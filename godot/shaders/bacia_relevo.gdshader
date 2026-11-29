shader_type spatial;
render_mode cull_disabled,unshaded;
varying vec3 pos;
varying vec3 geological_normal;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void vertex(){ pos=VERTEX; geological_normal=abs(NORMAL.y)<.001 ? NORMAL : normalize(vec3(-UV.x,1.,-UV.y)); }
void fragment(){
	vec2 p=floor(pos.xz*16.)/16.;
	float patch=noise2(p*.3)*.72+noise2(p*1.3)*.28;
	vec3 ground=COLOR.rgb*vec3(.79,.87,.86)*(.80+.08*floor(patch*4.));
	vec2 cell=floor(p*1.35);
	vec2 blade=fract(p*1.35+vec2(hash(cell)*.21,0.));
	bool turf=ground.g>ground.r*1.06 && ground.g>ground.b*1.22;
	if(turf && hash(cell)>.52 && patch>.39){
		float tip=step(abs(blade.x-.35-blade.y*.38),.075)*step(.20,blade.y)*step(blade.y,.64);
		tip=max(tip,step(abs(blade.x-.62+blade.y*.19),.070)*step(.23,blade.y)*step(blade.y,.49));
		ground=mix(ground,ground*vec3(.67,.81,.74),tip);
	}
	float steep=1.-smoothstep(.61,.86,abs(normalize(geological_normal).y));
	float row=floor((pos.y+noise2(p*.43)*.52)*1.45);
	vec2 wall=vec2((p.x+p.y)*.41+hash(vec2(row,1.)),(pos.y+noise2(p*.43)*.52)*1.45);
	vec2 brick=fract(wall);
	float joint=step(brick.y,.085)+step(brick.x,.047)*step(.18,brick.y);
	float rim=step(.086,brick.y)*step(brick.y,.16)*step(.12,brick.x);
	vec3 rock=mix(vec3(.25,.29,.34),vec3(.39,.43,.44),hash(floor(wall))*.75+patch*.25);
	rock*=1.-.18*step(.38,noise2(p*.77))*min(joint,1.);
	rock+=.04*rim*step(.42,patch);
	if(COLOR.b>.53 && COLOR.g>.63) rock=mix(rock,vec3(.42,.68,.78),.64);
	vec3 n=normalize(geological_normal);
	float meadow=step(COLOR.r*1.06,COLOR.g)*step(COLOR.b*1.2,COLOR.g);
	ground=mix(ground,mix(vec3(.52,.69,.36),vec3(.56,.73,.38),step(.59,patch)),meadow*.7);
	float road=COLOR.a+(noise2(p*2.)-.5)*.18;
	vec3 sand=mix(vec3(.86,.72,.51),vec3(.89,.76,.54),step(.32,patch));
	if(COLOR.b>COLOR.g*.85) sand=mix(COLOR.rgb,vec3(.70,.62,.55),.42);
	sand-=vec3(.075,.066,.047)*step(.59,patch)*step(.88,noise2(p*5.3));
	ground=mix(ground,ground*.82,step(.34,road)*step(road,.44));
	ground=mix(ground,sand,step(.43,road));
	float bedding=noise2(vec2((p.x+p.y)*1.85,pos.y*.66));
	rock=mix(rock,rock*vec3(1.36,1.09,.80)+.055*step(.52,bedding),meadow*.9);
	float light=.89+.055*floor(clamp(dot(n,normalize(vec3(-.44,.83,-.32))),0.,.999)*3.);
	ALBEDO=mix(ground,rock,steep)*light;
	ROUGHNESS=1.;
}
