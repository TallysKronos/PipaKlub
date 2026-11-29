"""Arco de lava solidificada com ombreiras e teto contínuos na projeção do mapa."""
from PIL import Image,ImageDraw
from random import Random

def build(out):
    im=Image.new('RGBA',(168,144));d=ImageDraw.Draw(im);rng=Random(593)
    def point(u,v,h):return round(82+24*(u-v)),round(112+12*(u+v)-h)
    outer=[(-1.85,0),(-1.82,20),(-1.46,43),(-.88,54),(-.12,59),(.66,55),(1.35,44),(1.8,24),(1.86,0)]
    inner=[(-1.0,0),(-.98,15),(-.83,31),(-.48,37),(-.04,39),(.47,37),(.84,30),(.99,16),(1.02,0)]
    def quads(profile,v0,v1,colors):
        for i,((a,h),(b,k)) in enumerate(zip(profile,profile[1:])):
            d.polygon([point(a,v0,h),point(b,v0,k),point(b,v1,k),point(a,v1,h)],fill=colors[i%len(colors)],outline='#444251')
    quads(inner,-1.38,0,['#414454','#565769','#4c4b59'])
    quads(outer,-1.38,0,['#686774','#78747d','#90888a','#aaa09a','#918b90','#827a81','#655e6b','#575765'])
    for i in range(8):
        a,h=outer[i];b,k=outer[i+1];e,g=inner[i];f,l=inner[i+1]
        p=[point(a,0,h),point(b,0,k),point(f,0,l),point(e,0,g)]
        d.polygon(p,fill=['#675f6c','#706c78','#877d82','#9f9390','#8b8286','#726b76','#635e6a','#575564'][i],outline='#494654')
        mid=((p[0][0]+p[2][0])//2+rng.randrange(-2,3),(p[0][1]+p[2][1])//2)
        d.polygon([p[0],mid,p[3]],fill=['#68616d','#79717b','#8e8488'][i%3])
        d.line([p[0],p[1]],fill='#a79c97')
        d.line([mid,(mid[0]+2,mid[1]-4),(mid[0]+5,mid[1]-6)],fill='#686071')
    # Lascas acompanham o sombreamento das faces e não invadem o vão.
    for _ in range(1150):
        x=rng.randrange(im.width-3);y=rng.randrange(im.height-2)
        r,g,b,a=im.getpixel((x,y))
        if a and im.getpixel((x+2,y))[3] and im.getpixel((x+1,y+1))[3]:
            value=rng.choice([-11,8,13])
            tint=tuple(max(0,min(255,c+value)) for c in (r,g,b))
            d.line((x,y,x+rng.randrange(1,3),y),fill=tint)
    im.save(out/'arco.png')
    ice=Image.new('RGBA',(68,58));d=ImageDraw.Draw(ice)
    # Blocos engrenados: neve no topo, veio de água azul junto à base.
    for i in range(6):
        x=i*9+2;y=18+round(i*1.4)+rng.randrange(-3,4);height=rng.randrange(18,32)
        d.polygon([(x,y),(x+8,y-6),(x+17,y-3),(x+10,y+4)],fill='#eaf5e8')
        d.polygon([(x,y),(x+10,y+4),(x+8,y+height),(x+1,y+height-3)],fill=rng.choice(['#9ed5dc','#abdee1','#86bdcf']))
        d.polygon([(x+10,y+4),(x+17,y-3),(x+15,y+height-4),(x+8,y+height)],fill='#6dabc4')
        d.line((x+1,y+1,x+9,y+4),fill='#f6fbf1')
        d.line((x+7,y+6,x+5,y+11,x+6,y+16),fill='#80b9cf')
    ice.save(out/'parede-gelo.png')

