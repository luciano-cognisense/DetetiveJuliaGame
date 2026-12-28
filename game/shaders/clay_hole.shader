shader_type spatial;
render_mode unshaded, shadows_disabled;
// Fundo do buraco: acompanha o raio da câmera para dentro de um cilindro virtual.
uniform vec4 color : hint_color = vec4(0.3, 0.4, 0.6, 1.0);

uniform float assemble = 100.0;

varying vec3 pos;
varying vec3 eye;

void vertex() {
	pos = VERTEX;
	VERTEX *= smoothstep(0.35, 0.75, assemble - (WORLD_MATRIX[3].x) * 0.022);
	eye = (inverse(WORLD_MATRIX) * vec4(CAMERA_MATRIX[3].xyz, 1.0)).xyz;
}

void fragment() {
	float r = 0.40;
	if (length(pos.xz) > r) discard;
	vec3 d = normalize(pos - eye);
	float a = dot(d.xz, d.xz);
	float b = dot(pos.xz, d.xz);
	float t = (-b + sqrt(max(b * b - a * (dot(pos.xz, pos.xz) - r * r), 0.0))) / max(a, 0.0001);
	float depth = -d.y * t;
	vec2 wall = (pos.xz + d.xz * t) / r;
	float rings = 0.9 + 0.1 * sin(depth * 26.0 + 1.5 * sin(atan(wall.y, wall.x) * 3.0));
	float shade = (0.10 + 0.90 * exp(-depth * 2.2)) * rings * (0.75 - 0.25 * wall.x);
	ALBEDO = color.rgb * shade;
}
