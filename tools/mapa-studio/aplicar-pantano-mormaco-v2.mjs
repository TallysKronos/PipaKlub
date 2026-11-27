import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=fileURLToPath(new URL('../../',import.meta.url));
const art=path.join(root,'art/overworld/pantano-mormaco-v2');
const original=path.join(art,'originais-runtime');fs.mkdirSync(original,{recursive:true});
for(const a of ['a','b','c']){
 const file=path.join(root,`godot/assets/overworld/maps/kronasta-pantano-${a}.json`);
 const backup=path.join(original,`${a}.json`);
 if(!fs.existsSync(backup))fs.copyFileSync(file,backup);
 const old=JSON.parse(fs.readFileSync(backup));
 const current=JSON.parse(fs.readFileSync(path.join(art,`blockout/${a}.json`)));
 current.id=old.id;current.name=old.name;current.scene=old.scene;
 current.forest={...old.forest,nativeProps:true,mormacoV2:true,water:{contour:current.blockout.waterContour,channel:[],noBridge:a==='c',bridge:{u:33,v:18,w:3,h:9},elevation:current.blockout.waterElevation},clearViews:[]};
 // Preserve world/event identifiers and loot exactly; only the geometry is replaced.
 if(JSON.stringify(current.events)!==JSON.stringify(old.events))throw Error(`Eventos divergentes: ${a}`);
 fs.writeFileSync(file,JSON.stringify(current));
 console.log(`Integrado ${old.id}: kit pantano-v2, eventos preservados`);
}
