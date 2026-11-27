uniform sampler2D paint_atlas : source_color, filter_linear;
uniform bool painted = false;

// Material space is measured in map cells, independent of camera movement.
vec3 brush(vec2 cell, vec2 swatch, float period) {
	vec2 p = cell / period;
	p += .047 * vec2(sin(p.y * 2.41 + p.x * .39), sin(p.x * 1.87 - p.y * .63));
	vec2 mirrored = 1.0 - abs(mod(p, 2.0) - 1.0);
	return texture(paint_atlas, (swatch + .015 + mirrored * .97) / 3.0).rgb;
}
