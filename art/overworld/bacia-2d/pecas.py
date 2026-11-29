"""Normaliza as peças do acervo na régua de Kael e pinta os ciclos da Bacia."""
from pathlib import Path
import arco
import fauna
import math
import random
from PIL import Image, ImageDraw, ImageFont

KIT = Path(__file__).resolve().parents[3] / 'godot/assets/overworld/kits'
# altura do recorte em pixels de mundo; pontos de apoio no centro inferior
SOURCES = {
    'ipe': ('comum/pecas/arvore-a.png', 55),
    'gameleira': ('pantano-v2/pecas/arvore.png', 72),
    'angico': ('planicie-v1/props/arvore.png', 54),
    'florida': ('comum/pecas/arvore-florida.png', 52),
    'rochedo': ('montanha-v1/pecas/rochedos.png', 14),
    'junco': ('parque/ambientacao-v2/pecas/capim-margem.png', 12),
    'moita': ('parque/decalques/arbusto-baixo-b.png', 13),
    'flores': ('comum/pecas/flores-azul.png', 9),
    'pinheiro': ('gelo-v1/pecas/pinheiro.png', 48),
    'neve': ('gelo-v1/pecas/rocha.png', 15),
    'frente-gelo': ('gelo-v1/pecas/formacao.png', 64),
    'cristal-gelo': ('gelo-v1/pecas/cristal.png', 25),
    'crista': ('montanha-v1/pecas/crista.png', 35),
    'espigao': ('montanha-v1/pecas/macico-v2.png', 43),
    'basalto': ('montanha-v1/pecas/crista.png', 22),
    'cinza': ('montanha-v1/pecas/rochedos.png', 11),
    'quartzo': ('cavernas-cristal-v1/pecas/cristal-pequeno.png', 14),
    'posto': ('pantano-v2/pecas/posto-referencia.png', 62),
}
TREES = list(SOURCES)[:4]

def foliage(source, height, phase):
    source = source.crop(source.getbbox())
    w = round(source.width * height/source.height)
    im = source.resize((w,height),Image.Resampling.LANCZOS)
    alpha = im.getchannel('A').point(lambda a: 255 if a>121 else 0)
    im = im.convert('RGB').quantize(32, method=Image.Quantize.MEDIANCUT).convert('RGB')
    # Aproxima verdes dos materiais de chão; conserva madeira, flores e metal.
    for y in range(height):
        for x in range(w):
            r,g,b=im.getpixel((x,y))
            if g>r*.91 and g>b*1.18:
                im.putpixel((x,y),(min(255,round(r*.87+12)),round(g*.81+14),round(b*.74+26)))
    im.putalpha(alpha)
    frame=Image.new('RGBA',(w+12,height+6))
    d=ImageDraw.Draw(frame)
    d.ellipse((w*.28,height-2,w*.85+6,height+3),fill=(47,67,49,95))
    for y in range(height):
        shift=round(phase * max(0,1-y/(height*.72))**1.4)
        frame.alpha_composite(im.crop((0,y,w,y+1)),(5+shift,y))
    return frame

def backdrop(out):
    rng=random.Random(581)
    im=Image.new('RGB',(1024,480)); d=ImageDraw.Draw(im)
    for y in range(480):
        t=min(1,y/230)
        d.line((0,y,1024,y),fill=(int(148+46*t),int(197+27*t),int(197-6*t)))
    for j,col in enumerate(['#9fbdb3','#84a89a','#769886']):
        points=[]
        for x in range(-8,1040,4):
            y=round(112+j*49+25*math.sin(x*.012+j)+13*math.sin(x*.035+j*2))
            points.append((x,y))
        d.polygon(points+[(1040,480),(-8,480)],fill=col)
        for x,y in points[::2]:
            r=rng.randrange(4,13); d.ellipse((x-r,y-r,x+r,y+5),fill=col)
    # Dossel distante em três valores: uma faixa visível pela lateral da mata.
    stamp=Image.open(out/'gameleira.png').convert('RGBA')
    stamp=stamp.crop((0,0,stamp.width//6,stamp.height-6))
    for index,(base,light,shade) in enumerate([(170,'#92b2a1','#88aa9c'),(262,'#83a791','#789c87'),(394,'#749883','#6d907c')]):
        for x in range(-24,1048,8+index*4):
            y=round(base+27*math.sin(x*.009+index)+12*math.sin(x*.03))+rng.randrange(12)
            size=rng.randrange(21,35)+index*7
            small=stamp.resize((size,round(size*.72)),Image.Resampling.NEAREST)
            tint=Image.new('RGBA',small.size)
            td=ImageDraw.Draw(tint)
            for sy in range(small.height):
                for sx in range(small.width):
                    r,g,b,a=small.getpixel((sx,sy))
                    if a>128:td.point((sx,sy),fill=light if g>100 else shade)
            im.paste(tint,(x,y),tint)
    im.save(out/'horizonte.png')

def build(out, folder):
    frames={}
    for name,(path,height) in SOURCES.items():
        source=Image.open(KIT/path).convert('RGBA')
        cycle=[0,1,2,1,0,-1] if name in TREES else [0]
        strip=[foliage(source,height,p) for p in cycle]
        if name in ('espigao','basalto','cinza'):
            from PIL import ImageOps
            for i,frame in enumerate(strip):
                alpha=frame.getchannel('A')
                frame=ImageOps.colorize(frame.convert('L'),'#292b3d','#b79e96',mid='#645d6c').convert('RGBA')
                frame.putalpha(alpha);strip[i]=frame
        base=strip[0];frames[name]=base
        sheet=Image.new('RGBA',(base.width*len(strip),base.height))
        for i,frame in enumerate(strip):sheet.paste(frame,(i*base.width,0))
        sheet.save(out/(name+'.png'))
    fauna.build(out,KIT.parents[1]/"campaign/overworld-animations-v1")
    arco.build(out)
    backdrop(out)
    sheet=Image.new('RGB',(610,174),'#243844');d=ImageDraw.Draw(sheet)
    d.text((14,9),'BACIA DO PRIMEIRO VENTO  /  MATA CILIAR',fill='#f2e6c9')
    x=12
    for name,im in frames.items():
        if name not in ('ipe','gameleira','angico','florida','rochedo','junco','moita','flores'):continue
        sheet.paste(im,(x,118-im.height),im);d.text((x,130),name,fill='#deebd5')
        x+=max(im.width+4,53)
    sheet.save(folder/'prancha.png')

