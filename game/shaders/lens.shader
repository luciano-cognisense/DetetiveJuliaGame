shader_type canvas_item;
// O vidro da lupa: a foto que está embaixo, maior e um pouco abaulada

uniform sampler2D photo;
// O ponto da foto no meio do vidro, e o raio do vidro na medida da foto
uniform vec2 center = vec2(0.5, 0.5);
uniform vec2 reach = vec2(0.17, 0.25);
uniform float zoom = 2.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	vec2 at = center + p * reach * mix(0.86, 1.0, r * r) / zoom;
	vec2 inside = step(vec2(0.0), at) * step(at, vec2(1.0));
	// Fora da foto, só o azulado do vidro
	vec4 glass = mix(vec4(0.75, 0.91, 0.97, 0.45), vec4(texture(photo, clamp(at, 0.0, 1.0)).rgb, 1.0), inside.x * inside.y);
	glass.rgb = mix(glass.rgb, vec3(0.10, 0.20, 0.30), 0.30 * smoothstep(0.78, 1.0, r));
	// O brilho no alto, à esquerda
	float shine = smoothstep(0.10, 0.0, abs(r - 0.78)) * smoothstep(0.80, 0.98, dot(p / max(r, 0.001), vec2(-0.707, -0.707)));
	glass.rgb = mix(glass.rgb, vec3(1.0), 0.55 * shine);
	glass.a *= 1.0 - smoothstep(0.97, 1.0, r);
	COLOR = glass;
}
