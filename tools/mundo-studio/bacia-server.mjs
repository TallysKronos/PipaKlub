import {execFile} from 'node:child_process';
import {promisify} from 'node:util';
import {createHash} from 'node:crypto';
import {mkdtemp, readdir, readFile, writeFile, rename, rm, access, mkdir} from 'node:fs/promises';
import {tmpdir, homedir} from 'node:os';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';

const run = promisify(execFile);
const baseAssets = fileURLToPath(new URL('../../godot/assets/overworld/bacia-2d/',import.meta.url));
const baseSource = fileURLToPath(new URL('../../art/overworld/bacia-2d/',import.meta.url));
const countryRoot = join(baseAssets,'../kronasta-pais');
const countrySource = join(baseSource,'../kronasta-pais');
const sprites = ['ipe','gameleira','angico','florida','rochedo','junco','moita','flores','posto','horizonte','atlas','volumes','parede-gelo','arco','pinheiro','neve','frente-gelo','cristal-gelo','crista','espigao','basalto','cinza','quartzo','mormaco','capiboia-condutor','braseco','alvaneve','caravento','dirum','folhante','brotim'];
const revision = data => createHash('sha256').update(data).digest('hex');
let busy=false;
async function readEdits(editsFile){
  try{return await readFile(editsFile,'utf8');}
  catch(error){if(error.code==='ENOENT')return '[]';throw error;}
}
function validate(edits,w,h,pieces){
  if(!Array.isArray(edits)||edits.length>w*h)return false;
  const used=new Set();
  for(const e of edits){
    if(!e||!Number.isInteger(e.x)||!Number.isInteger(e.y)||e.x<0||e.x>=w||e.y<0||e.y>=h)return false;
    if(Object.keys(e).some(k=>!['x','y','left','right','material','objeto'].includes(k)))return false;
    if(e.material!==undefined&&!['agua','grama','terra','natural'].includes(e.material))return false;
    if(e.objeto!==undefined&&![...sprites.slice(0,8),'pinheiro','neve','basalto','quartzo','crista','vazio',...pieces].includes(e.objeto))return false;
    if(e.left!==undefined||e.right!==undefined){
      if(![e.left,e.right].every(z=>Number.isInteger(z)&&z>=-16&&z<=24)||Math.abs(e.left-e.right)>8)return false;
    }
    const key=e.y*w+e.x;if(used.has(key))return false;used.add(key);
  }
  return true;
}
async function python(){
  if(process.env.MUNDO_STUDIO_PYTHON)return process.env.MUNDO_STUDIO_PYTHON;
  const bundled=join(homedir(),'.cache','codex-runtimes','codex-primary-runtime','dependencies','python','python.exe');
  try{await access(bundled);return bundled;}catch{return process.platform==='win32'?'python':'python3';}
}
function json(res,status,body){
  res.writeHead(status,{'Content-Type':'application/json; charset=utf-8','Cache-Control':'no-store'}).end(JSON.stringify(body));
}
export async function bacia(req,res,path){
  const country=JSON.parse(await readFile(join(countryRoot,'pais.json'),'utf8'));
  const key=new URL(req.url,'http://localhost').searchParams.get('setor')??'bacia';
  if(!Object.hasOwn(country.sectors,key))return json(res,404,{error:'Setor desconhecido.'});
  const baseArea=key==='bacia', spec=country.sectors[key];
  const assets=baseArea?baseAssets:join(countryRoot,key);
  const editsDir=baseArea?baseSource:join(countrySource,'edicoes');
  const editsFile=join(editsDir,baseArea?'edicoes.json':key+'.json');
  const pieces=baseArea?[]:country.pieces;
  if(req.method==='GET'){
    if(path==='/bacia/pais')return json(res,200,country);
    if(path==='/bacia/estado'){
      const raw=await readEdits(editsFile);return json(res,200,{edits:JSON.parse(raw),revision:revision(raw),plan:JSON.parse(await readFile(join(assets,'planta.json'),'utf8'))});
    }
    const id=path.slice(7,-4);
    if((sprites.includes(id)||pieces.includes(id))&&path==='/bacia/'+id+'.png'){
      res.writeHead(200,{'Content-Type':'image/png','Cache-Control':'no-store'}).end(await readFile(join(['atlas','volumes'].includes(id)?assets:pieces.includes(id)?countryRoot:baseAssets,id+'.png')));return;
    }
  }
  if(req.method!=='POST'||!['/bacia/prever','/bacia/salvar'].includes(path))return json(res,404,{error:'Rota desconhecida.'});
  if(req.headers.origin!=='http://127.0.0.1:'+req.socket.localPort || !req.headers['content-type']?.startsWith('application/json'))return json(res,403,{error:'Abra o Mundo Studio pelo endereço local do lançador.'});
  if(busy)return json(res,409,{error:'Uma compilação está em andamento.'});
  busy=true;
  let temp;
  try{
    let raw='';for await(const chunk of req){raw+=chunk;if(raw.length>262144)return json(res,413,{error:'Planta muito grande.'});}
    const {edits,base}=JSON.parse(raw);
    if(!validate(edits,spec.w,spec.h,pieces))return json(res,400,{error:'Célula, material ou cota inválida.'});
    const old=await readEdits(editsFile);
    if(base!==revision(old))return json(res,409,{error:'A planta mudou em outra sessão. Reabra a Bacia.'});
    temp=await mkdtemp(join(tmpdir(),'soulmon-bacia-'));
    const serial=JSON.stringify(edits,null,2)+'\n';
    await writeFile(join(temp,'edicoes.json'),serial);
    await run(await python(),[...(baseArea?[join(baseSource,'construir.py')]:[join(countrySource,'construir_pais.py'),'--setor',key]),'--destino',temp,'--planta',join(temp,'edicoes.json')],{windowsHide:true,timeout:90000});
    const atlas=await readFile(join(temp,'atlas.png'));
    const plan=JSON.parse(await readFile(join(temp,'planta.json'),'utf8'));
    if(path.endsWith('/salvar')){
      await mkdir(editsDir,{recursive:true});
      const files=[['atlas.png',assets],['volumes.png',assets],['planta.json',assets],
        ...(baseArea?[['planta.png',baseSource]]:[]),['edicoes.json',editsDir,baseArea?'edicoes.json':key+'.json']];
      const edges=join(temp,'bordas');
      await run(await python(),[join(countrySource,'fronteiras.py'),key,edges],{windowsHide:true,timeout:90000});
      for(const neighbor of await readdir(edges)){
        if(!Object.hasOwn(country.sectors,neighbor))throw Error('Destino de fronteira inválido.');
        const dir=join(countryRoot,neighbor);
        await mkdir(dir,{recursive:true});
        for(const file of await readdir(join(edges,neighbor)))files.push([join('bordas',neighbor,file),dir,file]);
      }
      const backups=[];
      try{
        for(const [name,dir,out=name] of files){
          const dest=join(dir,out);
          const prev=await readFile(dest).catch(e=>{if(e.code==='ENOENT')return null;throw e;});
          await writeFile(dest+'.novo',await readFile(join(temp,name)));
          await rename(dest+'.novo',dest);backups.push([dest,prev]);
        }
      }catch(error){
        for(const [dest,prev] of backups.reverse()){if(prev)await writeFile(dest,prev);else await rm(dest,{force:true});}
        throw error;
      }finally{for(const [name,dir,out=name] of files)await rm(join(dir,out)+'.novo',{force:true});}
    }
    json(res,200,{revision:revision(path.endsWith('/salvar')?serial:old),plan,atlas:atlas.toString('base64')});
  }catch(e){json(res,400,{error:'Falha ao compilar a Bacia. '+e.message});}
  finally{busy=false;if(temp)await rm(temp,{recursive:true,force:true});}
}

