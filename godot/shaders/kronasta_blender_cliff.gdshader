shader_type canvas_item;
render_mode unshaded;
uniform sampler2D strata : source_color, filter_linear;
uniform vec2 panel;
uniform bool drowned;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	vec2 p=1.-abs(mod(UV,2.)-1.);
	vec3 face=texture(strata,(panel+.015+p*.97)/2.).rgb;
	if(drowned){
		float light=dot(face,vec3(.29,.54,.17));
		face=mix(face*vec3(.48,1.04,1.09),vec3(.12,.34,.39)*(.63+light),.38);
	}
	COLOR=vec4(mix(face,tint.rgb,.19)*(.69+.56*dot(tint.rgb,vec3(.25,.55,.20))),tint.a);
}
