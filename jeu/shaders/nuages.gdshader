shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D bruits : repeat_enable, filter_linear_mipmap; varying vec3 pw;
global uniform float gris;
void vertex() { pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { // une mer de coton, vue de tres haut : grosses bosses, ombres bleutees
	float a = texture(bruits, pw.xz * 0.008 + TIME * 0.0012).r; float b = texture(bruits, pw.xz * 0.026 - TIME * 0.002).g; float k = a * 0.65 + b * 0.35;
	vec3 c = mix(vec3(0.42, 0.55, 0.88), vec3(0.72, 0.82, 0.98), smoothstep(0.36, 0.50, k)); c = mix(c, vec3(0.98, 0.98, 1.0), smoothstep(0.50, 0.54, k));
	ALBEDO = mix(c, vec3(dot(c, vec3(0.30, 0.55, 0.15))), gris);
}
