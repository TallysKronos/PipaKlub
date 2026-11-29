shader_type spatial;
render_mode cull_disabled,unshaded;
varying vec2 world_xz;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void vertex(){world_xz=VERTEX.xz;}
void fragment(){
	vec2 q=floor(world_xz*22.)/22.;
	vec2 flow=q*.63+vec2(noise2(q*.4+TIME*.07),noise2(q*.38-TIME*.06));
	vec2 id=floor(flow), f=fract(flow);
	float first=5.,second=5.;
	for(int x=-1;x<=1;x++){for(int y=-1;y<=1;y++){
		vec2 tile=vec2(float(x),float(y));
		vec2 center=tile+.17+.66*vec2(hash(id+tile),hash(id+tile+17.));
		float dist=length(center-f);
		second=min(second,max(first,dist));first=min(first,dist);
	}}
	float crust=smoothstep(.015,.21,second-first);
	float pulse=.5+.5*sin(TIME*.8+q.x*.4);
	vec3 ember=mix(vec3(1.,.27,.035),vec3(1.,.78,.22),pulse);
	ALBEDO=mix(ember,mix(vec3(.25,.075,.065),vec3(.55,.13,.055),noise2(q*1.6)),crust);
}
