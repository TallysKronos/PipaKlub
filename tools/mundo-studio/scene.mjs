import { placements } from './export.mjs';
import { cellAt, heights } from './world.mjs';

const label = value => value.replace(/[^a-zA-Z0-9_]/g,'_') || 'Regiao';

// Keep the terrain and external asset files next to the exported scene.
export function godotScene(world, meshPath){
  const placed=placements(world);
  const refs=[...new Set(placed.filter(p=>p.type==='glb').map(p=>p.asset))];
  const lines=[
    '[gd_scene format=3]',
    '',
    '[ext_resource type="PackedScene" path='+JSON.stringify(meshPath.split(/[\\/]/).at(-1))+' id="1_terrain"]',
    ...refs.map((path,i)=>'[ext_resource type="PackedScene" path='+JSON.stringify(path)+' id="asset_'+i+'"]'),
    '',
    '[node name="'+label(world.name)+'" type="Node3D"]',
    '',
    '[node name="Terreno" parent="." instance=ExtResource("1_terrain")]',
  ];
  for(const [i,p] of placed.entries()){
    const name=label(p.type)+'_'+i;
    const node=p.type==='glb'?'instance=ExtResource("asset_'+refs.indexOf(p.asset)+'")':'type="Marker3D"';
    lines.push('', '[node name="'+name+'" parent="." '+node+']',
      'position = Vector3('+p.position.join(', ')+')','scale = Vector3('+[p.scale,p.scale,p.scale].join(', ')+')');
  }
  if(world.spawn){
    const cell=cellAt(world,world.spawn.u,world.spawn.v);
    if(cell)lines.push('', '[node name="Entrada" type="Marker3D" parent="."]',
      'position = Vector3('+[world.spawn.u+.5,heights(cell).reduce((a,b)=>a+b,0)/4,world.spawn.v+.5].join(', ')+')');
  }
  return lines.join('\n')+'\n';
}

