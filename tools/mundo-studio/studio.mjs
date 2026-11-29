import { assets, regions, palettes, generate, parseWorld, faces, paint, audit, cellAt } from './world.mjs';
import { glb, placements } from './export.mjs';
import { godotScene } from './scene.mjs';

const $=id=>document.getElementById(id);
const canvas=$('viewport'), ctx=canvas.getContext('2d');
let world=generate(), geometry=[], objects=[], targets=[], hover=null, view='iso', turn=0;
let scene={x:0,y:0,scale:1}, pending=false, stroke=null, tool='superficie';
const undo=[], redo=[];
const labels={superficie:'Material',subir:'Elevar',descer:'Rebaixar',cota:'Definir cota',rampa:'Rampa',agua:'Água',lava:'Lava',vazio:'Recortar',objeto:'Colocar',remover:'Remover',entrada:'Entrada'};
const paletteNames={...regions,terra:'Terra de caminho',rocha:'Rocha',agua:'Água',lava:'Lava'};
const clamp=(n,lo,hi)=>Math.max(lo,Math.min(hi,n));
function options(id,items){
  $(id).replaceChildren(...Object.entries(items).map(([value,label])=>new Option(label,value)));
}
options('region',regions); options('material',paletteNames); options('asset',assets);
for (const [name,group] of [['terrain',Object.keys(labels).slice(0,8)],['objects',Object.keys(labels).slice(8)]]){
  for(const value of group){
    const b=document.createElement('button');b.textContent=labels[value];b.dataset.tool=value;b.onclick=()=>selectTool(value);
    $(name).append(b);
  }
}
function selectTool(value){
  tool=value;
  for(const button of document.querySelectorAll('[data-tool]'))button.setAttribute('aria-pressed',String(button.dataset.tool===tool));
}
function problem(e){$('status').textContent=e.message;}
function describe(){
  $('title').textContent=world.name;
  $('audit').textContent=audit(world).join(' ')||'Entrada e apoio dos objetos conferidos.';
  const fields={'Dimensões':world.w+' × '+world.h,'Células preenchidas':world.cells.filter(Boolean).length,'Objetos':world.props.length,'Cotas':world.cells.filter(Boolean).reduce(([lo,hi],c)=>[Math.min(lo,c.level),Math.max(hi,c.level)],[Infinity,-Infinity]).filter(Number.isFinite).join(' a ')||'—'};
  $('stats').replaceChildren(...Object.entries(fields).flatMap(([key,value])=>[Object.assign(document.createElement('dt'),{textContent:key}),Object.assign(document.createElement('dd'),{textContent:value})]));
  $('undo').disabled=!undo.length;$('redo').disabled=!redo.length;
}
function rebuild(){
  geometry=faces(world);objects=placements(world);describe();invalidate();
}
function setMap(next){
  world=next;$('name').value=world.name;$('size').value=world.w;$('height').value=world.h;
  $('seed').value=world.seed??123;
  if(Object.hasOwn(regions,world.biome))$('region').value=world.biome;
  rebuild();fit();
}
function record(){undo.push(structuredClone(world));if(undo.length>12)undo.shift();redo.length=0;}
function change(next){record();setMap(next);}
function between(from,to){if(from.length){to.push(structuredClone(world));setMap(from.pop());}}
function rotate(x,z){
  const u=x-world.w/2,v=z-world.h/2;
  return [[u,v],[-v,u],[-u,-v],[v,-u]][turn];
}
function project([x,y,z]){
  if(view==='plan')return [x-world.w/2,z-world.h/2,y];
  const [u,v]=rotate(x,z);
  return [u-v,(u+v)*.5-y*1.18,(u+v)+y*.8];
}
function fit(){
  const points=view==='plan'?[[0,0,0],[world.w,0,world.h]].map(project):geometry.flatMap(f=>f.points.map(project));
  if(!points.length){points.push([-world.w/2,-world.h/2],[world.w/2,world.h/2]);}
  let lowX=Infinity,lowY=Infinity,highX=-Infinity,highY=-Infinity;
  for(const [x,y] of points){lowX=Math.min(lowX,x);lowY=Math.min(lowY,y);highX=Math.max(highX,x);highY=Math.max(highY,y);}
  scene.scale=Math.min((canvas.clientWidth-48)/Math.max(1,highX-lowX),(canvas.clientHeight-160)/Math.max(1,highY-lowY));
  scene.scale=Math.max(1,scene.scale);
  scene.x=canvas.clientWidth/2-(lowX+highX)*scene.scale/2;
  scene.y=(canvas.clientHeight+26)/2-(lowY+highY)*scene.scale/2;
  invalidate();
}
function polygon(points,color,line){
  ctx.beginPath();for(const [i,[x,y]] of points.entries())ctx[i?'lineTo':'moveTo'](x*scene.scale+scene.x,y*scene.scale+scene.y);ctx.closePath();
  if(color){ctx.fillStyle=color;ctx.fill();}
  if(line){ctx.strokeStyle=line;ctx.lineWidth=1;ctx.stroke();}
}
function mark(position,type,scale){
  const [x,y]=project(position), p=x*scene.scale+scene.x,q=y*scene.scale+scene.y;
  const k=clamp(scene.scale*scale*.48,3,22);
  ctx.beginPath();ctx.ellipse(p,q,k*.8,k*.26,0,0,Math.PI*2);ctx.fillStyle='#172c3590';ctx.fill();
  if(type==='arvore'||type==='pinheiro'){
    ctx.fillStyle='#6f584d';ctx.fillRect(p-k*.15,q-k,k*.3,k);
    ctx.beginPath();ctx.moveTo(p,q-2.2*k);ctx.lineTo(p+k,q-k*.45);ctx.lineTo(p-k,q-k*.45);ctx.closePath();
    ctx.fillStyle=type==='arvore'?'#b7d983':'#73b8a9';ctx.fill();
  }else{
    ctx.beginPath();ctx.moveTo(p,q-k*1.65);ctx.lineTo(p+k*.75,q-k*.62);ctx.lineTo(p,q);ctx.lineTo(p-k*.75,q-k*.62);ctx.closePath();
    ctx.fillStyle=({cristal:'#baadff',marco:'#efd088',entrada:'#b8ffef',glb:'#f0a9d3'})[type]??'#afb7c5';ctx.fill();
  }
}
function draw(){
  pending=false;
  const {clientWidth:w,clientHeight:h}=canvas,ratio=window.devicePixelRatio||1;
  canvas.width=w*ratio;canvas.height=h*ratio;ctx.scale(ratio,ratio);
  const glow=ctx.createRadialGradient(w*.5,h*.46,15,w*.5,h*.46,Math.max(w,h)*.58);
  glow.addColorStop(0,'#20374b');glow.addColorStop(1,'#0a1421');ctx.fillStyle=glow;ctx.fillRect(0,0,w,h);
  ctx.fillStyle='#49677d55';
  for(let x=16;x<w;x+=24)for(let y=16;y<h;y+=24)ctx.fillRect(x,y,1,1);
  const ordered=[], props=[...objects], spawn=world.spawn;
  const c=spawn&&cellAt(world,spawn.u,spawn.v);
  if(c)props.push({type:'entrada',scale:1.4,position:[spawn.u+.5,c.level,spawn.v+.5]});
  for(const f of geometry){
    if(view==='plan'&&f.kind==='wall')continue;
    const points=f.points.map(project);
    ordered.push({...f,points,depth:view==='plan'?(f.kind==='top'?0:1):points.reduce((s,p)=>s+p[2],0)/points.length});
  }
  for(const p of props)ordered.push({...p,depth:view==='plan'?2:project(p.position)[2]+.38});
  ordered.sort((a,b)=>a.depth-b.depth);
  targets=[];
  for(const f of ordered){
    if(!f.points){mark(f.position,f.type,f.scale);continue;}
    const active=f.u===hover?.u&&f.v===hover?.v&&f.kind!=='wall';
    polygon(f.points,f.color,f.kind==='wall'?'#10192325':active?'#e6ffe2':'#161f2c28');
    targets.push(f);
  }
}
function invalidate(){if(!pending){pending=true;requestAnimationFrame(draw);}}
function pick(e){
  const rect=canvas.getBoundingClientRect();
  const x=(e.clientX-rect.left-scene.x)/scene.scale,y=(e.clientY-rect.top-scene.y)/scene.scale;
  if(view==='plan'){
    const u=Math.floor(x+world.w/2),v=Math.floor(y+world.h/2);
    return u>=0&&v>=0&&u<world.w&&v<world.h?{u,v}:null;
  }
  return targets.findLast(f=>{
    let inside=false;
    for(let i=0,j=f.points.length-1;i<f.points.length;j=i++){
      const [a,b]=f.points[i],[c,d]=f.points[j];
      if((b>y)!==(d>y)&&x<(c-a)*(y-b)/(d-b)+a)inside=!inside;
    }
    return inside;
  });
}
function apply(e){
  hover=pick(e);
  const c=hover&&cellAt(world,hover.u,hover.v);
  $('coord').textContent=hover?'U '+hover.u+' · V '+hover.v+(c?' · Cota '+c.level:''):'';
  if(!hover||!stroke){invalidate();return;}
  const key=hover.u+':'+hover.v;
  if(stroke.seen.has(key))return;
  stroke.seen.add(key);
  try{
    paint(world,hover.u,hover.v,tool==='rampa'?'rampa:'+$('slope').value:tool,{
      radius:clamp(Number($('radius').value)||1,1,9),level:clamp(Number($('level').value)||0,-16,32),
      biome:$('material').value,asset:$('asset').value,path:$('path').value.trim(),
    });rebuild();
  }catch(e){problem(e);}
}
canvas.onpointerdown=e=>{canvas.setPointerCapture(e.pointerId);if(e.button===2||e.button===1)stroke={pan:true,x:e.clientX,y:e.clientY};
  else if(e.button===0){record();stroke={seen:new Set()};apply(e);}
};
canvas.onpointermove=e=>{
  if(stroke?.pan){scene.x+=e.clientX-stroke.x;scene.y+=e.clientY-stroke.y;stroke.x=e.clientX;stroke.y=e.clientY;invalidate();}
  else apply(e);
};
canvas.onpointerup=canvas.onpointercancel=()=>{stroke=null;describe();};
canvas.oncontextmenu=e=>e.preventDefault();
function zoom(factor){const center=[canvas.clientWidth/2,canvas.clientHeight/2],next=clamp(scene.scale*factor,.75,160), k=next/scene.scale;
  scene.x=center[0]+(scene.x-center[0])*k;scene.y=center[1]+(scene.y-center[1])*k;scene.scale=next;invalidate();
}
canvas.onwheel=e=>{e.preventDefault();zoom(e.deltaY>0?.88:1.13);};
$('plus').onclick=()=>zoom(1.25);$('minus').onclick=()=>zoom(.8);$('rotate').onclick=()=>{turn=(turn+1)%4;fit();};$('fit').onclick=fit;
for(const id of ['plan','iso'])$(id).onclick=()=>{view=id;for(const n of ['plan','iso'])$(n).setAttribute('aria-pressed',String(n===view));fit();};
$('undo').onclick=()=>between(undo,redo);$('redo').onclick=()=>between(redo,undo);
$('name').onchange=()=>{record();world.name=$('name').value.trim()||'Região sem nome';describe();};
$('asset').onchange=()=>{$('pathrow').hidden=$('asset').value!=='glb';};
$('generate').onclick=()=>{try{change(generate($('region').value,Number($('seed').value),Number($('size').value),Number($('height').value)));}catch(e){problem(e);}};
$('open').onclick=()=>$('file').click();
$('file').onchange=async()=>{try{const file=$('file').files[0];if(file)change(parseWorld(JSON.parse(await file.text())));}catch(e){problem(e);}finally{$('file').value='';}};
function filename(){return world.name.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/[^a-z0-9]+/g,'-').replace(/^-|-$/g,'')||'regiao';}
function download(value,suffix,type){
  const blob=new Blob([value],{type}),url=URL.createObjectURL(blob);
  const a=document.createElement('a');
  a.href=url;a.download=filename()+suffix;
  a.click();setTimeout(()=>URL.revokeObjectURL(url),3000);
}
$('save').onclick=()=>download(JSON.stringify(world,null,2),'.world.json','application/json');
$('godot').onclick=()=>download(godotScene(world,filename()+'.glb'),'.tscn','text/plain');
$('placements').onclick=()=>download(JSON.stringify(placements(world),null,2),'.objetos.json','application/json');
$('mesh').onclick=()=>{try{download(glb(world),'.glb','model/gltf-binary');}catch(e){problem(e);}};
const mapSelect=document.createElement('select'), mapLabel=document.createElement('label');
mapLabel.textContent='Mapa do jogo';mapLabel.append(mapSelect);$('generate').before(mapLabel);
mapSelect.append(new Option('Abrir cópia de um mapa…',''));
fetch('/maps').then(r=>r.json()).then(data=>{
  for(const key of data)mapSelect.append(new Option(key,key));
}).catch(problem);
mapSelect.onchange=async()=>{
  try{if(mapSelect.value){const res=await fetch('/maps/'+encodeURIComponent(mapSelect.value));if(!res.ok)throw new Error('Mapa indisponível.');change(parseWorld(await res.json()));}}catch(e){problem(e);}finally{mapSelect.value='';}
};
const observer=new ResizeObserver(fit);observer.observe(canvas);
selectTool('superficie');setMap(world);

