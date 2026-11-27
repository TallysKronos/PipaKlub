import fs from 'node:fs';import path from 'node:path';import {fileURLToPath} from 'node:url';
import {pixelateImage,PixelationMode,CellColorPicker} from '../../tmp/xprite-azulfazo/node_modules/@xprite/pixelate/dist/index.js';
const root=fileURLToPath(new URL('../../',import.meta.url)),out=path.join(root,'art/creatures/overworld-video-v2');
const key=process.argv[2];if(!key)throw Error('Pass creature/action/view');
const folder=path.join(out,'review',key.replaceAll('/','-')),spec=JSON.parse(fs.readFileSync(path.join(folder,'extraction.json')));
for(let i=0;i<spec.poses.length;i++){
 const p=spec.poses[i],input={width:p.width,height:p.height,data:new Uint8ClampedArray(fs.readFileSync(path.join(out,p.file)))};
 const result=pixelateImage(input,{mode:PixelationMode.Convert,blockPicker:true,colorPicker:CellColorPicker.TwoStage,targetSize:{width:112,height:112}});
 fs.writeFileSync(path.join(folder,`pose-${i}-native.rgba`),result.data);
}
console.log(key+':8 xprite poses restored on fixed112px grid');
