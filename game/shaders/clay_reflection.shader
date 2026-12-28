shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_disabled, shadows_disabled;
// Reflexo no chão polido: espelha a malha e a achata no plano do chão ao longo do raio
// da câmera, assim o reflexo respeita paredes e objetos sem precisar de outra câmera.
uniform float opacity = 0.32;
uniform vec4 floor_color : hint_color = vec4(0.7, 0.85, 1.0, 1.0);

varying float depth;

void vertex() {
	vec3 w = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 mirrored = vec3(w.x, -w.y, w.z);
	vec3 cam = CAMERA_MATRIX[3].xyz;
	float t = cam.y / (cam.y - mirrored.y);
	vec3 p = mix(cam, mirrored, t);
	depth = max(w.y, 0.0);
	p.y = 0.030 - 0.018 * clamp(depth, 0.0, 1.0);
	VERTEX = (inverse(WORLD_MATRIX) * vec4(p, 1.0)).xyz;
}

void fragment() {
	vec3 c = mix(pow(COLOR.rgb, vec3(2.2)), floor_color.rgb, 0.35) * mix(0.55, 1.0, COLOR.a);
	ALBEDO = c * 0.9;
	ALPHA = opacity * (1.0 - smoothstep(0.35, 1.15, depth));
}
