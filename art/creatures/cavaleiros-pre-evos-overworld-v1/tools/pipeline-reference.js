// Registro do fluxo MCP Aseprite. call() adapta as ferramentas e load() os parâmetros da sessão.
// Não é um CLI autônomo. Os pixels são escritos/exportados somente pelo Aseprite.
async function process(m) {
const id=m.id,dir=load("preRoot")+"/"+id,ps=m.image.panels,maxw=Math.max(...ps.map(x=>x.width)),maxh=Math.max(...ps.map(x=>x.height)),target=m.targetHeight||54,factor=Math.min(target/maxh,(m.targetWidth||70)/maxw);
const n=await call("sprite_manage",{op:"new",width:Math.round(maxw*factor),height:Math.round(maxh*factor),colorMode:"rgb"}),s="#"+n.id;
await call("sprite_info",{sprite:s,includePalette:false});
await call("frame",{sprite:s,op:"add",count:1});
for(let f=1;f<=2;f++) {const p=ps[f-1];await call("reference",{op:"import",sprite:s,path:m.paths?load("w")+"/"+m.paths[f-1]:dir+"/geracao.png",region:{x:Math.round(p.x+(p.width-maxw)/2),y:p.y+p.height-maxh,width:maxw,height:maxh},fit:"stretch",frame:f,opacity:255,name:f===1?"frente":"costas"});}
await call("sprite_manage",{op:"resize_canvas",sprite:s,width:80,height:80,anchor:"bottom"});
await call("layer",{sprite:s,batch:[{op:"delete",name:"Layer 1"},{op:"set",name:"frente",editable:true},{op:"set",name:"costas",editable:true}]});
const reads=[];
for(let f=1;f<=2;f++){const layer=f===1?"frente":"costas";await call("transform",{op:"translate",sprite:s,layer,frame:f,dx:0,dy:-13});reads.push(await call("read_pixels",{sprite:s,layer,frame:f}));}
const pal=makePalette(reads);await call("palette",{op:"set",sprite:s,colors:["#00000000",...pal],replace:true});
for(let f=1;f<=2;f++){const p=reads[f-1],layer=f===1?"frente":"costas",rgb=c=>[parseInt(c.slice(1,3),16),parseInt(c.slice(3,5),16),parseInt(c.slice(5,7),16)],targets=pal.map(rgb);
const map=p.colors.map(c=>{if(c.length===9&&parseInt(c.slice(7),16)<128)return ".";const v=rgb(c);let best=0,d=Infinity;targets.forEach((t,i)=>{const e=(v[0]-t[0])**2*.3+(v[1]-t[1])**2*.59+(v[2]-t[2])**2*.11;if(e<d){d=e;best=i}});return chars[best]});
const rows=Array.from({length:80},(_,y)=>p.grid.slice(y*80,y*80+80).map(v=>map[v]).join(""));
await call("draw",{sprite:s,layer,frame:f,label:"Grade nativa, alpha binário e paleta comum",ops:[{kind:"grid",x:0,y:0,legend:Object.fromEntries(pal.map((c,i)=>[chars[i],c])),rows}]});
if(!m.paths)await call("transform",{sprite:s,layer,frame:f,op:"outline",side:"inside",color:"#090b13",thickness:1,diagonals:false});
}
await call("sprite_manage",{op:"slice_create",sprite:s,name:"chao",bounds:{x:0,y:0,width:80,height:80},pivot:{x:40,y:66}});
await call("sprite_manage",{op:"save_as",sprite:s,path:dir+"/"+id+"-overworld.aseprite"});
await call("export",{op:"png",sprite:s,frame:1,path:dir+"/frente-sw.png"});
await call("export",{op:"png",sprite:s,frame:2,path:dir+"/costas-nw.png"});
await call("export",{op:"spritesheet",sprite:s,sheetType:"horizontal",includeJson:true,path:dir+"/duas-vistas.png",padding:0,trim:false});
const view=await tools.mcp__aseprite_ai_artist__look({op:"filmstrip",sprite:s,scale:3});for(const b of view.content||[])if(b.type==="image")image(b);
return {id,sprite:s,palette:pal};
}

function makePalette(reads){
const histogram=new Map();
for(const p of reads)for(const i of p.grid){const c=p.colors[i];if(c==="#00000000"||(c.length===9&&parseInt(c.slice(7),16)<128))continue;const hex=c.slice(0,7);histogram.set(hex,(histogram.get(hex)||0)+1);}
const points=[...histogram].map(([c,n])=>({v:[parseInt(c.slice(1,3),16),parseInt(c.slice(3,5),16),parseInt(c.slice(5,7),16)],n}));
const boxes=[points];function variance(b){const n=b.reduce((a,p)=>a+p.n,0),mean=[0,1,2].map(i=>b.reduce((a,p)=>a+p.v[i]*p.n,0)/n);return [0,1,2].map(i=>b.reduce((a,p)=>a+(p.v[i]-mean[i])**2*p.n,0)*[.3,.59,.11][i]);}
while(boxes.length<23){let bi=-1,bv=-1,axis=0;boxes.forEach((b,i)=>{if(b.length<2)return;const v=variance(b),j=v.indexOf(Math.max(...v));if(v[j]>bv){bv=v[j];bi=i;axis=j}});if(bi<0)break;const b=boxes.splice(bi,1)[0].sort((a,z)=>a.v[axis]-z.v[axis]),half=b.reduce((a,p)=>a+p.n,0)/2;let sum=0,cut=1;for(let j=0;j<b.length-1;j++){sum+=b[j].n;if(sum>=half){cut=j+1;break;}}boxes.push(b.slice(0,cut),b.slice(cut));}
return ["#090b13",...boxes.map(b=>{const n=b.reduce((a,p)=>a+p.n,0);return "#"+[0,1,2].map(i=>Math.round(b.reduce((a,p)=>a+p.v[i]*p.n,0)/n).toString(16).padStart(2,"0")).join("")})];}
