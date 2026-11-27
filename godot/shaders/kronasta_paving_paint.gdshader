shader_type canvas_item;
#include "res://shaders/kronasta_paint.gdshaderinc"
uniform vec2 swatch;
uniform float period = 4.;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment() {
	vec3 stone = brush(UV, swatch, period);
	if (swatch == vec2(2.,0.)) stone = mix(stone, vec3(.64,.51,.37), .25);
	COLOR = vec4(stone * tint.rgb, tint.a);
}
