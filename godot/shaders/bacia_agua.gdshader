shader_type spatial;
render_mode cull_disabled, unshaded;
varying vec3 pos;
uniform vec2 mormaco;
uniform vec2 capiboia;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void vertex(){ pos=VERTEX; }
void fragment(){
	vec2 p=floor(pos.xz*22.)/22.;
	float pool=COLOR.r;
	float current=noise2(vec2(p.x*.85,p.y*.42-TIME*.31));
	vec3 color=mix(vec3(.16,.59,.57),vec3(.045,.29,.385),smoothstep(.03,.93,pool));
	float ripple=sin(p.y*5.+current*8.-TIME*1.8)+.42*sin(p.x*.85+p.y*1.3);
	color+=vec3(.13,.19,.18)*smoothstep(1.26,1.37,ripple)*smoothstep(.46,.63,current);
	float lip=smoothstep(.23,.75,current)*(1.-smoothstep(.013,.045,abs(pool-.088-.04*sin(TIME*1.5+p.x))));
	float cascade=(1.-smoothstep(.4,1.4,abs(pos.z-32.55)))*smoothstep(.05,.30,pool);
	float spray=(1.-smoothstep(.5,2.2,length((p-vec2(62.15,33.7))*vec2(.8,1.2))))*smoothstep(.25,.64,current);
	color=mix(color,vec3(.65,.94,.93),max(lip*.42,max(cascade*(.32+.68*noise2(vec2(p.x*4.,pos.y-TIME*4.))),spray)));
	float fall=step(abs(pos.z-32.5),.57);
	float streak=noise2(vec2(floor(p.x*12.)*.36,floor(pos.y*12.+TIME*25.)*.12));
	color=mix(color,mix(vec3(.25,.68,.76),vec3(.81,.98,.94),step(.52,streak)),fall*.92);
	float ring=length((p-vec2(62.2,33.65))*vec2(.75,1.15))+current*.48;
	float crest=step(.58,fract(ring*1.6-TIME*.75))*step(ring,2.3)*step(.3,current);
	color=mix(color,vec3(.76,.93,.86),crest*.82);
	float wake=min(length(p-mormaco)/1.35,length(p-capiboia)/.8);
	float arc=step(.84,fract(wake*1.8-TIME*.55))*step(.38,wake)*step(wake,1.2)*step(.28,current);
	color=mix(color,vec3(.66,.87,.83),arc*.66);
	ALBEDO=floor(color*32.)/32.;
}
