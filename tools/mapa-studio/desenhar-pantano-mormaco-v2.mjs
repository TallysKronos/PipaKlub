// Isolated approval blockout. Does not overwrite active campaign maps or index.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {fileURLToPath} from 'node:url';
import {parseTiled,audit,reachable,walkable,blockedByPiece,findPath} from './model.mjs';
import {compile} from '../import-overworld.mjs';
const root=fileURLToPath(new URL('../../',import.meta.url));
const out=path.join(root,'art/overworld/pantano-mormaco-v2/blockout');
fs.mkdirSync(out,{recursive:true});
const ts=JSON.parse(fs.readFileSync(path.join(root,'art/overworld/tiles/rascunho.tsj')));
const gid=Object.fromEntries(ts.tiles.filter(t=>t.id<16).map(t=>[t.properties[0].value,t.id+1]));
const W=48,H=40,idx=(u,v)=>v*W+u;
const lakeTrees=[[16,26],[20,34],[16,31],[34,31],[39,30],[43,16],[32,2],[21,2]];
const props=o=>Object.entries(o).map(([name,value])=>({name,type:typeof value==='number'?'int':typeof value==='boolean'?'bool':'string',value}));
function dist(p,a,b){let x=b[0]-a[0],y=b[1]-a[1],t=Math.max(0,Math.min(1,((p[0]-a[0])*x+(p[1]-a[1])*y)/(x*x+y*y)));return Math.hypot(p[0]-a[0]-x*t,p[1]-a[1]-y*t);}
const inpoly=(p,ps)=>{let yes=false;for(let i=0,j=ps.length-1;i<ps.length;j=i++){let a=ps[i],b=ps[j];if((a[1]>p[1])!==(b[1]>p[1])&&p[0]<(b[0]-a[0])*(p[1]-a[1])/(b[1]-a[1])+a[0])yes=!yes;}return yes;};
const reports=[];
for(const area of ['a','b','c']){
 const archived=path.join(root,`art/overworld/pantano-mormaco-v2/originais-runtime/${area}.json`);
 const legacy=JSON.parse(fs.readFileSync(fs.existsSync(archived)?archived:path.join(root,`godot/assets/overworld/maps/kronasta-pantano-${area}.json`)));
 const cells=Array.from({length:W*H},(_,i)=>({material:'grama',level:0}));
 const ramps=[];
 const cell=(u,v)=>cells[idx(u,v)];
 const rect=(u,v,w,h,fn)=>{for(let y=v;y<v+h;y++)for(let x=u;x<u+w;x++)fn(cell(x,y),x,y);};
 const route=(ps,width=3)=>{for(let v=0;v<H;v++)for(let u=0;u<W;u++)if(ps.slice(1).some((b,i)=>dist([u+.5,v+.5],ps[i],b)<width/2)){let c=cell(u,v);if(c.material!=='agua'){c.material='terra';c.level=0;}}};
 const plateau=(u,v,w,h)=>rect(u,v,w,h,c=>{if(c.material!=='agua'){c.level=1;c.material='grama';}});
 const ramp=(u,v,w=2)=>{
  rect(u,v-2,w,2,c=>{c.level=1;c.material='terra';});
  rect(u,v,w,4,c=>{c.level=0;c.material='terra';});
  for(let x=u;x<u+w;x++){cell(x,v).seed=true;ramps.push([x,v]);}
 };
 for(let v=0;v<H;v++)for(let u=0;u<W;u++){
  const border=Math.min(u,v,W-1-u,H-1-v)<4;
  if(border){cell(u,v).material='bosque';cell(u,v).level=1;}
 }
 let water;
 if(area==='c')water=[[16,11],[20,8],[27,8],[32,10],[34,15],[33,21],[29,25],[23,26],[17,24],[14,20],[14,15]];
 else if(area==='a')water=[[0,20],[10,19],[16,19],[22,18],[28,19],[35,19],[48,21],[48,26],[35,25],[28,25],[22,26],[16,25],[9,25],[0,27]];
 else water=[[0,19],[9,17],[17,18],[24,21],[29,20],[35,19],[48,20],[48,26],[35,25],[29,27],[22,27],[16,24],[9,24],[0,26]];
 for(let v=0;v<H;v++)for(let u=0;u<W;u++)if(inpoly([u+.5,v+.5],water)){cell(u,v).material='agua';cell(u,v).level=0;}
 if(area!=='c'){
  plateau(4,4,14,12);plateau(30,4,14,8);
  route([[24,40],[24,31],[34,29],[34,26]],3);
  route([[34,18],[34,16],[26,12],[24,6],[24,0]],3);
  // Uniform deck crosses the full wet span and seats one cell into each bank.
  rect(33,18,3,9,c=>{c.material='ponte';c.level=0;});
  rect(33,17,3,1,c=>{c.material='terra';c.level=0;});
  rect(33,27,3,1,c=>{c.material='terra';c.level=0;});
  if(area==='a'){
   route([[24,31],[15,30],[11,30],[11,19]],2);
   route([[11,19],[11,18]],2);
   ramp(10,16);
  }else{
   route([[24,31],[15,30],[10,27]],2);
   route([[26,12],[20,15],[11,16]],2);
   ramp(10,14);
  }
  ramp(38,12);
  route([[34,16],[39,16]],2);
  if(area==='a'){
   route([[24,31],[16.5,28],[16.5,25.5]],3);
   route([[16.5,18.5],[20,15],[26,12]],3);
   route([[21,33],[17.5,35],[12.5,36],[9.4,36.1]],2.2);
   // Exact compatibility with the six-cell Remar corridor.
   rect(15,18,3,1,c=>{c.material='terra';c.level=0;});
   rect(16,19,1,6,c=>{c.material='agua';c.level=0;});
   rect(15,25,3,1,c=>{c.material='terra';c.level=0;});
  }
 }else{
  plateau(4,4,8,20);plateau(40,4,4,20);
  route([[24,40],[24,29],[12,29],[10,26]],3);
  route([[12,29],[12,24],[12,12],[17,6],[24,5],[24,0]],3);
  route([[24,29],[35,29],[38,23],[39,12],[38,7],[34,5],[24,5]],3);
  ramp(6,24);ramp(40,24);
  route([[12,29],[7,29]],2);route([[35,29],[41,29]],2);
  // A flat, generous approach for both actors and the existing story anchor.
  rect(20,27,9,6,c=>{c.material='terra';c.level=0;});
  // Scenic roots and the elevated monitoring pad remain outside the dry routes.
  for(const [u,v,w,h] of [[29,8,6,4],[35,8,2,2],[19,33,3,2],[27,34,3,2],[15,25,3,2],[31,26,3,2]]){
   rect(u,v,w,h,c=>{if(c.material==='grama')c.material='bosque';});
  }
  for(const [u,v] of lakeTrees){
   const tree=cell(u,v);
   if(!['grama','bosque'].includes(tree.material))throw Error(`Árvore do lago sem apoio em ${u},${v}`);
   rect(u-1,v-1,3,3,c=>{if(c.material==='grama'&&c.level===tree.level)c.material='bosque';});
  }
 }
 // Three item anchors stay in place. Paths on each terrace remain in its own level.
 const events=legacy.events.map(e=>({...e,props:{...e.props}}));
 const pieces=[];
 if(area==='a'){
  pieces.push({id:100,name:'Cabine do posto',type:'',x:8*32,y:29*32,point:true,properties:props({asset:'posto-blockout',pegada:'6x5',bloqueia:true})});
  pieces.push({id:101,name:'Bancada de coleta',type:'',x:14*32,y:31*32,point:true,properties:props({asset:'bancada-posto',pegada:'4x1',bloqueia:true})});
 }
 for(const e of events.filter(e=>e.type==='item')){
  const c=cell(e.u,e.v);c.material='terra';
  // The terrace stays continuous; never paint a resource spur across a ramp.
 }
 const raw={type:'map',version:'1.10',orientation:'isometric',renderorder:'right-down',width:W,height:H,tilewidth:64,tileheight:32,infinite:false,
  properties:props({nome:`Mormaço v2 · ${area.toUpperCase()} · blockout`,bioma:'pantano',rampa_comprimento:2}),
  tilesets:[{firstgid:1,source:'rascunho.tsj'}],layers:[
   {id:1,name:'chao',type:'tilelayer',width:W,height:H,data:cells.map(c=>gid[c.material])},
   {id:2,name:'altura',type:'tilelayer',width:W,height:H,data:cells.map(c=>c.seed?24:c.level?17:0)},
   {id:3,name:'pecas',type:'objectgroup',objects:pieces},
   {id:4,name:'eventos',type:'objectgroup',objects:events.map(e=>({id:e.id,name:e.name,type:e.type,x:e.u*32,y:e.v*32,point:true,properties:props(e.props)}))}
  ]};
 let m=parseTiled(raw,{'rascunho.tsj':ts});
 let seen=reachable(m,m.spawn),solid=blockedByPiece(m);
 // Remove isolated incidental ground; never relocate or erase an event to hide an error.
 for(let i=0;i<cells.length;i++)if(walkable(m,i%W,Math.floor(i/W),solid)&&!seen[i]&&!m.cells[i].ramp){raw.layers[0].data[i]=gid.bosque;}
 m=parseTiled(raw,{'rascunho.tsj':ts});seen=reachable(m,m.spawn);
 const anchors=[...events.map(e=>({name:e.name,u:e.u,v:e.v}))];
 if(area==='a')anchors.push({name:'Embarque norte',u:16,v:18},{name:'Embarque sul',u:16,v:25},{name:'Vento parou',u:24,v:31},{name:'Descanso',u:21,v:30});
 if(area==='c')anchors.push({name:'Mormaço',u:24,v:28},{name:'Descanso',u:21,v:30});
 // Scenic upper shelves: nested in existing raised ground, with no climbable
 // paths or rewards. Preserve the route skeleton and every ramp landing.
 const protectedCells=new Set();
 const protect=(u,v,r=1)=>{for(let y=v-r;y<=v+r;y++)for(let x=u-r;x<=u+r;x++)if(x>=0&&y>=0&&x<W&&y<H)protectedCells.add(idx(x,y));};
 for(const anchor of anchors)for(const p of findPath(m,m.spawn,anchor)||[])protect(p.u,p.v);
 for(let i=0;i<m.cells.length;i++)if(m.cells[i].ramp)protect(i%W,Math.floor(i/W),2);
 if(area==='c')rect(19,27,11,7,(_,u,v)=>protect(u,v));
 const shadeBlocks=area==='a'?[[0,0,18,10],[30,0,18,8],[0,10,4,8]]:area==='b'?[[0,0,18,10],[30,0,18,10],[0,10,4,6]]:[[0,0,12,14],[12,0,8,4],[30,0,18,4],[44,4,4,16]];
 const peaks=area==='a'?[[0,0,10,4],[38,0,10,4]]:area==='b'?[[0,0,8,6],[40,0,8,6]]:[[0,0,4,8],[38,0,10,2]];
 const risks=[];
 function coversProtected(u,v,level){
  // Conservative projected bounds; reject foreground cells intersecting the
  // character's 80px vertical envelope on any protected path cell.
  const x=(u-v)*32,top=(u+v)*16-level*64;
  for(const i of protectedCells){const a=i%W,b=Math.floor(i/W);if(u<=a||v<=b)continue;const ax=(a-b)*32,ay=(a+b)*16-m.cells[i].level*64;
   if(Math.abs(x-ax)<52&&top<ay+12&&(u+v+2)*16>ay-80)return true;
  }return false;
 }
 function tier(box,level){
  const [x,y,w,h]=box;
  for(let v=y;v<y+h;v+=2)for(let u=x;u<x+w;u+=2){
   const points=[[u,v],[u+1,v],[u,v+1],[u+1,v+1]].filter(([a,b])=>a<W&&b<H);
   if(points.length!==4||points.some(([a,b])=>protectedCells.has(idx(a,b))||m.cells[idx(a,b)].material==='agua'||m.cells[idx(a,b)].ramp||m.cells[idx(a,b)].level<1))continue;
   if(level===3&&points.some(([a,b])=>[[1,0],[-1,0],[0,1],[0,-1]].some(([du,dv])=>a+du>=0&&b+dv>=0&&a+du<W&&b+dv<H&&![...points.map(p=>idx(...p))].includes(idx(a+du,b+dv))&&raw.layers[1].data[idx(a+du,b+dv)]<18)))continue;
   if(points.some(([a,b])=>coversProtected(a,b,level))){risks.push([u,v,level]);continue;}
   for(const [a,b]of points){raw.layers[0].data[idx(a,b)]=gid.bosque;raw.layers[1].data[idx(a,b)]=16+level;}
  }
 }
 for(const box of shadeBlocks)tier(box,2);
 for(const box of peaks)tier(box,3);
 // Foreground frame remains solid forest, but low enough not to bury the post,
 // the companion or items behind a 64px opaque front wall.
 for(let v=0;v<H;v++)for(let u=0;u<W;u++)if((v>=36||u>=44)&&raw.layers[0].data[idx(u,v)]===gid.bosque&&raw.layers[1].data[idx(u,v)]===17)raw.layers[1].data[idx(u,v)]=0;
 // Keep encounter patches at their original coordinates, on supported ground.
 for(const [i,previous] of legacy.cells.entries()){
  if(previous.material!=='mato')continue;
  if(raw.layers[0].data[i]!==gid.grama)throw Error(`Mato original de ${area} perdeu o apoio na célula ${i}`);
  raw.layers[0].data[i]=gid.mato;
 }
 m=parseTiled(raw,{'rascunho.tsj':ts});seen=reachable(m,m.spawn);
 const issues=audit(m),fail=issues.filter(x=>x.level==='fail');
 const routes=anchors.map(e=>({name:e.name,u:e.u,v:e.v,steps:findPath(m,m.spawn,e)?.length??0}));
 for(const r of routes)if(!r.steps)fail.push({rule:'Âncora exata',text:r.name,cell:{u:r.u,v:r.v}});
 const raised=m.cells.filter(c=>c.level>=1).length;
 const levelCounts=Object.fromEntries([0,1,2,3].map(l=>[l,m.cells.filter(c=>c.level===l).length]));
 const report={area,errors:fail,warnings:issues.filter(x=>x.level==='warn'),routes,raisedPercent:Math.round(raised/cells.length*1000)/10,levelCounts,scenicRejectedForOcclusion:risks.length,reachableCells:seen.reduce((a,b)=>a+b,0),rampCells:m.cells.filter(c=>c.ramp).length};
 reports.push(report);
 if(fail.length){console.log(JSON.stringify(report,null,2));process.exitCode=1;continue;}
 // Embed the tileset so the Tiled document is self-contained and movable.
 const tiled=structuredClone(raw);tiled.tilesets=[{firstgid:1,...ts,image:'../../tiles/rascunho.png'}];
 fs.writeFileSync(path.join(out,`${area}.tmj`),JSON.stringify(tiled));
 const compiled=compile(raw,`pantano-mormaco-v2-${area}`);
 compiled.source.file=`art/overworld/pantano-mormaco-v2/blockout/${area}.tmj`;
 compiled.source.sha256=crypto.createHash('sha256').update(JSON.stringify(tiled)).digest('hex');
 compiled.blockout={area,waterContour:water,waterElevation:area==='c'?-54:area==='b'?-16:0,ramps,post:area==='a'?[8,29,6,5]:null,guardian:area==='c'?[24,18]:null};
 if(area==='c')compiled.blockout.treeBeds=lakeTrees;
 fs.writeFileSync(path.join(out,`${area}.json`),JSON.stringify(compiled));
 console.log(`${area.toUpperCase()}: ${fail.length} erros; ${report.reachableCells} células alcançáveis; ${report.raisedPercent}% elevadas; ${routes.length} âncoras exatas acessíveis`);
}
fs.writeFileSync(path.join(out,'auditoria.json'),JSON.stringify(reports,null,2));
