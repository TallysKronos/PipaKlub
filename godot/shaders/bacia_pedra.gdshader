shader_type spatial;
render_mode cull_disabled;
varying vec3 point;
void vertex(){ point=VERTEX; }
void fragment(){
	vec3 p=floor(point*16.)/16.;
	float face=p.x*.76+p.z*.69;
	float vein=fract(p.y*.61+face*.19+.09*sin(face*3.)+.11*sin(p.z));
	float chip=sin(face*3.9)*cos(p.y*2.3+p.x);
	float frost=step(.64,COLOR.b)*step(.59,COLOR.g);
	vec3 rock=COLOR.rgb*(.84+.10*step(.34,vein)+.06*step(.35,chip));
	rock+=vec3(.08,.10,.11)*step(.88,vein)*step(-.34,chip);
	rock=mix(rock,vec3(.78,.91,.92),frost*step(.67,NORMAL.y)*.48);
	ALBEDO=rock;
	ROUGHNESS=1.;
}
