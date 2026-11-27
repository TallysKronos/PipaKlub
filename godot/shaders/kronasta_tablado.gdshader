shader_type canvas_item;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	vec2 st=UV;
	float board=floor(st.y*3.0);
	float along=st.x+mod(board,3.)*.58;
	float seam=min(fract(st.y*3.),1.-fract(st.y*3.));
	float end=min(fract(along*.36),1.-fract(along*.36));
	float grain=sin(st.y*163.+sin(along*3.4+board)*2.8+sin(along*8.)*.43);
	float tone=fract(sin(board*23.71+floor(along*.36)*31.45)*1758.3);
	vec3 wood=mix(vec3(.43,.30,.22),vec3(.68,.51,.34),.32+tone*.5+.10*grain);
	wood*=mix(.51,1.,smoothstep(.012,.072,seam)*smoothstep(.002,.014,end));
	float nail=length(vec2((end-.028)*2.78,(fract(st.y*3.)-.24)/3.));
	wood=mix(wood,vec3(.27,.28,.28),1.-smoothstep(.016,.027,nail));
	COLOR=vec4(wood*tint.rgb,1.);
}
