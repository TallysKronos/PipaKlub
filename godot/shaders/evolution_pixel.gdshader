shader_type canvas_item;
uniform float light_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 ink : source_color = vec4(0.87, 0.94, 0.96, 1.0);
uniform float transmute = -1.0;
uniform float cell_uv_height = 0.5;
uniform bool egg_window = false;
uniform float egg_opening = 0.0;
uniform vec2 stage_origin = vec2(0.0);
varying vec2 stage_pixel;
void vertex() {
	stage_pixel = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - stage_origin;
}
void fragment() {
	vec4 sprite = COLOR;
	float rising = transmute < 0.0 ? 0.0 : step(1.0 - transmute, UV.y / cell_uv_height);
	// The cubic seam is pinned at the top and bottom of the paper petals.
	float v = (stage_pixel.y - 45.0) / 126.0;
	float half_width = 13.0 * egg_opening * 4.0 * v * (1.0 - v);
	float aperture = step(0.0, v) * step(v, 1.0) * step(abs(stage_pixel.x - 192.0), half_width);
	float mask = egg_window ? aperture : 1.0;
	COLOR = vec4(mix(sprite.rgb, ink.rgb, max(light_amount, rising)), sprite.a * mask);
}
