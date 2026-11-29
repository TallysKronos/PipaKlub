shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scene_color : hint_screen_texture, filter_nearest, repeat_disable;
uniform int style : hint_enum("Original", "Pixel art", "Mangá", "Cel shading") = 1;
uniform vec3 daylight = vec3(1.0, 0.45, -0.5);
uniform vec2 print_origin;
uniform bool scanlines = false;

float brightness(vec3 color) {
	return dot(color, vec3(0.2126, 0.7152, 0.0722));
}

vec3 pixel_art(vec3 base, float value, vec2 screen_uv) {
	float chroma = max(base.r, max(base.g, base.b)) - min(base.r, min(base.g, base.b));
	float midtones = smoothstep(0.07, 0.32, value) * (1.0 - smoothstep(0.68, 1.0, value));
	float contrast = (value - 0.48) * midtones * 0.21;
	vec3 color = base + (base - value) * (0.20 - 0.13 * chroma) * midtones + contrast;
	float shadow = smoothstep(0.02, 0.17, value) * (1.0 - smoothstep(0.20, 0.57, value));
	color += vec3(-0.018, 0.018, 0.043) * shadow;
	color += daylight * 0.035 * smoothstep(0.30, 0.70, value) * (1.0 - smoothstep(0.77, 1.0, value));
	vec2 edge = abs(screen_uv - 0.5) * 2.0;
	return color * (1.0 - 0.028 * smoothstep(0.40, 1.45, dot(edge, edge)));
}

// Sample the darker side of each transition so the line stays on a single side.
float contour(vec2 uv, vec2 texel, float center) {
	vec2 step_x = vec2(texel.x * 2.0, 0.0);
	vec2 step_y = vec2(0.0, texel.y * 2.0);
	float near_x = min(brightness(texture(scene_color, uv - step_x).rgb),
	                  brightness(texture(scene_color, uv + step_x).rgb));
	float near_y = min(brightness(texture(scene_color, uv - step_y).rgb),
	                  brightness(texture(scene_color, uv + step_y).rgb));
	return max(center - min(near_x, near_y), 0.0);
}

vec3 manga(float value, float edge, vec2 pixel) {
	vec3 ink = vec3(0.08, 0.10, 0.13);
	vec3 paper = vec3(1.0, 0.984, 0.944);
	float cover = 1.0 - smoothstep(0.16, 0.74, value);
	vec2 grid = (pixel + print_origin) / 5.0;
	// Offset alternate rows to reduce columns and keep the screen tone fixed to the ground.
	grid.x += mod(floor(grid.y), 2.0) * 0.5;
	float radius = mix(0.045, 0.42, cover);
	float dots = 1.0 - smoothstep(radius - 0.073, radius + 0.073, length(fract(grid) - 0.5));
	float wash = 0.32 * cover * cover;
	float tones = wash + (1.0 - wash) * dots * 0.58 * smoothstep(0.08, 0.23, cover);
	float solids = 1.0 - smoothstep(0.055, 0.16, value);
	float outlines = smoothstep(0.12, 0.30, edge) * 0.78;
	return mix(paper, ink, max(tones, max(solids, outlines)));
}

vec3 cel_shading(vec3 base, float value, float edge) {
	// Quantize luminance while keeping the native hue of the character and its surroundings.
	float band = floor(clamp(value, 0.0, 0.999) * 5.0) / 5.0 + 0.08;
	float shift = (band - value) * 0.80 * smoothstep(0.06, 0.34, value);
	vec3 color = base + shift + (base - value) * 0.13;
	color += vec3(-0.025, -0.001, 0.042) * (1.0 - smoothstep(0.08, 0.55, value));
	color += daylight * 0.019 * smoothstep(0.45, 0.84, value);
	float outlines = smoothstep(0.15, 0.37, edge) * 0.46 * (1.0 - smoothstep(0.56, 0.87, value));
	return mix(color, vec3(0.067, 0.105, 0.155), outlines);
}

void fragment() {
	vec3 base = texture(scene_color, SCREEN_UV).rgb;
	float value = brightness(base);
	vec3 color = base;
	if (style == 1) {
		color = pixel_art(base, value, SCREEN_UV);
	} else if (style == 2) {
		color = manga(value, contour(SCREEN_UV, SCREEN_PIXEL_SIZE, value), FRAGCOORD.xy);
	} else if (style == 3) {
		color = cel_shading(base, value, contour(SCREEN_UV, SCREEN_PIXEL_SIZE, value));
	}
	color = clamp(color, vec3(0.0), vec3(1.0));
	if (scanlines && style != 2) {
		float row = floor(FRAGCOORD.y);
		color *= mod(row, 3.0) < 1.0 ? 0.978 : 1.0;
	}
	COLOR = vec4(color, 1.0);
}
