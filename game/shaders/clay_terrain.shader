shader_type spatial;
render_mode ambient_light_disabled;
// Massinha do terreno: R = topo do platô, G = parede, A = oclusão. As cores são de cada mundo.

uniform sampler2D detail;
uniform float detail_scale = 0.55;
uniform float detail_strength = 0.95;
uniform float gloss = 0.35;
uniform vec4 sky_light : hint_color = vec4(0.62, 0.70, 0.86, 1.0);
uniform vec4 ground_light : hint_color = vec4(0.55, 0.42, 0.38, 1.0);
uniform float ambient = 0.72;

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

uniform vec4 top_color : hint_color = vec4(1.0);
uniform vec4 top_color_2 : hint_color = vec4(1.0);
uniform vec4 side_color : hint_color = vec4(0.5, 0.7, 0.9, 1.0);
uniform vec4 side_color_2 : hint_color = vec4(0.8, 0.9, 1.0, 1.0);
uniform vec4 floor_color : hint_color = vec4(0.7, 0.85, 1.0, 1.0);
uniform float floor_gloss = 0.4;
uniform float bricks = 0.0;
uniform float raw = 0.0;
// Quarto da Júlia: tábuas no chão e estrelas douradas no tapete dos platôs
uniform float planks = 0.0;
uniform float cobbles = 0.0;
uniform float stars = 0.0;
// Mundo 2: o mar raso das pedras, as lajotas do calçadão e as ondinhas da areia molhada
uniform float water = 0.0;
uniform float tiles = 0.0;
uniform float ripples = 0.0;
// Mundo 3: gelo riscado pelos patins
uniform float ice = 0.0;
// Mundo 4: o mármore xadrez do salão e o chão de estrelas da sala do espaço
uniform float checker = 0.0;
uniform float galaxy = 0.0;

// Marcas de polegar no topo dos platôs (mais fundas na neve)
uniform float thumbs = 0.6;
// Segundos desde o início da montagem da fase: os platôs crescem do chão
uniform float assemble = 100.0;

varying vec3 world_pos;
varying vec3 world_nrm;

void vertex() {
	vec3 w = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Amassa as paredes; o ruído usa a posição no mundo para emendar entre as peças
	float d = sin(w.x * 5.1 + 1.7 * sin(w.z * 2.3)) * sin(w.z * 4.7 + 1.3 * sin(w.x * 1.9 + w.y * 2.0)) * 0.055
			+ sin(w.x * 11.0 + w.z * 9.0 + w.y * 3.0) * 0.018;
	VERTEX += NORMAL * d * COLOR.g * smoothstep(0.02, 0.15, w.y);
	if (assemble < 10.0) {
		float grow = clamp((assemble - w.x * 0.014) / 0.32, 0.0, 1.0);
		VERTEX.y *= grow * (2.0 - grow) + 0.12 * sin(grow * 3.14159);
	}
	world_pos = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize((WORLD_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(world_nrm);
	vec4 relief = clay_relief(world_pos * detail_scale * 0.62, wn);
	float top = COLOR.r;
	float floor_mask = (1.0 - smoothstep(0.02, 0.09, world_pos.y)) * step(0.5, wn.y);
	float along = world_pos.x * 1.0 + world_pos.z * 1.0;
	float strips = 0.5 + 0.5 * sin(along * 6.5 + 2.0 * sin(along * 1.7) + world_pos.y * 1.5);
	vec3 side = mix(side_color.rgb, side_color_2.rgb, smoothstep(0.25, 0.75, strips) * 0.55 + world_pos.y * 0.45);
	// Manchas largas de outra massa misturada no topo do platô
	float blot = sin(world_pos.x * 0.83 + 1.9 * sin(world_pos.z * 0.61)) * sin(world_pos.z * 0.97 + 1.6 * sin(world_pos.x * 0.47 + 1.0));
	vec3 cover = mix(top_color.rgb, top_color_2.rgb, smoothstep(0.05, 0.45, blot + (relief.w - 0.5) * 0.25));
	vec3 col = mix(mix(side, cover, top), floor_color.rgb, floor_mask);
	vec3 push = relief.xyz * detail_strength * mix(1.0, 0.55, floor_mask);
	if (top > 0.5 && thumbs > 0.0) {
		vec2 g = world_pos.xz / 2.3;
		vec2 id = floor(g);
		vec3 h = fract(sin(vec3(dot(id, vec2(12.99, 78.23)), dot(id, vec2(39.35, 11.14)), dot(id, vec2(73.16, 52.24)))) * 437.5);
		vec2 q = (fract(g) - 0.5 - (h.xy - 0.5) * 0.5) * 2.3;
		float turn = h.z * 6.28;
		q = vec2(q.x * cos(turn) + q.y * sin(turn), q.y * cos(turn) - q.x * sin(turn)) / vec2(0.19, 0.27);
		float r = length(q);
		if (r < 1.25) {
			// Fundo côncavo, bordinha levantada e as linhas da digital
			float slope = (smoothstep(0.35, 0.95, r) - 1.6 * smoothstep(0.95, 1.25, r)) * step(r, 1.25);
			float line = sin((q.y * 5.0 + q.x * q.x * 3.0) * 4.2) * (1.0 - smoothstep(0.55, 0.9, r));
			vec2 away = vec2(q.x * cos(turn) - q.y * sin(turn), q.x * sin(turn) + q.y * cos(turn)) / max(r, 0.01);
			push += (vec3(away.x, 0.0, away.y) * slope * 0.55 + vec3(-sin(turn), 0.0, cos(turn)) * line * 0.20) * thumbs;
			col *= 1.0 - 0.14 * thumbs * (1.0 - smoothstep(0.6, 1.0, r));
		}
	}
	if (stars > 0.5 && top > 0.5) {
		// Uma estrela pintada em cada quadrado, com lugar, tamanho e giro sorteados
		vec2 g = world_pos.xz / 1.35;
		vec2 id = floor(g);
		vec3 h = fract(sin(vec3(dot(id, vec2(12.99, 78.23)), dot(id, vec2(39.35, 11.14)), dot(id, vec2(73.16, 52.24)))) * 437.5);
		vec2 q = (fract(g) - 0.5 - (h.xy - 0.5) * 0.45) * 1.35;
		float turn = h.z * 1.2;
		q = vec2(q.x * cos(turn) + q.y * sin(turn), q.x * sin(turn) - q.y * cos(turn));
		float a = abs(mod(atan(q.x, q.y) + 0.6283, 1.2566) - 0.6283);
		float r = length(q);
		float edge = (r * cos(a) - mix(0.07, 0.15, h.x)) * 0.891 + r * sin(a) * 0.862;
		col = mix(col, vec3(0.80, 0.52, 0.16), 0.75 * (1.0 - smoothstep(-0.012, 0.012, edge)) * smoothstep(0.7, 0.95, top) * (1.0 - floor_mask));
	}
	if (planks > 0.5 && floor_mask > 0.0) {
		// Tábuas deitadas, com emendas desencontradas e veios
		vec2 b = world_pos.xz * vec2(0.27, 2.0) + relief.xy * 0.02;
		float row = floor(b.y);
		b.x += fract(sin(row * 91.7) * 437.5);
		float tone = fract(sin(dot(vec2(floor(b.x), row), vec2(12.99, 78.23))) * 437.5);
		vec2 f = fract(b) - 0.5;
		vec2 e = smoothstep(vec2(0.488, 0.40), vec2(0.5), abs(f)) * sign(f);
		push -= vec3(e.x, 0.0, e.y) * 0.45 * floor_mask;
		float groove = max(abs(e.x), abs(e.y));
		float grain = 0.5 + 0.5 * sin(b.y * 38.0 + 3.0 * sin(world_pos.x * 0.9 + tone * 20.0) + 1.5 * sin(world_pos.x * 2.3));
		col *= mix(1.0, (0.86 + 0.22 * tone) * (0.95 + 0.07 * grain) * (1.0 - 0.45 * groove * groove), floor_mask);
	}
	if (bricks > 0.5 && floor_mask > 0.0) {
		// Tijolinhos prensados na massa
		vec2 b = world_pos.xz * vec2(1.6, 3.2) + relief.xy * 0.05;
		b.x += 0.5 * mod(floor(b.y), 2.0);
		vec2 id = floor(b);
		vec2 f = fract(b) - 0.5;
		vec2 e = smoothstep(vec2(0.36, 0.30), vec2(0.5), abs(f)) * sign(f);
		push -= vec3(e.x, 0.0, e.y) * 0.55 * floor_mask;
		float groove = max(abs(e.x), abs(e.y));
		float tone = fract(sin(dot(id, vec2(12.99, 78.23))) * 437.5);
		col *= mix(1.0, (0.92 + 0.16 * tone) * (1.0 - 0.38 * groove * groove), floor_mask);
	}
	if (cobbles > 0.5 && floor_mask > 0.0) {
		// Pedras arredondadas do calçamento, cada uma do seu tom
		vec2 b = world_pos.xz * vec2(1.35, 1.9) + relief.xy * 0.05;
		b.x += 0.5 * mod(floor(b.y), 2.0) + 0.16 * sin(floor(b.y) * 5.3);
		vec2 f = fract(b) - 0.5;
		vec2 q = pow(abs(f) / vec2(0.47, 0.45), vec2(3.5));
		float round_edge = smoothstep(0.35, 1.05, q.x + q.y);
		push -= vec3(sign(f.x) * q.x, 0.0, sign(f.y) * q.y) * 0.42 * (1.0 - step(1.05, q.x + q.y)) * floor_mask;
		float tone = fract(sin(dot(floor(b), vec2(12.99, 78.23))) * 437.5);
		vec3 stone = mix(col * vec3(0.90, 0.90, 1.0), col * vec3(1.10, 1.04, 1.08), tone);
		col = mix(col, stone * (1.0 - 0.50 * round_edge), floor_mask);
	}
	if (water > 0.5 && floor_mask > 0.0) {
		// Pinceladas brancas que ondulam, como o mar do desenho
		vec2 p = world_pos.xz;
		float t = TIME * 0.55;
		float bend = 0.30 * sin(p.x * 0.9 + t) + 0.18 * sin(p.x * 2.1 - t * 1.3) + relief.x * 0.12;
		float row = p.y * 0.85 + bend * 0.85;
		float id = floor(row);
		float reach = sin(p.x * (0.75 + 0.22 * sin(id * 7.3)) + id * 4.1 + t * (0.5 + 0.3 * sin(id * 3.7)));
		float foam = (1.0 - smoothstep(0.02, 0.085, abs(fract(row) - 0.5))) * smoothstep(0.15, 0.65, reach);
		float deep = 0.5 + 0.5 * sin(p.x * 0.55 + 1.4 * sin(p.y * 0.42 + t * 0.4));
		vec3 sea = mix(col * vec3(0.72, 0.88, 0.95), col * vec3(1.12, 1.05, 1.02), deep);
		push += vec3(cos(p.x * 2.3 + t * 2.0), 0.0, cos(row * 6.28)) * 0.10 * floor_mask;
		col = mix(col, mix(sea, vec3(0.92, 0.98, 1.0), foam * 0.80), floor_mask);
	}
	if (tiles > 0.5 && floor_mask > 0.0) {
		// Lajotas grandes, com uma faixa de barro a cada quatro
		vec2 b = world_pos.xz * vec2(0.5, 1.0) + relief.xy * 0.02;
		b.x += 0.5 * mod(floor(b.y), 2.0);
		vec2 f = fract(b) - 0.5;
		vec2 e = smoothstep(vec2(0.47, 0.44), vec2(0.5), abs(f)) * sign(f);
		push -= vec3(e.x, 0.0, e.y) * 0.45 * floor_mask;
		float groove = max(abs(e.x), abs(e.y));
		float tone = fract(sin(dot(floor(b), vec2(12.99, 78.23))) * 437.5);
		float band = step(mod(floor(b.y), 4.0), 0.5);
		vec3 stone = mix(col * (0.92 + 0.12 * tone), vec3(0.62, 0.25, 0.13) * (0.90 + 0.18 * tone), band * 0.75);
		col = mix(col, stone * (1.0 - 0.40 * groove * groove), floor_mask);
	}
	if (ripples > 0.5 && floor_mask > 0.0) {
		// Areia molhada com as marcas da maré
		vec2 p = world_pos.xz;
		float wave = p.y * 7.0 + 1.6 * sin(p.x * 0.8 + 0.7 * sin(p.y * 0.6)) + 0.6 * sin(p.x * 2.3);
		push += vec3(0.0, 0.0, cos(wave)) * 0.16 * floor_mask;
		float wet = 0.5 + 0.5 * sin(p.x * 0.5 + 1.8 * sin(p.y * 0.35 + 0.8));
		col *= mix(1.0, (0.88 + 0.16 * wet) * (0.96 + 0.05 * sin(wave)), floor_mask);
	}
	if (ice > 0.5 && floor_mask > 0.0) {
		// Manchas claras de gelo velho e riscos finos de patins, uns retos e outros em arco
		vec2 p = world_pos.xz;
		float cloudy = 0.5 + 0.5 * sin(p.x * 0.62 + 1.7 * sin(p.y * 0.53 + 0.4)) * sin(p.y * 0.71 + 1.5 * sin(p.x * 0.39));
		vec3 frozen = mix(col * vec3(0.84, 0.93, 1.0), mix(col, vec3(0.93, 0.97, 1.0), 0.42), cloudy);
		float marks = 0.0;
		for (int i = 0; i < 3; i++) {
			float k = float(i);
			float turn = 0.5 + k * 1.15;
			vec2 q = vec2(p.x * cos(turn) + p.y * sin(turn), p.y * cos(turn) - p.x * sin(turn));
			float row = q.y * 0.42 + 0.35 * sin(q.x * (0.30 + 0.10 * k) + k * 2.0);
			float id = floor(row);
			float gate = smoothstep(0.35, 0.60, sin(q.x * 0.55 + id * 5.7 + k * 3.1));
			marks += (1.0 - smoothstep(0.004, 0.016, abs(fract(row) - 0.5))) * gate;
		}
		float s = clamp(marks, 0.0, 1.0) * floor_mask;
		col = mix(col, mix(frozen, vec3(0.97, 0.99, 1.0), s * 0.75), floor_mask);
		push *= mix(1.0, 0.45, floor_mask);
	}
	if (checker > 0.5 && floor_mask > 0.0) {
		// Placas de mármore em xadrez, com veios e uma junta fina
		vec2 b = world_pos.xz + relief.xy * 0.012;
		vec2 id = floor(b);
		vec2 f = fract(b) - 0.5;
		float dark = mod(id.x + id.y, 2.0);
		float tone = fract(sin(dot(id, vec2(12.99, 78.23))) * 437.5);
		vec2 q = b + tone * 7.0;
		float vein = 1.0 - smoothstep(0.02, 0.16, abs(sin(q.x * 2.6 + 1.6 * sin(q.y * 2.3 + tone * 6.0) + q.y * 1.3)));
		vec3 stone = mix(col * vec3(1.02, 1.0, 0.97), col * vec3(0.60, 0.63, 0.78), dark);
		stone = mix(stone, mix(vec3(0.62, 0.58, 0.66), vec3(0.72, 0.74, 0.84), dark), vein * 0.40);
		float groove = max(smoothstep(0.475, 0.5, abs(f.x)), smoothstep(0.475, 0.5, abs(f.y)));
		col = mix(col, stone * (1.0 - 0.30 * groove), floor_mask);
		push *= mix(1.0, 0.45, floor_mask);
	}
	if (galaxy > 0.5 && floor_mask > 0.0) {
		// O céu pintado no chão: manchas de nebulosa e estrelas de vários tamanhos
		vec2 p = world_pos.xz;
		float cloud = 0.5 + 0.5 * sin(p.x * 0.55 + 1.9 * sin(p.y * 0.47 + 0.6)) * sin(p.y * 0.62 + 1.7 * sin(p.x * 0.35));
		vec3 deep = mix(col * vec3(0.80, 0.80, 0.95), col * vec3(1.55, 1.15, 1.35), cloud * cloud);
		float shine = 0.0;
		for (int i = 0; i < 2; i++) {
			float k = float(i);
			vec2 g = p * (1.15 + 0.95 * k) + k * 3.7;
			vec2 id = floor(g);
			vec3 h = fract(sin(vec3(dot(id, vec2(12.99, 78.23)), dot(id, vec2(39.35, 11.14)), dot(id, vec2(73.16, 52.24)))) * 437.5);
			vec2 q = fract(g) - 0.5 - (h.xy - 0.5) * 0.7;
			// Estrelinha de quatro pontas
			float d = pow(abs(q.x), 0.6) + pow(abs(q.y), 0.6);
			shine += (1.0 - smoothstep(0.17, 0.26, d / (0.55 + 0.6 * h.z))) * step(0.35, h.z);
		}
		col = mix(col, mix(deep, vec3(1.0, 0.93, 0.70), clamp(shine, 0.0, 1.0) * 0.72), floor_mask);
		push *= mix(1.0, 0.45, floor_mask);
	}
	col = mix(col, vec3(0.21, 0.19, 0.17), raw);
	vec3 n = normalize(wn - push);
	NORMAL = normalize((INV_CAMERA_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = col * mix(0.88, 1.06, relief.w);
	ROUGHNESS = 1.0 - mix(gloss, floor_gloss, floor_mask) * COLOR.a * COLOR.a;
	SPECULAR = 0.0;
	EMISSION = clay_ambient(ALBEDO, n, COLOR.a, 0.0);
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
