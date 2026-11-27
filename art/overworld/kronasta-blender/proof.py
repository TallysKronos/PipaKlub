"""Reabre os mapas editáveis e fotografa a praça de Campina em duas câmeras."""
from pathlib import Path
import bpy
from mathutils import Vector

root=Path(__file__).resolve().parent
output=root/'provas'
for file in sorted((root/'mapas').glob('*.blend')):
    bpy.ops.wm.open_mainfile(filepath=str(file))
    scene=bpy.context.scene
    assert scene['campaign_map']==file.stem
    assert len(bpy.data.collections['Terreno e percursos'].objects)>=2
    assert len(bpy.data.collections['Contatos de campanha'].objects)>0
    assert scene.camera.type=='CAMERA'
bpy.ops.wm.open_mainfile(filepath=str(root/'mapas'/'planicie-d.blend'))
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=5
scene.render.resolution_x=800
scene.render.resolution_y=450
scene.render.resolution_percentage=100
scene.view_settings.view_transform='Standard'
focus=bpy.data.objects['Chafariz da Vila'].location.copy()
focus.z+=.65
camera=scene.camera
camera.data.ortho_scale=16
for label,offset in [('campina-volume',Vector((12,-12,9.8))),('campina-material',Vector((12,-12,9.8))),('campina-obliqua',Vector((-10,-16,7.2)))]:
    camera.location=focus+offset
    camera.rotation_euler=(-offset).to_track_quat('-Z','Y').to_euler()
    layer=bpy.context.view_layer
    if label=='campina-volume':
        matte=bpy.data.materials.new('Argila');matte.diffuse_color=(.5,.5,.5,1);layer.material_override=matte
    else:layer.material_override=None
    scene.render.filepath=str(output/(label+'.png'))
    bpy.ops.render.render(write_still=True)
