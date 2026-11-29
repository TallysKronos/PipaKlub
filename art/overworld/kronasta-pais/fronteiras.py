"""Perspectiva de aproximação: as primeiras células reais do setor adjacente."""
import json
from functools import lru_cache
from pathlib import Path
from PIL import Image
from territorio import BASE, OUT, geography

DEPTH=15
def folder(key):return BASE if key=='bacia' else OUT/key

@lru_cache(maxsize=4)
def data(key, override=None):
    d=override or folder(key)
    plan=json.loads((d/'planta.json').read_text('utf8'))
    with Image.open(d/'atlas.png') as im:atlas=im.copy()
    return plan,atlas

@lru_cache(maxsize=80)
def sprite(name,frames):
    path=OUT/(name+'.png')
    if not path.exists():path=BASE/(name+'.png')
    with Image.open(path) as im:return im.crop((0,0,im.width//frames,im.height)).convert('RGBA')

def build(key=None, staging=None):
    chart=geography()
    result={}
    for origin,s in chart.items():
        target=(staging or OUT)/origin
        result[origin]=[]
        for gate in s['exits']:
            other=gate['to'];adj=chart[other]
            back=next(e for e in adj['exits'] if e['to']==origin)
            side=gate['side']
            dx,dy={'leste':(1,0),'oeste':(-1,0),'norte':(0,-1),'sul':(0,1)}[side]
            ox=round(gate['x']-back['x'])+dx
            oy=round(gate['y']-back['y'])+dy
            def included(x,y):
                a=x-back['x'];b=y-back['y']
                return -.6<=a*dx+b*dy<DEPTH and abs(a*dy-b*dx)<17
            # Project the shared road into the current sector's coordinate system.
            def project(x,y):return (round((x+ox-y-oy)*24),round((x+ox+y+oy)*12))
            corners=[project(back['x']+dx*t+dy*w,back['y']+dy*t-dx*w) for t in (-.6,DEPTH) for w in (-17,17)]
            left=min(x for x,y in corners)-150;top=min(y for x,y in corners)-300
            width=max(x for x,y in corners)-left+150;height=max(y for x,y in corners)-top+90
            result[origin].append([side,left,top])
            if key is not None and other!=key and origin!=key:continue
            plan,atlas=data(other,staging.parent if staging and other==key else None)
            scene=Image.new('RGBA',(width,height));layers=[]
            for c in plan['cells']:
                x,y=c['x'],c['y']
                if not included(x+.5,y+.5):continue
                px,py=project(x,y)
                layers.append((x+y,atlas.crop((x*50,y*90,x*50+50,y*90+90)),px-24,py-44))
            trees=['ipe','gameleira','angico','florida']
            for x,y,name,frames in [(x,y,trees[i],6) for x,y,i in plan['trees']]+[(x,y,n,1) for x,y,n in plan['props']]:
                if not included(x,y):continue
                c=plan['cells'][int(y)*plan['w']+int(x)]
                z=c['left']+(c['right']-c['left'])*(x%1)
                im=sprite(name,frames);px,py=project(x,y)
                layers.append((x+y,im,px-im.width//2,round(py-z-im.height+3)))
            for _,im,x,y in sorted(layers,key=lambda a:a[0]):scene.alpha_composite(im,(x-left,y-top))
            target.mkdir(exist_ok=True,parents=True)
            scene.save(target/('horizonte-'+side+'.png'))
        if s['province']=='costa':
            w,h=s['w'],s['h']
            left,top=-(h+DEPTH+2)*24,h*12-44
            result[origin].append(['mar',left,top])
            if key is None or origin==key:
                plan,atlas=data(origin,staging.parent if staging else None)
                sea=Image.new('RGBA',((w+DEPTH+3)*24,(w+DEPTH+3)*12+90))
                samples=[c for c in plan['cells'] if c['y']==h-1 and c['wet'] and not c['bridge']]
                for y in range(h,h+DEPTH if samples else h):
                    for x in range(w):
                        c=samples[(x+3*y)%len(samples)]
                        a,b=c['x']*50,c['y']*90
                        sea.alpha_composite(atlas.crop((a,b,a+50,b+90)),((x-y)*24-24-left,(x+y)*12-44-top))
                target.mkdir(exist_ok=True,parents=True)
                sea.save(target/'horizonte-mar.png')
    if not staging:(OUT/'fronteiras.json').write_text(json.dumps(result,separators=(',',':')),'utf8')

if __name__=='__main__':
    import sys
    build(sys.argv[1] if len(sys.argv)>1 else None, Path(sys.argv[2]) if len(sys.argv)>2 else None)
