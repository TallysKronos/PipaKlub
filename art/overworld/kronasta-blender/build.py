"""Build with Blender --background --python build.py from any working directory."""
from pathlib import Path
import json
import math
import sys
import bpy
from mathutils import Vector

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
sys.dont_write_bytecode=True
sys.path.insert(0,str(HERE))
from forms import Form, build
from landmarks import monument, detail
from cliffs import profile
from acabamento import attach, paint_terrain
from arenas import inlay
OUT=ROOT/'godot/assets/overworld/kits/kronasta-blender'
MAPS=ROOT/'godot/assets/overworld/maps'
LEVEL=64/(32*math.sqrt(2)*math.cos(math.pi/6))
REGIONS={'planicie':4,'caverna':3,'vulcao':1,'serra-gelada':3,'abismo':4}
PALETTES={
 'planicie':('81a755','cbb17e','6f805b','51979c','60734b'),
 'caverna':('727e78','958978','5e6677','387787','535263'),
 'vulcao':('686070','8d7064','5e5364','f99747','574757'),
 'serra-gelada':('bedcdb','a6c9d4','9fb5c8','68aec1','718997'),
 'abismo':('4b9996','98b7a4','548991','41898c','47767e')}
library={}
dressing={}
arenas={}


def piece_key(p,region,map_id):
    a=p['asset']; v=p['props'].get('variante','default')
    named={
        ('planicie-b','Boca da Gruta do Moinho'):'portal',('planicie-c','Pedra do círculo'):'menir',
        ('abismo-a','Colônia de coral'):'jardim',('abismo-b','Colônia do eco'):'kelp',
        ('abismo-c','Coluna da praça'):'arcada',('abismo-c','Fonte de coral'):'jardim',
        ('serra-gelada-a','Cristal da nascente'):'sonda',
        ('serra-gelada-c','Cristal da arena'):'coroa',
    }
    special=named.get((map_id,p['name']))
    
    if map_id=='abismo-d' and p['id']==5005:special='trono'
    if map_id=='caverna-b' and p['id']==5001:special='veio'
    if map_id=='caverna-a' and p['id']==5001:special='roda'
    if map_id=='vulcao-a' and p['id'] in (5002,5012,5025):special='chamine'
    if special:return 'marco:'+special
    if a=='arvore-grande':return 'tree:copa'
    if a=='arvore':return 'tree:'+v
    if a=='pedra':return ('basalt:' if region=='vulcao' else 'stone:')+v
    if a=='submerso-prop':
        if map_id=='abismo-c' and 'Coluna' in p['name']:v='ruina'
        return 'reef:'+v
    if a=='gelo-prop':
        if v=='abrigo':return 'shelter:abrigo'
        if v=='pinheiro':return 'tree:pinheiro'
        return 'ice:'+v
    if a=='biruta':return 'mill' if 'moinho' in p['name'].lower() else 'windsock'
    fixed={'bau':'chest','banco':'bench','pipa-presa':'kite','poste':'beacon','gelo-marker':'beacon',
           'submerso-marker':'beacon','centro-fonte':'fountain','centro-jardineira':'planter'}
    if a in fixed:return fixed[a]
    return {'mina-cave':'cave','feira-banca':'stall','bambuzal-casa':'house','flores':'flowers'}[a]+':'+v


def make_form(key):
    return attach(base_form(key),key)


def base_form(key):
    if key.startswith('detalhe:'):return detail(key.split(':')[1])
    if key.startswith('marco:'):return monument(key.split(':')[1])
    if key=='windsock':
        f=Form()
        f.limb((0,0,0),(0,0,1.95),.075,.045,'766246')
        for n in range(6):
            f.limb((n*.145,0,1.86-n*.033),((n+1)*.145,0,1.86-(n+1)*.033),
                   .16-n*.02,.14-n*.02,'ef9162' if n%2==0 else 'f4ddae',8)
        return f
    if key=='planter':
        f=build('flowers:coral')
        f.points=[(x,y,z+.43) for x,y,z in f.points]
        f.box(0,0,0,1.46,.86,.42,'c99879')
        f.box(0,0,.40,1.50,.89,.085,'eed7b5')
        return f
    return build(key)


def scale_for(p,key):
    fu,fv=p['fu'],p['fv']
    if key=='marco:trono':return 1.3
    if key.startswith('reef:'):return max(1,math.sqrt(fu*fv)*.77)
    if key.startswith('ice:'):return max(1,math.sqrt(fu*fv)*.85)
    if key.startswith('tree:'):return 1.12 if p['asset']=='arvore-grande' else .76
    return 1


def material(code):
    existing=bpy.data.materials.get(code)
    if existing:return existing
    mat=bpy.data.materials.new(code)
    rgb=[int(code[i:i+2],16)/255 for i in (0,2,4)]
    linear=[((c+.055)/1.055)**2.4 if c>.04045 else c/12.92 for c in rgb]
    mat.diffuse_color=(*linear,1)
    mat.use_nodes=True
    mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(*linear,1)
    return mat


def mesh(form,name):
    data=bpy.data.meshes.new(name)
    data.from_pydata(form.points,[],form.faces)
    colors=list(dict.fromkeys(form.colors))
    lookup={c:i for i,c in enumerate(colors)}
    for col in colors:data.materials.append(material(col))
    data.polygons.foreach_set('material_index',[lookup[c] for c in form.colors])
    data.update()
    return data


def level(cell,x,y):
    ramp=cell.get('ramp')
    if not ramp:return cell['level']
    t={'u+':x,'u-':1-x,'v+':y,'v-':1-y}[ramp]
    lo=cell.get('rampFrom',0)
    return cell['level']+lo+t*(cell.get('rampTo',1)-lo)


def ground(d,region):
    f=Form(); w,h=d['w'],d['h']
    grass,path,stone,water,wall=PALETTES[region]
    surfaces={'terra':path,'agua':water,'piso':stone,'rocha':stone,'ponte':'ad8a68','bosque':grass,'mato':grass,'canteiro':'72975b'}
    for v in range(h):
        for u in range(w):
            c=d['cells'][v*w+u]
            if c['level']<0:continue
            corners=[(0,0),(0,1),(1,1),(1,0)]
            pts=[(u+x,-v-y,level(c,x,y)*LEVEL) for x,y in corners]
            start=len(f.points);f.points.extend(pts)
            f.face(tuple(range(start,start+4)),surfaces.get(c['material'],grass))
            for k,(du,dv) in enumerate([(-1,0),(0,1),(1,0),(0,-1)]):
                nu,nv=u+du,v+dv
                adj=d['cells'][nv*w+nu] if 0<=nu<w and 0<=nv<h else None
                i,j=k,(k+1)%4
                bottom=[level(adj,corners[t][0]-du,corners[t][1]-dv)*LEVEL if adj else -1.35 for t in (i,j)]
                if max(pts[t][2]-z for t,z in zip((i,j),bottom))<.001:continue
                if region=='caverna' and c['material']=='ponte' and adj and adj['material']=='agua':
                    f.box(u+.5,-v-.5,pts[i][2]-.13,1,1,.13,'74563d')
                    if (u+v)%3==0:f.box(u+.5,-v-.5,bottom[0],.18,.18,pts[i][2]-bottom[0],'795d48')
                    continue
                shape=profile(region,(u+v)%3)
                begin=len(f.points)
                for along,out,drop in shape.points:
                    top=[pts[i][axis]*(1-along)+pts[j][axis]*along for axis in range(3)]
                    base=min(pts[i][2],bottom[0])*(1-along)+min(pts[j][2],bottom[1])*along
                    f.points.append((top[0]+du*out,top[1]-dv*out,top[2]+(base-top[2])*drop))
                for face,col in zip(shape.faces,shape.colors):f.face(tuple(begin+k for k in reversed(face)),col)
    return f


def obj(name,data,collection,loc=(0,0,0)):
    o=bpy.data.objects.new(name,data);collection.objects.link(o);o.location=loc
    return o


def group(name):
    c=bpy.data.collections.new(name);bpy.context.scene.collection.children.link(c);return c


def crossings(d,region):
    f=Form()
    for st in d['forest'].get('stairs',[]):
        u,v,w=st['u'],st['v'],st['width']
        base=d['cells'][v*d['w']+u]['level']*LEVEL
        for step in range(8):
            y=-v-2+(step+.5)/4
            h=(step+1)*LEVEL/8
            f.box(u+w/2,y,base,w,.25,h,PALETTES[region][2])
    for kind,col in [('waterFalls','72bfce'),('iceFalls','a4d6df'),('lavaFalls','e68242')]:
        for fall in d['forest'].get(kind,[]):
            u,v=fall['u'],fall['v']; z=d['cells'][v*d['w']+u]['level']*LEVEL
            height=fall['drop']*LEVEL
            for i in range(fall['width']*4):
                x=u+(i+.5)/4
                f.box(x,-v-1.04,z-height,.25,.08,height,col)
                if i%3==0:
                    f.limb((x,-v-1.09,z),(x+.035,-v-1.09,z-height*.88),
                           .036,.023,'ffc86b' if kind=='lavaFalls' else 'd6f0ef')
    for rail in d['forest'].get('rails',[]):
        for a,b in zip(rail,rail[1:]):
            for offset in (-.27,.27):
                ends=[]
                for x,y in (a,b):
                    c=d['cells'][int(y)*d['w']+int(x)]
                    ends.append((x+.5+offset,-y-.5,level(c,.5,.5)*LEVEL+.06))
                if ends[0]!=ends[1]:f.limb(*ends,.038,.038,'738086')
    return f


def setup_camera(d):
    sc=bpy.context.scene
    c=group('Luz e câmera')
    focus=Vector((d['w']/2,-d['h']/2,2.0))
    camera=bpy.data.cameras.new('Ortográfica 2:1');cam=obj('Câmera do mapa',camera,c)
    cam.location=focus+Vector((62,-62,50.623))
    cam.rotation_euler=(focus-cam.location).to_track_quat('-Z','Y').to_euler()
    camera.type='ORTHO';camera.ortho_scale=(d['w']+d['h'])*.75+5;camera.clip_end=400;sc.camera=cam
    sun=bpy.data.lights.new('Sol','SUN');sun.energy=3;sun.angle=math.radians(12)
    lamp=obj('Luz da esquerda',sun,c);lamp.rotation_euler=(.5,-.48,-.35)
    sc.render.engine='CYCLES';sc.cycles.samples=4
    sc.render.resolution_x=960;sc.render.resolution_y=610;sc.render.resolution_percentage=100
    sc.world=bpy.data.worlds.new('Luz ambiente');sc.world.color=(.34,.39,.45)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                area.spaces.active.region_3d.view_perspective='CAMERA'
                area.spaces.active.shading.color_type='MATERIAL'


def prototype(key):
    if key not in library:
        f=make_form(key)
        if not f.faces:raise ValueError(key)
        library[key]={'vertices':[[round(x,4) for x in p] for p in f.points],'faces':f.faces,'colors':f.colors}
    return library[key]


def model_map(map_id,region):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    d=json.loads((MAPS/(map_id+'.json')).read_text(encoding='utf-8'))
    terrain=group('Terreno e percursos'); decor=group('Arquitetura e vegetação');markers=group('Contatos de campanha')
    land=mesh(ground(d,region),'Superfície e escarpas')
    paint_terrain(land,region,PALETTES[region],OUT/'materiais-pintados.png')
    obj(d['name'],land,terrain)
    artwork,arenas[map_id]=inlay(d,LEVEL)
    if artwork.faces:obj("Piso do guardião",mesh(artwork,"Incrustações"),terrain)
    paths=crossings(d,region)
    if paths.faces:obj('Degraus, trilhos e quedas',mesh(paths,'Travessias'),terrain)
    used={};placements={}
    for p in d['pieces']:
        key=piece_key(p,region,map_id)
        prototype(key)
        if key not in used:used[key]=mesh(make_form(key),key)
        x,y=p['u']+p['fu']*.5,p['v']+p['fv']*.5
        u,v=min(d['w']-1,int(x)),min(d['h']-1,int(y))
        z=level(d['cells'][v*d['w']+u],x-u,y-v)*LEVEL
        ob=obj(p['name'],used[key],decor,(x,-y,z))
        s=scale_for(p,key)*p['props'].get('escala',1)
        ob.scale=(s,s,s)
        placements[str(p['id'])]=[key,round(s,4)]
    # Pequenos contatos no terreno orientam sem alterar a área caminhável.
    import random
    rng=random.Random(map_id)
    scatter=group('Detalhes do percurso')
    extra=[]
    blocked={(u,v) for p in d['pieces'] for v in range(p['v'],p['v']+p['fv']) for u in range(p['u'],p['u']+p['fu'])}
    reserved={(int(e['u']),int(e['v'])) for e in d['events']}
    biome_detail={'planicie':'feto','caverna':'calcita','vulcao':'clinquer','serra-gelada':'laje','abismo':'conchas'}[region]
    for v in range(1,d['h']-1):
        for u in range(1,d['w']-1):
            if (u,v) in blocked or (u,v) in reserved or rng.random()>.13:continue
            cell=d['cells'][v*d['w']+u]
            if cell.get('ramp') or cell['level']<0 or cell['material'] not in ('terra','grama','piso','mato'):continue
            neighbours=[d['cells'][(v+dv)*d['w']+u+du] for du,dv in ((-1,0),(1,0),(0,-1),(0,1))]
            if not any(c['level']!=cell['level'] or c['material']!=cell['material'] for c in neighbours):continue
            key='detalhe:'+biome_detail
            prototype(key)
            if key not in used:used[key]=mesh(make_form(key),key)
            x,y=u+rng.uniform(.27,.73),v+rng.uniform(.27,.73)
            size=rng.uniform(.74,1.30)
            item=obj(biome_detail,used[key],scatter,(x,-y,cell['level']*LEVEL))
            item.scale=(size,size,size)
            extra.append([key,round(x,3),round(y,3),round(size,3)])
    # O lago e a boca da caldeira recebem marcos em células de água fora da rota.
    for key,u,v,size in {'caverna-c':[('marco:altar',31,21,1.5)],'vulcao-a':[('marco:chamine',48,1,1.8)]}.get(map_id,[]):
        cell=d['cells'][v*d['w']+u]
        assert cell['material']=='agua'
        prototype(key)
        item=obj(key,mesh(make_form(key),key),scatter,(u+.5,-v-.5,cell['level']*LEVEL))
        item.scale=(size,size,size);extra.append([key,u+.5,v+.5,size])
    dressing[map_id]=extra
    for e in d['events']:
        u,v=int(e['u']),int(e['v'])
        ob=obj(e.get('name',e['type']),None,markers,(u+.5,-v-.5,level(d['cells'][v*d['w']+u],.5,.5)*LEVEL))
        ob.empty_display_size=.22;ob['event_id']=str(e['id'])
    setup_camera(d)
    sc=bpy.context.scene;sc['campaign_map']=map_id
    (HERE/'mapas').mkdir(exist_ok=True)
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE/'mapas'/(map_id+'.blend')),compress=True)
    return placements


if __name__=='__main__':
    entries={}
    for region,count in REGIONS.items():
        for part in 'abcd'[:count]:
            mid=region+'-'+part;entries[mid]=model_map(mid,region)
    profiles={}
    for region in REGIONS:
        for v in range(3):
            f=profile(region,v)
            profiles[region+str(v)]={'points':f.points,'faces':f.faces,'colors':f.colors}
    for name,data in [('mapas',entries),('formas',library),('escarpas',profiles),('detalhes',dressing),('arenas',arenas)]:
        (OUT/(name+'.json')).write_text(json.dumps(data,separators=(',',':')),encoding='utf8')
