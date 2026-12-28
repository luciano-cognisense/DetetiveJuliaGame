shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// Clarão macio no chão em volta de lâmpadas, tochas e cogumelos, sem o custo de uma luz de verdade.
uniform vec4 color : hint_color = vec4(1.0, 0.7, 0.3, 1.0);
uniform float strength = 0.5;

uniform float assemble = 100.0;

varying float phase;

void vertex() {
	phase = WORLD_MATRIX[3].x * 3.1 + WORLD_MATRIX[3].z * 1.3;
}

void fragment() {
	float r = clamp(1.0 - length(UV - vec2(0.5)) * 2.0, 0.0, 1.0);
	ALBEDO = color.rgb * r * r * strength * smoothstep(0.9, 1.4, assemble) * (0.92 + 0.08 * sin(TIME * 5.0 + phase));
}
