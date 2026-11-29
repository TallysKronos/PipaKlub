"""Monta os charts a partir dos concepts e publica um atlas com marcadores por família."""
import json
import re
import unicodedata
from functools import lru_cache
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps, ImageFilter
from reportlab.pdfgen.canvas import Canvas

DEST = Path(__file__).resolve().parent
ATLAS = DEST.parent
ROOT = ATLAS.parents[2]
SRC = DEST / 'fontes'
STAGES = ['Bebê', 'Criança', 'Jovem', 'Adulto']
TITLES = ['Cafifa', 'Pipa', 'Arraia', 'Pandorga']
GREEN, PURPLE, INK = '#286c61', '#765490', '#20342f'

def read(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))

def slug(value):
    plain = unicodedata.normalize('NFKD', value).encode('ascii','ignore').decode()
    return re.sub(r'[^a-z0-9]+','-',plain.lower()).strip('-')

@lru_cache(maxsize=64)
def font(size, bold=False):
    return ImageFont.truetype('arialbd.ttf' if bold else 'arial.ttf', size)

def trim(im):
    gray = ImageChops.difference(im,Image.new('RGB',im.size,'white')).convert('L')
    return im.crop(gray.point(lambda p: 255 if p>44 else 0).getbbox() or (0,0,*im.size))

def cell(im, col, row, cols, rows):
    # Adult figures often occupy more than one third of the sheet width.
    # Cut in the actual white gutters of each row, preserving paws and wing tips.
    def dividers(profile, count):
        size=len(profile)
        step=size/count
        cuts=[0]
        for i in range(1,count):
            target=step*i
            left=max(cuts[-1]+1,round(target-.44*step))
            right=min(size-1,round(target+.44*step))
            costs=profile[left:right+1].astype(float)
            radius=max(1,int(step*.009))
            smooth=np.convolve(costs,np.ones(radius)/radius,mode='same')
            score=smooth+np.abs(np.arange(left,right+1)-target)/step*.9
            cuts.append(left+int(np.argmin(score)))
        return cuts+[size]
    ink=np.asarray(im).min(axis=2)<208
    ys=dividers(ink.sum(axis=1),rows)
    top,bottom=ys[row:row+2]
    xs=dividers(ink[top:bottom].sum(axis=0),cols)
    return trim(im.crop((xs[col],top,xs[col+1],bottom)))

def hero(path):
    # Pick the largest connected colored drawing; leave typography and line studies outside it.
    with Image.open(path) as im:
        im=im.convert('RGBA')
        white=Image.new('RGBA',im.size,'white')
        white.alpha_composite(im)
        im=white.convert('RGB')
    reduced=ImageOps.contain(im,(360,300))
    a=np.array(reduced).astype(int)
    saturated=(a.max(2)-a.min(2)>22)&(a.min(2)<228)
    mask=Image.fromarray((saturated*255).astype('uint8')).filter(ImageFilter.MaxFilter(11))
    marked=np.asarray(mask)>0
    # Walk once through horizontal ink runs and merge vertically adjacent components.
    parents=[]
    runs=[]
    previous=[]
    def leader(k):
        while parents[k]!=k:
            parents[k]=parents[parents[k]]
            k=parents[k]
        return k
    for y,line in enumerate(marked):
        bounds=np.flatnonzero(np.diff(np.r_[False,line,False]))
        current=[]
        for left,right in bounds.reshape(-1,2):
            ident=len(parents)
            parents.append(ident)
            for l,r,other in previous:
                if l<right and left<r:
                    parents[leader(other)]=leader(ident)
            current.append((left,right,ident))
            runs.append((left,y,right,ident,int(saturated[y,left:right].sum())))
        previous=current
    components={}
    for left,y,right,ident,count in runs:
        box=components.setdefault(leader(ident),[0,left,y,right,y+1])
        box[:]=[box[0]+count,min(box[1],left),min(box[2],y),max(box[3],right),y+1]
    largest=max(components.values(),default=None)
    best=(largest[0],largest[1:]) if largest else None
    if best is None:
        return im
    x0,y0,x1,y1=best[1]
    sx,sy=im.width/reduced.width,im.height/reduced.height
    return im.crop((max(0,int(x0*sx)-3),max(0,int(y0*sy)-3),min(im.width,int(x1*sx)+3),min(im.height,int(y1*sy)+3)))

def clean(name):
    name=re.sub(r'^Adulto — Lince de Cerco', 'Lince de Cerco',name)
    return re.sub(r'\s*\((nome proposto|proposto|proposta|rótulo)\)','',name)

def render(title,nodes,edges,footer,dest):
    W,H=2100,1390
    im=Image.new('RGB',(W,H),'#f9faf6')
    d=ImageDraw.Draw(im)
    d.text((60,44),'SOULMONSTERS    /    ATLAS DE REMONTAS',font=font(22,True),fill=GREEN)
    d.text((56,86),title,font=font(53,True),fill=INK)
    d.line((60,171,2040,171),fill='#bdcbc4',width=2)
    coords={}
    for stage in range(4):
        x=60+stage*516
        d.text((x,198),TITLES[stage],font=font(31,True),fill=INK)
        d.text((x,240),STAGES[stage],font=font(21),fill=GREEN)
        col=[n for n in nodes if n['stage']==stage]
        step=min(460,910/max(len(col),1))
        h=int(min(390,step-20))
        for i,n in enumerate(col):
            cy=int(744+(i-(len(col)-1)/2)*step)
            coords[n['id']]=(x,cy,h)
    for a,b,prop in edges:
        x,y,_=coords[a];xx,yy,_=coords[b]
        turn=x+460+(12 if prop else 0)
        c=PURPLE if prop else GREEN
        d.line([(x+419,y),(turn,y),(turn,yy),(xx,yy)],fill=c,width=4)
    for n in nodes:
        x,y,h=coords[n['id']]
        top=y-h//2
        color=PURPLE if n['new'] else GREEN
        d.rounded_rectangle((x,top,x+419,top+h),radius=16,fill='white',outline=color,width=3)
        obj=ImageOps.contain(n['art'],(391,h-86),Image.Resampling.LANCZOS)
        im.paste(obj,(x+(419-obj.width)//2,top+10+(h-86-obj.height)//2))
        size=24
        while d.textlength(n['name'],font=font(size,True))>398 and size>11: size-=1
        d.text((x+209,top+h-47),n['name'],anchor='mm',font=font(size,True),fill=INK)
        d.text((x+209,top+h-20),'Proposta' if n['new'] else 'Concept do acervo',anchor='mm',font=font(15),fill=color)
    d.line((60,1237,2040,1237),fill='#bdcbc4',width=2)
    d.text((60,1264),footer,font=font(22),fill=INK)
    d.text((60,1320),'Verde · percurso de referência        Violeta · ramificação ou ligação proposta',font=font(18),fill=GREEN)
    im.save(dest)
    ids={n['id'] for n in nodes}
    assert len(ids)==len(nodes)
    stages={n['id']:n['stage'] for n in nodes}
    assert all(stages[a]+1==stages[b] for a,b,_ in edges)
    reached={n for n,s in stages.items() if s==0}
    for s in range(3):
        reached.update(b for a,b,_ in edges if stages[a]==s and a in reached)
    assert reached==ids,(title,ids-reached)
    assert any(sum(a==k for a,_,_ in edges)>1 for k in ids),title
    return {'familia':title,'arquivo':dest.name,'formas':[{k:v for k,v in n.items() if k!='art'} for n in nodes],'ligacoes':[{'origem':a,'destino':b,'proposta':p} for a,b,p in edges]}

def main(selection=None):
    charts=[]
    catalog=read(ATLAS/'rotas.json')
    for row in read(SRC/'rotas.json'):
        if selection and row['key'] not in selection: continue
        g=catalog[row['page']]
        nodes=[dict(id=f['id'],name=clean(f['nome']),stage=STAGES.index(f['estagio']),new=f['arte_nova'],art=hero(ROOT/f['imagem']),source=f['imagem']) for f in g['formas']]
        links=list(dict.fromkeys((e['origem'],e['destino'],e['proposta']) for e in g['ligacoes_ilustradas']))
        key=row['key'];stage=row['stage']
        if key=='corvotengu':
            # Ordem explicitada em onis-do-vento-bravio/pre-evolucoes-v1/LINHAGENS.md.
            next(n for n in nodes if n['id']=='lequeiro')['stage']=2
            links=[('penabroto','bicapena',False),('bicapena','lequeiro',False),('lequeiro','corvotengu',False)]
        # Repair missing recorded links only as explicit proposals.
        for n in nodes:
            if n['stage'] and not any(b==n['id'] for _,b,_ in links):
                parent=next(p for p in nodes if p['stage']==n['stage']-1)
                links.append((parent['id'],n['id'],True))
        parent=next(n for n in nodes if n['stage']==stage-1)
        source=SRC/('art-%02d.png'%row['group'])
        with Image.open(source) as sheet:
            art=cell(sheet.convert('RGB'),row['slot']%2,row['slot']//2,2,2)
        nid=key+'-ramo-'+slug(row['name'])
        nodes.append(dict(id=nid,name=row['name'],stage=stage,new=True,art=art,source=source.name))
        pre=SRC/('pre-%02d.png'%row['group'])
        with Image.open(pre) as sheet:
            sheet=sheet.convert('RGB')
            child_art=cell(sheet,row['slot'],0,4,2)
            young_art=cell(sheet,row['slot'],1,4,2)
        baby=next(n for n in nodes if n['stage']==0)
        # The new children and adolescents have descriptive field labels pending naming.
        child_id=nid+'-crianca'
        nodes.append(dict(id=child_id,name=row['name']+' · aprendiz',stage=1,new=True,art=child_art,source=pre.name))
        links.append((baby['id'],child_id,True))
        if stage==3:
            young_id=nid+'-jovem'
            nodes.append(dict(id=young_id,name=row['name']+' · jovem',stage=2,new=True,art=young_art,source=pre.name))
            links.extend([(child_id,young_id,True),(young_id,nid,True)])
        else:
            links.append((child_id,nid,True))
        if stage==2:
            end=next(n for n in reversed(nodes) if n['stage']==3)
            links.append((nid,end['id'],True))
        text=row['brief'].split('. ')[0].rstrip('.')+'.'
        if len(text)>147: text=row['name']+' · '+('Jovem alternativo' if stage==2 else 'Adulto alternativo')
        charts.append(render(clean(g['familia']),nodes,links,text,DEST/(key+'.png')))
    origins={r['key']:r for r in read(SRC/'origens.json')}
    for line in (DEST/'linhagens.txt').read_text(encoding='utf8').splitlines():
        if not line or line.startswith('#'):continue
        key,*parts=line.split('|')
        if selection and key not in selection: continue
        row=origins[key]
        names=parts[:6]
        index=next((i for i,n in enumerate(names) if slug(n)==slug(row['name'])),None)
        assert index is not None,(key,row['name'])
        sheetpath=SRC/('origem-'+key+'.png')
        with Image.open(sheetpath) as sheet:
            sheet=sheet.convert('RGB')
            pieces=[cell(sheet,c,r,3,2) for c,r in [(0,0),(0,1),(1,0),(2,0),(1,1),(2,1)]]
        ref=ROOT/'art/creatures/soulsmonsters concept art'/Path(row['path']).name
        pieces[index]=hero(ref)
        nodes=[dict(id=slug(n),name=n,stage=s,new=i!=index,art=pieces[i],source=ref.relative_to(ROOT).as_posix() if i==index else sheetpath.name) for i,(n,s) in enumerate(zip(names,[0,1,2,3,2,3]))]
        links=[(nodes[a]['id'],nodes[b]['id'],True) for a,b in [(0,1),(1,2),(2,3),(1,4),(4,5)]]
        charts.append(render(row['name'],nodes,links,'Caminhos propostos · '+parts[6]+'   /   '+parts[7],DEST/(key+'.png')))
    if not selection:
        (DEST/'charts.json').write_text(json.dumps(charts,ensure_ascii=False,indent=2),encoding='utf8')
    return charts

if __name__=='__main__':
    import sys
    main(set(sys.argv[1:]))

