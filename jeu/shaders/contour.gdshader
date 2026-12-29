shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
uniform float largeur = 0.0085;
varying vec3 cc;
void vertex() {
	float d = distance((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, CAMERA_POSITION_WORLD); float e = length(MODEL_MATRIX[0].xyz); cc = COLOR.rgb;
	VERTEX += normalize(NORMAL) * largeur * clamp(d * 0.18, 0.45, 2.2) / max(e, 0.01);
}
void fragment() { ALBEDO = mix(vec3(0.045, 0.018, 0.06), cc * cc * 0.35, 0.55); }
