shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// Rastro do Leo no chão: um sulco liso com duas beiradas. COLOR.a = quanto ainda resta dele.
uniform vec4 color : hint_color = vec4(1.0);
uniform vec4 edge : hint_color = vec4(1.0);

varying vec2 spot;

void vertex() {
	spot = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	// A beirada treme um pouco, como massa empurrada
	float wobble = sin(spot.x * 7.3 + 2.0 * sin(spot.y * 5.1)) * sin(spot.y * 6.7 + 2.0 * sin(spot.x * 4.3));
	float side = abs(UV.y - 0.5) * 2.0 + wobble * 0.10;
	float ridge = smoothstep(0.55, 0.78, side) * (1.0 - smoothstep(0.80, 1.0, side));
	float bed = 1.0 - smoothstep(0.45, 0.80, side);
	ALBEDO = mix(color.rgb, edge.rgb, ridge);
	ALPHA = (bed * color.a + ridge * edge.a * (0.65 + 0.45 * wobble)) * COLOR.a;
}
