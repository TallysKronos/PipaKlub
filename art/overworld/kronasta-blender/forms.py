"""Modelos de Kronasta. Coordenadas em metros, X=u, Y=-v, Z=altura."""
import math
import random
from mathutils import Vector

TAU = math.tau


class Form:
    def __init__(self, seed=17):
        self.points, self.faces, self.colors = [], [], []
        self.rng = random.Random(seed)

    def face(self, ids, color):
        self.faces.append(ids)
        self.colors.append(color)

    def rings(self, rings, color):
        start = len(self.points)
        count = len(rings[0])
        for ring in rings:
            self.points.extend(ring)
        self.face(tuple(reversed(range(start, start + count))), color)
        for j in range(len(rings)-1):
            first = start + j*count
            for i in range(count):
                a, b = first+i, first+(i+1)%count
                self.face((a,b,b+count,a+count), color)
        last = start + (len(rings)-1)*count
        self.face(tuple(range(last,last+count)), color)

    def spindle(self, x,y,z, profile, color, sides=7, tilt=(0,0), aspect=1, twist=.17):
        rings = []
        for height, radius in profile:
            rings.append([(x+tilt[0]*height+radius*math.cos(twist+i*TAU/sides),
                           y+tilt[1]*height+radius*aspect*math.sin(twist+i*TAU/sides),
                           z+height) for i in range(sides)])
        self.rings(rings,color)

    def box(self,x,y,z,w,d,h,col):
        self.rings([[(x+a*w/2,y+b*d/2,z+k*h) for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))]
                    for k in (0,1)],col)

    def limb(self,a,b,r,s,col,n=6):
        a,b=Vector(a),Vector(b)
        axis=(b-a).normalized()
        side=axis.cross(Vector((0,0,1)) if abs(axis.z)<.9 else Vector((0,1,0))).normalized()
        up=axis.cross(side)
        self.rings([[tuple(p+rad*(side*math.cos(i*TAU/n)+up*math.sin(i*TAU/n))) for i in range(n)]
                    for p,rad in ((a,r),(b,s))],col)

    def stone(self,x,y,z,r,h,col,tilt=(.07,-.03)):
        self.spindle(x,y,z,[(0,r*.78),(.23*h,r),(.77*h,r*.8),(h,r*.37)],col,7,tilt,.83,self.rng.random())

    def crystal(self,x,y,z,r,h,col,tilt):
        self.spindle(x,y,z,[(0,r*.78),(.16*h,r),(.72*h,r),(h,.012)],col,5,tilt)

    def leaves(self,x,y,z,r,c):
        if r > .45:
            # Uma copa larga tem saias de folhas e clareiras entre os ramos.
            sides=15
            turn=self.rng.uniform(0,TAU)
            silhouette=[self.rng.uniform(.83,1.10) for _ in range(sides)]
            rings=[]
            for layer,(h,span) in enumerate(((.02,.38),(.17,.87),(.4,1),(.63,.82),(.81,.43),(.87,.12))):
                ring=[]
                for k,extent in enumerate(silhouette):
                    angle=turn+k*TAU/sides+layer*.065
                    drop=.11*math.sin(3*angle+.8) + .055*math.sin(7*angle)
                    ring.append((x+math.cos(angle)*span*extent*r,y+math.sin(angle)*span*r*.86,
                                 z+(h+drop*(1-abs(layer-2)/4))*r))
                rings.append(ring)
            self.rings(rings,c)
            for k in range(7):
                a=turn+k*2.4
                self.spindle(x+.72*r*math.cos(a),y+.59*r*math.sin(a),z+.46*r,
                             [(0,.08*r),(.065*r,.18*r),(.13*r,.12*r),(.16*r,.025*r)],
                             c,5,tilt=(.7*math.cos(a),.7*math.sin(a)),aspect=.61,twist=a)
            return
        self.spindle(x,y,z,[(0,.28*r),(.16*r,.85*r),(.43*r,r),(.72*r,.74*r),(.84*r,.29*r)],c,9,aspect=.9,twist=self.rng.random())


def grove(m, kind):
    pine=kind=='pinheiro'
    m.spindle(0,0,0,[(0,.26),(.26,.18),(1.8,.12),(2.4,.06)],'684a3d',8)
    for i in range(5):
        a=i*TAU/5
        m.limb((0,0,.22),(.46*math.cos(a),.46*math.sin(a),.025),.13,.02,'735341')
    if pine:
        for i in range(4):
            z=.63+i*.48
            r=1.05-i*.19
            m.spindle(0,0,z,[(0,r*.8),(.12,r),(.94,r*.08)],'28636c',9)
            m.spindle(-.02,.02,z+.20,[(0,r*.82),(.13,r*.72),(.77,.02)],'d9f4f2',9)
    else:
        for i in range(8):
            a=i*2.4
            r=.9 if i<6 else .36
            x,y=r*math.cos(a),r*math.sin(a)
            z=1.38+i*.105
            m.limb((0,0,.91),(x,y,z+.11),.13,.055,'825741')
            m.leaves(x,y,z,.86,['347470','498258','609552','7aab57'][i%4])
            m.leaves(x-.12,y+.08,z+.37,.52,'94b95b')
            for j in range(3):
                b=a+j*2.22
                m.leaves(x+.58*math.cos(b),y+.5*math.sin(b),z+.27+.1*(j%2),.29,
                         ['608f51','7da457','9abe65'][j])


def reef(m,kind):
    if kind=='alga':
        for i in range(9):
            a=i*2.4; r=.15+.1*(i%3); h=1.15+.23*(i%5)
            rings=[]
            for j in range(9):
                t=j/8; x=r*math.cos(a)+.32*math.sin(t*4+a)*t
                y=r*math.sin(a)+.20*math.cos(t*3+a)*t
                w=.022+.125*math.sin(math.pi*t)**.65
                rings.append([(x+w*math.cos(a+k*TAU/4),y+w*.47*math.sin(a+k*TAU/4),h*t) for k in range(4)])
            m.rings(rings,['269f83','53bd91','147e81'][i%3])
        return
    if kind in ('espirao','ruina','trono'):
        n=3 if kind=='trono' else 1
        for i in range(n):
            x=(i-(n-1)/2)*.57
            h=(2.25 if i==1 else 1.65) if n>1 else 2.1
            m.spindle(x,0,0,[(0,.55),(.16,.55),(.24,.37),(h*.77,.31),(h*.82,.43),(h*.9,.43),(h,.27)],'588d96',7)
            for z in (.28,h*.66):
                m.spindle(x,0,z,[(0,.36),(.09,.37)],'aac3a4',7)
            m.crystal(x,0,h,.22,.52,'65e2d5',(.12,0))
        if kind=='trono':m.box(0,-.4,.16,1.8,.88,.46,'548990')
    for i in range(9 if kind=='colonia' else 5):
        a=i*2.4; x=.42*math.cos(a); y=.40*math.sin(a)
        color=['eb785e','ed9d73','c95b77','db817e'][i%4]
        base=(x*.4,y*.4,.08)
        joint=(x,y,.45+i%3*.13); tip=(x*1.4,y*1.4,joint[2]+.37)
        m.limb(base,joint,.12,.09,color); m.limb(joint,tip,.09,.055,color)
        fork=(tip[0]-.25,tip[1]+.1,tip[2]-.07)
        m.limb(joint,fork,.064,.032,color)
        m.limb(tip,(tip[0]+.04,tip[1],tip[2]+.15),.055,.025,'ffc69a')
    m.stone(0,.04,0,.54,.2,'426f78')


def shelter(m,kind,accent):
    snow=kind=='abrigo'
    w,d=(2.55,2.15) if snow else (3.55,3.05)
    h=1.48 if snow else 2.1
    m.box(0,0,0,w+.14,d+.14,.18,'595d68')
    m.box(0,0,.18,w,d,h,'ded3b5' if not snow else '437781')
    m.box(0,0,h+.18,w+.20,d+.20,.16,'3c5d73')
    m.box(0,0,h+.34,w+.10,d+.10,.13,'d8eff2' if snow else accent)
    m.box(0,.28,h+.47,w*.7,d*.54,.20,'abc1c4')
    for x in (-w*.35,w*.32):
        m.box(x,-d*.505,.63,w*.21,.07,.73,'344f69')
        m.box(x,-d*.52,.69,w*.17,.05,.56,'78bdc6')
        m.box(x,-d*.54,.69,.045,.036,.56,'e9e4cf')
    m.box(0,-d*.51,.18,.65,.08,1.24,'273d53')
    m.box(0,-d*.54,.67,.43,.02,.49,'66aeb9')
    m.box(0,-d*.61,1.54,.99,.6,.10,accent)
    for y in (-.56,.48):
        m.box(w*.506,y,.68,.07,.64,.74,'48788c')
    # Soleiras, beiral, venezianas e linha de ventilação lateral.
    m.box(0,-d*.56,.10,.82,.36,.10,'a3a9a7')
    for x in (-w*.35,w*.32):
        m.box(x,-d*.54,.59,w*.244,.13,.08,'ebd9b6')
        m.box(x,-d*.54,1.38,w*.25,.16,.09,accent)
    for i in range(5):
        m.box(w*.52,.44,.84+i*.09,.05,.46,.026,'99bac1')
    if not snow:
        for i in range(3):
            for j in range(2):
                m.box((i-1)*.49,.27+(j-.5)*.53,h+.68,.44,.48,.05,'466989')
        m.box(w*.26,-d*.28,h+.49,.36,.42,.38,'a7a9a2')
        for x in (-w*.36,w*.34):
            m.spindle(x,-d*.59,0,[(0,.16),(.34,.23),(.37,.25)],'bd835e',8)
            m.leaves(x,-d*.59,.34,.29,'709952')
    if snow:
        m.limb((-.75,.48,h+.47),(-.75,.48,h+1.35),.036,.028,'657482')
        m.box(-.59,.48,h+1.13,.32,.04,.18,'ef9151')


def mill(m):
    m.spindle(0,0,0,[(0,1.0),(.17,1.08),(.30,.99),(2.85,.65)],'efe1b9',8)
    m.spindle(0,0,2.82,[(0,.82),(.14,.87),(.74,.08)],'347e88',8)
    m.box(0,-.91,0,.53,.14,1.04,'466478')
    m.limb((0,0,2.43),(0,-1.23,2.43),.16,.14,'795838')
    for i in range(4):
        a=.45+i*math.pi/2
        def pt(r,t):return (r*math.cos(a)-t*math.sin(a),-1.24,2.43+r*math.sin(a)+t*math.cos(a))
        m.limb(pt(.08,0),pt(1.65,0),.06,.043,'654938')
        for j in range(6):
            r=.6+j*.17
            m.limb(pt(r,0),pt(r,.28),.075,.07,'e8ba72',4)
    m.limb((0,-1.21,2.43),(0,-1.36,2.43),.16,.12,'dba654')


def build(key):
    m=Form(sum(map(ord,key))); kind,_,v=key.partition(':')
    if kind=='tree':grove(m,v)
    elif kind=='reef':reef(m,v)
    elif kind in ('house','shelter'):
        shelter(m,'abrigo' if kind=='shelter' else 'casa',
                {'rosa':'d78682','verde':'65a88b','azul':'547ba1','amarela':'dbad64','creme':'c39676'}.get(v,'f0a452'))
    elif kind=='mill':mill(m)
    elif kind=='cave' and v=='entrada-gruta':
        for i in range(9):
            a=i*math.pi/8
            m.stone(math.cos(a)*1.10,0,math.sin(a)*1.20,.39,.60,'767d7a')
    elif kind=='cave' and 'cogumelo' in v:
        for i in range(8):
            x,y=m.rng.uniform(-.5,.5),m.rng.uniform(-.4,.4)
            h=m.rng.uniform(.3,.88)
            m.limb((x,y,0),(x,y,h),.08,.055,'c9c3aa')
            m.spindle(x,y,h,[(0,.19),(.07,.28),(.20,.16),(.24,.05)],'73cbb9',9)
    elif kind in ('ice','cave','basalt','stone'):
        ice=kind=='ice'; lava=kind=='basalt'
        rock='95b3c7' if ice else '464252' if lava else '858479'
        m.stone(0,0,0,.60,.34,rock)
        for i in range(6):
            a=i*2.4;r=.42 if i else .04
            x,y=r*math.cos(a),r*math.sin(a)
            h=m.rng.uniform(.42,1.22)*(1.55 if v in ('formacao','coluna-calcario','estalagmite-alta') else 1)
            if lava:
                profile=[(0,.23),(.40*h,.24),(.42*h,.20),(.47*h,.21),(h,.19)]
                m.spindle(x,y,.06,profile,'524655',6)
                m.spindle(x,y,.06+.41*h,[(0,.226),(.044*h,.224)],'ec8b41',6)
            elif ice or 'cristal' in v:
                col=('c2eff4' if i%2 else '73c3dc') if ice else ('efa650' if 'ambar' in v else '52b7d3')
                m.crystal(x,y,.1,.16+.07*(i%2),h,col,(x*.46,y*.46))
            else:m.stone(x,y,.03,.30,h*(.55 if kind=='stone' else 1),rock)
    elif kind=='stall':
        for x in (-.85,.85):
            for y in (-.54,.54):m.box(x,y,0,.09,.09,1.55,'7f6047')
        m.box(0,0,.58,1.95,1.28,.18,'b58b59')
        for i in range(7):
            c=({'coral':'dc7b6c','amarela':'d8ad50'}.get(v,'408f93') if i%2 else 'eee5c7')
            x=(i-3)*.30
            for j in range(5):
                m.box(x,(j-2)*.30,1.53+.068*(2-abs(j-2)),.30,.31,.085,c)
            m.spindle(x,-.70,1.40,[(0,.118),(.06,.16),(.13,.16)],c,6,aspect=.26)
        for x in (-.56,0,.56):
            m.box(x,-.08,.755,.50,.84,.08,'80593e')
            for yy in (-.47,.31):m.box(x,yy,.79,.53,.045,.14,'bc915e')
            for side in (-1,1):m.box(x+side*.25,-.08,.79,.045,.82,.14,'b88a58')
            for j in range(6):
                xx=x+.085*(j%2*2-1);yy=-.33+.19*(j//2)
                m.leaves(xx,yy,.86,.13,{'coral':'e88b59','teal':'8cab5b'}.get(v,'e0b94e'))
        m.box(.56,-.57,.49,.31,.045,.26,'284554')
        for j in range(2):m.box(.56,-.596,.57+j*.057,.17,.012,.018,'e5d5a8')
        for i in range(5):m.stone((i-2)*.30,0,.76,.18,.19,['c9914d','7eae66'][i%2])
    elif kind=='fountain':
        m.spindle(0,0,0,[(0,1.29),(.13,1.41),(.36,1.39)],'c9b992',12)
        m.spindle(0,0,.36,[(0,1.23),(.025,1.21)],'54b9c4',12)
        m.spindle(0,0,.38,[(0,.37),(.15,.34),(.63,.19),(.70,.65),(.84,.65)],'abae9e',10)
        m.crystal(0,0,1.22,.20,.57,'71d3da',(0,0))
        for i in range(8):
            a=i*TAU/8
            for j in range(6):
                t=j/6;tt=(j+1)/6
                def jet(f):
                    r=.42+.61*f
                    return (r*math.cos(a),r*math.sin(a),1.08+.27*f-.96*f*f)
                m.limb(jet(t),jet(tt),.022,.019,'9edbd9',5)
            x,y=1.04*math.cos(a),1.04*math.sin(a)
            m.spindle(x,y,.393,[(0,.105),(.009,.09)],'c1e8df',8)
        for i in range(12):
            a=i*TAU/12
            m.spindle(1.34*math.cos(a),1.34*math.sin(a),.33,[(0,.065),(.035,.068)],'e0c995',6)
    elif kind=='flowers':
        for i in range(11):
            x,y=m.rng.uniform(-.46,.46),m.rng.uniform(-.42,.42)
            m.limb((x,y,0),(x+.02,y,.22),.027,.016,'688b46')
            m.leaves(x,y,.21,.105,{'coral':'ed9472','azul':'7cadde'}.get(v,'f3ca62'))
    elif kind=='bench':
        for x in (-.60,.60):m.box(x,0,0,.14,.47,.42,'56616a')
        for y in (-.17,0,.17):m.box(0,y,.41,1.62,.14,.10,'b68f65')
        m.box(0,.23,.68,1.62,.09,.19,'b68f65')
    elif kind=='beacon':
        m.stone(0,0,0,.27,.20,'527784')
        m.limb((0,0,.16),(0,0,1.24),.085,.065,'5f7984')
        m.spindle(0,0,1.16,[(0,.18),(.15,.21),(.35,.12)],'8cd9d8',6)
    elif kind=='chest':
        m.box(0,0,0,.84,.57,.51,'976843')
        for x in (-.30,.30):m.box(x,0,.02,.10,.59,.52,'e2bd72')
        m.box(0,-.30,.22,.14,.06,.14,'f6ce70')
    elif kind=='kite':
        m.spindle(0,0,.33,[(0,.02),(.38,.42),(.78,.02)],'ecb04d',4,aspect=.26)
        m.limb((0,0,0),(0,0,.38),.024,.017,'725853')
    return m
