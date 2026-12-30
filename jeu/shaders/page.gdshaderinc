// Les Pages Blanches : hors des ronds colories (x, z, rayon), le decor n'est qu'un dessin au crayon sur du papier.
global uniform mat4 encres_a; global uniform mat4 encres_b;
float colorie(vec3 p) {
	if (p.x < 880.0) return 1.0;
	float m = 1e3; float t = 1.3 * sin(p.x * 0.9 + p.z * 0.5) + 0.8 * sin(p.z * 1.7 - p.x * 0.6);
	for (int i = 0; i < 4; i++) { m = min(m, distance(p.xz, encres_a[i].xy) - encres_a[i].z); m = min(m, distance(p.xz, encres_b[i].xy) - encres_b[i].z); }
	return smoothstep(0.9, -0.3, m + t);
}
vec3 au_trait(vec3 c, vec3 p) {
	if (p.x < 880.0) return c;
	float l = dot(c, vec3(0.30, 0.55, 0.15)); vec3 w = mix(vec3(0.50, 0.47, 0.62), vec3(0.84, 0.82, 0.79), smoothstep(0.04, 0.55, l));
	float h = abs(fract((p.x + p.z * 0.8 + p.y * 1.3) * 1.9) - 0.5); w = mix(w, w * vec3(0.80, 0.78, 0.88), smoothstep(0.10, 0.04, h) * smoothstep(0.40, 0.16, l)); // hachures dans les tons sombres
	return mix(w, c, colorie(p));
}
