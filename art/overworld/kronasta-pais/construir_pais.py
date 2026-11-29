"""Gera os setores nacionais. Execute com Python e Pillow a partir de qualquer pasta."""
import argparse
import json
import math
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from functools import lru_cache
from pathlib import Path
from PIL import Image, ImageDraw

from urbanismo import CIVIC, CORE, Paving, crossings, paving_color, ground_floor, street_light, doorway
from moradores import RESIDENTS
from territorio import ROOT, OUT, BASE, W, H, SITES, VEGETATION, TOWNS, PROVINCES, geography
sys.path.insert(0,str(ROOT/'art/overworld/bacia-2d'))
from construir import paint, surface
from pecas import foliage, KIT, TREES

PIECES={
    'banco-praca':('aracati-v1/banco.png',20),'banca-feira':('cais-v1/banca.png',44),
    'mastro-cais':('cais-v1/mastro.png',72),'luz-rua':('centro-studio-v1/poste-de-rua.png',69),
    'moinho':('planicies-v1/pecas/moinho.png',114),'feno':('planicies-v1/pecas/feno.png',12),
    'buriti':('veredas/pecas/buriti.png',44),'costeira':('aracati-v1/arvore-costeira.png',47),
    'abrigo':('gelo-v1/pecas/abrigo.png',76),'fornos':('industrial-v1/pecas/caldeiras.png',101),
    'barco':('cais-v1/barco.png',47),'poste':('mirante-v1/poste.png',37),
}
for name,source,height in [('cooperativa','sede-cooperativa',52),('mercado','papelaria',43),('observatorio','observatorio-almatico',69),('meteo','estacao-meteorologica',48),('oficina','oficina-reparos',48),('armazem','centro-logistico',59),('casa','casa-jardim',42),('torre','torre-elos',93),('cartografia','editora-cartografica',58),('cafe','cafe-do-vento',43),('clube','clube-pipeiros',56),('sobrado','sobrado-varanda',57),('clinica','clinica-elos',49)]:
    PIECES[name]=(f'urbano/pecas/{source}-default.png',round(height*2.35))
PALETTES={
    'campina':('#819752','#a4b967','#bdd282','#d2bd78'),
    'serra':('#839aa9','#acbdc2','#cad9dc','#e5ede7'),
    'ferro':('#876d64','#a28472','#b49c80','#c6ac89'),
    'veredas':('#557c63','#779963','#94b278','#acca86'),
    'matriz':('#829583','#a0af90','#b1bea2','#c4c9a9'),
    'costa':('#b2ac79','#d9c38c','#e7d3a1','#f2dfb3'),
}
FAUNA={'campina':['brotim','folhante'],'serra':['alvaneve','caravento'],'ferro':['dirum','braseco'],'veredas':['folhante','brotim'],'matriz':['caravento','folhante'],'costa':['caravento','brotim']}

def write_json(path,data):
    path.write_text(json.dumps(data,ensure_ascii=False,separators=(',',':')),encoding='utf8')

def route_mask(spec,sites,seed):
    _,center,look,village,*_=sites
    resolution=12
    im=Image.new('L',(W*resolution,H*resolution),0)
    d=ImageDraw.Draw(im)
    def line(points,width,value):
        pts=[(round(x*resolution),round(y*resolution)) for x,y in points]
        d.line(pts,fill=value,width=round(width*resolution),joint='curve')
    routes=[]
    for e in spec['exits']:
        x,y=e['x'],e['y'];cx,cy=center
        a,b={'norte':(0,1),'sul':(0,-1),'oeste':(1,0),'leste':(-1,0)}[e['side']]
        routes.append([(x-a,y-b),(x+3*a,y+3*b),((x+cx)/2+2*b*math.sin(seed),(y+cy)/2+2*a*math.cos(seed)),center])
    routes.extend([[center,(look[0],center[1]-2),look],[center,(center[0]+2,village[1]),village]])
    if spec['province'] in ('matriz','campina','veredas'):
        routes.append([look,(village[0],look[1]+2),village])
    for width,value in [(3.4,65),(2.6,150),(1.94,255)]:
        for route in routes:line(route,width,value)
    pix=im.load()
    def sample(u,v):
        return pix[min(W*resolution-1,max(0,int(u*resolution))),min(H*resolution-1,max(0,int(v*resolution)))]
    return sample

def generate(key,dest=None,edits=None):
    chart=geography(); spec=chart[key];prov=spec['province'];sites=SITES[key]
    title,center,look,town,landmark,signature,note=sites
    seed=list(SITES).index(key)+125;i=ord(key[-1])-97
    rng=random.Random(seed);mask=route_mask(spec,sites,seed)
    target=Path(dest) if dest else OUT/key;target.mkdir(parents=True,exist_ok=True)
    paving=Paving(W,H)
    if key in CORE:paving.street(key)
    def path(u,v):return -1 if paving.at(u,v) else 1.6-mask(u,v)/92.
    def sea(u,v):
        if key=='costa-c' and 13<u<35:return v>=27
        if prov=='costa':return v>28.3+3.4*math.sin(u*.18+i*1.8)+1.8*math.cos(u*.34+i)
        if prov=='matriz':return abs(u-(9+9*i+1.1*math.sin(v*.11)))<1.15 and (i!=1 or v<13)
        if prov=='veredas':
            axis=18+7*math.sin(v*.15+i)+4*math.sin(v*.32+.8)
            return abs(u-axis)<2.4 or (i!=0 and abs(u-(35-4*math.sin(v*.21+i)))<1.8)
        if prov=='campina':return abs(u-(7+9*i+2*math.sin(v*.21)))<1.1
        return ((u-(9+11*i))/5.2)**2+((v-(22-4*i))/3.2)**2<1
    def level(x):
        stops=[0,W]+[e['x'] for e in spec['exits'] if e['side'] in ('norte','sul')]
        return max(0,min(12 if prov in ('serra','ferro') else 4,2*int(min(abs(x-a) for a in stops)-1)))
    grid={}
    for y in range(H):
        for x in range(W):
            u=x+.5;v=y+.5;lr=[level(x),level(x+1)];wet=sea(u,v)
            if key not in ('campina-c','costa-c') and min(math.dist((u,v),p) for p in (center,town,look))<2.65:wet=False
            if any(math.hypot(u-e['x'],v-e['y'])<3.8 for e in spec['exits']):wet=False
            zone={'serra':'gelo','ferro':'basalto','costa':'praia','matriz':'cidade','veredas':'brejo','campina':'campo'}[prov]
            ridge=math.sin(u*.15+seed)*.8+math.cos(v*.27-seed)*.55+math.sin(u*.32-v*.19)*.36
            if not wet and not paving.at(u,v) and mask(u,v)==0 and ridge>.82 and min(math.dist((u,v),p) for p in (center,town,look))>4 and min(math.hypot(u-e['x'],v-e['y']) for e in spec['exits'])>4:
                lift=(16 if ridge>1.27 else 8) if prov in ('serra','ferro') else 6
                lr=[z+lift for z in lr]
            deck=False
            c=dict(x=x,y=y,left=-9 if wet else lr[0],right=-9 if wet else lr[1],wet=wet,bridge=deck,material='natural',zone=zone)
            if deck:c['deck']=round((lr[0]+lr[1])/2)
            grid[x,y]=c
    crossings(grid,W,H,key,mask)
    if key=='costa-c':
        for y in range(26,32):
            for x in range(24,27):
                grid[x,y].update(bridge=True,axis='v')
    for (x,y),c in grid.items():
        if c['bridge']:c['deck']=round((level(x)+level(x+1))/2)
    for edit in edits or []:
        c=grid[edit['x'],edit['y']]
        m=edit.get('material','natural')
        if m!='natural':
            c.update(material=m,wet=m=='agua',bridge=False,left=-9 if m=='agua' else max(0,c['left']),right=-9 if m=='agua' else max(0,c['right']))
        if 'left' in edit:c.update(left=edit['left'],right=edit['right'])
    pal=PALETTES[prov]
    aprons={}
    for gate in spec['exits']:
        if chart[gate['to']]['province']==prov:continue
        for y in range(H):
            for x in range(W):
                if abs(x+.5-gate['x'])+abs(y+.5-gate['y'])<14:
                    dist={'norte':y,'sul':H-1-y,'oeste':x,'leste':W-1-x}[gate['side']]
                    if dist<5:aprons[x,y]=dist
    def pigment(u,v,c,coast):
        if c['wet']:return surface(u,v,c,coast)
        kind=paving.at(u,v) if c['material']=='natural' else 0
        if kind:return paving_color(kind,u,v,prov)
        road=mask(u,v) if c['material']=='natural' else 255 if c['material']=='terra' else 0
        field=math.sin(u*1.3+.9*math.sin(v*.7))+math.cos(v*1.7-u*.65)+.28*math.sin(u*7-v*5)
        boundary=aprons.get((c['x'],c['y']),6)
        if boundary+field*.8<3.4:
            if road>100:return '#cfb990' if field<.4 else '#d6c19a'
            if road:return '#aea281'
            return '#a8aa85' if field<-.5 else '#b6b693' if field<1.2 else '#c0bfa1'
        if road>100:
            if prov=='matriz':
                joint=int(v*10)%5==0 or int(u*9+int(v*2)%2*4)%11==0
                return '#ab9f94' if joint else '#d0beb0' if field>.4 else '#c6b7ac'
            return '#d4bb91' if field<-.9 else '#e6cda2' if prov!='serra' else '#c7c8bb'
        if road:return '#b9af85' if prov not in ('serra','ferro') else '#aaa6a0'
        grove=math.sin(u*.34+i)*math.cos(v*.27)
        if prov=='campina' and grove>.2 and int(v)%12<9:
            row=int((u+v*.08)*4)%4
            return ('#8a9b52','#a4aa59','#c6c174','#d6ca82')[row]
        if prov=='matriz' and math.dist((u,v),center)<8:
            return '#a6a09f' if int(u*4)%3==0 and int(v*4)%3==0 else '#beb5b0'
        return pal[0 if field<-1.78 and grove>.36 else 1 if field<-.64 and grove>-.12 else 3 if field>1.88 and grove>.38 else 2]
    props=[];trees=[];fauna=[];fixed=[]
    lots=[]
    core=CIVIC.get(key,[])
    def estate(x,y,name,r,authored=False):
        if not (4<x<W-2 and 4<y<H-2):return False
        width=dimensions[name][0]
        depth=max(.68,(width-12)/96.)
        # The front corner is the visual foot; the ground recedes on both axes.
        bounds=(x-2*depth,y-2*depth,x+.12,y+.12)
        left,top,right,bottom=bounds
        patch=[grid[i,j] for j in range(int(top),int(bottom)+1) for i in range(int(left),int(right)+1)]
        if any(c['wet'] or c['bridge'] for c in patch):return False
        if any(math.dist((x,y),(a,b))<s+r+.8 for a,b,s in fixed):return False
        if not authored:
            if any(mask(c['x']+.5,c['y']+.5)>100 or paving.at(c['x']+.5,c['y']+.5) for c in patch):return False
            for a,b in (center,(center[0]-.85,center[1]+.75),look,town):
                dy=(x+y-a-b)*12
                if -8<dy<dimensions[name][1]+37 and abs((x-y-a+b)*24)<width*.5+29:return False
        for c in patch:
            c.update(left=level(c['x']),right=level(c['x']+1))
        lots.append(list(bounds))
        props.append([x,y,name]);fixed.append((x,y,r))
        paving.rect(left-.22,top-.22,right+.42,bottom+.42,2)
        if authored and key in CORE:
            curb=CORE[key][1]+.45
            paving.rect(right, min(top+.5,curb),right+.85,max(bottom+.5,curb+.2),2)
        else:
            # Connect the entrance to the nearest dry section of existing road.
            options=[]
            for j in range(max(1,int(y)-6),min(H-1,int(y)+7)):
                for i in range(max(1,int(x)-6),min(W-1,int(x)+7)):
                    if mask(i+.5,j+.5)>100:options.append((math.dist((x,y),(i+.5,j+.5)),i+.5,j+.5))
            for _,a,b in sorted(options):
                points=[(x+(a-x)*k/16,y+(b-y)*k/16) for k in range(17)]
                if any(grid[int(u),int(v)]['wet'] for u,v in points):continue
                for u,v in points:paving.rect(u-.36,v-.36,u+.36,v+.36,2)
                break
        return True
    def site(near,name,r):
        for rad in (3.4,4.6,5.8,7.2,8.6,10.2,12.4,14.5):
            for j in range(16):
                theta=j*math.pi/8-2.36
                if estate(round(near[0]+rad*math.cos(theta),2),round(near[1]+rad*math.sin(theta),2),name,r):return
    def sprite_size(name):
        with Image.open((OUT if name in PIECES else BASE)/(name+'.png')) as img:return img.size
    dimensions={name:sprite_size(name) for name in {signature,*TOWNS[prov],*(n for _,_,n in core)}}
    for x,y,name in core:
        if not estate(x,y,name,2.45,True):site((x,y),name,2.45)
    if not core:site(center,signature,2.65)
    blocks=[name for name in TOWNS[prov] if name not in [signature,'moinho','torre']]
    for j in range(5 if prov=='matriz' else 3):
        site(town if j%3 or core else center,blocks[(j+i)%len(blocks)],2.3)
    street_props={
        'campina-c':[(16.4,21.7,'banca-feira'),(22.1,22.1,'banco-praca'),(14.6,15.6,'luz-rua')],
        'matriz-b':[(20.5,21.3,'banco-praca'),(30,21.2,'banco-praca'),(21.4,15.6,'luz-rua'),(32.8,15.6,'luz-rua')],
        'costa-c':[(24.4,30.5,'mastro-cais'),(21.8,22.9,'luz-rua'),(16.9,25.8,'banco-praca')]
    }
    props.extend(street_props.get(key,[]))
    for (x,y),c in grid.items():
        u,v=x+.5,y+.5
        if c['wet'] or c['bridge'] or paving.at(u,v) or mask(u,v)>0 or math.dist((u,v),center)<4 or any(math.hypot(u-a,v-b)<s+1 for a,b,s in fixed):continue
        if any(math.hypot(u-e['x'],v-e['y'])<3.5 for e in spec['exits']):continue
        cluster=math.sin(u*.47+seed)+math.cos(v*.39-u*.23)
        if cluster<.15 or rng.random()>(.30 if prov in ('veredas','serra') else .19):continue
        piece=rng.choice(VEGETATION[prov])
        if piece in TREES:trees.append([u,v,TREES.index(piece)])
        else:props.append([u,v,piece])
    for j,p in enumerate([look,town]):fauna.append([p[0]+.35,p[1]+.55,FAUNA[prov][j],False])
    if prov in ('veredas','costa'):
        shoals=[c for c in grid.values() if c['wet'] and not c['bridge'] and 3<c['x']<W-3 and 4<c['y']<H-3]
        if shoals:
            c=min(shoals,key=lambda c:math.dist((c['x'],c['y']),town))
            fauna.append([c['x']+.5,c['y']+.5,'capiboia-condutor',True])
            if key=='costa-c':
                props.append([28.1,30.7,'barco'])
                fauna[-1]=[20.4,30.9,'capiboia-condutor',True]
            elif prov=='costa':
                c=min(shoals,key=lambda c:math.dist((c['x'],c['y']),center))
                props.append([c['x']+.5,c['y']+.5,'barco'])
    for e in edits or []:
        if 'objeto' not in e:continue
        x,y=e['x'],e['y'];name=e['objeto']
        lots=[rect for rect in lots if (int(rect[2]-.12+1e-7),int(rect[3]-.12+1e-7))!=(x,y)]
        props=[p for p in props if (int(p[0]),int(p[1]))!=(x,y)]
        trees=[p for p in trees if (int(p[0]),int(p[1]))!=(x,y)]
        if name in TREES:trees.append([x+.5,y+.5,TREES.index(name)])
        elif name!='vazio':
            props.append([x+.5,y+.5,name])
            if name in PIECES and (PIECES[name][0].startswith('urbano/') or name in ('moinho','abrigo','fornos')):
                side=(sprite_size(name)[0]-12)/48
                lots.append([x+.5-side,y+.5-side,x+.62,y+.62])
    marks=[dict(name=landmark,u=center[0],v=center[1],note=note),
           dict(name=title,u=town[0],v=town[1],note=PROVINCES[prov][2]+'.'),
           dict(name='Mirante de '+title,u=look[0],v=look[1],note='Daqui se avistam as vias de '+PROVINCES[prov][0]+'.')]
    plan=dict(w=W,h=H,lots=lots,cells=list(grid.values()),props=props,trees=trees,fauna=fauna,landmarks=marks)
    write_json(target/'planta.json',plan)
    render_grid=dict(grid)
    # A connected boundary has a neighboring plateau, not a free-standing cliff.
    for gate in spec['exits']:
        if gate['side']=='leste':
            for y in range(H):
                if abs(y+.5-gate['y'])<17:render_grid[W,y]=grid[W-1,y]
        elif gate['side']=='sul':
            for x in range(W):
                if abs(x+.5-gate['x'])<17:render_grid[x,H]=grid[x,H-1]
    for x in range(W):
        if prov=='costa' and grid[x,H-1]['wet']:
            render_grid[x,H]=grid[x,H-1]
    for flat,file in [(False,'atlas'),(True,'volumes')]:
        atlas=Image.new('RGBA',(W*50,H*90))
        for (x,y),c in grid.items():atlas.paste(paint(c,render_grid,flat,path,pigment),(x*50,y*90))
        atlas.save(target/(file+'.png'))
    return key

def compile_pieces():
    OUT.mkdir(exist_ok=True,parents=True)
    for name,(path,height) in PIECES.items():
        sprite=foliage(Image.open(KIT/path).convert('RGBA'),height,0)
        if name=='luz-rua':sprite=street_light()
        if name=='barco':
            sprite.putalpha(sprite.getchannel('A').point(lambda a:255 if a>=128 else 0))
        if path.startswith('urbano/'):sprite=doorway(ground_floor(sprite),name)
        sprite.save(OUT/(name+'.png'))
def compile_country(workers):
    compile_pieces()
    write_json(OUT/'pais.json',dict(provinces=PROVINCES,sectors=geography(),pieces=list(PIECES),residents=RESIDENTS))
    with ProcessPoolExecutor(max_workers=workers) as pool:
        for result in pool.map(build_saved,SITES):print(result,flush=True)

def build_saved(key):
    saved=Path(__file__).with_name('edicoes')/(key+'.json')
    return generate(key,edits=json.loads(saved.read_text('utf8')) if saved.exists() else [])

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--setor',choices=list(SITES));parser.add_argument('--destino',type=Path);parser.add_argument('--planta',type=Path)
    parser.add_argument('--workers',type=int,default=4)
    args=parser.parse_args()
    if args.setor:generate(args.setor,args.destino,json.loads(args.planta.read_text('utf-8-sig')) if args.planta else [])
    else:
        compile_country(args.workers)
        from fronteiras import build as build_borders
        build_borders()
        from cartografia import build
        build()

