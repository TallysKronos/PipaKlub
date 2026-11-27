shader_type spatial;
render_mode diffuse_burley, specular_disabled;
uniform float patina = .85;
varying vec3 local_p;
void vertex(){
	local_p=VERTEX;
}
float hash3(vec3 p){
	p=fract(p*vec3(.1031,.11369,.13787));
	p+=dot(p,p.yzx+19.19);
	return fract((p.x+p.y)*p.z);
}
float noise3(vec3 p){
	vec3 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),
	           mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+1.),f.x),f.y),f.z);
}
void fragment(){
	vec3 base=COLOR.rgb;
	vec3 p=floor(local_p*32.)/32.;
	float mottling=noise3(p*vec3(7.,9.,6.));
	float leaf=step(base.r*1.09,base.g)*step(base.b*1.06,base.g);
	float grain=noise3(p*vec3(4.,26.,7.));
	float marks=smoothstep(.58,.68,mottling);
	vec3 ink=mix(vec3(.85,.85,.95),vec3(1.08,1.03,.94),smoothstep(.31,.68,mottling));
	base*=mix(ink,ink*(.91+.16*grain),1.-leaf);
	base+=leaf*(marks*.065*vec3(.86,.90,.32));
	ALBEDO=mix(COLOR.rgb,base,patina);
	ROUGHNESS=.94;
}
