shader_type spatial;
// Une chose sans nom, dans l'Encre : il n'en reste que des traits, sans corps
render_mode unshaded, cull_back, shadows_disabled;
varying vec3 pw;
void vertex() { pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = 1.0 - max(dot(NORMAL, VIEW), 0.0);
	float d = fract((pw.x + pw.z) * 1.6 + pw.y * 2.2 + TIME * 0.10);
	if (d > 0.30 + 0.45 * smoothstep(0.62, 0.95, r)) discard;
	ALBEDO = mix(vec3(0.52, 0.46, 0.80), vec3(0.96, 0.94, 1.0), r);
}
