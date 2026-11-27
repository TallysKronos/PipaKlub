shader_type canvas_item;
render_mode unshaded;
uniform sampler2D atlas : filter_nearest, repeat_disable;
uniform sampler2D ground_mask : filter_linear, repeat_disable;
uniform vec2 map_size = vec2(48.0,40.0);
uniform float kind = 0.0;
uniform float slot = 0.0;
uniform float fixed_time = -1.0;
uniform bool has_bridge = false;
uniform bool lake = false;
uniform bool scenic_vegetation = false;
varying vec4 vertex_tint;
void vertex(){vertex_tint=COLOR;}
vec4 tile(float id, vec2 pixel){
 return texture(atlas,(vec2(mod(id,8.0)*64.0,floor(id/8.0)*64.0)+mod(floor(pixel),64.0)+vec2(0.5))/vec2(512.0,384.0));
}
float region_seed(vec2 block){
 return fract(sin(dot(block,vec2(71.13,193.37)))*5951.43);
}
void fragment(){
 vec2 coord=UV*vec2(512.0,384.0);
 vec4 tint=vertex_tint;
 vec4 ink;
 if(kind<0.5){
  vec2 ground=coord/64.0;
  vec2 masks=texture(ground_mask,ground/map_size).rg;
  vec2 detail=floor(ground*36.0);
  float grain=region_seed(floor(detail/3.0));
  float edge_variation=(grain-.5)*.14 + sin(detail.x*.22+detail.y*.17)*.035;
  float blend=scenic_vegetation?0.0:floor(smoothstep(.38,.60,masks.r+edge_variation)*3.0)/3.0;
  vec4 vegetation=mix(tile(1.0,ground*32.0),vec4(.322,.490,.337,1.0),step(.48,masks.g));
  // Sparse muted clumps, staggered across the world. Walkable sand stays quiet.
  vec2 pixel=floor(ground*32.0);
  vec2 block=floor(pixel/118.0);
  float seed=region_seed(block);
  vec2 center=vec2(24.0+seed*59.0,20.0+region_seed(block+vec2(3.0,7.0))*65.0);
  vec2 offset=(mod(pixel,118.0)-center)/vec2(31.0,13.0);
  float patch=step(length(offset)+sin(offset.x*7.0+seed*12.0)*.12,.79);
  vegetation.rgb*=1.0-.075*patch*step(.34,seed);
  float tuft=step(.80,region_seed(floor(detail/8.0)))*step(.66,grain);
  vegetation.rgb=mix(vegetation.rgb,vegetation.rgb*.78,tuft*.30);
  vec4 sand=tile(0.0,ground*32.0);
  sand.rgb*=1.0-.055*step(.77,region_seed(floor(detail/18.0)))*step(.60,grain);
  ink=mix(vegetation,sand,blend);
  if(lake){
   vec2 cell=floor(ground*8.0);
   float canopy_wave=sin(cell.x*.093+sin(cell.y*.063)*1.9)+sin(cell.y*.089+sin(cell.x*.044)*1.36);
   float fleck=region_seed(floor(cell/2.0));
   float bands=floor(smoothstep(-.8,1.0,canopy_wave+(fleck-.5)*.48)*3.0)/3.0;
   float focus=1.0-clamp(distance(ground,vec2(24.0,23.5))/23.0,0.0,1.0);
   ink.rgb*=mix(vec3(.80,.86,.86),vec3(1.09,1.04,.93),bands*.74+focus*.19);
  }
 }else if(kind>1.5&&kind<2.5){
  float t=fixed_time>=0.0?fixed_time:TIME;
  vec2 ground=coord/64.0;
  vec2 screen_pixel=floor(vec2((ground.x-ground.y)*32.0,(ground.x+ground.y)*16.0));
  vec2 ripple_cell=floor(screen_pixel/vec2(87.0,36.0));
  float phase=region_seed(ripple_cell);
  vec2 local=mod(screen_pixel,vec2(87.0,36.0));
  float ripple=step(abs(local.y-(9.0+phase*17.0)),.7)*step(abs(local.x-(29.0+phase*29.0+sin(t*.9+phase*6.28)*2.0)),5.0+phase*14.0);
  float depth=texture(ground_mask,(coord/64.0)/map_size).b;
  if(lake){
   vec2 wave=floor(screen_pixel/vec2(7.0,4.0));
   depth+=sin(screen_pixel.x*.063+screen_pixel.y*.041)*.023+(region_seed(wave)-.5)*.033;
  }
  float shallows=floor(clamp(depth*2.25,0.0,1.0)*4.0)/4.0;
  vec4 base=mix(vec4(.095,.358,.303,1.0),vec4(.043,.235,.231,1.0),shallows);
  ink=mix(base,vec4(.21,.46,.40,1.0),ripple*.35);
  if(lake){
   float bank_shadow=1.0-smoothstep(.03,.37,depth);
   bank_shadow*=1.0-smoothstep(33.0,42.0,ground.x+ground.y);
   ink.rgb*=1.0-bank_shadow*.40;
   float mottling=region_seed(floor(screen_pixel/vec2(10.0,5.0)));
   vec2 shelf=(ground-vec2(24.3,17.7))/vec2(3.55,2.65);
   float uneven=sin(ground.x*3.0+ground.y)*.11+sin(ground.y*2.6)*.12;
   float ridge=1.0-smoothstep(.53,1.13,length(shelf)+uneven);
   vec2 neck=(ground-vec2(24.7,13.52))/vec2(1.67,4.03);
   ridge=max(ridge,(1.0-smoothstep(.48,1.18,length(neck)+uneven))*.59);
   float bed=max(clamp((.52-depth)*1.56,0.0,.60),ridge*.57);
   vec3 pebbles=mix(vec3(.19,.33,.24),vec3(.29,.40,.27),step(.62,mottling));
   ink.rgb=mix(ink.rgb,pebbles,bed*step(.36,mottling)*.52);
   float gleam=step(.85,region_seed(floor(screen_pixel/vec2(21.0,3.0))));
   ink.rgb=mix(ink.rgb,vec3(.25,.45,.38),gleam*bed*.68);
  }
  if(has_bridge){
   float shadow=step(33.45,ground.x)*step(ground.x,37.1)*step(19.0,ground.y)*step(ground.y,26.0);
   ink.rgb*=1.0-.30*shadow;
  }
 }else if(kind>2.5){
  float value=dot(tile(slot,coord).rgb,vec3(.299,.587,.114));
  float strata=sin(coord.y*.086+sin(coord.x*.048)*.66);
  float facets=region_seed(vec2(floor((coord.x+coord.y*.20)/21.0),floor((coord.y+sin(coord.x*.09)*6.0)/16.0)));
  float shade=floor(clamp(value+strata*.065+facets*.15,0.0,1.0)*7.0)/7.0;
  ink=vec4(mix(vec3(.277,.295,.296),vec3(.704,.645,.552),shade),1.0);
 }else{ink=tile(slot,coord);}
 COLOR=ink*tint;
}
