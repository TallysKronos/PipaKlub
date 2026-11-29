"""Geografia da região em células; os dois lados de cada peça usam o mesmo perfil."""
from math import floor, hypot, sin, cos
from functools import lru_cache

WIDTH, HEIGHT = 40, 39
# Ordem do diário de campo da Bacia original.
LANDMARKS = [(5.6,13.5),(4.5,22.5),(9.5,33.5),(6.5,9.5),(11.5,10.5),
             (24.5,25.5),(26.5,18.5),(18.5,6.5),(26.5,3.5),(11.5,3.5)]
ROUTES = [
    [(6,10),(4,16),(4,23),(7,29),(10,33),(15,35),(18,35),(22,31),(24,26),(27,22),(29,19),(30,17)],
    [(18,11),(20,11),(24,14),(27,16),(29,19)],
    [(19,10),(19,7),(20,6),(21,6),(22,4),(26,3)],
    [(5,10),(8,7),(9,6),(6,6),(4,6),(5,3),(15,3),(17,4),(22,4)],
]
@lru_cache(None)
def segments(cx,cy):
    found=[]
    for points in ROUTES:
        for (x,y),(u,v) in zip(points,points[1:]):
            if min(x,u)-2<=cx<=max(x,u)+2 and min(y,v)-2<=cy<=max(y,v)+2:
                found.append((x,y,u-x,v-y))
    return found

def track(x,y):
    best=5
    for u,v,dx,dy in segments(floor(x),floor(y)):
        t=max(0,min(1,((x-u)*dx+(y-v)*dy)/(dx*dx+dy*dy)))
        best=min(best,hypot(x-u-t*dx,y-v-t*dy)-.87)
    return best

def geography(c):
    x,y=c['x'],c['y'];u=x+.5;v=y+.5
    zone='bosque'
    if y>=20:
        stream=y<29 and abs(u-(11.2+.32*(y-20)))<2
        lake=((u-14.6)/7.2)**2+((v-28.1)/5.8)**2 < 1+.09*sin(u*.85+v*.56)
        c['wet']=lake or stream
        zone='lago' if 5<u<23 and y>=20 else 'campo'
        # Patamar leste encontra a margem ao sul por uma rampa larga.
        z=16 if x>=19 else 0
        if y<23 and x in (17,18):z=16
        slope=17<=x<=18 and 33<=y<=36
        if slope:z=(x-17)*8
        if c['wet']:z=-12
        c.update(left=z,right=z+(8 if slope else 0))
    if y<=4:
        zone='serra' if x<17 else 'gelo'
        if 13<=x<=29 and y==1:
            c.update(wet=True,left=16,right=16)
        if x>=26 and y==0:
            c.update(left=36,right=36)
        if 10<=x<=12 and y==3:
            c.update(bridge=True,deck=25)
    if 5<=y<=6 and not c['wet']:
        if x<=3:c.update(left=24,right=24)
        if 4<=x<=6:c.update(left=(7-x)*8,right=(6-x)*8)
        if x==20:c.update(left=16,right=24)
        if x>=21:c.update(left=24,right=24)
    if x>=16 and 4<y<9:zone='serra'
    if x>=24 and 7<=y<=10:zone='serra'
    snow_edge=3.5+.14*(x-18)+1.4*sin(x*.48)
    if x>=17 and y<11:
        if v<snow_edge:zone='gelo'
        elif zone=='gelo':zone='serra'
        if x>=29 and not c['wet'] and (y<1 or y in (2,3) and x>=32+2*sin(y)):
            z=32 if x<36 else 40
            c.update(left=z,right=z)
    if x>=21.5+2.0*sin(v*.34)+1.25*cos(v*.6) and v>=12.+2.5*sin(u*.33) and y<36+2*sin(u*.3):
        zone='basalto'
        radius=hypot((u-33)/5.0,(v-18.5)/4.4)
        breach=(u>33.5 and abs(v-(18.5+(u-33)*.82))<1.25)
        if radius<.87 or (breach and u<39):
            zone='lava';c.update(left=4,right=4)
        elif radius<1.28 and not breach:
            z=28+4*((x+2*y)%3)
            c.update(left=z,right=z)
        if 23<=y<=28 and x<=28:
            zone='galeria'
            # Duas ombreiras contínuas deixam o túnel de duas células livre.
            west=((u-22.1)/2.1)**2+((v-25.1)/2.3)**2
            east=((u-27.4)/2.1)**2+((v-24.9)/2.1)**2
            if min(west,east)<1 and not 23.3<u<25.8:
                z=36 if min(west,east)<.55 else 28
                c.update(left=z,right=z)
    c['zone']=zone
    return c

MATERIALS={
    'serra':('#899480','#a5aa92','#bbbca1'),
    'gelo':('#9ebdc5','#c5dadd','#e1eae3'),
    'basalto':('#706871','#7e747b','#908187'),
    'galeria':('#757176','#898285','#9e9389'),
}
def stone_color(zone,p,s):
    if zone=='lava':return '#f7bb58' if p>1.22 else '#ff9548' if p>.45 else '#e96a3a' if p>-.75 else '#c74936'
    if zone not in MATERIALS:return None
    if s<0:
        return ('#bbc6b5' if zone=='gelo' else '#b09a88' if zone in ('basalto','galeria') else '#c1b498') if p>.15 else ('#aabfb9' if zone=='gelo' else '#a08a7b' if zone in ('galeria','basalto') else '#b3ac92')
    return MATERIALS[zone][0 if p<-.76 else 1 if p<.9 else 2]

