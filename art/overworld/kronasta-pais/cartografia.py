"""Carta do país desenhada a partir das mesmas plantas usadas pelo Godot."""
import json
import math
from PIL import Image, ImageDraw, ImageFont, ImageColor
from territorio import OUT, BASE, PROVINCES, geography

# Coordenadas dos mapas na carta, também gravadas para o marcador no Godot.
LEFT,TOP,WIDTH,HEIGHT=34,84,218,123

def font(size,bold=False):
    for name in (('segoeuib.ttf','DejaVuSans-Bold.ttf') if bold else ('segoeui.ttf','DejaVuSans.ttf')):
        try:return ImageFont.truetype(name,size)
        except OSError:pass
    return ImageFont.load_default()

def tint(rgb,k):
    return tuple(max(0,min(255,round(c*k))) for c in rgb)

def build():
    chart=geography()
    im=Image.new('RGB',(1158,654),'#182f3b')
    d=ImageDraw.Draw(im)
    for y in range(84,580,11):
        for x in range(34+(y*7)%31,1124,43):
            d.line((x,y,x+8,y-1),fill='#274452')
    d.text((33,12),'KRONASTA',font=font(36,True),fill='#ffedca')
    d.text((264,31),'Atlas de estradas e povoamentos',font=font(20),fill='#abd1c8')
    d.line((34,68,1123,68),fill='#55777a',width=2)
    boxes={}
    for key,s in chart.items():
        plan=json.loads(((BASE if key=='bacia' else OUT/key)/'planta.json').read_text('utf8'))
        w,h=plan['w'],plan['h']
        x,y=LEFT+s['col']*WIDTH,TOP+s['row']*HEIGHT
        boxes[key]=[x,y,WIDTH,HEIGHT]
        base=ImageColor.getrgb(PROVINCES[s['province']][1])
        for c in plan['cells']:
            i,j=c['x'],c['y']
            k=.83+.005*c['left']+.073*math.sin(i*.25)*math.cos(j*.35)
            color=('#4c949c' if c['left']<0 else '#71afaf') if c['wet'] else tint(base,k)
            if c['zone']=='lava':color='#c16d45'
            d.rectangle((x+i*WIDTH//w,y+j*HEIGHT//h,x+(i+1)*WIDTH//w-1,y+(j+1)*HEIGHT//h-1),fill=color)
        def uv(a,b):return (x+round(a*WIDTH/w),y+round(b*HEIGHT/h))
        for a,b,*_ in plan['trees']:
            xx,yy=uv(a,b);d.polygon([(xx,yy-2),(xx+2,yy+1),(xx-2,yy+1)],fill=tint(base,.58))
        center=plan['landmarks'][0]
        for gate in s['exits']:
            # Estradas esquemáticas ligam os marcos às passagens reais.
            a,b=uv(center['u'],center['v']);c,e=uv(gate['x'],gate['y'])
            points=[(a,b),((a+c)//2,b),(c,e)]
            d.line(points,fill='#7c715d',width=3);d.line(points,fill='#f3d69b',width=1)
        for mark in plan['landmarks']:
            a,b=uv(mark['u'],mark['v']);d.rectangle((a-1,b-1,a+1,b+1),fill='#ffedcb')
        d.line((x,y+HEIGHT-1,x+WIDTH-1,y+HEIGHT-1,x+WIDTH-1,y),fill=tint(base,.59))
        d.text((x+WIDTH//2,y+HEIGHT//2+11),s['name'],anchor='mm',font=font(14,True),fill='#fff3d9',stroke_width=2,stroke_fill='#354349')
    d.text((135,510),'MAR DO ARACATI',anchor='mm',fill='#8bbabb',font=font(16))
    d.line((34,594,1123,594),fill='#55777a')
    x=34
    for _,(name,color,_) in PROVINCES.items():
        short=name.replace('Bacia do Primeiro Vento','Primeiro Vento').replace('Planícies de Campina','Campina').replace('Distrito da Matriz','Matriz').replace('Serra do Minuano','Minuano').replace('Costa do Aracati','Aracati')
        d.rectangle((x,617,x+10,627),fill=color);d.text((x+18,611),short,font=font(17),fill='#e1e8dc')
        x+=int(d.textlength(short,font=font(17)))+45
    im.save(OUT/'atlas-nacional.png')
    d.rectangle((29,8,1130,65),fill='#182f3b')
    d.text((33,12),'MUNDO DOS SOULMONSTERS',font=font(36,True),fill='#ffedca')
    d.text((650,29),'Atlas dos caminhos de campo',font=font(20),fill='#abd1c8')
    im.save(OUT/'atlas-soulmonsters.png')
    (OUT/'carta.json').write_text(json.dumps(boxes),'utf8')

if __name__=='__main__':build()
