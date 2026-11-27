"""Acabamento dos sólidos e UVs intrínsecas do chão de Kronasta."""
import math
import bpy


def pennants(m):
    # Cordão com flecha entre os postes. As pipas de papel têm duas faces e espinha.
    def knot(t):
        return (1.72*t-.86,-.67,1.53-.23*math.sin(math.pi*t))
    for i in range(8):
        m.limb(knot(i/8),knot((i+1)/8),.014,.014,'705044',4)
    for i in range(5):
        x,y,z=knot((i+1)/6)
        color=['e4916c','e7c883','559fa7'][i%3]
        m.spindle(x,y,z-.31,[(0,.012),(.19,.13),(.31,.012)],color,4,aspect=.22,twist=0)
        m.limb((x,y-.031,z-.31),(x,y-.031,z),.009,.009,'f3dca7',4)
        m.limb((x,y,z-.31),(x+.055,y-.04,z-.41),.012,.007,color,4)


def sea_fan(m):
    # Ramificação em leque, entrelaçada com travessas marinhas.
    def branch(x,z,angle,length,width,depth):
        tip=(x+math.sin(angle)*length,-.20+.06*math.cos(angle*2+z),z+math.cos(angle)*length)
        base=(x,-.20+.06*math.cos(angle*2+z*.8),z)
        colors=['f3ab88','e89777','d77c69','b76770','974d6a']
        m.limb(base,tip,width,width*.66,colors[depth],5)
        if depth:
            for da in (-.41,.34):
                branch(tip[0],tip[2],angle*.91+da,length*.72,width*.71,depth-1)
        return tip
    for i in (-1,0,1):
        branch(-.12,.13,i*.71,.42,.06,4)
    for i in range(8):
        x=-.41+i*.11
        m.spindle(x,.07,.04,[(0,.071),(.16,.080),(.23,.10),(.25,.062)],'d6a5ad',7)


def stone_flowers(m,ice):
    # Rosetas radiais de selenita; o perfil aberto dá uma silhueta distinta dos prismas.
    for n in range(2):
        x,y=(-.42,.14) if n==0 else (.32,-.36)
        for i in range(9):
            a=i*2.4; k=.12+(i%3)*.07
            m.crystal(x+.08*math.cos(a),y+.08*math.sin(a),.10,.062,k,
                      ('d5f2f0' if i%2 else '8abdd5') if ice else ('ecd1ab' if i%2 else 'b4bcba'),
                      (1.15*math.cos(a),1.15*math.sin(a)))


def fumarole(m):
    for i in range(13):
        a=i*2.4;r=.36+.17*math.sin(i*1.4)
        x,y=r*math.cos(a),r*math.sin(a)
        m.spindle(x,y,.09,[(0,.11),(.055,.146),(.12,.090),(.16,.031)],
                  ['c77743','df9a51','b16a49'][i%3],6,aspect=.71)
    for i in range(3):
        x,y=.4-i*.15,-.28+i*.05
        m.spindle(x,y,0,[(0,.14),(.26,.105),(.33,.13)],'735854',7)
        m.spindle(x,y,.329,[(0,.089),(.005,.087)],'412f39',7)


def attach(form,key):
    if key.startswith('stall:'):
        pennants(form)
        if key.endswith('amarela'):
            for i in range(3):
                x=.85+.14*i; y=-.72+i*.30
                form.spindle(x,y,.01,[(0,.22),(.09,.22),(.12,.15),(.41,.15),(.43,.22),(.50,.22)],'d39858',10)
                for z in (.17,.24,.31):
                    form.spindle(x,y,z,[(0,.157),(.05,.157)],'517d8a',10)
        elif key.endswith('coral'):
            for i in range(3):
                x=.96; y=.35-i*.44; z=1.85+i*.12
                form.limb((x,y,0),(x,y,z),.025,.018,'a47953',5)
                form.spindle(x,y,z-.35,[(0,.014),(.42,.28),(.66,.014)],['eb8668','f2c874','51a2a4'][i],4,aspect=.27)
        
    elif key in ('reef:coral','reef:colonia','marco:jardim'):sea_fan(form)
    elif key.startswith('ice:') or key.startswith('cave:cristal'):stone_flowers(form,key.startswith('ice:'))
    elif key.startswith('basalt:') or key=='marco:chamine':fumarole(form)
    return form


def paint_terrain(mesh,region,palette,atlas_path):
    # Os 3 primeiros slots lógicos correspondem a relva, caminho e pavimento.
    swatches={'planicie':(0,1,2),'caverna':(3,3,3),'vulcao':(4,4,4),
              'serra-gelada':(5,5,6),'abismo':(7,7,8)}[region]
    image=bpy.data.images.load(str(atlas_path),check_existing=True)
    image.pack()
    uv=mesh.uv_layers.new(name='Pintura do solo')
    replacements={}
    for code,swatch in zip(palette[:3],swatches):
        idx=mesh.materials.find(code)
        if idx<0:continue
        mat=mesh.materials[idx].copy()
        mat.name=region+' • '+code
        tex=mat.node_tree.nodes.new('ShaderNodeTexImage')
        tex.image=image
        mat.node_tree.links.new(tex.outputs['Color'],mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
        replacements[idx]=(len(mesh.materials),swatch)
        mesh.materials.append(mat)
    def mirror(t):return 1-abs(t%2-1)
    for poly in mesh.polygons:
        if poly.normal.z<.45 or poly.material_index not in replacements:continue
        replacement,tile=replacements[poly.material_index]
        poly.material_index=replacement
        for loop in poly.loop_indices:
            co=mesh.vertices[mesh.loops[loop].vertex_index].co
            uv.data[loop].uv=((tile%3+.015+.97*mirror(co.x/4))/3,
                              1-(tile//3+.015+.97*mirror(-co.y/4))/3)

    # Caras verticais usam a extensão e a altura da rocha como coordenadas.
    walls=bpy.data.images.load(str(atlas_path.with_name('escarpas-pintadas.png')),check_existing=True)
    walls.pack()
    panel={'planicie':0,'caverna':1,'abismo':1,'vulcao':2,'serra-gelada':3}[region]
    support=bpy.data.materials.new(region+' • escarpa')
    support.use_nodes=True
    tex=support.node_tree.nodes.new('ShaderNodeTexImage')
    tex.image=walls
    support.node_tree.links.new(tex.outputs['Color'],support.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
    slot=len(mesh.materials)
    mesh.materials.append(support)
    for poly in mesh.polygons:
        if abs(poly.normal.z)>.42:continue
        poly.material_index=slot
        for loop in poly.loop_indices:
            co=mesh.vertices[mesh.loops[loop].vertex_index].co
            along=-co.y if abs(poly.normal.x)>abs(poly.normal.y) else co.x
            uv.data[loop].uv=((panel%2+.015+.97*mirror(along/4))/2,
                              1-(panel//2+.015+.97*mirror(-co.z/3.266))/2)
