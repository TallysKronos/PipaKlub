const sector=new URLSearchParams(location.search).get('setor')??'bacia';
const api=path=>'/bacia/'+path+'?setor='+encodeURIComponent(sector);
const $ = id => document.getElementById(id);
const names = {ipe:'Ipê',gameleira:'Gameleira',angico:'Angico',florida:'Copa florida',rochedo:'Rochedo',junco:'Junco',moita:'Moita',flores:'Flores',pinheiro:'Pinheiro nevado',neve:'Rocha nevada',basalto:'Basalto',quartzo:'Quartzo',crista:'Crista',vazio:'Remover peça'};
for(const [value,text] of Object.entries(names))$('piece').add(new Option(text,value));
const trees=Object.keys(names).slice(0,4);
const canvas=$('map'),ctx=canvas.getContext('2d'),images={},history=[];
let plan,edits,revision,scale,ox,oy,active,locked=false;
function img(url){return new Promise((resolve,reject)=>{const i=new Image();i.onload=()=>resolve(i);i.onerror=reject;i.src=url;});}
const xy=(x,y,z)=>[(x-y)*24,(x+y)*12-z];
function diamond(c){
  return [[0,0],[1,0],[1,1],[0,1]].map(([u,v])=>xy(c.x+u,c.y+v,c.bridge?(c.deck??1):c.left+(c.right-c.left)*u));
}
function path(c){
  const pts=diamond(c);ctx.beginPath();ctx.moveTo(...pts[0]);pts.slice(1).forEach(p=>ctx.lineTo(...p));ctx.closePath();
}
function water(c,tick){
  const [sx,sy]=xy(c.x,c.y,c.left);
  for(let i=0;i<3;i++){
    const seed=c.x*31+c.y*17+i*13,t=(seed+tick)%21;
    if(t>11)continue;
    ctx.fillStyle='#8ad0c5';ctx.fillRect(sx+seed%15-7-Math.floor(t/4),sy+7+seed%8+Math.floor(t/5),1+Math.min(t,11-t),1);
  }
  const next=plan.cells[(c.y+1)*plan.w+c.x],prev=plan.cells[(c.y-1)*plan.w+c.x];
  for(let i=0;i<24;i++){
    const strand=c.x*24+i;
    if(next?.wet&&c.left-next.left>=6){
      const h=c.left-next.left,y=sy+Math.round(12+i*.5);
      const band=Math.sin(strand*.37)+.45*Math.sin(strand*1.07);
      ctx.fillStyle=band>.25?'#88d4d3':band>-.75?'#57b6c6':'#3c98b0';ctx.fillRect(sx+i-24,y,1,h);
      const t=(tick*3+Math.round(4*Math.sin(strand*.32))+Math.floor(strand/6)*7)%h;
      ctx.fillStyle='#b3e9df';ctx.fillRect(sx+i-24,y+t,1,Math.min(4,h-t));
    }
    if(prev?.wet&&prev.left-c.left>=6){
      const reach=3+Math.round(1.6*Math.sin(strand*.45+tick*.55));
      for(let j=0;j<reach;j++){ctx.fillStyle=j<2?'#d2f0dc':'#94d3ca';ctx.fillRect(sx+i-j,sy+Math.round((i+j)*.5),2,2);}
    }
  }
}
function bridgeRail(x,y,z,axis){
  const [a,b]=xy(x,y,z);
  ctx.lineWidth=3;ctx.strokeStyle='#795e47';ctx.beginPath();ctx.moveTo(a,b-8);ctx.lineTo(a+(axis==='v'?-24:24),b+4);ctx.stroke();
  ctx.fillStyle='#926e4b';ctx.fillRect(a-2,b-12,4,13);
  ctx.fillStyle='#e7c58a';ctx.fillRect(a-2,b-13,4,2);
}
function render(){
  if(!plan)return;
  const width=canvas.clientWidth,height=canvas.clientHeight;
  if(canvas.width!==width||canvas.height!==height){canvas.width=width;canvas.height=height;}
  ctx.setTransform(1,0,0,1,0,0);
  const tick=Math.floor(performance.now()*.007);
  ctx.imageSmoothingEnabled=false;
  ctx.drawImage(images.horizonte,0,0,width,height);
  scale=Math.min((width-28)/((plan.w+plan.h)*24+28),(height-72)/((plan.w+plan.h)*12+100));
  ox=width/2-(plan.w-plan.h)*12*scale;oy=(height-(plan.w+plan.h)*12*scale)/2+30*scale;
  ctx.setTransform(scale,0,0,scale,ox,oy);
  const sorted=[];
  for(const c of plan.cells){
    sorted.push({depth:c.x+c.y,paint(){
      const [x,y]=xy(c.x,c.y,0);ctx.drawImage(images.atlas,c.x*50,c.y*90,50,90,x-24,y-44,50,90);
      if(c.wet&&!c.bridge)water(c,tick);
      if(active?.x===c.x&&active?.y===c.y){path(c);ctx.fillStyle='#d5f9d169';ctx.fill();ctx.strokeStyle='#eff9b8';ctx.lineWidth=2;ctx.stroke();}
    }});
    if(c.bridge){
      for(const side of [0,1]){
        const vertical=c.axis==='v', dx=vertical?(side?1:-1):0, dy=vertical?0:(side?1:-1);
        const nx=c.x+dx,ny=c.y+dy;
        if(nx<0||nx>=plan.w||ny<0||ny>=plan.h||!plan.cells[ny*plan.w+nx].bridge)
          sorted.push({depth:c.x+c.y+side+.56,paint:()=>bridgeRail(c.x+(vertical?side:0),c.y+(vertical?0:side),c.deck??1,c.axis)});
      }
    }
  }
  for(const [u,v,name] of [...plan.trees.map(([x,y,i])=>[x,y,trees[i]]),...plan.props,...plan.fauna,...(sector==='bacia'?[[4.5,13.5,'posto']]:[])]){
    const c=plan.cells[Math.floor(v)*plan.w+Math.floor(u)];
    const [x,y]=xy(u,v,c.left+(c.right-c.left)*(u%1));
    const i=images[name],animal=plan.fauna.some(a=>a[2]===name),w=i.width/(trees.includes(name)?6:animal?8:1);
    sorted.push({depth:u+v,paint:()=>ctx.drawImage(i,trees.includes(name)?w*((Math.floor((tick+Math.round(x*.09+y*.025))/2)%6+6)%6):animal?w*(tick%8):0,0,w,i.height,Math.round(x-w/2+(name==="arco"?2:0)),Math.round(y-i.height+(name==="arco"?32:3)),w,i.height)});
  }
  sorted.sort((a,b)=>a.depth-b.depth).forEach(v=>v.paint());
}
function inspect(c){$('inspect').textContent='('+c.x+', '+c.y+') · '+(c.bridge?'Ponte':c.wet?'Água':'Solo')+' · cota '+c.left+' → '+c.right;}
canvas.onclick=e=>{
  if(!plan||locked)return;
  const px=(e.offsetX-ox)/scale,py=(e.offsetY-oy)/scale;
  const cells=[...plan.cells].sort((a,b)=>b.x+b.y-a.x-a.y);
  const hit=cells.find(c=>{
    const dx=px/24-(c.x-c.y),dy=py-12*(c.x+c.y);
    const left=c.bridge?(c.deck??1):c.left,right=c.bridge?(c.deck??1):c.right;
    const u=(dy+left+12*dx)/(24-right+left),v=u-dx;
    return u>=0&&u<=1&&v>=0&&v<=1;
  });
  if(!hit)return;
  active=hit;inspect(hit);
  const tool=$('tool').value;
  if(tool!=='select'){
    const list=structuredClone(edits);
    let row=list.find(o=>o.x===hit.x&&o.y===hit.y);
    if(!row){row={x:hit.x,y:hit.y};list.push(row);}
    if(tool==='material')row.material=$('material').value;
    if(tool==='objeto')row.objeto=$('piece').value;
    if(tool==='height'){row.left=Number($('left').value);row.right=Number($('right').value);}
    if(tool==='reset')list.splice(list.indexOf(row),1);
    history.push(edits);edits=list;$('status').textContent='Edição pendente. Confira a planta ou aplique ao Godot.';
  }
  render();
};
async function compile(save){
  if(locked)return;locked=true;
  ['save','preview','undo'].forEach(id=>$(id).disabled=true);$('status').textContent='Compilando as margens e as cotas…';
  try{
    const res=await fetch(api(save?'salvar':'prever'),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({edits,base:revision})});
    const data=await res.json();if(!res.ok)throw Error(data.error);
    images.atlas=await img('data:image/png;base64,'+data.atlas);
    revision=data.revision;plan=data.plan;render();if(active)inspect(plan.cells[active.y*plan.w+active.x]);
    $('status').textContent=save?'Planta e atlas salvos. Reabra a cena no Godot.':'Prévia compilada. Aplique para usar a planta no jogo.';
  }catch(err){$('status').textContent=err.message;}
  finally{locked=false;['save','preview','undo'].forEach(id=>$(id).disabled=false);}
}
$('save').onclick=()=>compile(true);$('preview').onclick=()=>compile(false);
$('undo').onclick=()=>{if(history.length){edits=history.pop();compile(false);}};
try{
  const country=await (await fetch('/bacia/pais')).json();
  for(const [code,spec] of Object.entries(country.sectors)){
    const option=new Option(spec.name,code);option.selected=sector===code;$('sectors').add(option);
  }
  $('sectors').onchange=()=>{location.href='/bacia?setor='+encodeURIComponent($('sectors').value);};
  if(sector!=='bacia')for(const piece of country.pieces){names[piece]??=piece;$('piece').add(new Option(piece,piece));}
  const data=await (await fetch(api('estado'))).json();
  await Promise.all([...new Set([...Object.keys(names).filter(id=>id!=='vazio'),...data.plan.props.map(p=>p[2]),...data.plan.fauna.map(p=>p[2]),...trees,'rochedo','junco','moita','flores','posto','horizonte','atlas'])].map(async id=>images[id]=await img(api(id+'.png'))));
  ({plan,edits,revision}=data);render();new ResizeObserver(render).observe(canvas);setInterval(()=>{if(!document.hidden)render();},145);
  $('status').textContent='Selecione uma célula para inspecionar a cota ou aplicar o pincel.';
}catch(error){$('status').textContent='Falha ao abrir o atlas. '+error.message;}

