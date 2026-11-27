shader_type canvas_item;

// Distant buildings share the blue of the sky. Keep the near floor more defined.
void fragment() {
	vec3 scene = texture(TEXTURE, UV).rgb;
	float distance_mix = 1.0 - smoothstep(0.53, 0.82, UV.y);
	float luminance = dot(scene, vec3(0.299, 0.587, 0.114));
	vec3 muted = mix(scene, vec3(luminance), 0.18 + 0.12 * distance_mix);
	COLOR = vec4(mix(muted, vec3(0.49, 0.65, 0.78), 0.10 + 0.25 * distance_mix), 1.0);
}
