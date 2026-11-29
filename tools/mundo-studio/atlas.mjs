import { mkdir, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { generate, regions, cellAt, audit } from './world.mjs';
import { glb, placements } from './export.mjs';
import { godotScene } from './scene.mjs';

const [directory, seedText='123']=process.argv.slice(2);
if(!directory)throw new Error('Informe uma pasta nova ou de rascunhos para o atlas.');
const links=[
  ['cidade','planicie'],['planicie','bosque'],['planicie','caverna'],
  ['bosque','montanha'],['montanha','geleira'],['montanha','vulcao'],['cidade','abismo'],
];
const seed=Number(seedText);
const atlas={schema:'kronasta-atlas-1',label:'Kronasta',seed,regions:[],connections:[]};
await mkdir(directory,{recursive:true});
for(const [i,biome] of Object.keys(regions).entries()){
  const world=generate(biome,seed+i*197);
  const anchors={};
  for(const [n,link] of links.filter(pair=>pair.includes(biome)).entries()){
    const target=link.find(id=>id!==biome);
    const u=5+n*7,v=world.h-6;
    const cell=cellAt(world,u,v);
    cell.fluid=null;cell.material='terra';
    anchors[target]={u,v};
  }
  atlas.regions.push({id:biome,name:world.name,file:biome+'.world.json',anchors});
  const stem=join(directory,biome);
  await Promise.all([
    writeFile(stem+'.world.json',JSON.stringify(world,null,2)),
    writeFile(stem+'.glb',glb(world)),
    writeFile(stem+'.tscn',godotScene(world,stem+'.glb')),
    writeFile(stem+'.objetos.json',JSON.stringify(placements(world),null,2)),
  ]);
  for(const issue of audit(world))console.warn(world.name+' · '+issue);
}
for(const [a,b] of links)atlas.connections.push({
  from:{region:a,...atlas.regions.find(r=>r.id===a).anchors[b]},
  to:{region:b,...atlas.regions.find(r=>r.id===b).anchors[a]},
});
await writeFile(join(directory,'atlas.json'),JSON.stringify(atlas,null,2));
console.log('Atlas gerado em '+directory+' · '+atlas.regions.length+' regiões · '+atlas.connections.length+' conexões planejadas');

