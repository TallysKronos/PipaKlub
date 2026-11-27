shader_type canvas_item;
#include "res://shaders/kronasta_paint.gdshaderinc"
uniform bool regional_finish = false;
uniform sampler2D masks : filter_linear;
uniform sampler2D sand_mask : filter_linear;
uniform sampler2D noise_texture : repeat_enable, filter_linear;
uniform vec2 map_size=vec2(56.,48.);
uniform bool still=false;
uniform vec2 throne_center=vec2(-100.);
varying vec2 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy;}
void fragment(){
 float t=still?0.:TIME*.17;
 vec4 m=texture(masks,UV/map_size);
 float sand=texture(sand_mask,UV/map_size).r;
 float grain=texture(noise_texture,world*.0017).g;
 vec3 bed=mix(vec3(.15,.46,.48),vec3(.26,.60,.55),smoothstep(.2,.85,grain));
 bed=mix(bed,vec3(.32,.65,.59),smoothstep(.2,.8,m.r)*.75);
 bed=mix(bed,vec3(.46,.73,.65),smoothstep(.2,.8,sand)*.72);
 bed=mix(bed,vec3(.06,.24,.33),smoothstep(.15,.8,m.g)*.65);
 bed=mix(bed,vec3(.15,.36,.34),smoothstep(.2,.8,m.a)*.6);
 vec2 p=world*.008+vec2(sin(world.y*.005+t),cos(world.x*.006-t))*.65;
 float ripple=sin(p.x*1.31+p.y*.49+t)*sin(p.y*1.72-p.x*.32-t*.8);
 float caustic=pow(max(0.,1.-abs(ripple)*9.),3.);
 bed+=vec3(.10,.18,.16)*caustic*.23;
 if(regional_finish){
  vec2 sand_uv=UV*vec2(1.2,2.8);
  float dunes=sin(sand_uv.y*2.4+sin(sand_uv.x*.73)*1.8+grain*4.0);
  float ripples=smoothstep(.46,.91,dunes)-smoothstep(.92,1.,dunes)*.52;
  float bedrock=smoothstep(.42,.71,grain+sin(UV.x*.23+UV.y*.4)*.14);
  bed=mix(bed,bed*vec3(.78,.88,.92)+vec3(.055,.035,.002)*ripples,.68);
  bed+=vec3(.038,.047,.028)*ripples*(1.-bedrock);
  bed+=vec3(.035,.047,.051)*sin(UV.x*.39-UV.y*.22+grain*3.1);
 }
 if(painted){
  vec3 bank=brush(UV,vec2(1.,2.),6.8);
  vec3 reef=brush(UV,vec2(2.,2.),5.5);
  vec3 seabed=mix(bank,reef,smoothstep(.32,.72,sand));
  bed=mix(bed,seabed*vec3(.82,.91,.94),.68);
  bed+=vec3(.055,.09,.075)*caustic;
  float quiet=1.-smoothstep(2.8,6.5,distance(UV,throne_center));
  bed=mix(bed,vec3(.22,.46,.48),quiet*.65);
 }
 COLOR=vec4(bed*COLOR.rgb,1.);
}
