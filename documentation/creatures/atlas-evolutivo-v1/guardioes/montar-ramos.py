from pathlib import Path
import json
from PIL import Image, ImageDraw, ImageFont, ImageChops

folder = Path(__file__).resolve().parent
lines = json.loads((folder / 'linhagens.json').read_text(encoding='utf-8-sig'))
branches = json.loads((folder / 'ramos.json').read_text(encoding='utf-8-sig'))
palette = ('#246560', '#885519', '#614b82')
stages = ('I   CAFIFA', 'II   PIPA', 'III   ARRAIA', 'IV   PANDORGA')
edges = [(0,1,0), (0,2,1), (1,3,0), (2,4,1), (2,5,2), (3,6,0), (4,7,1), (5,8,2)]

def load_sheet(path):
    with Image.open(path) as im:
        return im.convert('RGB')

def trim(im):
    diff = ImageChops.difference(im, Image.new('RGB', im.size, 'white')).convert('L')
    box = diff.point(lambda v: 255 if v > 39 else 0).getbbox()
    if box is None:
        raise ValueError('Célula de concept vazia')
    l,t,r,b = box
    return im.crop((max(0,l-7),max(0,t-7),min(im.width,r+7),min(im.height,b+7)))

def put(draw, x, y, text, size, color, bold=False, anchor=None):
    font = ImageFont.truetype('segoeuib.ttf' if bold else 'segoeui.ttf', size)
    draw.text((x,y),text,font=font,fill=color,anchor=anchor)

def concepts(key, branch):
    main = load_sheet(folder / 'fontes' / f'{key}.png')
    alt = load_sheet(folder / 'fontes' / f'{key}-ramos.png')
    cuts = [0,*branch['cuts'],1536]
    lower = [trim(main.crop((a,0,b,900))) for a,b in zip(cuts,cuts[1:])]
    if key in {'rabiolava','tufanocorte'}:
        # The adult sail starts left of the lower-body gutter. Preserve that corner.
        x = cuts[3]
        adult = main.crop((x-75,0,1536,900))
        ImageDraw.Draw(adult).rectangle((0,365,74,900),fill='white')
        lower[3] = trim(adult)
        young = main.crop((cuts[2],0,x,900))
        ImageDraw.Draw(young).rectangle((x-cuts[2]-75,0,x-cuts[2],365),fill='white')
        lower[2] = trim(young)
    boundaries = [0,470,1024]
    other = [trim(alt.crop((c*512,boundaries[r],(c+1)*512,boundaries[r+1])))
             for c,r in [(0,0),(1,0),(2,0),(0,1),(1,1)]]
    return [lower[0],lower[1],other[0],lower[2],other[1],other[2],lower[3],other[3],other[4]]

for key, main in lines.items():
    branch = branches[key]
    names = [main['names'][0],main['names'][1],branch['names'][0],
             main['names'][2],*branch['names'][1:3],main['names'][3],*branch['names'][3:]]
    im = Image.new('RGB',(1920,1320),'#f7f8f6')
    draw = ImageDraw.Draw(im)
    ink = '#182b2e'
    put(draw,58,35,'SOULMONSTERS  /  REMONTAS DOS GUARDIÕES',21,palette[0],True)
    put(draw,58,68,main['title'],56,ink,True)
    put(draw,1862,94,'1 bebê   ·   2 crianças   ·   3 jovens   ·   3 adultos',21,ink,False,'rt')
    draw.line((58,145,1862,145),fill='#bfcac6',width=2)
    x_positions = [58,516,974,1432]
    for x,stage in zip(x_positions,stages):
        put(draw,x,173,stage,23,palette[0],True)
    cw,ch = 403,286
    cy = [693,488,852,370,693,1016,370,693,1016]
    column = [0,1,1,2,2,2,3,3,3]
    roles = {3:0,4:1,5:2,6:0,7:1,8:2}
    for start,end,route in edges:
        x0,x1 = x_positions[column[start]]+cw,x_positions[column[end]]
        y0,y1 = cy[start],cy[end]
        if start in (0,2):
            y0 += (route - (0.5 if start==0 else 1.5))*26
        lane = (x0+x1)//2
        color = palette[route]
        draw.line([(x0,y0),(lane,y0),(lane,y1),(x1,y1)],fill=color,width=4,joint='curve')
    for i,art in enumerate(concepts(key,branch)):
        x,y = x_positions[column[i]],cy[i]-ch//2
        route = roles.get(i)
        color = palette[route] if route is not None else '#566c68'
        draw.rounded_rectangle((x,y,x+cw,y+ch),radius=12,fill='white',outline=color,width=3)
        art.thumbnail((cw-24,ch-62),Image.Resampling.LANCZOS)
        im.paste(art,(x+(cw-art.width)//2,y+10+(ch-62-art.height)//2))
        put(draw,x+cw//2,y+ch-40,names[i],27,ink,True,'mt')
    draw.line((58,1205,1862,1205),fill='#bfcac6',width=2)
    for i,(color,role) in enumerate(zip(palette,branch['roles'])):
        x=58+i*304
        draw.line((x,1234,x+38,1234),fill=color,width=4)
        put(draw,x+50,1220,role,21,ink,True)
    put(draw,58,1260,'Formas e ligações em proposta. A primeira rota leva ao design de referência do guardião.',19,'#50636a')
    im.save(folder / f'{key}-chart.png')

