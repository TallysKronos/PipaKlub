import { bacia } from './bacia-server.mjs';
import { createServer } from 'node:http';
import { readFile, readdir } from 'node:fs/promises';

const maps=new URL('../../godot/assets/overworld/maps/',import.meta.url);
const files={
  '/bacia':['bacia.html','text/html'], '/bacia.mjs':['bacia.mjs','text/javascript'],
  '/':['index.html','text/html'], '/studio.css':['studio.css','text/css'],
  '/studio.mjs':['studio.mjs','text/javascript'], '/world.mjs':['world.mjs','text/javascript'],
  '/export.mjs':['export.mjs','text/javascript'], '/scene.mjs':['scene.mjs','text/javascript'],
};
export const server=createServer(async (req,res)=>{
  try{
    const path=new URL(req.url,'http://localhost').pathname;
    if(path.startsWith('/bacia/')){await bacia(req,res,path);return;}
    if(req.method!=='GET'){res.writeHead(405,{Allow:'GET'}).end();return;}
    if(path==='/maps'){
      const ids=(await readdir(maps)).filter(n=>/^[\w-]+\.json$/.test(n)&&n!=='index.json').map(n=>n.slice(0,-5));
      res.writeHead(200,{'Content-Type':'application/json'}).end(JSON.stringify(ids));return;
    }
    const id=/^\/maps\/([\w-]+)$/.exec(path)?.[1];
    const entry=Object.hasOwn(files,path)?files[path]:null;
    if(!id&&!entry){res.writeHead(404).end();return;}
    const data=await readFile(id?new URL(id+'.json',maps):new URL(entry[0],import.meta.url));
    res.writeHead(200,{'Content-Type':(id?'application/json':entry[1])+'; charset=utf-8'}).end(data);
  }catch{res.writeHead(404).end();}
});
const port=Number(process.env.MUNDO_STUDIO_PORT??5258);
server.listen(port,'127.0.0.1',()=>console.log('Mundo Studio em http://127.0.0.1:'+server.address().port+'/'));


