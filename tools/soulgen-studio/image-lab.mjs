const $ = id => document.getElementById(id);
const endpoint = '/api/image-lab/';
async function api(route,options){
  const response=await fetch(endpoint+route,options);
  const value=await response.json();
  if(!response.ok)throw Error(value.error||'Falha de comunicação.');
  return value;
}
function saved(key,fallback){
  try{return JSON.parse(localStorage.getItem('image-lab:'+key))??fallback;}catch{return fallback;}
}
function save(key,value){try{localStorage.setItem('image-lab:'+key,JSON.stringify(value));}catch{$('message').textContent='Armazenamento do navegador cheio. Baixe o workflow para guardar a geração.';}}
const samples=['Estrondorso','Jubanévoa','Tapifluxo','Baby','Child','Jovem'].map(name=>({name,url:endpoint+'sample?name='+encodeURIComponent(name)}));
import {concept,stages} from './creature-direction.mjs';
const styleRef=new Option('Hiponilo · referência de traço','Hiponilo');
$('reference').add(styleRef,1);
let catalog=[],directions={},filtered=[],jobs=saved('jobs',[]),active=samples[1],pinned=samples[1],previewUrl='';
function normalize(value){return value.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();}
function filter(){
  const query=normalize($('search').value);
  filtered=catalog.filter(p=>normalize([p.nome,p.animal,p.tema,p.id].join(' ')).includes(query));
  $('preset').replaceChildren(...filtered.map(p=>new Option(p.nome+' · '+p.tema,p.id)));
  $('random').disabled=!filtered.length;
  if(!filtered.length)$('preset').add(new Option('Nenhum conceito encontrado',''));
}
function preset(){return catalog.find(p=>p.id===$('preset').value);}
function fill(){
  const p=preset();
  if(!p)return;
  const stage=$('stage').value;
  const approved=stage==='Adulto'?directions[p.nome]:p.nome==='Jubanévoa'?directions[stage]:null;
  $('createMode').value=p.nome==='Jubanévoa'&&stage!=='Adulto'?'identity':'original';
  updateMode();
  $('prompt').value=approved||concept(p,stage);
  $('reference').value=stage!=='Adulto'&&samples.slice(0,3).some(sample=>sample.name===p.nome)?p.nome:'Hiponilo';
  draft();
}
let study=null;
function showStudy(){ $('studyName').textContent=study?.name||'';$('clearStudy').hidden=!study; }
function updateMode(){$('referenceFields').hidden=$('createMode').value!=='identity';}
function draft(){save('draft',{version:3,mode:$('createMode').value,id:$('preset').value,prompt:$('prompt').value,stage:$('stage').value,steps:$('steps').value,size:$('size').value,seed:$('seed').value,ref:$('reference').value,inspiration:$('inspiration').value,study});}
function show(item){
  if(item.url!==active.url){$('pixelPreview').hidden=true;$('productionStatus').textContent='';}
  active=item;$('art').src=item.url;$('title').textContent=item.name;$('caption').textContent=item.name;
  $('download').href=item.url;$('download').download=item.name+'.png';
  gallery();mode();
}
function silhouette(){
  const image=$('art');if(!image.complete||!image.naturalWidth)return;
  const canvas=$('mask'),ctx=canvas.getContext('2d',{willReadFrequently:true});
  const scale=Math.min(96/image.naturalWidth,96/image.naturalHeight);
  const w=Math.round(image.naturalWidth*scale),h=Math.round(image.naturalHeight*scale);
  ctx.fillStyle='white';ctx.fillRect(0,0,96,96);ctx.drawImage(image,(96-w)/2,(96-h)/2,w,h);
  const pixels=ctx.getImageData(0,0,96,96);
  const background=new Uint8Array(96*96);
  const boundary=[];
  function visit(x,y){
    if(x<0||x>=96||y<0||y>=96)return;
    const p=y*96+x,i=p*4;
    if(background[p]||pixels.data[i]*.299+pixels.data[i+1]*.587+pixels.data[i+2]*.114<195)return;
    background[p]=1;boundary.push(p);
  }
  for(let edge=0;edge<96;edge++){visit(edge,0);visit(edge,95);visit(0,edge);visit(95,edge);}
  for(let cursor=0;cursor<boundary.length;cursor++){
    const x=boundary[cursor]%96,y=Math.floor(boundary[cursor]/96);
    visit(x-1,y);visit(x+1,y);visit(x,y-1);visit(x,y+1);
  }
  for(let i=0;i<pixels.data.length;i+=4){
    pixels.data[i]=pixels.data[i+1]=pixels.data[i+2]=background[i/4]?250:23;
  }
  ctx.putImageData(pixels,0,0);
}
function mode(){
  const mask=$('view').value==='Silhueta 96 px',compare=$('view').value==='Comparar';
  $('left').hidden=!compare;$('mask').hidden=!mask;$('art').hidden=mask;
  if(mask)silhouette();
  if(compare){$('left').querySelector('img').src=pinned.url;$('left').querySelector('figcaption').textContent=pinned.name+' · fixada';}
}
function btn(label,handler){
  const b=document.createElement('button');b.type='button';b.textContent=label;b.onclick=handler;return b;
}
function gallery(){
  const list=[...jobs.filter(j=>j.state==='Concluído').map(j=>({name:j.name,url:endpoint+'result?id='+j.id})),...samples];
  $('count').textContent=list.length+' artes';
  $('gallery').replaceChildren(...list.map(item=>{
    const button=btn(item.name,()=>show(item));button.setAttribute('aria-pressed',String(item.url===active.url));
    const img=document.createElement('img');img.src=item.url;img.alt='';img.loading='lazy';button.prepend(img);return button;
  }));
}
function workflow(job){
  const u=URL.createObjectURL(new Blob([JSON.stringify(job.graph,null,2)],{type:'application/json'}));
  const a=document.createElement('a');a.href=u;a.download=job.id+'.api.json';a.click();setTimeout(()=>URL.revokeObjectURL(u),1000);
}
function jobList(){
  drawSheet();
  $('jobs').replaceChildren();
  if(!jobs.length){$('jobs').textContent='Nenhuma geração enviada por este navegador.';return;}
  for(const job of jobs){
    const p=document.createElement('p');p.textContent=job.name+' · '+job.state+' · seed '+job.seed;
    p.append(btn('Workflow',()=>workflow(job)));
    if(job.state==='Concluído')p.append(btn('Ver arte',()=>show({name:job.name,url:endpoint+'result?id='+job.id})));
    $('jobs').append(p);
  }
}
async function poll(){
  try{
    await api('status');$('connection').textContent='● ComfyUI conectado';
    for(const job of jobs.filter(j=>!['Concluído','Falhou'].includes(j.state))){
      const update=await api('job?id='+job.id);
      if(update.state!==job.state){job.state=update.state;save('jobs',jobs);jobList();gallery();
        if(job.state==='Concluído')show({name:job.name,url:endpoint+'result?id='+job.id});
      }
    }
  }catch(e){$('connection').textContent=e.message;}
  setTimeout(poll,3500);
}
$('art').onload=mode;
const briefs={
  face:'A tight enlarged FACE study, crop to just the head and jaw, both eyes and signature facial markings readable. Face fills the canvas, no full body or diagrams.',
  organ:'Extreme macro close-up. Zoom inside the signature organ until its anchoring joint touches the frame edges. The rest of the body and entire face are outside the canvas. Show the tension line, anchoring structure and fold. One cropped component. No diagram, annotations, arrows or writing.',
  sheet:'Create a clean landscape studio model sheet for the EXACT individual in the input. Upper row: three separate complete views of equal scale on one baseline, strict front, left profile and straight rear. The rear must show the back structure and no eyes. Lower row: three-quarter black ink contour drawing, enlarged face and enlarged functional kite joint. Modest space between panels, white ground. No labels. Preserve all appendages, palette, expression, proportions and kite anatomy consistently across views.',
  front:'One full body orthographic front view looking straight at camera. Preserve exactly the support or floating posture of the source. Reveal only the appendages actually present; keep suspended bodies suspended.',
  side:'One full body exact left profile. Only the near eye is visible if appropriate. Show depth of the head and silhouette of the signature organ.',
  rear:'One full body orthographic REAR VIEW. Camera directly behind the creature. Show back of head and dorsal attachments. Hide facial features naturally occluded by the skull.',
  three:'One full body front three-quarter view, balanced neutral stance, joints clearly readable.',
  ink:'One full body clean black manga line drawing for a model sheet. White interior, no shading, no color, economical structural lines.',
  battle:'Redraw the EXACT reference as a single production-ready 2D battle sprite, three-quarter facing left. Strong stepped dark outer contour, tightly clustered flat colors, no anti-aliasing or gradients. Entire body centered, distinct limbs and face. Pure white background, no ground shadow or effects. Clear at 96 pixels.'
};
const panels={front:'Frente',side:'Perfil',rear:'Costas',ink:'Lineart',face:'Rosto',organ:'Órgão de pipa'};
const sheets=saved('sheets',[]);
let currentSheet=sheets[0],submitting=false;
const angles=['front','side','rear'];
let atlasKey='',atlasBusy=false;
const editCanvas=$('atlasEditor'), editCtx=editCanvas.getContext('2d');
let edit=null, stroke=null;
function renderEditedAtlas(){
  const {atlas,size,original,removed}=edit;
  const ctx=atlas.getContext('2d');
  ctx.putImageData(original,0,0);
  for(const i of removed)ctx.clearRect(i%atlas.width,Math.floor(i/atlas.width),1,1);
  editCtx.clearRect(0,0,size,size);
  editCtx.drawImage(atlas,$('editAngle').selectedIndex*size,0,size,size,0,0,size,size);
  $('undoPixels').disabled=!edit.history.length;
}
function commitPixels(){
  const href=edit.atlas.toDataURL('image/png');
  $('atlasPNG').href=href;
  $('atlasPreview').querySelector('img').src=href;
  save('pixel-mask:'+edit.key,Array.from(edit.removed));
}
function paintAt(event){
  if(!stroke||event.pointerId!==stroke.pointer)return;
  const rect=editCanvas.getBoundingClientRect(),size=edit.size;
  const x=Math.floor((event.clientX-rect.left)*size/rect.width),y=Math.floor((event.clientY-rect.top)*size/rect.height);
  if(x<0||y<0||x>=size||y>=size){stroke.last=null;return;}
  const [sx,sy]=stroke.last||[x,y],steps=Math.max(1,Math.abs(x-sx),Math.abs(y-sy));
  for(let t=1;t<=steps;t++){
    const cx=Math.round(sx+(x-sx)*t/steps),cy=Math.round(sy+(y-sy)*t/steps);
    for(let py=Math.max(0,cy-stroke.radius);py<=Math.min(size-1,cy+stroke.radius);py++){
      for(let px=Math.max(0,cx-stroke.radius);px<=Math.min(size-1,cx+stroke.radius);px++){
        const i=py*edit.atlas.width+stroke.offset+px;
        if(!edit.original.data[i*4+3]||edit.removed.has(i)===stroke.erase)continue;
        stroke.changed.add(i);
        if(stroke.erase)edit.removed.add(i);else edit.removed.delete(i);
      }
    }
  }
  stroke.last=[x,y];renderEditedAtlas();
}
function finishStroke(event){
  if(!stroke||event.pointerId!==stroke.pointer)return;
  const {changed,erase}=stroke;stroke=null;
  if(!changed.size)return;
  edit.history.push({changed,erase});
  if(edit.history.length>50)edit.history.shift();
  renderEditedAtlas();commitPixels();
}
editCanvas.onpointerdown=event=>{
  if(!edit||stroke||event.button!==0)return;
  editCanvas.setPointerCapture(event.pointerId);
  stroke={pointer:event.pointerId,offset:$('editAngle').selectedIndex*edit.size,radius:(Number($('brushSize').value)-1)/2,erase:$('editMode').value==='erase',changed:new Set()};
  paintAt(event);
};
editCanvas.onpointermove=paintAt;
editCanvas.onpointerup=editCanvas.onpointercancel=editCanvas.onlostpointercapture=finishStroke;
$('editAngle').onchange=()=>{if(edit)renderEditedAtlas();};
$('undoPixels').onclick=()=>{
  const previous=edit?.history.pop();
  if(!previous)return;
  for(const i of previous.changed){if(previous.erase)edit.removed.delete(i);else edit.removed.add(i);}
  renderEditedAtlas();commitPixels();
};
function atlasSelection(){
  return JSON.stringify([currentSheet?.id,...angles.map(k=>currentSheet&&tileJob(currentSheet,k)?.id),$('atlasSize').value,$('atlasColors').value]);
}
function refreshAtlas(){
  $('makeAtlas').disabled=atlasBusy||!currentSheet||!angles.every(k=>tileJob(currentSheet,k)?.state==='Concluído');
  $('atlasPreview').hidden=!atlasKey||atlasSelection()!==atlasKey;
}
function sheetMenu(){
  $('sheetList').replaceChildren(...sheets.map((s,i)=>new Option(s.name+' · '+new Date(s.created).toLocaleString('pt-BR'),s.id)));
  if(currentSheet)$('sheetList').value=currentSheet.id;
  drawSheet();
}
function tileJob(sheet,key){return jobs.find(j=>j.sheet===sheet.id&&j.panel===key);}
function drawSheet(){
  refreshAtlas();
  const container=$('sheetTiles');container.replaceChildren();
  $('exportSheet').disabled=true;
  if(!currentSheet)return;
  const sheet=currentSheet;
  let complete=true;
  for(const [key,label] of Object.entries(panels)){
    const job=tileJob(sheet,key),p=document.createElement('p');
    p.textContent=label+' · '+(job?.state||'Por enviar')+' ';
    const finished=job?.state==='Concluído';
    if(finished)p.append(btn('Ver',()=>show({name:job.name,url:endpoint+'result?id='+job.id})));
    else complete=false;
    const action=btn(job?'Refazer':'Enviar',()=>sendPanels(sheet,[key],$('tileCorrection').value.trim()));
    action.disabled=submitting||!!job&&!['Falhou','Concluído'].includes(job.state);
    p.append(action);container.append(p);
  }
  $('exportSheet').disabled=!complete||submitting;
}
async function sendPanels(sheet,keys,correction=''){
  submitting=true;$('startSheet').disabled=true;drawSheet();
  try{
    for(const key of keys){
      const old=tileJob(sheet,key);
      const seed=old?(old.seed+1)>>>0:sheet.seed;
      const prompt=briefs[key]+' Use this image as a strict character model. Preserve species, palette, proportions, number of limbs and placement of all markings. One individual study only. Plain white background. No typography.'+(sheet.marks?' Identity details: '+sheet.marks:'')+(correction?' Priority correction for this view: '+correction:'');
      const {id,graph}=await api('generate',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({seed,prompt,ref:sheet.ref,size:sheet.size,steps:sheet.steps})});
      jobs.unshift({id,graph,seed,sheet:sheet.id,panel:key,name:sheet.name+' · '+panels[key],state:'Na fila'});
      save('jobs',jobs);jobList();
    }
    $('productionStatus').textContent='Estudos enviados para '+sheet.name+'.';
  }catch(e){$('productionStatus').textContent=e.message+' Use Enviar para as vistas pendentes.';}
  finally{submitting=false;$('startSheet').disabled=false;drawSheet();}
}
$('startSheet').onclick=async()=>{
  const item=active;
  const sheet={id:crypto.randomUUID(),name:item.name,created:Date.now(),marks:$('identity').value.trim(),size:Number($('size').value),steps:Number($('steps').value),seed:$('seed').value===''?crypto.getRandomValues(new Uint32Array(1))[0]:Number($('seed').value)};
  if(!$('steps').reportValidity()||!$('seed').reportValidity())return;
  $('startSheet').disabled=true;
  try{
    sheet.ref=(await api('upload',{method:'POST',body:await selectedPng(item)})).ref;
    currentSheet=sheet;sheets.unshift(sheet);save('sheets',sheets);sheetMenu();
    await sendPanels(sheet,Object.keys(panels));
  }catch(e){$('productionStatus').textContent=e.message;}
  finally{$('startSheet').disabled=false;}
};
$('sheetList').onchange=()=>{currentSheet=sheets.find(s=>s.id===$('sheetList').value);drawSheet();};
$('exportSheet').onclick=async()=>{
  const sheet=currentSheet;
  try{
    const canvas=document.createElement('canvas');canvas.width=1800;canvas.height=1330;
    const ctx=canvas.getContext('2d');ctx.fillStyle='white';ctx.fillRect(0,0,canvas.width,canvas.height);
    ctx.fillStyle='#242332';ctx.font='bold 32px sans-serif';ctx.fillText(sheet.name,24,45,1750);
    let index=0;
    for(const [key,label] of Object.entries(panels)){
      const job=tileJob(sheet,key),image=new Image();image.src=endpoint+'result?id='+job.id;await image.decode();
      const scale=Math.min(566/image.width,558/image.height),w=image.width*scale,h=image.height*scale;
      const x=index%3*600,y=Math.floor(index/3)*625+65;
      ctx.drawImage(image,x+(600-w)/2,y+(558-h)/2,w,h);
      ctx.font='24px sans-serif';ctx.fillText(label,x+18,y+590);index++;
    }
    const blob=await new Promise(resolve=>canvas.toBlob(resolve,'image/png'));
    const a=document.createElement('a'),url=URL.createObjectURL(blob);a.href=url;a.download=sheet.name+'-prancha.png';a.click();
    setTimeout(()=>URL.revokeObjectURL(url),2000);
  }catch(e){$('productionStatus').textContent='Falha ao montar a prancha: '+e.message;}
};
$('atlasSize').onchange=refreshAtlas;
$('atlasColors').onchange=refreshAtlas;
$('makeAtlas').onclick=async()=>{
  const key=atlasSelection(),sheet=currentSheet,size=Number($('atlasSize').value),colors=Number($('atlasColors').value);
  const ids=angles.map(k=>tileJob(sheet,k).id);
  atlasBusy=true;refreshAtlas();
  try{
    const cell=768,canvas=document.createElement('canvas');
    canvas.width=cell*angles.length;canvas.height=cell;
    const ctx=canvas.getContext('2d');ctx.fillStyle='white';ctx.fillRect(0,0,canvas.width,cell);
    await Promise.all(ids.map(async(id,i)=>{
      const img=new Image();img.src=endpoint+'result?id='+id;await img.decode();
      const scale=Math.min((cell-4)/img.width,(cell-4)/img.height);
      const w=img.width*scale,h=img.height*scale;
      ctx.drawImage(img,i*cell+(cell-w)/2,(cell-h)/2,w,h);
    }));
    const source=await new Promise(resolve=>canvas.toBlob(resolve,'image/png'));
    const response=await fetch(endpoint+'sprite?'+new URLSearchParams({cols:3,size,colors}),{method:'POST',body:source});
    if(!response.ok)throw Error((await response.json()).error);
    const png=await response.blob();
    if(atlasSelection()!==key)return;
    const filename=sheet.name+'-'+size+'px';
    const meta={image:filename+'.png',width:size*3,height:size,frames:angles.map((direction,i)=>({direction,x:i*size,y:0,width:size,height:size,anchor:{x:size/2,y:size-2},sourceJob:ids[i]}))};
    for(const [link,blob,extension] of [['atlasPNG',png,'png'],['atlasJSON',new Blob([JSON.stringify(meta,null,2)],{type:'application/json'}),'json']]){
      const a=$(link);if(a.href)URL.revokeObjectURL(a.href);a.href=URL.createObjectURL(blob);a.download=filename+'.'+extension;
    }
    const bitmap=await createImageBitmap(png);
    const atlas=document.createElement('canvas');atlas.width=bitmap.width;atlas.height=bitmap.height;
    const atlasCtx=atlas.getContext('2d');atlasCtx.drawImage(bitmap,0,0);bitmap.close();
    edit={atlas,key,size,original:atlasCtx.getImageData(0,0,atlas.width,atlas.height),removed:new Set(saved('pixel-mask:'+key,[])),history:[]};
    editCanvas.width=editCanvas.height=size;
    stroke=null;atlasKey=key;
    URL.revokeObjectURL($('atlasPNG').href);
    renderEditedAtlas();commitPixels();
  }catch(e){$('productionStatus').textContent='Falha ao preparar atlas: '+e.message;}
  finally{atlasBusy=false;refreshAtlas();}
};
sheetMenu();
async function selectedPng(item){
  if(item.file)return item.file;
  const response=await fetch(item.url);
  if(!response.ok)throw Error('A imagem de origem está indisponível.');
  const blob=await response.blob();
  if(blob.type!=='image/png')throw Error('Selecione uma arte PNG disponível no acervo.');
  return blob;
}
$('derive').onclick=async()=>{
  const item=active,kind=$('deliverable').value;
  const label=$('deliverable').selectedOptions[0].textContent;
  const marks=$('identity').value.trim();
  const spec={size:Number($('size').value),steps:Number($('steps').value),
    seed:$('seed').value===''?crypto.getRandomValues(new Uint32Array(1))[0]:Number($('seed').value)};
  $('derive').disabled=true;
  try{
    const {ref}=await api('upload',{method:'POST',body:await selectedPng(item)});
    const prompt=briefs[kind]+' Use the input as the canonical identity of this exact Soulmonster. Maintain the species, body construction, marking placement, number of limbs and silhouette. Do not evolve or redesign the species. Plain white ground, no writing.'+(marks?' Identity details: '+marks:'');
    const {id,graph}=await api('generate',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...spec,ref,prompt})});
    jobs.unshift({id,graph,seed:spec.seed,name:item.name+' · '+label,state:'Na fila'});
    save('jobs',jobs);jobList();$('productionStatus').textContent='Estudo enviado usando '+item.name+' como referência.';
  }catch(e){$('productionStatus').textContent=e.message;}finally{$('derive').disabled=false;}
};
let spriteUrl='';
$('pixelize').onclick=async()=>{
  const item=active,size=$('grid').value,colors=$('colors').value;
  $('pixelize').disabled=true;
  try{
    const response=await fetch(endpoint+'sprite?'+new URLSearchParams({size,colors}),{method:'POST',body:await selectedPng(item)});
    if(!response.ok)throw Error((await response.json()).error);
    if(active.url!==item.url)return;
    const blob=await response.blob();URL.revokeObjectURL(spriteUrl);spriteUrl=URL.createObjectURL(blob);
    $('pixelPreview').querySelector('img').src=spriteUrl;
    $('savePixel').href=spriteUrl;$('savePixel').download=item.name+'-'+size+'px.png';$('pixelPreview').hidden=false;
    $('productionStatus').textContent=item.name+' · '+size+' × '+size+' px · até '+colors+' cores.';
  }catch(e){$('productionStatus').textContent=e.message;}finally{$('pixelize').disabled=false;}
};
$('view').onchange=mode;
$('pin').onclick=()=>{pinned=active;$('view').value='Comparar';mode();$('message').textContent='Imagem fixada. Escolha outra arte no acervo.';};
$('search').oninput=()=>{filter();if(filtered.length)fill();};
$('preset').onchange=fill;$('stage').onchange=fill;
$('random').onclick=()=>{$('preset').value=filtered[Math.floor(Math.random()*filtered.length)].id;fill();};
$('form').oninput=draft;
$('createMode').onchange=updateMode;
$('clearStudy').onclick=()=>{study=null;$('studyFile').value='';showStudy();draft();};
$('studyFile').onchange=async()=>{
  const f=$('studyFile').files[0];if(!f)return;
  try{
    if(f.size>12*1024*1024)throw Error('O limite é 12 MB por PNG.');
    $('form').inert=true;
    const {ref}=await api('upload',{method:'POST',body:f});
    study={ref,name:f.name};showStudy();draft();
  }catch(err){$('message').textContent=err.message;}finally{$('form').inert=false;}
};
$('file').onchange=async()=>{
  const f=$('file').files[0];if(!f)return;
  try{
    if(f.size>12*1024*1024)throw Error('O limite é 12 MB por PNG.');
    $('generate').disabled=true;
    const {ref}=await api('upload',{method:'POST',body:f});
    $('reference').add(new Option(f.name,ref));$('reference').value=ref;
    URL.revokeObjectURL(previewUrl);previewUrl=URL.createObjectURL(f);show({name:f.name,url:previewUrl,file:f});draft();
  }catch(e){$('message').textContent=e.message;}finally{$('generate').disabled=false;}
};
$('form').onsubmit=async e=>{
  e.preventDefault();$('generate').disabled=true;
  const intent=$('createMode').value;
  const seed=$('seed').value===''?crypto.getRandomValues(new Uint32Array(1))[0]:Number($('seed').value);
  try{
    if(intent==='identity'&&!$('reference').value)throw Error('Escolha a criatura de referência.');
    const {id,graph}=await api('generate',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({
      prompt:$('prompt').value.trim(),seed,steps:Number($('steps').value),size:Number($('size').value),intent,ref:intent==='identity'?$('reference').value:'',study:intent==='identity'?study?.ref:undefined,inspiration:$('inspiration').value
    })});
    const job={id,graph,seed,name:(preset()?.nome||'Conceito')+' · '+$('stage').value,state:'Na fila'};
    jobs.unshift(job);save('jobs',jobs);jobList();$('message').textContent='Pedido enviado ao ComfyUI.';
  }catch(err){$('message').textContent=err.message;}finally{$('generate').disabled=false;}
};
try{
  [catalog,directions]=await Promise.all([api('catalog'),api('directions')]);filter();const d=saved('draft',{});
  $('preset').value=catalog.some(p=>p.id===d.id)?d.id:'SM-0002';$('stage').value=d.stage||'Adulto';fill();
  const oldDefault=preset().prompt.replace(/Soulmonster original adulto/i,'Soulmonster original')+' '+stages[$('stage').value];
  const migrate=d.prompt===oldDefault||d.prompt?.startsWith('Original creature-collection manga key art. Use any supplied picture');
  if(d.prompt&&!migrate)$('prompt').value=d.prompt;
  for(const key of ['steps','size','seed'])if(d[key])$(key).value=d[key];
  if(d.ref!==undefined&&!(migrate&&!d.ref)){if(d.ref.startsWith('soulgen-'))$('reference').add(new Option('PNG importado',d.ref));$('reference').value=d.ref;}
  if(d.mode==='identity'||d.mode==='original')$('createMode').value=d.mode;
  updateMode();study=d.study||null;showStudy();$('inspiration').value=d.inspiration||'';draft();
}catch(e){$('message').textContent=e.message;}
show(active);jobList();poll();
