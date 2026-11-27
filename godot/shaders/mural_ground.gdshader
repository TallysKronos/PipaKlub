shader_type canvas_item;
#include "res://shaders/kronasta_paint.gdshaderinc"
uniform bool regional_finish = false;
uniform sampler2D masks : filter_linear;
uniform sampler2D rock_mask : filter_nearest;
uniform sampler2D stone : repeat_enable, filter_linear;
uniform sampler2D earth : repeat_enable, filter_linear;
uniform vec2 map_size=vec2(40.);
varying vec2 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy;}
void fragment(){
 vec4 m=texture(masks,UV/map_size);
 float rock=texture(rock_mask,UV/map_size).r;
 float grain=dot(texture(stone,world*.002).rgb,vec3(.3,.5,.2));
 vec3 floor_tone=mix(vec3(.40,.34,.25),vec3(.56,.46,.32),smoothstep(.1,.85,m.r));
 floor_tone*=mix(.8,1.16,texture(earth,world*.0025).g);
 floor_tone=mix(floor_tone,vec3(.25,.21,.18),smoothstep(.2,.8,m.a)*.5);
 vec3 ceiling=texture(stone,world*.0018).rgb*vec3(.47,.40,.32);
 ceiling=mix(ceiling,vec3(.12,.10,.09),.45);
 if(regional_finish){
  float seams=sin(UV.y*2.2+sin(UV.x*.81)*1.6+grain*3.5);
  floor_tone*=.88+.18*grain+.08*smoothstep(.32,.95,seams);
  floor_tone+=vec3(.015,.03,.047)*smoothstep(.3,.72,grain);
  ceiling=mix(ceiling,vec3(.20,.22,.25),.22);
 }
 if(painted){
  vec3 slate=brush(UV,vec2(0.,1.),5.2);
  floor_tone=mix(floor_tone,slate*vec3(.96,.98,1.06),.72);
  ceiling=mix(ceiling,slate*.51,.66);
 }
 COLOR=vec4(mix(floor_tone,ceiling,rock)*COLOR.rgb,1.);
}
