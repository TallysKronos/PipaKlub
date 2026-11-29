import fs from 'node:fs/promises';
import {randomUUID} from 'node:crypto';
import {concept,stages} from './creature-direction.mjs';
import {convert,pixels} from '../pixelgen/core.mjs';
import {decodePNG,encodePNG} from '../pixelgen/png.mjs';

const base = new URL('../../art/creatures/laboratorio-1000/', import.meta.url);
const samples = {
  Estrondorso:'redesign/SM-0001.png', Jubanévoa:'redesign/SM-0002.png', Tapifluxo:'redesign/SM-0003.png',
  Baby:'redesign/jubanevoa/Baby.png', Child:'redesign/jubanevoa/Child.png', Jovem:'redesign/jubanevoa/Jovem.png'
};
const comfy = 'http://127.0.0.1:8188';
let legacyIndex;
const legacyDirectedPrefix='Original creature-collection manga key art. Use any supplied picture';
async function migrateCatalogRequest(spec){
  const directed=spec.prompt.startsWith(legacyDirectedPrefix);
  if(!directed&&!spec.prompt.startsWith('Ilustração oficial de '))return false;
  if(!legacyIndex){
    const presets=JSON.parse(await fs.readFile(new URL('presets.json',base)));
    legacyIndex=new Map();
    for(const preset of presets){
      legacyIndex.set(preset.nome,preset);
      const basePrompt=preset.prompt.replace(/Soulmonster original adulto/i,'Soulmonster original');
      for(const [stage,description] of Object.entries(stages)){
        legacyIndex.set(basePrompt+' '+description,{preset,stage});
      }
    }
  }
  if(directed){
    const name=/ Family: ([^(]+) \(/.exec(spec.prompt)?.[1];
    const preset=legacyIndex.get(name);
    const stage=Object.keys(stages).find(key=>spec.prompt.includes(stages[key]));
    if(preset&&stage)spec.prompt=concept(preset,stage);
    return true;
  }
  const match=legacyIndex.get(spec.prompt.trim());
  if(!match)return false;
  spec.prompt=concept(match.preset,match.stage);
  return true;
}
const uuid = /^[a-f0-9-]{36}$/;
function fail(message,status=400){throw Object.assign(new Error(message),{status});}
async function upstream(route,options){
  let response;
  try {response=await fetch(comfy+route,{...options,signal:AbortSignal.timeout(30000)});}
  catch {fail('ComfyUI indisponível em 127.0.0.1:8188.',503);}
  if(!response.ok) fail('ComfyUI recusou a operação ('+response.status+'). Confira o modelo e os nós instalados.',502);
  return response;
}
async function body(req,max){
  const chunks=[];let size=0;
  for await(const chunk of req){size+=chunk.length;if(size>max)fail('Arquivo ou pedido muito grande.',413);chunks.push(chunk);}
  return Buffer.concat(chunks);
}
async function upload(bytes){
  const name='soulgen-'+randomUUID()+'.png';
  const form=new FormData();
  form.append('image',new Blob([bytes],{type:'image/png'}),name);
  return (await (await upstream('/upload/image',{method:'POST',body:form})).json()).name;
}
function integer(n,min,max){return Number.isSafeInteger(n)&&n>=min&&n<=max;}
export async function imageLab(req,res,route,headers){
  function reply(data,type='application/json',status=200){
    res.writeHead(status,{...headers,'Content-Type':type});
    res.end(type==='application/json'?JSON.stringify(data):data);
  }
  try{
    const url=new URL(req.url,'http://localhost');
    const ref=url.searchParams.get('name');
    if(req.method==='GET'){
      if(route==='catalog')return reply(await fs.readFile(new URL('presets.json',base)),'application/json; charset=utf-8');
      if(route==='directions'){
        const directions={};
        for(const [name,file] of Object.entries(samples)){
          const graph=JSON.parse(await fs.readFile(new URL(file.replace('.png','.api.json'),base)));
          directions[name]=graph['4'].inputs.prompt;
        }
        return reply(directions);
      }
      if(route==='status'){await upstream('/system_stats');return reply({online:true});}
      if(route==='sample'&&Object.hasOwn(samples,ref))return reply(await fs.readFile(new URL(samples[ref],base)),'image/png');
      const id=url.searchParams.get('id');
      if((route==='job'||route==='result')&&uuid.test(id)){
        const history=await (await upstream('/history/'+id)).json();
        const entry=history[id];
        if(!entry){
          const queue=await (await upstream('/queue')).json();
          const active=queue.queue_running.some(row=>row[1]===id);
          const waiting=queue.queue_pending.some(row=>row[1]===id);
          return reply({state:active?'Gerando':waiting?'Na fila':'Aguardando histórico'});
        }
        const img=entry.outputs?.['7']?.images?.[0];
        if(!img||img.subfolder!=='soulgen-lab'||img.type!=='output')return reply({state:'Falhou',error:'Sem imagem de saída. Consulte o log do ComfyUI.'});
        if(route==='job')return reply({state:'Concluído'});
        return reply(Buffer.from(await (await upstream('/view?'+new URLSearchParams(img))).arrayBuffer()),'image/png');
      }
    }
    if(req.method==='POST'&&route==='upload'){
      const bytes=await body(req,12*1024*1024);
      if(!bytes.subarray(0,8).equals(Buffer.from('89504e470d0a1a0a','hex')))fail('Escolha uma imagem PNG.');
      return reply({ref:await upload(bytes)});
    }
    if(req.method==='POST'&&route==='sprite'){
      const size=Number(url.searchParams.get('size')),colors=Number(url.searchParams.get('colors'));
      const cols=Number(url.searchParams.get('cols')??1);
      if(![1,3].includes(cols))fail('A folha deve ter uma ou três vistas.');
      if(![48,64,96,128,192].includes(size)||![16,32,64].includes(colors))fail('Tamanho ou paleta inválidos.');
      const bytes=await body(req,12*1024*1024);
      let project;
      try{
        project=convert(decodePNG(bytes),{width:size,height:size,cols,colors,margin:2,background:'auto',specks:1});
      }catch{fail('Envie um PNG válido de até 16 megapixels.');}
      if(project.frames.some(frame=>!frame.indices.some(Boolean)))fail('Uma vista ficou vazia após o recorte do fundo.');
      const stride=size*4;
      const atlas=new Uint8Array(stride*cols*size);
      for(const frame of project.frames){
        const data=pixels(project,frame);
        for(let y=0;y<size;y++)atlas.set(data.subarray(y*stride,(y+1)*stride),(y*cols+frame.col)*stride);
      }
      return reply(encodePNG(atlas,size*cols,size),'image/png');
    }
    if(req.method==='POST'&&route==='generate'){
      let spec;try{spec=JSON.parse(await body(req,64000));}catch{fail('Pedido inválido.');}
      if(!spec||typeof spec.prompt!=='string'||!spec.prompt.trim()||spec.prompt.length>10000||
        !integer(spec.seed,0,4294967295)||!integer(spec.steps,4,40)||![512,768,1024].includes(spec.size))fail('Confira a direção, a seed, os passos e a resolução.');
      const graph=JSON.parse(await fs.readFile(new URL('SM-0001.api.json',base),'utf8'));
      const legacy=spec.intent!=='identity'&&await migrateCatalogRequest(spec);
      if(legacy||spec.intent==='original'){
        spec.ref='';spec.study='';
      }
      graph['4'].inputs.prompt=spec.prompt;
      graph['4'].inputs.resolution=spec.size;
      graph['5'].inputs.seed=spec.seed;graph['5'].inputs.steps=spec.steps;
      if(spec.ref){
        let name;
        if(spec.ref==='Hiponilo')name=await upload(await fs.readFile(new URL('redesign/hiponilo-estilo.png',base)));
        else if(Object.hasOwn(samples,spec.ref))name=await upload(await fs.readFile(new URL(samples[spec.ref],base)));
        else if(/^soulgen-[a-f0-9-]{36}\.png$/.test(spec.ref))name=spec.ref;
        else fail('Referência inválida.');
        graph['9']={class_type:'LoadImage',inputs:{image:name}};
        graph['4'].inputs['images.image_1']=['9',0];graph['4'].inputs.vae=['3',0];
      }
      if(spec.study){
        if(!/^soulgen-[a-f0-9-]{36}\.png$/.test(spec.study))fail('Referência complementar inválida.');
        graph['10']={class_type:'LoadImage',inputs:{image:spec.study}};
        graph['4'].inputs[spec.ref?'images.image_2':'images.image_1']=['10',0];
        graph['4'].inputs.vae=['3',0];
        graph['4'].inputs.prompt+=spec.ref?' Image one governs the family rendering. Study image two for shape rhythm and proportions only.':' Study the supplied image for shape rhythm and proportions.';
      }
      const influences={
        digimon:'Digimon as a structural study: exaggerate the relationship between the signature organ, face and limbs. Match complexity to the selected evolutionary stage. Give the pose a distinctive center of gravity.',
        pokemon:'Pokémon as a silhouette study: build the anatomy from two or three bold masses. Exaggerate one species-defining proportion; use economical markings and one clearly readable gesture.',
        fakemon:'Fakemon as a concept-design study: fuse the animal and its theme into one unexpected living organ. Make the behavior and the family resemblance legible in silhouette.'
      };
      if(spec.inspiration){
        if(!Object.hasOwn(influences,spec.inspiration))fail('Inspiração desconhecida.');
        graph['4'].inputs.prompt+=' '+influences[spec.inspiration]+' Invent an original Soulmonster with living kite anatomy, clean manga inks and flat shadows. Avoid recognizable franchise characters or emblems.';
      }
      graph['7'].inputs.filename_prefix='soulgen-lab/'+randomUUID();
      const result=await (await upstream('/prompt',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({prompt:graph})})).json();
      return reply({id:result.prompt_id,graph});
    }
    fail('Recurso não encontrado.',404);
  }catch(error){reply({error:error.status?error.message:'Falha ao acessar o laboratório.'},'application/json',error.status||500);}
}
