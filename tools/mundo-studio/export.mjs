import { faces, validate, heights, cellAt } from './world.mjs';

export function glb(world) {
  const groups = new Map();
  for(const face of faces(validate(world))){
    const vertices=groups.get(face.color)??[];
    for(let i=1;i<face.points.length-1;i++)vertices.push(...face.points[0],...face.points[i],...face.points[i+1]);
    groups.set(face.color,vertices);
  }
  if (!groups.size) throw new Error('Pinte algum terreno antes de exportar.');
  const doc={asset:{version:'2.0',generator:'Kronasta · Mundo Studio'},scene:0,scenes:[{nodes:[0]}],
    nodes:[{mesh:0,name:world.name}],meshes:[{primitives:[]}],materials:[],buffers:[],bufferViews:[],accessors:[]};
  const binary=new Uint8Array([...groups.values()].reduce((sum,v)=>sum+v.length*4,0));
  const data=new DataView(binary.buffer);
  let offset=0;
  for(const [color,vertices] of groups){
    const id=doc.materials.length, min=[Infinity,Infinity,Infinity], max=[-Infinity,-Infinity,-Infinity];
    const rgb=color.slice(1).match(/../g).map(s=>{
      const c=parseInt(s,16)/255;
      return c<=.04045?c/12.92:((c+.055)/1.055)**2.4;
    });
    doc.materials.push({name:color,pbrMetallicRoughness:{baseColorFactor:[...rgb,1],metallicFactor:0,roughnessFactor:.95}});
    vertices.forEach((v,i)=>{
      const component=i%3;
      min[component]=Math.min(min[component],v);max[component]=Math.max(max[component],v);
      data.setFloat32(offset+i*4,v,true);
    });
    doc.bufferViews.push({buffer:0,byteOffset:offset,byteLength:vertices.length*4,target:34962});
    doc.accessors.push({bufferView:id,componentType:5126,count:vertices.length/3,type:'VEC3',min,max});
    doc.meshes[0].primitives.push({attributes:{POSITION:id},material:id});
    offset+=vertices.length*4;
  }
  doc.buffers.push({byteLength:binary.length});
  const json=new TextEncoder().encode(JSON.stringify(doc)), size=Math.ceil(json.length/4)*4;
  const result=new Uint8Array(28+size+binary.length), header=new DataView(result.buffer);
  [0x46546c67,2,result.length,size,0x4e4f534a].forEach((v,i)=>header.setUint32(i*4,v,true));
  result.fill(32,20,20+size);result.set(json,20);
  header.setUint32(20+size,binary.length,true);header.setUint32(24+size,0x004e4942,true);
  result.set(binary,28+size);
  return result;
}

export function placements(world){
  return world.props.flatMap(p=>{
    const c=cellAt(world,p.u,p.v);
    if(!c)return [];
    const y=heights(c).reduce((a,b)=>a+b,0)/4;
    return [{...p,position:[p.u+.5,y,p.v+.5]}];
  });
}

