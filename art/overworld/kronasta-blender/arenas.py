"""Pisos de arena embutidos no patamar do guardião. Recorte por célula e cota."""
import math
from forms import Form, TAU

def clip(poly,axis,edge,sign):
    result=[]
    for a,b in zip(poly,poly[1:]+poly[:1]):
        first=(a[axis]-edge)*sign>=0
        second=(b[axis]-edge)*sign>=0
        if first:result.append(a)
        if first!=second:
            t=(edge-a[axis])/(b[axis]-a[axis])
            result.append((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t))
    return result


def inlay(d,height_unit):
    bosses={'Estratonte':(6,'a1b4a9','758c8a'),'Coromar':(8,'a6c6b4','557d82'),
            'Borealvo':(6,'e5eeef','799db4'),'Tricórdio':(3,'d79665','735363')}
    floor=Form();cells={}
    boss=next((e for e in d['events'] if e.get('name') in bosses),None)
    if not boss:return floor,cells
    u,v=boss['u'],boss['v']
    level=d['cells'][v*d['w']+u]['level']
    n,light,dark=bosses[boss['name']]
    radius=3.5 if n in (6,8) else 2.3
    def at(r,a):return (u+.5+r*math.cos(a),v+.5+r*math.sin(a))
    def paint(poly,col):
        for y in range(math.floor(min(p[1] for p in poly)),math.ceil(max(p[1] for p in poly))):
            for x in range(math.floor(min(p[0] for p in poly)),math.ceil(max(p[0] for p in poly))):
                if not(0<=x<d['w'] and 0<=y<d['h']):continue
                cell=d['cells'][y*d['w']+x]
                if cell['material'] not in ('piso','grama','terra') or cell['level']!=level or cell['ramp']:continue
                cut=poly
                for axis,edge,sign in ((0,x,1),(0,x+1,-1),(1,y,1),(1,y+1,-1)):
                    cut=clip(cut,axis,edge,sign)
                area=sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(cut,cut[1:]+cut[:1]))
                if abs(area)<.00001:continue
                start=len(floor.points)
                floor.points.extend([(px,-py,level*height_unit+.007) for px,py in cut])
                floor.face(tuple(range(start,start+len(cut)))[::(-1 if area>0 else 1)],col)
                cells.setdefault(f'{x},{y}',[]).append([col,[[round(px-x,4),round(py-y,4)] for px,py in cut]])
    if boss['name']=='Coromar':
        # Três ondas quebrando atrás do guardião, com o primeiro plano livre.
        for band in range(4):
            for j in range(21):
                def crest(step,offset):
                    t=step/21
                    return (u-2.5+t*6,v-1.2-band*.52+.30*math.sin(t*TAU*1.5)+offset)
                paint([crest(j,0),crest(j+1,0),crest(j+1,.09),crest(j,.09)],light)
        return floor,cells
    if boss['name']=='Tricórdio':
        for arm in range(3):
            a=arm*TAU/3
            for j in range(3):
                t=.34+j*.61
                paint([at(t,a),at(t+.28,a-.17),at(t+.68,a+.11),at(t+.33,a-.04)],light)
        return floor,cells
    if boss['name']=='Estratonte':
        for i in range(7):
            angle=i*TAU/7
            paint([at(1.4,angle),at(2.8,angle-.17),at(3.2,angle),at(2.4,angle+.16)],dark)
        return floor,cells
    for i in range(64):
        a,b=i*TAU/64,(i+1)*TAU/64
        for r,width,c in [(radius,.12,dark),(radius-.22,.052,light),(radius*.53,.065,dark)]:
            if r!=radius and i%8==7:continue
            paint([at(r,a),at(r,b),at(r-width,b),at(r-width,a)],c)
    for i in range(n):
        a=i*TAU/n
        paint([at(.38,a),at(radius*.55,a-.18),at(radius*.84,a),at(radius*.55,a+.18)],dark)
        paint([at(.55,a),at(radius*.54,a-.09),at(radius*.76,a)],light)
        paint([at(radius+.04,a),at(radius+.25,a-.05),at(radius+.54,a),at(radius+.25,a+.05)],light)
    return floor,cells
