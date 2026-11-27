"""Marcos de navegação e assembléias de cada parte da região."""
import math
from forms import Form, reef, TAU


def hoop(m,x,y,z,r,width,metal,partial=1.0):
    steps=24
    for i in range(round(steps*partial)):
        a,b=i*TAU/steps,(i+1)*TAU/steps
        m.limb((x+r*math.cos(a),y,z+r*math.sin(a)),(x+r*math.cos(b),y,z+r*math.sin(b)),width,width,metal,6)


def wheel(m):
    for y in (-.32,.24):
        hoop(m,0,y,1.24,1.07,.075,'795844')
        for i in range(12):
            a=i*TAU/12;x=1.04*math.cos(a);z=1.24+1.04*math.sin(a)
            m.limb((0,y,1.24),(x,y,z),.05,.075,'ab8054')
            m.box(x,-.04,z,.22,.73,.12,'c4a273')
    for y in (-.51,.49):
        m.limb((-.37,y,0),(0,y,1.28),.14,.12,'57647a')
        m.limb((.37,y,0),(0,y,1.28),.14,.12,'57647a')
    m.limb((0,-.65,1.24),(0,.62,1.24),.14,.14,'b28758')


def arch(m,metal,height=2.1,width=1.01):
    for side in (-1,1):
        x=side*width
        for i in range(4):
            m.box(x,0,i*height/4,.47 if i else .65,.66,height/4-.015,metal)
        m.box(x,0,height-.12,.65,.84,.18,'adc1af')
    for i in range(11):
        a,b=i*math.pi/11,(i+1)*math.pi/11
        def pt(t,r,y):return (math.cos(t)*r,y,height+math.sin(t)*r)
        f=len(m.points)
        for y in (-.29,.29):
            m.points.extend([pt(a,width-.22,y),pt(a,width+.22,y),pt(b,width+.22,y),pt(b,width-.22,y)])
        for face in [(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]:
            m.face(tuple(f+j for j in face),metal if i%3 else 'a2ae9a')


def monument(name):
    m=Form(331)
    if name=='roda':wheel(m)
    elif name=='veio':
        m.stone(0,0,0,.95,.53,'4b5769')
        for i in range(16):
            a=i*2.4;r=.75*(i%5)/5
            m.crystal(r*math.cos(a),r*math.sin(a),.28,.13+.11*(i%3),1.2+.9*math.sin(i)**2,
                      ['4589a7','68b6c8','94dad4','bd8bc1'][i%4],(.32*math.cos(a),.38*math.sin(a)))
    elif name=='portal':
        arch(m,'7c7165',1.3,.84)
        for side in (-1,1):
            m.limb((side*.86,-.25,0),(side*.86,-.25,1.46),.09,.075,'ad804d')
            m.box(side*.84,-.39,1.36,.18,.19,.28,'e9b966')
        m.box(0,-.25,2.13,1.84,.32,.21,'825f40')
    elif name=='altar':
        for i in range(8):
            a=i*2.4
            m.stone(.58*math.cos(a),.52*math.sin(a),0,.36,.44,'657175')
        hoop(m,0,0,1.27,.90,.115,'919b91')
        for x in (-.66,.66):m.crystal(x,0,.22,.23,1.32,'70c2c2',(x*.15,0))
        m.crystal(0,0,.42,.24,.94,'d7bd83',(0,0))
    elif name=='chamine':
        for i in range(8):
            a=i*2.4;x=.53*math.cos(a);y=.56*math.sin(a);h=.88+(i%4)*.42
            m.spindle(x,y,0,[(0,.32),(.3*h,.31),(.53*h,.25),(.58*h,.28),(h,.22)],'504756',6)
            m.spindle(x,y,h*.58,[(0,.26),(.065,.25)],'f09847',6)
            m.spindle(x,y,h,[(0,.20),(.025,.16)],'f2ac55',6)
    elif name=='sonda':
        for x,y in ((-.51,-.41),(.51,-.41),(0,.51)):
            m.limb((x,y,0),(0,0,1.28),.085,.07,'66677a')
            m.box(x,y,.05,.26,.3,.09,'dcb468')
        m.limb((0,0,.6),(0,0,2.08),.074,.054,'98a5a3')
        hoop(m,0,0,1.89,.42,.045,'5f7b83')
        m.box(.32,-.32,.66,.56,.35,.45,'c5804f')
        m.box(.32,-.506,.77,.41,.024,.23,'62b5bb')
    elif name=='coroa':
        for i in range(7):
            a=i*TAU/7;x=.65*math.cos(a);y=.65*math.sin(a)
            m.crystal(x,y,0,.24,1.25+(i%3)*.35,'7fb8ce' if i%2 else 'b7e7e7',(x*.32,y*.32))
        hoop(m,0,0,1.09,.61,.078,'d2bc83')
        m.crystal(0,0,.13,.26,1.42,'5696ba',(0,0))
    elif name=='arcada':
        arch(m,'64939a',1.35,.86)
        reef(m,'coral')
    elif name=='trono':
        for n in range(3):m.box(0,-.20+n*.14,n*.13,2.24-n*.18,1.52-n*.20,.15,'62858c')
        m.box(0,0,.37,1.39,.81,.42,'8eaaa3')
        for i in range(9):
            x=(i-4)*.17;h=2.15-.81*abs(x)
            m.crystal(x,.31,.55,.17,h,'8bc5bc' if i%2 else 'b7cbb3',(x*.37,0))
        for x in (-.8,.8):
            m.spindle(x,-.2,.4,[(0,.25),(.59,.19),(.66,.26)],'629094',7)
            m.crystal(x,-.19,1.06,.16,.42,'e7b581',(0,0))
    elif name=='jardim':
        reef(m,'colonia')
        for i in range(12):
            a=i*2.4; x=.50*math.cos(a);y=.46*math.sin(a)
            for j in range(5):
                t=j*TAU/5
                m.limb((x,y,.12),(x+.16*math.cos(t),y+.16*math.sin(t),.28),.06,.02,'c1a2c8')
    elif name=='kelp':
        reef(m,'alga')
        for x in (-.50,.50):
            m.stone(x,.04,0,.38,.27,'447e82')
            for j in range(5):
                y=math.sin(j)*.15
                m.spindle(x+y,y,.2,[(0,.07),(.44,.09),(.55,.12),(.64,.04)],'deb36b',6,(y,.08))
    elif name=='menir':
        m.stone(0,0,0,.65,1.53,'797c76')
        hoop(m,0,-.41,.79,.22,.043,'d2b579')
        m.crystal(.28,-.17,0,.15,.48,'a2b7a0',(.15,0))
    else:raise ValueError(name)
    return m
def detail(key):
    m=Form()
    if key.startswith('feto'):
        for i in range(10):
            a=i*2.4;reach=.29+.05*(i%4);h=.20+.04*(i%4)
            for j in range(5):
                t=(j+1)/6
                x=math.cos(a)*reach*t;y=math.sin(a)*reach*t;z=h*math.sin(t*2.0)
                prev=t-1/6
                m.limb((math.cos(a)*reach*prev,math.sin(a)*reach*prev,h*math.sin(prev*2)),(x,y,z),.014,.01,'769456',4)
                for side in (-1,1):
                    l=(1-t*.65)*.12
                    m.limb((x,y,z),(x-side*math.sin(a)*l,y+side*math.cos(a)*l,z+.04),.041,.006,'8da55c',4)
    elif key=='conchas':
        for i in range(3):
            x,y=.2*math.sin(i*2.4),.21*math.cos(i*2.4)
            for k in range(7):
                a=(k-3)*.23
                m.limb((x,y,.02),(x+math.sin(a)*.21,y+math.cos(a)*.23,.065),.024,.035,'dfba99' if k%2 else 'eacaab',5)
    elif key=='laje':
        for i in range(4):
            a=i*2.4
            m.stone(.27*math.cos(a),.23*math.sin(a),0,.13+.045*(i%2),.08,'87aaa8' if i%2 else '86a29d')
        m.crystal(0,.12,.05,.07,.19,'a6cacc',(.35,0))
    elif key=='clinquer':
        for i in range(5):
            a=i*2.4
            m.stone(.28*math.cos(a),.20*math.sin(a),0,.14+.04*(i%2),.12+.12*(i%3),'594858')
        m.crystal(.07,-.12,.03,.07,.22,'dda260',(.45,0))
    elif key=='calcita':
        for i in range(7):
            a=i*2.4
            m.crystal(.22*math.cos(a),.20*math.sin(a),0,.07+.035*(i%2),.13+.14*(i%3),'8baba9' if i%2 else 'b9b89b',(.38*math.cos(a),.3*math.sin(a)))
    return m
