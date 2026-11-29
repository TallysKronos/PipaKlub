"""Implantação, pavimentos e cabeceiras na grade 48 × 24 do overworld."""
from PIL import Image, ImageDraw
import math

# Frente da construção = canto do losango mais próximo da câmera.
CIVIC = {
    'campina-c': [(20.6,14.5,'mercado'),(14.6,14.25,'casa'),(9.5,19,'cooperativa'),(35,11,'moinho')],
    'matriz-b': [(24,12,'torre'),(16,15,'cafe'),(32,13.5,'cartografia'),(37,20,'clinica')],
    'costa-c': [(21,22,'armazem'),(15,22,'sobrado'),(30,21,'clube'),(35.5,22,'cafe')],
}
CORE = {'campina-c':(12,14.5,35,19.5),'matriz-b':(13,14.5,38,20),'costa-c':(12,22,37,25.65)}
SCALE=16

def ground_floor(sprite):
    # Along either façade the sill follows the isometric baseline. Stretch only
    # the inhabited floor, leaving roof pitch, cornice and windows above intact.
    sprite=sprite.copy()
    sprite.putalpha(sprite.getchannel('A').point(lambda a:255 if a>=128 else 0))
    w,h=sprite.size
    lift=21
    result=Image.new('RGBA',(w,h+lift))
    for x in range(w):
        sill=round(h-6-abs(x-w*.5)*.48)
        top=max(0,sill-32)
        end=max(top+1,min(h,sill))
        result.paste(sprite.crop((x,0,x+1,top)),(x,0))
        floor=sprite.crop((x,top,x+1,end)).resize((1,end-top+lift),Image.Resampling.NEAREST)
        result.paste(floor,(x,top))
        result.paste(sprite.crop((x,end,x+1,h)),(x,end+lift))
    # A short contact shadow follows each column of the actual sill.
    contact=Image.new('RGBA',result.size)
    draw=ImageDraw.Draw(contact)
    alpha=result.getchannel('A')
    for x in range(1,w-3):
        edge=alpha.crop((x,0,x+1,h+lift)).getbbox()
        if edge and edge[3]>h*.65:
            draw.line((x,edge[3]-1,x+3,edge[3]+1),fill=(49,57,48,100),width=2)
    contact.alpha_composite(result)
    return contact.resize((round(w*1.13),h+lift),Image.Resampling.NEAREST)

class Paving:
    def __init__(self,w,h):
        self.image=Image.new('L',(w*SCALE,h*SCALE))
        self.draw=ImageDraw.Draw(self.image)
        self.pix=self.image.load()
    def rect(self,x,y,r,b,kind):
        self.draw.rectangle((round(x*SCALE),round(y*SCALE),round(r*SCALE)-1,round(b*SCALE)-1),fill=kind)
    def at(self,x,y):
        return self.pix[max(0,min(self.image.width-1,int(x*SCALE))),max(0,min(self.image.height-1,int(y*SCALE)))]
    def street(self,key):
        l,t,r,b=CORE[key]
        self.rect(l,t,r,b+1.35,2)
        self.rect(l,t+1.45,r,b,4)
        self.rect(l,t+1.60,r,b-.15,1)
        cx={'campina-c':21,'matriz-b':25,'costa-c':23}[key]
        for stripe in range(5):
            x=cx+stripe*.33
            self.rect(x,t+1.85,x+.16,b-.39,3)
        self.rect(cx-2,b+.2,cx+2,b+3.1,2)

def paving_color(kind,u,v,province):
    if kind==3:return '#e9debe'
    if kind==4:return '#847c70'
    if kind==1:
        t=math.sin(u*.68+v*.22)+.35*math.cos(v*1.4-u*.31)
        colors={'matriz':('#777e7c','#7b8180','#7e8482'),
                'costa':('#aaa08e','#afa594','#b3a997'),
                'campina':('#b89b78','#bda17d','#c2a681')}
        return colors[province][0 if t<-.95 else 2 if t>1.1 else 1]
    # Staggered quiet stone slabs, one pixel joints at world density.
    joint=(v*2)%1<.07 or (u+(int(v*2)%2)*.5)%1<.04
    return '#a99d87' if joint else '#d9cbb2' if (int(u)+int(v*2))%5 else '#d7c6ac'

def bridge_to_market(grid):
    rows=range(15,21)
    stream=[x for y in rows for x in range(19,30) if grid[x,y]['wet']]
    if stream:
        for y in rows:
            for x in range(min(stream),max(stream)+1):grid[x,y]['bridge']=True

def crossings(grid,w,h,key,mask):
    """Straight two-cell decks terminate on dry land on both banks."""
    province=key.split('-')[0]
    if province not in ('campina','veredas','matriz'):return
    rows=[int(CORE[key][1])+2] if key in CORE else []
    rows += sorted(range(3,h-3),key=lambda y:-sum(mask(x+.5,y+.5) for x in range(w) if grid[x,y]['wet']))
    centers=[]
    if key=='campina-c':
        bridge_to_market(grid)
        centers.append((24,17))
    for y in rows:
        x=1
        while x<w-2:
            if not grid[x,y]['wet']:
                x+=1
                continue
            a=x
            while x<w-1 and grid[x,y]['wet']:x+=1
            lo,hi=a,x-1
            while lo>1 and grid[lo-1,y+1]['wet']:lo-=1
            while hi<w-2 and grid[hi+1,y+1]['wet']:hi+=1
            if hi-lo>9 or lo<2 or hi>=w-2:continue
            if not any(grid[n,y+1]['wet'] for n in range(lo,hi+1)):continue
            if y!=rows[0] and max(mask(n+.5,y+.5) for n in range(lo,hi+1))<100:continue
            mid=(lo+hi)/2
            if any(abs(mid-m)<10 and abs(y-row)<10 for m,row in centers):continue
            centers.append((mid,y))
            for j in (y,y+1):
                for n in range(lo,hi+1):grid[n,j]['bridge']=True


def street_light():
    """Luminária fotovoltaica de braço curto, com lente voltada para o passeio."""
    im=Image.new('RGBA',(31,61))
    d=ImageDraw.Draw(im)
    d.polygon([(10,56),(14,53),(22,57),(18,60)],fill='#687475')
    d.polygon([(12,54),(15,52),(19,54),(16,57)],fill='#cad3c9')
    d.line([(15,54),(15,11),(22,7)],fill='#384d54',width=4)
    d.line([(14,52),(14,11),(22,6)],fill='#9caea7',width=1)
    d.polygon([(11,9),(21,4),(29,7),(18,13)],fill='#304e60')
    d.polygon([(12,8),(22,3),(28,6),(18,11)],fill='#5c929b')
    d.line((15,8,24,4),fill='#93bac0')
    d.line((18,12,27,8),fill='#e7edbb',width=2)
    d.rectangle((12,37,16,43),fill='#415c61')
    d.point((13,39),fill='#8ed5ce')
    return im

# Centro da soleira, largura útil e inclinação da fachada na arte normalizada.
ENTRANCES={'mercado':(103,106,24,-.43),'torre':(108,215,27,-.43),
           'sobrado':(111,143,23,-.43),'casa':(25,94,22,.47)}
def doorway(sprite,name):
    if name not in ENTRANCES:return sprite
    cx,base,width,slope=ENTRANCES[name]
    d=ImageDraw.Draw(sprite)
    left=cx-width//2
    for x in range(left-2,left+width+2):
        sill=round(base+(x-cx)*slope)
        jamb=x<left or x>=left+width
        d.line((x,sill-48,x,sill),fill='#a98c69' if jamb else '#23404b')
        if not jamb:
            edge=x-left
            d.line((x,sill-45,x,sill-2),fill='#365965' if edge<width//3 else '#2d505f')
            d.line((x,sill-43,x,sill-29),fill='#497581' if edge<width//3 else '#426873')
            if name=='torre' and edge==width//2:
                d.line((x,sill-45,x,sill-2),fill='#a3b3aa')
            if edge in (width-5,width-4):
                d.line((x,sill-23,x,sill-18),fill='#edd3a0')
        d.line((x,sill+1,x,sill+2),fill='#decba9')
        d.point((x,sill-49),fill='#d8bb93')
    return sprite
