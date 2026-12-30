shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 pw;
void vertex() { pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { // tout en bas, une page de cahier : lignes bleues, marge rouge, qui se perdent dans la brume
	float d = length(pw.xz - CAMERA_POSITION_WORLD.xz); float f = fwidth(pw.z) * 1.2; float l = smoothstep(0.10 + f, 0.05, abs(fract(pw.z / 6.0) - 0.5) * 6.0); float m = smoothstep(0.25 + fwidth(pw.x), 0.12, abs(pw.x - 936.0));
	vec3 c = vec3(0.955, 0.925, 0.86); c = mix(c, vec3(0.60, 0.72, 0.90), l * 0.75); c = mix(c, vec3(0.92, 0.50, 0.52), m * 0.8);
	ALBEDO = mix(c, vec3(0.965, 0.94, 0.885), smoothstep(40.0, 170.0, d));
}
