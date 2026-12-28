shader_type spatial;
render_mode ambient_light_disabled;
// Massinha para personagens e objetos: a cor vem dos vértices (RGB) e a oclusão do canal A.

uniform sampler2D detail;
uniform float detail_scale = 0.55;
uniform float detail_strength = 0.75;
uniform float gloss = 0.35;
uniform vec4 sky_light : hint_color = vec4(0.62, 0.70, 0.86, 1.0);
uniform vec4 ground_light : hint_color = vec4(0.55, 0.42, 0.38, 1.0);
uniform float ambient = 0.72;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, vec3(lessThan(c, vec3(0.04045))));
}

// Projeta o relevo da massinha pelos três eixos; xyz = desvio da normal, w = altura
vec4 clay_relief(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= w.x + w.y + w.z;
	vec3 tx = texture(detail, p.zy).rgb;
	vec3 ty = texture(detail, p.xz + vec2(0.37, 0.11)).rgb;
	vec3 tz = texture(detail, p.xy + vec2(0.71, 0.53)).rgb;
	vec3 d = w.x * vec3(0.0, tx.g - 0.5, tx.r - 0.5) + w.y * vec3(ty.r - 0.5, 0.0, ty.g - 0.5) + w.z * vec3(tz.r - 0.5, tz.g - 0.5, 0.0);
	return vec4(d * 2.0, w.x * tx.b + w.y * ty.b + w.z * tz.b);
}

vec3 clay_ambient(vec3 albedo, vec3 world_n, float ao, float rim) {
	vec3 env = mix(ground_light.rgb, sky_light.rgb, world_n.y * 0.5 + 0.5);
	return albedo * env * ambient * mix(albedo * 0.5, vec3(1.0), ao) * ao + albedo * env * rim * 0.35 * ao;
}

uniform vec4 tint : hint_color = vec4(1.0);
// Cor da massinha do Leo: troca só o cinza do corpo. A = quanto troca
uniform vec4 coat : hint_color = vec4(1.0, 1.0, 1.0, 0.0);
// 1.0 = argila crua, sem pintura (mundos bloqueados)
uniform float raw = 0.0;
// Brilho próprio (cogumelos, lâmpadas, fogo), pulsando devagar
uniform float glow = 0.0;
// Balanço com o vento: "sway" para plantas (cresce com a altura), "flutter" para panos (cresce com x)
uniform float sway = 0.0;
uniform float flutter = 0.0;

// 1.0 = animação "quadro a quadro", a 12 poses por segundo
uniform float stop_motion = 0.0;
// Personagens: a massa parece remodelada a cada pose, com as digitais mudando de lugar
uniform float boil = 0.0;
// Segundos desde o início da montagem da fase; as peças caem no lugar, da esquerda para a direita
uniform float assemble = 100.0;

varying vec3 local_pos;
varying vec3 local_nrm;
varying vec3 view_x;
varying vec3 view_y;
varying vec3 view_z;
varying float phase;

void vertex() {
	// Escala junto com o objeto: digitais e dedadas têm sempre o mesmo tamanho
	local_pos = VERTEX * length(WORLD_MATRIX[0].xyz);
	local_nrm = NORMAL;
	// Calculada aqui porque no fragment a WORLD_MATRIX ignora a posição de cada item de um MultiMesh
	mat3 to_view = mat3(INV_CAMERA_MATRIX) * mat3(normalize(WORLD_MATRIX[0].xyz), normalize(WORLD_MATRIX[1].xyz), normalize(WORLD_MATRIX[2].xyz));
	view_x = to_view[0];
	view_y = to_view[1];
	view_z = to_view[2];
	float now = mix(TIME, floor(TIME * 12.0) / 12.0, stop_motion);
	if (assemble < 10.0) {
		vec3 spot = WORLD_MATRIX[3].xyz;
		float start = 0.25 + spot.x * 0.022 + fract(sin(dot(spot.xz, vec2(12.99, 78.23))) * 437.5) * 0.22;
		float fall = clamp((assemble - start) / 0.30, 0.0, 1.0);
		float land = clamp((assemble - start - 0.30) / 0.22, 0.0, 1.0);
		VERTEX.y *= 1.0 - 0.32 * sin(land * 3.14159) * (1.0 - land);
		VERTEX *= step(0.001, fall);
		VERTEX.y += (1.0 - fall * fall) * 6.0 / length(WORLD_MATRIX[0].xyz);
	}
	phase = WORLD_MATRIX[3].x * 1.7 + WORLD_MATRIX[3].z * 2.3;
	VERTEX.x += sin(now * 1.7 + phase) * sway * VERTEX.y * VERTEX.y;
	VERTEX.z += sin(now * 6.0 - VERTEX.x * 9.0 + phase) * flutter * max(VERTEX.x, 0.0);
}

void fragment() {
	vec3 remold = boil * stop_motion * fract(vec3(0.37, 0.71, 0.53) * floor(TIME * 6.0));
	vec4 relief = clay_relief(local_pos * detail_scale + remold, normalize(local_nrm));
	vec3 n = normalize(mat3(view_x, view_y, view_z) * (normalize(local_nrm) - relief.xyz * detail_strength));
	NORMAL = n;
	float high = max(COLOR.r, max(COLOR.g, COLOR.b));
	float dull = 1.0 - smoothstep(0.10, 0.20, (high - min(COLOR.r, min(COLOR.g, COLOR.b))) / max(high, 0.01));
	float body = coat.a * dull * smoothstep(0.24, 0.40, high) * (1.0 - smoothstep(0.76, 0.92, high));
	vec3 paint = mix(to_linear(COLOR.rgb) * tint.rgb, coat.rgb * (0.45 + high), body);
	vec3 base = mix(paint, vec3(0.21, 0.19, 0.17), raw);
	ALBEDO = base * mix(0.86, 1.08, relief.w);
	ROUGHNESS = 1.0 - gloss;
	SPECULAR = 0.0;
	float rim = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0);
	EMISSION = clay_ambient(ALBEDO, (CAMERA_MATRIX * vec4(n, 0.0)).xyz, COLOR.a, rim) + base * glow * (0.8 + 0.2 * sin(TIME * 1.9 + phase));
}

// Luz "massinha": difusa que vaza além do terminador (a massa espalha a luz),
// sombras quentes e um brilho largo e fraco, de material levemente oleoso.
void light() {
	float ndl = dot(NORMAL, LIGHT);
	float wrap = clamp((ndl + 0.35) / 1.35, 0.0, 1.0);
	wrap *= wrap * (3.0 - 2.0 * wrap) * 0.5 + 0.5;
	vec3 bleed = mix(ALBEDO * ALBEDO, vec3(1.0), clamp(wrap * 1.6, 0.0, 1.0));
	// LIGHT_COLOR já vem multiplicada por PI no Godot 3
	vec3 sun = LIGHT_COLOR / 3.14159;
	vec3 lit = sun * ATTENUATION * wrap * bleed;
	DIFFUSE_LIGHT += ALBEDO * lit;
	vec3 h = normalize(LIGHT + VIEW);
	float ndh = max(dot(NORMAL, h), 0.0);
	float polish = 1.0 - ROUGHNESS;
	SPECULAR_LIGHT += sun * ATTENUATION * clamp(ndl * 4.0, 0.0, 1.0) * (pow(ndh, 10.0 + 90.0 * polish) * polish * 0.55 + pow(ndh, 7.0) * 0.035);
}
