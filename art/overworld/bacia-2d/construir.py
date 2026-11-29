"""Compila planta, materiais e peças da Bacia. Requer Python e Pillow."""
from pathlib import Path
from functools import lru_cache
from math import sin, cos, floor, hypot, exp
import argparse
import json
import random
from PIL import Image, ImageDraw, ImageColor
from pecas import build, TREES
from fauna import HABITATS
from regiao import WIDTH, HEIGHT, LANDMARKS, track, geography, stone_color

SOURCE=Path(__file__).resolve().parent
OUT=SOURCE.parents[2]/'godot/assets/overworld/bacia-2d'
W,H=WIDTH,HEIGHT
BANKS=[(10,12),(10,12),(10,12),(10,12),(10,12),(9,13),(8,14),(8,14),
       (9,14),(10,13),(10,12),(10,12),(10,12),(10,13),(11,13),(11,14),
       (11,14),(10,13),(10,13),(9,12)]

def path_distance(x,y):
    return min(track(x,y), max(x-23, abs(y-(10.9+1.8*sin((min(x,9)-9)*.36))) -1.12-.58*exp(-((x-5)/2)**2)))

def project(u,v,z):
    return round(24+24*(u-v)),round(44+12*(u+v)-z)

def base(x,y):
    lo,hi=BANKS[min(y,19)]; wet=lo<=x<=hi
    deck=wet and y in (10,11)
    z=16 if wet and y<5 else -12 if wet else 24 if y<5 else 16 if x>=17 else 0
    slope=15<=x<=16 and 9<=y<=12
    if slope:z=(x-15)*8
    return geography(dict(x=x,y=y,wet=wet,bridge=deck,left=z,right=z+(8 if slope else 0),material='natural'))

@lru_cache(maxsize=None)
def color(hex_value):
    return ImageColor.getrgb(hex_value)+(255,)

def surface(X,Y,cell,coast):
    # A textura contínua em coordenadas de mundo atravessa as emendas do atlas.
    p=sin(X*2.5+Y*.47)+.64*cos(Y*2.8-X*.39)+.28*sin(X*9+Y*8)
    if cell['zone'] in ('basalto','galeria','serra','gelo','lava'):
        p=.91*sin(X*1.3+Y*.78+1.8*sin(Y*.83))+.60*cos(Y*2.1-X*.71+sin(X*1.7))+.26*sin(7*X+3*Y)*cos(5*Y)
    grain=.035*sin(X*23+Y*17)+.04*cos(X*11-Y*13)
    if cell['wet']:
        distance=min((hypot(max(x-X,0,X-x-1),max(y-Y,0,Y-y-1)) for x,y in coast),default=4)
        depth=distance+.10*p
        return '#a6d5b8' if depth<.09 else '#77bcb2' if depth<.31 else '#52aaa9' if depth<.64 else '#3c949e' if depth<1.04 else '#317e91' if p<.9 else '#368796'
    s=path_distance(X,Y)+grain+.12*sin(X*3+Y*2)
    if cell['material']=='terra':s=-.8
    if cell['material']=='grama':s=2
    regional=stone_color(cell['zone'],p,s)
    if regional and cell['material']=='natural':return regional
    if s<-.16:return '#d8af77' if p<-1.18 else '#e2bc86' if p<.6 else '#e9c997'
    if s<0:return '#cbb27b'
    if s<.10:return '#b2af70'
    return '#81aa69' if p<-1.05 else '#90b770' if p<.40 else '#9cc078' if p<1.33 else '#a5c67e'

def draw_face(im,a,b,da,db,side,rng,flat,zone):
    if max(da,db)<=0:return
    shape=[a,b,(b[0],b[1]+db),(a[0],a[1]+da)]
    mask=Image.new('L',im.size);ImageDraw.Draw(mask).polygon(shape,fill=255)
    colors=['#736453','#8f7c63','#a38b6b','#c0a580'] if side else ['#5d5b52','#786e60','#8a7c68','#9f9177']
    if zone=='gelo':colors=['#5a8caa','#7aaec1','#a2cfd7','#dcf5ec']
    elif zone in ('basalto','galeria','lava'):colors=['#424250','#585564','#746974','#93848a']
    layer=Image.new('RGBA',im.size,colors[1]);d=ImageDraw.Draw(layer)
    if not flat:
        for j in range(-1,6):
            for k in range(4):
                t=(k+.25*(j%2))/3
                px=a[0]+(b[0]-a[0])*t;py=a[1]+(b[1]-a[1])*t+j*8
                w=rng.randrange(4,9)
                poly=[(px-w,py),(px-w+2,py-4),(px+2,py-5),(px+w,py-3),(px+w-2,py+2),(px-2,py+4)]
                d.polygon(poly,fill=rng.choice(colors[:3]));d.line(poly[1:3],fill=colors[3])
        d.line([a,b],fill=colors[3] if zone in ('gelo','basalto','galeria') else '#6d8e55',width=2)
    im.paste(layer,(0,0),mask)

def paint(c,grid,flat,path_distance=path_distance,surface=surface):
    x,y=c['x'],c['y'];rng=random.Random(491*x+773*y)
    z=lambda u:c['left']+(c['right']-c['left'])*u
    corners=[project(u,v,z(u)) for u,v in [(0,0),(1,0),(1,1),(0,1)]]
    im=Image.new('RGBA',(50,90));d=ImageDraw.Draw(im)
    for side,(nx,ny) in enumerate([(x+1,y),(x,y+1)]):
        n=grid.get((nx,ny),{'left':-16,'right':-16})
        a,b=(corners[1],corners[2]) if not side else (corners[2],corners[3])
        da=c['right']-(n['right'] if side else n['left'])
        db=(c['left'] if side else c['right'])-n['left']
        draw_face(im,a,b,max(0,da),max(0,db),side,rng,flat,c['zone'])
    coast=[(i,j) for i in range(x-2,x+3) for j in range(y-2,y+3) if (i,j) in grid and not grid[i,j]['wet']] if c['wet'] else []
    d.polygon(corners,fill='#4390a1' if c['wet'] else stone_color(c['zone'],0,1) or '#92b775')
    for py in range(min(p[1] for p in corners),max(p[1] for p in corners)+1):
        for px in range(49):
            diff=(px-24)/24;u=(py-44+c['left']+12*diff)/(24-c['right']+c['left']);v=u-diff
            if not (-.012<=u<=1.012 and -.012<=v<=1.012):continue
            if flat:
                col='#529ab6' if c['wet'] else '#d59652' if c['left']!=c['right'] else '#e1c797' if path_distance(x+u,y+v)<0 else '#82a477' if c['left'] else '#a2c184'
            else:col=surface(x+u,y+v,c,coast)
            im.putpixel((px,py),color(col))
    if not flat and c['wet'] and not c['bridge'] and y in (6,7,13,16,17) and (x+y)%3==0 and coast:
        for _ in range(4):
            u,v=rng.uniform(.22,.76),rng.uniform(.22,.78)
            px,py=project(u,v,z(u))
            d.ellipse((px-3,py-1,px+3,py+1),fill='#5c9668')
            d.line((px-2,py-1,px+1,py-1),fill='#a5bb78')
            d.point((px+2,py),fill='#48939a')
    if not flat and not c['wet'] and c['zone'] in ('serra','gelo','basalto','galeria','lava'):
        for k in range(rng.randrange(4,12)):
            u,v=rng.uniform(.14,.86),rng.uniform(.14,.86)
            px,py=project(u,v,z(u));zone=c['zone']
            if zone=='lava':
                if k%4==0:d.line((px-3,py+1,px,py-1,px+2,py-1),fill='#ffcb76')
            else:
                shade,light=('#a8c5cc','#f0f3e9') if zone=='gelo' else ('#918f80','#c4bca7') if zone=='serra' else ('#645d68','#a39492')
                n=rng.randrange(1,5)
                d.line((px-n,py+1,px,py,px+n,py),fill=shade)
                d.line((px,py-1,px+n-1,py-1),fill=light)
    if not flat and not c['wet'] and c['zone'] not in ('lava','gelo','basalto','galeria','cidade','praia'):
        for j in range(7):
            u,v=rng.uniform(.07,.93),rng.uniform(.07,.93)
            px,py=project(u,v,z(u))
            if path_distance(x+u,y+v)<-.14 or c['material']=='terra':
                if j<3:
                    d.line((px-1,py,px+2,py),fill='#caa771');d.point((px,py-1),fill='#f1d7a5')
            elif sin(x+y*.32)+cos(y-x*.42)>.25:
                d.line((px-2,py-2,px,py,px+2,py-3),fill='#759c5f');d.point((px+1,py-2),fill='#b2cf88')
    deck=c.get('deck',1)
    if c['bridge']:
        for k in range(5):
            a,b=k/5,(k+1)/5
            d.polygon([project(a,0,deck),project(b,0,deck),project(b,1,deck),project(a,1,deck)],fill=['#bf945f','#caa16d','#b68a59'][(k+x)%3])
            d.line([project(a,0,deck),project(a,1,deck)],fill='#765b49')
            d.line([project(a+.055,.12,deck),project(a+.055,.74,deck)],fill='#d9b681')
    return im

def compile_map(overrides):
    grid={(x,y):base(x,y) for y in range(H) for x in range(W)}
    for edit in overrides:
        c=grid[edit['x'],edit['y']]
        if 'material' in edit:
            m=edit['material'];c['material']=m
            if m!='natural':c.update(zone='campo',wet=m=='agua',bridge=False,left=-12 if m=='agua' else max(0,c['left']),right=-12 if m=='agua' else max(0,c['right']))
        if 'left' in edit:c.update(left=edit['left'],right=edit['right'])
    props=[];trees=[]; rng=random.Random(276)
    original=[(x,y) for y in range(20) for x in range(25)]
    for x,y in original+[key for key in grid if key[0]>=25 or key[1]>=20]:
        c=grid[x,y]
        u,v=x+rng.uniform(.32,.68),y+rng.uniform(.32,.68)
        if c['wet'] or c['left']!=c['right'] or hypot(u-4.5,v-13.5)<1.8:continue
        edge=path_distance(u,v)
        if edge<.45 or any(hypot(u-a,v-b)<1.25 for a,b in LANDMARKS):continue
        biome=c['zone']
        if biome in ('lava','gelo','serra','basalto','galeria'):
            if biome!='lava' and rng.random()<(.18 if biome=='gelo' else .10):
                options={'gelo':['pinheiro','neve','cristal-gelo'],'serra':['crista','rochedo'],'basalto':['basalto','cinza'],'galeria':['basalto','quartzo']}
                props.append([u,v,rng.choice(options[biome])])
            continue
        bank=any(grid.get((x+i,y+j),{}).get('wet') for i,j in [(1,0),(-1,0),(0,-1),(0,1)])
        patch=sin(x*1.07+y*.56)+cos(y*1.37-x*.40)
        if patch>.0 and edge>1 and not bank and rng.random()<.53:
            typ=1 if patch>1.45 else 2 if x>=16 else 3 if rng.random()<.09 else 0
            trees.append([u,v,typ])
        elif bank or (patch>.3 and rng.random()<.76):
            name=rng.choice(['junco','rochedo','junco','flores'] if bank else ['moita','flores','moita','rochedo'])
            props.append([u,v,name])
    props.extend([[28.3,.76,'frente-gelo'],[30.0,.93,'frente-gelo'],[31.8,1.06,'cristal-gelo'],
                  [24.5,25.8,'arco'],[23.2,25.8,'quartzo'],[25.9,25.6,'basalto'],
                  [22.2,25.4,'espigao'],[27.4,24.9,'espigao'],
                  [29.1,1.7,'parede-gelo'],[30.8,1.7,'parede-gelo'],[32.5,1.8,'parede-gelo'],
                  [32.1,13.8,'espigao'],[35.2,14.4,'espigao'],[37.6,16.7,'basalto']])
    for e in overrides:
        if 'objeto' in e:
            x,y=e['x'],e['y'];trees=[t for t in trees if (floor(t[0]),floor(t[1]))!=(x,y)];props=[t for t in props if (floor(t[0]),floor(t[1]))!=(x,y)]
            name=e['objeto']
            if name in TREES:trees.append([x+.5,y+.5,TREES.index(name)])
            elif name!='vazio':props.append([x+.5,y+.5,name])
    cells=list(grid.values())
    for kind,flat in [('atlas',False),('volumes',True)]:
        im=Image.new('RGBA',(W*50,H*90))
        for c in cells:im.paste(paint(c,grid,flat),(50*c['x'],90*c['y']))
        im.save(OUT/(kind+'.png'))
    original_map=Path(__file__).resolve().parents[3]/'godot/assets/overworld/bacia-do-primeiro-vento/regiao.json'
    landmarks=[dict(item,u=u,v=v) for item,(u,v) in zip(json.loads(original_map.read_text(encoding='utf8'))['landmarks'],LANDMARKS,strict=True)]
    (OUT/'planta.json').write_text(json.dumps(dict(w=W,h=H,cells=cells,trees=trees,props=props,landmarks=landmarks,fauna=[[u,v,name,swims] for name,_,u,v,swims in HABITATS])))
    plan=Image.new('RGB',(W*16,H*16));d=ImageDraw.Draw(plan)
    for c in cells:
        x,y=c['x'],c['y'];col='#ab845b' if c['bridge'] else '#4e9caa' if c['wet'] else '#f78548' if c['zone']=='lava' else stone_color(c['zone'],.2,1) or ('#ddbd87' if path_distance(x+.5,y+.5)<0 else '#739d71' if c['left']>0 else '#9dbb78')
        d.rectangle((x*16,y*16,x*16+15,y*16+15),fill=col)
    for x,y,_ in trees:d.ellipse((x*16-3,y*16-3,x*16+3,y*16+3),fill='#426953')
    for index,(x,y) in enumerate(LANDMARKS,1):
        l=str(index)
        d.text((x*16,y*16),l,fill='white',stroke_width=1,stroke_fill='#384c48')
    plan.save(SOURCE/'planta.png')

if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--destino',type=Path);parser.add_argument('--planta',type=Path,default=SOURCE/'edicoes.json');args=parser.parse_args()
    edits=json.loads(args.planta.read_text(encoding='utf-8-sig')) if args.planta.exists() else []
    if args.destino:
        OUT=args.destino
        SOURCE=args.destino
    compile_map(edits)
    if not args.destino:build(OUT,SOURCE)


