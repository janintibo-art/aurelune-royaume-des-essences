uniform sampler2D nuages : repeat_enable, filter_linear_mipmap; uniform sampler2D bruits : repeat_enable, filter_linear_mipmap;
uniform vec3 bas : source_color = vec3(0.80, 0.95, 1.0); uniform vec3 milieu : source_color = vec3(0.36, 0.72, 0.98); uniform vec3 haut : source_color = vec3(0.10, 0.34, 0.82);
uniform vec3 clair : source_color = vec3(1.0, 0.99, 0.95); uniform vec3 ombre : source_color = vec3(0.60, 0.74, 0.95);
uniform float fente = 1.0;   // largeur de la felure de la lune
vec3 ciel(vec3 v) {
	float y = v.y; vec3 c = mix(bas, milieu, smoothstep(0.0, 0.28, y)); c = mix(c, haut, smoothstep(0.22, 0.95, y));
	// la lune felee, immense, visible en plein jour
	vec3 m = normalize(vec3(-0.34, 0.42, -0.84)); vec3 u = normalize(cross(vec3(0.0, 1.0, 0.0), m)); vec3 w = cross(m, u); vec2 p = vec2(dot(v, u), dot(v, w)) / 0.235; float r = length(p); float devant = step(0.0, dot(v, m));
	float cr = p.x + 0.16 * sin(p.y * 5.0) + 0.10 * sin(p.y * 13.0 + 1.0) - 0.08; float bn = texture(bruits, p * 0.22).r; float tr = texture(bruits, p * 0.30 + 0.3).a;
	float disque = smoothstep(1.0, 0.985, r) * devant; float fel = smoothstep(0.0, 0.03, abs(cr) - 0.055 * fente * (1.0 - 0.55 * abs(p.y)));
	fel = mix(1.0, fel, step(0.01, fente)); vec3 lu = mix(vec3(0.97, 0.98, 1.0), vec3(0.72, 0.84, 0.99), smoothstep(0.42, 0.62, bn)); lu = mix(vec3(0.70, 0.82, 0.98), lu, smoothstep(0.10, 0.16, tr)); lu = mix(lu, c, 0.22 + 0.30 * smoothstep(-0.5, 1.0, p.x * 0.7 - p.y * 0.5));
	c += vec3(0.55, 0.70, 0.85) * 0.22 * exp(-max(r - 1.0, 0.0) * 3.0) * devant * (1.0 - disque); c = mix(c, mix(vec3(0.13, 0.08, 0.30), lu, fel), disque);
	float ecl = 0.0; for (int i = 0; i < 5; i++) { vec2 q = vec2(0.10 + 0.17 * float(i % 3) - 0.12, -1.22 - 0.15 * float(i)); vec2 d2 = abs(p - q); ecl = max(ecl, smoothstep(0.012, 0.0, d2.x + d2.y * 0.6 - 0.055 + 0.007 * float(i))); } c = mix(c, vec3(0.92, 0.95, 1.0), ecl * devant * 0.8 * step(0.01, fente));
	// soleil doux derriere
	vec3 s = normalize(vec3(0.45, 0.62, 0.64)); float so = max(dot(v, s), 0.0); c += vec3(1.0, 0.86, 0.60) * (pow(so, 220.0) * 1.2 + pow(so, 14.0) * 0.16);
	float an = atan(v.x, v.z) / 6.2831853;
	for (int k = 0; k < 2; k++) { float f = float(k); vec2 q = vec2(an * (6.0 - 2.0 * f) + TIME * 0.00035 * (1.0 + f) + f * 0.37, 1.0 - (y - 0.005 + f * 0.06) / (0.46 - 0.10 * f)); if (q.y > 0.01 && q.y < 0.99) { vec4 n = textureLod(nuages, q, 0.0); vec3 cn = mix(ombre, clair, smoothstep(0.35, 0.72, n.r)); cn = mix(cn, bas, smoothstep(0.65, 1.0, q.y) * 0.65); c = mix(c, cn, n.a * (0.96 - 0.25 * f)); } }
	c = mix(c, bas, smoothstep(0.05, -0.02, y)); return c;
}
