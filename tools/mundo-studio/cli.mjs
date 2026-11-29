import { readFile, writeFile } from 'node:fs/promises';
import { generate, parseWorld, audit } from './world.mjs';
import { glb, placements } from './export.mjs';
import { godotScene } from './scene.mjs';

const [command,source,output,...args]=process.argv.slice(2);
if(!['gerar','exportar'].includes(command)||!source||!output){
  console.error('gerar <bioma> <prefixo-da-saída> [semente] [largura] [altura]\nexportar <mapa.json> <prefixo-da-saída>');
  process.exit(1);
}
const world=command==='gerar'?generate(source,...args.map(Number)):parseWorld(JSON.parse(await readFile(source,'utf8')));
const mesh=glb(world);
await Promise.all([
  writeFile(output+'.world.json',JSON.stringify(world,null,2)+'\n'),
  writeFile(output+'.glb',mesh),
  writeFile(output+'.tscn',godotScene(world,output+'.glb')),
  writeFile(output+'.objetos.json',JSON.stringify(placements(world),null,2)+'\n'),
]);
for(const message of audit(world))console.warn(message);
console.log(world.name+' · '+world.w+' × '+world.h+' · '+world.props.length+' objetos');

