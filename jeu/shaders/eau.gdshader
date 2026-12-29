shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_opaque, shadows_disabled;
uniform sampler2D bruits : repeat_enable, filter_linear_mipmap; varying vec3 pw; uniform vec3 sombre = vec3(0.05, 0.42, 0.68); uniform vec3 clair = vec3(0.12, 0.66, 0.80); uniform vec3 ecume = vec3(0.85, 0.99, 1.0); uniform float plein = 0.88;
global uniform float gris; // l'Encre : le decor perd ses couleurs, pas ceux qui la visitent
vec3 sans_nom(vec3 c) { return mix(c, vec3(0.92, 0.90, 1.06) * (0.10 + 0.80 * dot(c, vec3(0.30, 0.55, 0.15))), gris); }
void vertex() { pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 a = pw.xz * 0.16 + vec2(TIME * 0.05, sin(TIME * 0.3 + pw.x * 0.2) * 0.03); float k = texture(bruits, a + texture(bruits, pw.xz * 0.05 - TIME * 0.01).rg * 0.15).a; float c = smoothstep(0.40, 0.55, k); float r = smoothstep(0.62, 0.66, k);
	float rive = smoothstep(0.55, 1.0, COLOR.r + 0.12 * sin(TIME * 1.2 + pw.x * 1.5)); vec3 e = mix(sombre, clair, c); e = mix(e, ecume, max(r * 0.75, step(0.62, rive + (k - 0.4) * 0.6)));
	ALBEDO = sans_nom(e); ALPHA = plein;
}
