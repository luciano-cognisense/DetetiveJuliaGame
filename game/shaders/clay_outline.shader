shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// O traço de nanquim: a mesma peça, um pouco maior e do avesso

uniform vec4 ink = vec4(0.030, 0.012, 0.006, 1.0);
uniform float width = 0.0070;

void vertex() {
	VERTEX += NORMAL * width;
}

void fragment() {
	ALBEDO = ink.rgb;
}
