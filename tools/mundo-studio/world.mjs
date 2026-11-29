export const palettes = {
  planicie: ['#92b968','#779b59','#546647'], bosque: ['#528a67','#427555','#344d42'],
  montanha: ['#93a185','#738681','#4b5963'], caverna: ['#647291','#4e5c77','#39435c'],
  vulcao: ['#716273','#544657','#362f46'], geleira: ['#bbd9e2','#94bdcf','#567995'],
  abismo: ['#668da0','#4a718b','#314e70'], cidade: ['#b3a99e','#908e93','#5a6270'],
  terra: ['#dabc87','#af936b','#77634c'], rocha: ['#8d95a2','#6c778a','#4d5666'],
  agua: ['#479cb3','#316d8d','#294e6b'], lava: ['#ff934f','#b75248','#653a4b'],
};
export const regions = {
  planicie:'Planícies de Kronasta', bosque:'Bosque dos Ventos', montanha:'Serra do Minuano',
  caverna:'Gruta do Moinho', vulcao:'Vulcão', geleira:'Serra Gelada',
  abismo:'Abismo de Kronasta', cidade:'Vila Campina',
};
export const assets = { arvore:'Árvore', rocha:'Rocha', pinheiro:'Pinheiro', cristal:'Cristal', marco:'Marco', glb:'Modelo GLB' };
const index = (m,u,v) => v*m.w+u;
export const cellAt = (m,u,v) => u<0 || v<0 || u>=m.w || v>=m.h ? null : m.cells[index(m,u,v)];
export const ground = c => c.level;
export const material = c => palettes[c.material] ?? palettes.planicie;
const bound = (v,lo,hi) => Math.max(lo,Math.min(hi,v));
const neighbors = [[0,-1],[1,0],[0,1],[-1,0]];
export function generate(biome='planicie', seed=123, w=44, h=38) {
  if (!Object.hasOwn(regions,biome) || !Number.isSafeInteger(seed) || ![w,h].every(n=>Number.isInteger(n)&&n>=8&&n<=128)) throw new Error('Use um bioma válido, semente inteira e dimensões de 8 a 128.');
  const m={schema:'kronasta-world-1', name:regions[biome], biome, seed, w, h, cells:[], props:[], spawn:{u:Math.floor(w*.26),v:h-4}};
  let state=seed>>>0;
  const rng=()=>{state=(Math.imul(1664525,state)+1013904223)>>>0;return state/4294967296;};
  for(let v=0;v<h;v++) for(let u=0;u<w;u++){
    const x=u/(w-1),z=v/(h-1), radial=Math.hypot((x-.55)*1.2,(z-.34)*1.1);
    const slope=(1-z)*3+Math.sin(x*7+seed%19)*.8+Math.cos((x+z)*9)*.45;
    let level=Math.max(0,Math.floor(slope * ({montanha:2.3,geleira:1.9,caverna:1.15,bosque:1.05,planicie:.7,cidade:.38,abismo:.8,vulcao:1}[biome])));
    if (biome==='vulcao') level=Math.max(0,Math.floor(7-radial*14));
    const channel=Math.abs(x-(.49+Math.sin(z*6.6+seed%5)*.13));
    let tile=biome, fluid=null;
    if(['planicie','bosque','montanha','geleira'].includes(biome) && channel < .05) {
      level=Math.max(-2,level-2);
      fluid={material:'agua', level:level+.66};
    }
    if(biome==='vulcao' && radial<.18){level=2;fluid={material:'lava',level:3.1};}
    if(biome==='abismo' && radial<.22){level=-3;fluid={material:'agua',level:-.5};}
    if(biome==='caverna' && radial<.15){level=-2;fluid={material:'agua',level:-.7};}
    const path=Math.abs(x-(.27+Math.sin(z*4)*.07))<.047;
    if(path&&!fluid) tile='terra';
    if(biome==='cidade' && (Math.abs(x-.5)<.10 || Math.abs(z-.58)<.10))tile='terra';
    if(u===m.spawn.u&&v===m.spawn.v){fluid=null;tile='terra';}
    m.cells.push({material:tile,level,fluid,ramp:null});
    if(!path&&!fluid && rng()<.037 && u>1&&v>1&&u<w-2&&v<h-2 && (u!==m.spawn.u||v!==m.spawn.v)) {
      const type={planicie:'arvore',bosque:'arvore',montanha:'rocha',caverna:'cristal',vulcao:'rocha',geleira:'pinheiro',abismo:'cristal',cidade:'marco'}[biome];
      m.props.push({u,v,type,scale:.75+rng()*.55});
    }
  }
  return m;
}

const aliases={grama:'planicie',piso:'cidade',ponte:'terra',canteiro:'bosque',gelo:'geleira',neve:'geleira',asfalto:'cidade'};
export function parseWorld(raw) {
  if(raw?.schema==='overworld-godot-1') {
    const props=Array.isArray(raw.pieces)?raw.pieces.filter(p => p&&raw.cells?.[p.v*raw.w+p.u]&&Number.isInteger(p.u)&&Number.isInteger(p.v)&&p.u>=0&&p.v>=0&&p.u<raw.w&&p.v<raw.h):[];
    return validate({...raw,schema:'kronasta-world-1',source:raw.id,props:props.map(p=>({u:p.u,v:p.v,type:/arvore|pinheiro/i.test(p.asset)?'arvore':'marco',scale:1,asset:p.asset})),cells:raw.cells.map(c=>c?.material==='agua'? {...c, level:c.level-1, fluid:{material:'agua',level:c.level}}:c)});
  }
  return validate(raw);
}
export function validate(m){
  if(m?.schema!=='kronasta-world-1'||typeof m.name!=='string'||![m.w,m.h].every(n=>Number.isInteger(n)&&n>=1&&n<=256)||!Array.isArray(m.cells)||m.cells.length!==m.w*m.h||!Array.isArray(m.props))throw new Error('Arquivo de mundo inválido.');
  const height=n=>Number.isFinite(n)&&Math.abs(n)<=100;
  if(m.cells.some(c=>c!==null&&(!c||typeof c.material!=='string'||!height(c.level)||(c.fluid&&(!['agua','lava'].includes(c.fluid.material)||!height(c.fluid.level)||c.fluid.level<=c.level)) || (c.ramp&&(!['u+','u-','v+','v-'].includes(c.ramp)|| ![c.rampFrom??0,c.rampTo??1].every(height))))))throw new Error('O mapa contém uma célula inválida.');
  if(m.props.some(p=>!p||!Number.isInteger(p.u)||!Number.isInteger(p.v)||!cellAt(m,p.u,p.v)||!Object.hasOwn(assets,p.type)||!Number.isFinite(p.scale)||p.scale<=0||p.scale>10||(p.type==='glb'&&!validAsset(p.asset))))throw new Error('O mapa contém um objeto inválido.');
  return m;
}
export const validAsset = name => typeof name==='string'&&/^[a-zA-Z0-9_./-]+\.glb$/i.test(name)&&!name.startsWith('/')&&!name.split('/').includes('..');
export function paint(m,u,v,tool,{radius=1,level=0,biome='bosque',asset='arvore',path=''}={}) {
  if(![u,v].every(Number.isInteger)||u<0||v<0||u>=m.w||v>=m.h)return;
  radius=Number.isFinite(radius)?bound(Math.trunc(radius),1,9):1;
  if(!cellAt(m,u,v) && tool!=='superficie')return;
  if(tool==='entrada'){m.spawn={u,v};return;}
  if(tool==='objeto'||tool==='remover') {
    if(tool==='objeto' && asset==='glb'&&!validAsset(path))throw new Error('Use um caminho relativo para um arquivo .glb.');
    m.props=m.props.filter(p=>p.u!==u||p.v!==v);
    if(tool==='objeto') m.props.push({u,v,type:asset,scale:1,...(asset==='glb'?{asset:path}:{})});
    return;
  }
  for(let y=Math.max(0,v-radius+1);y<=Math.min(m.h-1,v+radius-1);y++)for(let x=Math.max(0,u-radius+1);x<=Math.min(m.w-1,u+radius-1);x++){
    if(Math.hypot(x-u,y-v)>radius-.45)continue;
    const i=index(m,x,y),c=m.cells[i]??{level:0,material:biome,fluid:null,ramp:null};
    if(tool==='vazio'){m.cells[i]=null;m.props=m.props.filter(p=>p.u!==x||p.v!==y);continue;}
    if(tool==='subir'||tool==='descer'||tool==='cota'){
      c.level=tool==='cota'?level:bound(c.level+(tool==='subir'?1:-1),-16,32);
      c.ramp=null;
      if(c.fluid&&c.level>=c.fluid.level)c.fluid=null;
    }
    if(tool==='superficie') {c.material=biome;c.fluid=null;}
    if(tool==='agua'||tool==='lava'){c.level=Math.min(c.level,level-1);c.ramp=null;c.fluid={material:tool,level};}
    if(tool.startsWith('rampa:')){c.ramp=tool.slice(6);c.rampFrom=0;c.rampTo=1;c.fluid=null;}
    m.cells[i]=c;
  }
}
export function heights(c) {
  if(!c?.ramp) return [c?.level,c?.level,c?.level,c?.level];
  const a=c.level+(c.rampFrom??0), b=c.level+(c.rampTo??1);
  return {'u+':[a,b,b,a],'u-':[b,a,a,b],'v+':[a,a,b,b],'v-':[b,b,a,a]}[c.ramp];
}
export function faces(m) {
  const all=[], base=m.cells.reduce((min,c)=>c?Math.min(min,...heights(c).map(y=>y-1)):min,-2);
  const push=(points,color,u,v,kind)=>all.push({points,color,u,v,kind});
  for(let v=0;v<m.h;v++)for(let u=0;u<m.w;u++){
    const c=cellAt(m,u,v);if(!c)continue;
    const y=heights(c), xz=[[u,v],[u+1,v],[u+1,v+1],[u,v+1]], p=xz.map(([x,z],i)=>[x,y[i],z]);
    const colors=palettes[aliases[c.material]??c.material]??palettes.planicie;
    push([...p].reverse(), colors[0],u,v,'top');
    for(let i=0;i<4;i++){
      const j=(i+1)%4,[dx,dz]=neighbors[i], n=cellAt(m,u+dx,v+dz), k=(i+2)%4,l=(k+1)%4;
      const h=n?heights(n):[base,base,base,base];
      const da=y[i]-h[l],db=y[j]-h[k];
      if(da<=0&&db<=0)continue;
      let a=p[i],b=p[j];
      let lowA=[a[0],h[l],a[2]], lowB=[b[0],h[k],b[2]];
      if(da<0||db<0){
        const f=da/(da-db), t=a.map((q,index)=>q+(b[index]-q)*f);
        if(da<0){a=t;lowA=t;}else{b=t;lowB=t;}
      }
      push([a,b,lowB,lowA], colors[(i%2)+1],u,v,'wall');
    }
    if(c.fluid)push([...xz].reverse().map(([x,z])=>[x,c.fluid.level,z]),palettes[c.fluid.material][0],u,v,c.fluid.material);
  }
  return all;
}
export function audit(m){
  const messages=[];
  if(!m.spawn||!Number.isInteger(m.spawn.u)||!Number.isInteger(m.spawn.v)||!cellAt(m,m.spawn.u,m.spawn.v)||cellAt(m,m.spawn.u,m.spawn.v)?.fluid)messages.push('Defina a entrada sobre chão seco.');
  const levelMismatch=m.cells.filter(c=>c?.fluid&&c.fluid.level<=c.level).length;
  if(levelMismatch)messages.push('Há superfícies líquidas abaixo do solo.');
  if(m.props.some(p=>!cellAt(m,p.u,p.v)||cellAt(m,p.u,p.v)?.fluid))messages.push('Existe um objeto em área inundada ou sem apoio.');
  return messages;
}
