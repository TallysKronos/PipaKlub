"""Produz as vistas e animações do atlas. Grava manifestos apenas após validar o lote completo."""
import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageOps

from preparar import ROOT, TMP, OUT, RUNTIME, STAGES, read

HEIGHTS=(41,55,70,84)
SIZE=112
GROUND=100
FRAMES={'idle':4,'walk':6}
# Indices da folha, da esquerda para a direita. A vista original aponta para leste.
FRONT_EAST={
    3:{0,4,5,6},35:{4,5,6,7},36:{1,3,4,5,6,7},37:{0,1,4,5,6},
    38:{1,2,3,4,5,6,7},39:{0,1,2,3,4,5,6,7},
    40:{0,1,2,3,5,6,7},41:{0,1,2,3,4,5,6,7},
    42:{0,1,2,3},43:{1,2,3,4,7},44:{0,1,2,3,4,5,6,7},
    45:{0,1,2,3,4,6,7},46:{0,1,4,5,6},47:{0,1,2},
    48:{2,3,4,5,6,7},49:{6,7},50:{0,1},58:{0,1,2,3,4,5,7},
}
VIEWS=RUNTIME/'overworld-v2'
ANIM=RUNTIME/'overworld-animations-v1'
SOURCES=OUT/'mestres'
REPORT=OUT/'producao.json'

def write_json(path,data):
    tmp=path.with_suffix('.tmp')
    tmp.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    os.replace(tmp,path)

def sectors(profile,count):
    total=len(profile);stride=total/count
    result=[0]
    for i in range(1,count):
        target=i*stride;lo=int(target-stride*.32);hi=int(target+stride*.32)
        values=np.convolve(profile.astype(float),np.ones(5)/5,mode='same')
        cost=values[lo:hi]+np.abs(np.arange(lo,hi)-target)/stride*.4
        result.append(lo+int(np.argmin(cost)))
    return result+[total]

def silhouettes(img,count):
    arr=np.asarray(img)
    ink=arr.min(axis=2)<178
    # Ignore tiny compression noise and retain the blank half on the final batch.
    bottom=np.nonzero(ink.sum(axis=1)>6)[0][-1]+1
    rows=2 if count<=4 else 4
    used=img.height if rows==4 or bottom>img.height*.74 else min(img.height,int(bottom*1.065))
    ys=sectors(ink[:used].sum(axis=1),rows)
    result={}
    for y in range(rows):
        top,end=ys[y:y+2]
        cols=min(4,count-(y//2)*4)
        xs=sectors(ink[top:end].sum(axis=0),cols)
        for c in range(cols):
            crop=img.crop((xs[c],top,xs[c+1],end))
            result[y//2*4+c,y%2]=extract(crop)
    return result

def extract(crop):
    # Only discard near-white pixels connected to the exterior; preserve white fur.
    rgb=np.asarray(crop.convert('RGB'))
    low=rgb.min(2)
    bg=(low>=228)&((rgb.max(2)-low)<22)
    # Label horizontal runs. All runs touching the padded perimeter belong to the outside.
    padded=np.pad(bg,1,constant_values=True)
    exterior=np.zeros_like(padded)
    stack=[(0,0)]
    height,width=padded.shape
    while stack:
        x,y=stack.pop()
        if exterior[y,x]:continue
        stops=np.flatnonzero(~padded[y])
        left=stops[stops<x]
        right=stops[stops>x]
        a=left[-1]+1 if len(left) else 0
        b=right[0] if len(right) else width
        exterior[y,a:b]=True
        for yy in (y-1,y+1):
            if not 0<=yy<height:continue
            available=padded[yy,a:b]&~exterior[yy,a:b]
            starts=np.flatnonzero(available & ~np.r_[False,available[:-1]])
            stack.extend((int(a+xx),yy) for xx in starts)
    assert exterior.sum()>padded.size*.025,'Fundo não isolado'
    alpha=np.where(exterior[1:-1,1:-1],0,255).astype('uint8')
    image=crop.convert('RGBA')
    image.putalpha(Image.fromarray(alpha))
    if not image.getbbox():raise ValueError('Célula vazia')
    return image.crop(image.getbbox())

def fit_views(pair,stage):
    goal=HEIGHTS[stage]
    height=min(goal,*[round(104*im.height/im.width) for im in pair])
    height=max(1,height)
    scaled=[]
    for im in pair:
        thumb=im.resize((min(104,max(1,round(im.width*height/im.height))),height),Image.Resampling.LANCZOS)
        thumb.putalpha(thumb.getchannel('A').point(lambda a:255 if a>=146 else 0))
        scaled.append(thumb)
    colors=np.concatenate([np.asarray(i.convert('RGB'))[np.asarray(i.getchannel('A'))>0] for i in scaled],axis=0)
    palette=Image.fromarray(colors[None,:,:]).quantize(colors=20,method=Image.Quantize.MEDIANCUT)
    frames=[]
    for im in scaled:
        pal=im.convert('RGB').quantize(palette=palette,dither=Image.Dither.NONE).convert('RGBA')
        pal.putalpha(im.getchannel('A'))
        bbox=pal.getbbox()
        if not bbox: raise ValueError('Forma vazia após normalizar')
        pal=pal.crop(bbox)
        cell=Image.new('RGBA',(SIZE,SIZE));cell.alpha_composite(pal,((SIZE-pal.width)//2,GROUND-pal.height))
        frames.append(cell)
    return frames

def motion_type(row):
    name=(row['family']+' '+row['name']).casefold()
    if row['stage']==0:return 'flutuação'
    if any(k in name for k in ('morsa','marfenda','anaconda','jarabrasa','serpente','riovela','boto','marulume','caracol','lunafauce','vortent','alvorraia','azulongo','coroabiss','makaréu','cavalo-marinho','najarcal','marenove')):return 'ondulação'
    if any(k in name for k in ('flautrevo','pteralis','araruna','auriflama','grifar','carcará','azulão','melicódia','corvotengu','vesper','coruja')):return 'voo'
    return 'passada'

Y,X=np.indices((SIZE,SIZE),dtype=float)

def animate(frame,kind,action):
    # Sample the authored pose without interpolation to preserve clusters and palette.
    pixels=np.asarray(frame);l,t,r,b=frame.getbbox()
    h=b-t;w=r-l
    vertical=np.clip((Y-t)/max(1,h-1),0,1)
    horizontal=np.clip((X-(l+r)/2)/max(1,w/2),-1,1)
    lower=np.clip((vertical-.48)/.52,0,1)
    seq=[]
    phases=([0,math.pi/2,0,-math.pi/2] if action=='idle' else [i*math.tau/6 for i in range(6)])
    for phase in phases:
        sine=math.sin(phase)
        dx=np.zeros_like(X);dy=np.zeros_like(Y)
        if action=='idle':
            dy=sine*(1-vertical)*max(1.25,h*.023)
            dx=sine*horizontal*np.sin(vertical*math.pi)*max(1,w*.014)
        elif kind=='passada':
            dx=sine*lower*np.tanh(horizontal*4)*max(2,w*.075)
            dy=lower*(sine*np.tanh(horizontal*4))*(h*.050)+abs(sine)*(1-lower)*1.4
        elif kind=='voo':
            dy=sine*(1+abs(horizontal)**1.7*max(2,h*.084))
            dx=sine*horizontal*2
        elif kind=='ondulação':
            dx=sine*np.sin(vertical*math.pi*1.6+horizontal)*max(2,w*.046)
            dy=sine*horizontal*max(1.3,h*.032)
        else:
            dy=sine*(1.6+vertical)
            dx=sine*horizontal*1.25
        # The widest tails have only a few pixels of side clearance in the runtime cell.
        dx=np.clip(dx,-max(0,l-2),max(0,SIZE-r-2))
        px=np.clip(np.rint(X-dx).astype(int),0,SIZE-1)
        py=np.clip(np.rint(Y-dy).astype(int),0,SIZE-1)
        seq.append(Image.fromarray(pixels[py,px]))
    return seq

def save_checked(path,im):
    path.parent.mkdir(parents=True,exist_ok=True)
    temp=path.with_suffix('.part')
    im.save(temp,format='PNG')
    os.replace(temp,path)

def produce(row,pair):
    key=row['sprite'];frames=fit_views(pair,row['stage'])
    if row['slot'] in FRONT_EAST.get(row['lote'],set()):
        frames[0]=ImageOps.mirror(frames[0])
    kind=motion_type(row)
    rest=Image.new('RGBA',(224,112))
    for i,frame in enumerate(frames):rest.paste(frame,(112*i,0))
    save_checked(VIEWS/key/'duas-vistas.png',rest)
    for action,n in FRAMES.items():
        sheet=Image.new('RGBA',(112*n,224))
        for v,frame in enumerate(frames):
            seq=animate(frame,kind,action)
            assert len({img.tobytes() for img in seq})>=2,(key,action)
            for j,img in enumerate(seq):
                l,t,r,b=img.getbbox()
                assert 0<l<r<112 and 0<t<b<112,(key,action,img.getbbox())
                sheet.paste(img,(112*j,112*v))
        save_checked(ANIM/key/(action+'.png'),sheet)
    colors={p[:3] for p in rest.getdata() if p[3]}
    assert len(colors)<=20 and all(f.getbbox()[3]==GROUND for f in frames),key
    def uri(p):return 'res://'+p.relative_to(ROOT/'godot').as_posix()
    stat=dict(id=key,name=row['name'],family=row['family'],stage=STAGES[row['stage']],height=frames[0].getbbox()[3]-frames[0].getbbox()[1],colors=len(colors),image=uri(VIEWS/key/'duas-vistas.png'),sheet=f'{key}/duas-vistas.png',source=row['source'],method='atlas-pixel-duas-vistas',sha256=hashlib.sha256((VIEWS/key/'duas-vistas.png').read_bytes()).hexdigest())
    anim=dict(idle=uri(ANIM/key/'idle.png'),walk=uri(ANIM/key/'walk.png'),frame_counts=FRAMES,idle_durations=[.4,.15,.4,.15],art_version='atlas-ramificado-v1')
    return dict(id=key,visual=stat,animacao=anim,movimento=kind,lote=row['lote'],slot=row['slot'])

def main(numbers=None):
    records=read(OUT/'inventario.json')
    batches={}
    for r in records:
        if not r['existente']:batches.setdefault(r['lote'],[]).append(r)
    made=[]
    SOURCES.mkdir(exist_ok=True)
    for number,items in batches.items():
        if numbers and number not in numbers:continue
        name=f'sprite-{number:03}'
        src=SOURCES/(name+'.webp')
        if not src.exists():
            with Image.open(TMP/(name+'.png')) as img:img.convert('RGB').save(src,lossless=True,method=1)
        with Image.open(src) as img:
            im=img.convert('RGB')
            if number==65:
                # The last master repeats the same four forms on its lower half.
                im=im.crop((0,0,im.width,im.height//2))
            parts=silhouettes(im,len(items))
        for row in items:
            if row.get('reutilizar'):continue
            made.append(produce(row,[parts[row['slot'],v] for v in (0,1)]))
        print(number,len(made),flush=True)
    if numbers:return
    for path,field in [(VIEWS/'manifest.json','visual'),(ANIM/'manifest.json','animacao')]:
        manifest=read(path)
        for item in made:
            old=manifest.get(item['id'])
            if old and old!=item[field] and old.get('method',old.get('art_version')) not in ('atlas-pixel-duas-vistas','atlas-ramificado-v1'):
                raise ValueError('Entrada existente divergente: '+item['id'])
            manifest[item['id']]=item[field]
        write_json(path,manifest)
    write_json(REPORT,made)
if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('lotes',type=int,nargs='*')
    main(set(parser.parse_args().lotes))

