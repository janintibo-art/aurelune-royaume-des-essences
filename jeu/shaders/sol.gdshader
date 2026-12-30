shader_type spatial;
render_mode diffuse_burley, specular_disabled;
#include "res://shaders/page.gdshaderinc"
global uniform float gris; // l'Encre : le decor perd ses couleurs, pas ceux qui la visitent
vec3 sans_nom(vec3 c) { return mix(c, vec3(0.92, 0.90, 1.06) * (0.10 + 0.80 * dot(c, vec3(0.30, 0.55, 0.15))), gris); }
#include "res://shaders/sol.gdshaderinc"
uniform float seuil = 0.46; uniform float doux = 0.05; uniform float bord = 0.0;
varying vec3 pw; varying vec3 nw;
void vertex() { pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = NORMAL; }
void fragment() {
	vec4 b = texture(bruits, pw.xz * 0.11); vec4 f = texture(bruits, pw.xz * 0.45); vec3 n = normalize(nw);
	vec3 c = couleur_herbe(pw) * (0.94 + 0.16 * f.b);
	// chemin de terre blonde, bord dechiquete, cailloux clairs
	float ch = smoothstep(0.46, 0.54, COLOR.r + (b.g - 0.5) * 0.45 + (f.b - 0.5) * 0.25); vec3 t = mix(vec3(0.46, 0.27, 0.12), vec3(0.62, 0.41, 0.20), b.r); vec4 g = texture(bruits, pw.xz * 0.20); t = mix(t, vec3(0.70, 0.55, 0.36), smoothstep(0.15, 0.11, g.a) * 0.55); t *= 1.0 - 0.18 * smoothstep(0.5, 0.75, ch) * (1.0 - smoothstep(0.75, 1.0, ch));
	c = mix(c, t, ch);
	// dallage du temple
	vec2 q = pw.xz / vec2(1.6, 1.2); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 fq = abs(fract(q) - 0.5); float h = fract(sin(dot(floor(q), vec2(12.9, 78.2))) * 43758.5); float j = smoothstep(0.455, 0.475, max(fq.x, fq.y) + (f.b - 0.5) * 0.03);
	vec3 d = mix(vec3(0.40, 0.36, 0.33), vec3(0.58, 0.51, 0.42), h) * (0.92 + 0.16 * f.g); d = mix(d, vec3(0.17, 0.14, 0.20), j); d = mix(d, couleur_herbe(pw), smoothstep(0.62, 0.70, b.r + (f.b - 0.5) * 0.3)); c = mix(c, d, smoothstep(0.45, 0.55, COLOR.g + (f.b - 0.5) * 0.2));
	// falaise en strates douces
	vec2 v = vec2(pw.x + pw.z, pw.y); float s = texture(bruits, v * vec2(0.02, 0.17)).g; float s2 = texture(bruits, v * vec2(0.07, 0.10)).r; vec3 r = mix(vec3(0.27, 0.19, 0.18), vec3(0.50, 0.37, 0.27), smoothstep(0.36, 0.60, s)); r = mix(r, vec3(0.22, 0.17, 0.25), smoothstep(0.55, 0.62, s2) * 0.6); r = mix(r, vec3(0.62, 0.48, 0.34), smoothstep(0.62, 0.70, s) * 0.6);
	c = mix(c, r, smoothstep(0.80, 0.70, n.y + (b.g - 0.5) * 0.22 + (f.b - 0.5) * 0.10)); c = mix(c, vec3(0.42, 0.36, 0.28), smoothstep(-0.55, -1.0, pw.y));
	if (COLOR.b > 0.012 && COLOR.b < 0.03) { // la lune : poussiere claire, petits crateres, sentiers tasses, craie bleutee
		float a = texture(bruits, pw.xz * 0.014).r; vec3 h = mix(vec3(0.42, 0.39, 0.62), vec3(0.62, 0.60, 0.76), smoothstep(0.32, 0.62, a + (b.g - 0.5) * 0.25)) * (0.95 + 0.10 * f.b);
		for (int k = 0; k < 2; k++) { float e = k == 0 ? 5.2 : 2.3; vec2 g2 = floor(pw.xz / e); vec2 al = fract(sin(vec2(dot(g2, vec2(127.1, 311.7)), dot(g2, vec2(269.5, 183.3)))) * 43758.5); vec2 o = (fract(pw.xz / e) - 0.30 - 0.40 * al) * e; float ra = e * (0.10 + 0.15 * al.x); float di = length(o) / ra; float la = step(0.45, al.y) * (1.0 - COLOR.g); float om = dot(normalize(o + 0.0001), vec2(0.6, 0.8));
			h = mix(h, h * (om > 0.0 ? 1.13 : 0.72), smoothstep(1.0, 0.86, di) * smoothstep(0.45, 0.80, di) * la); h = mix(h, h * vec3(0.84, 0.83, 0.92), smoothstep(0.86, 0.70, di) * la); h = mix(h, vec3(0.74, 0.72, 0.86), smoothstep(1.22, 1.06, di) * smoothstep(0.96, 1.04, di) * la * 0.7); }
		h = mix(h, mix(vec3(0.33, 0.27, 0.52), vec3(0.42, 0.35, 0.60), b.r), ch * 0.85); vec3 dl = mix(vec3(0.55, 0.53, 0.72), vec3(0.70, 0.67, 0.78), fract(sin(dot(floor(q), vec2(12.9, 78.2))) * 43758.5)); dl = mix(dl, vec3(0.80, 0.60, 0.28), j); h = mix(h, dl, smoothstep(0.45, 0.55, COLOR.g));
		vec3 fa = mix(vec3(0.32, 0.28, 0.54), vec3(0.50, 0.47, 0.70), smoothstep(0.30, 0.68, s)); fa = mix(fa, vec3(0.66, 0.63, 0.82), smoothstep(0.58, 0.72, s) * 0.6); fa = mix(fa, vec3(0.25, 0.21, 0.46), smoothstep(0.50, 0.66, s2) * 0.4); c = mix(h, fa, smoothstep(0.80, 0.70, n.y + (b.g - 0.5) * 0.18)); }
	if (COLOR.b > 0.03 && COLOR.b < 0.1) { // le pays du Bazar : herbe rousse, terre d'ocre, falaises orange
		float a = texture(bruits, pw.xz * 0.012).r; vec3 h = mix(vec3(0.52, 0.42, 0.10), vec3(0.74, 0.56, 0.16), smoothstep(0.35, 0.62, a)); h = mix(h, vec3(0.42, 0.44, 0.12), smoothstep(0.55, 0.72, b.g) * 0.6) * (0.94 + 0.16 * f.b);
		vec3 te = mix(vec3(0.62, 0.32, 0.14), vec3(0.78, 0.47, 0.22), b.r); te = mix(te, vec3(0.86, 0.66, 0.42), smoothstep(0.15, 0.11, g.a) * 0.5); h = mix(h, te, max(ch, smoothstep(0.58, 0.70, b.r + (f.b - 0.5) * 0.3) * 0.75)); h = mix(h, d, smoothstep(0.45, 0.55, COLOR.g));
		vec3 fa = mix(vec3(0.44, 0.16, 0.09), vec3(0.76, 0.38, 0.16), smoothstep(0.36, 0.60, s)); fa = mix(fa, vec3(0.90, 0.62, 0.34), smoothstep(0.60, 0.68, s) * 0.7); fa = mix(fa, vec3(0.36, 0.13, 0.18), smoothstep(0.55, 0.62, s2) * 0.5); c = mix(h, fa, smoothstep(0.82, 0.72, n.y + (b.g - 0.5) * 0.18)); }
	if (COLOR.b > 0.1 && COLOR.b < 0.145) { // la cote : sable blond, dunes d'herbe bleutee, sable mouille, falaises d'ardoise claire
		float a = texture(bruits, pw.xz * 0.016).r; vec2 on = pw.xz * vec2(0.9, 2.6) + (b.rg - 0.5) * 2.2; float ri = 0.5 + 0.5 * sin(on.x + on.y * 2.0); vec3 h = mix(vec3(0.74, 0.58, 0.36), vec3(0.88, 0.75, 0.52), smoothstep(0.30, 0.66, a + (b.g - 0.5) * 0.3)) * (0.93 + 0.07 * ri + 0.06 * f.b);
		vec3 he = mix(vec3(0.22, 0.46, 0.30), vec3(0.42, 0.60, 0.32), b.g); h = mix(h, he, smoothstep(0.50, 0.58, a + (b.r - 0.5) * 0.4) * smoothstep(0.25, 0.55, pw.y) * (1.0 - ch)); h = mix(h, vec3(0.66, 0.50, 0.33) * (0.94 + 0.12 * f.g), ch * 0.7);
		h = mix(h, vec3(0.50, 0.40, 0.30), smoothstep(0.10, -0.35, pw.y + (b.g - 0.5) * 0.3)); h = mix(h, vec3(0.16, 0.34, 0.38), smoothstep(-0.7, -1.7, pw.y)); vec3 dl = mix(vec3(0.42, 0.55, 0.58), vec3(0.62, 0.72, 0.70), fract(sin(dot(floor(q), vec2(12.9, 78.2))) * 43758.5)); dl = mix(dl, vec3(0.22, 0.32, 0.38), j); h = mix(h, dl, smoothstep(0.45, 0.55, COLOR.g));
		vec3 fa = mix(vec3(0.34, 0.38, 0.48), vec3(0.62, 0.64, 0.68), smoothstep(0.34, 0.64, s)); fa = mix(fa, vec3(0.84, 0.82, 0.76), smoothstep(0.60, 0.70, s) * 0.6); fa = mix(fa, vec3(0.24, 0.30, 0.38), smoothstep(0.52, 0.64, s2) * 0.5); fa = mix(fa, vec3(0.14, 0.30, 0.26), smoothstep(0.5, -0.4, pw.y + (b.r - 0.5)) * 0.7); c = mix(h, fa, smoothstep(0.80, 0.70, n.y + (b.g - 0.5) * 0.18)); }
	if (COLOR.b > 0.145 && COLOR.b < 0.2) { // le Temple des Marees : ecailles de nacre, filets d'or pale, ronds d'eau au centre (COLOR.r)
		vec2 e = pw.xz / vec2(1.5, 0.75); float li = floor(e.y); e.x += 0.5 * mod(li, 2.0); vec2 fe = fract(e) - vec2(0.5, 0.0); float he = fract(sin(dot(floor(e), vec2(12.9, 78.2))) * 43758.5); float ar = length(fe * vec2(1.0, 0.62)); float je = smoothstep(0.045, 0.02, abs(ar - 0.47));
		vec3 pl = mix(vec3(0.16, 0.34, 0.46), vec3(0.34, 0.56, 0.66), he * 0.6 + 0.4 * fract(e.y)) * (0.93 + 0.14 * f.g); pl = mix(pl, vec3(0.72, 0.62, 0.72), smoothstep(0.80, 0.86, he) * 0.7); pl = mix(pl, vec3(0.09, 0.20, 0.30), je * 0.8);
		float ta = smoothstep(0.42, 0.50, COLOR.r); pl = mix(pl, mix(vec3(0.74, 0.80, 0.84), vec3(0.86, 0.86, 0.88), f.b), ta * 0.85); pl = mix(pl, vec3(0.70, 0.56, 0.30), smoothstep(0.36, 0.42, COLOR.r) * (1.0 - smoothstep(0.50, 0.56, COLOR.r)));
		pl = mix(pl, vec3(0.06, 0.20, 0.30), smoothstep(-0.5, -1.4, pw.y)); vec3 mu = mix(vec3(0.10, 0.24, 0.36), vec3(0.22, 0.44, 0.54), smoothstep(0.35, 0.62, texture(bruits, vec2(pw.x + pw.z, pw.y * 1.6) * 0.05).g)); c = mix(pl, mu, smoothstep(0.80, 0.70, n.y)); }
	else if (COLOR.b > 0.5 && COLOR.b < 0.8) { // la Grande Reserve : vieilles planches et caisses
		float l = floor(pw.x / 0.62); float he = fract(sin(l * 91.7) * 4375.5); float z = pw.z + he * 5.0; float jo = max(smoothstep(0.455, 0.485, abs(fract(pw.x / 0.62) - 0.5)), smoothstep(0.490, 0.497, abs(fract(z / 4.2) - 0.5))); float ve = texture(bruits, vec2(pw.x * 0.9 + he, z * 0.07)).g;
		vec3 pl = mix(vec3(0.30, 0.18, 0.15), vec3(0.50, 0.32, 0.22), smoothstep(0.32, 0.64, ve) * 0.7 + he * 0.3); pl = mix(pl, vec3(0.11, 0.06, 0.09), jo * 0.85); pl = mix(pl, pl * vec3(0.70, 0.62, 0.95), smoothstep(0.55, 0.66, b.r)); pl = mix(pl, vec3(0.55, 0.18, 0.20), smoothstep(0.6, 1.0, COLOR.r) * 0.45);
		float my = abs(fract(pw.y / 0.8) - 0.5); vec3 mu = mix(vec3(0.17, 0.10, 0.13), vec3(0.36, 0.22, 0.18), fract(sin(floor(pw.y / 0.8) * 37.1) * 911.3)); mu = mix(mu, vec3(0.08, 0.04, 0.08), smoothstep(0.44, 0.48, my)); c = mix(pl, mu, smoothstep(0.80, 0.70, n.y)); }
	else if (COLOR.b > 0.5) { // l'interieur de l'Arbre-Mere : bois file, cernes, mousse
		float w = texture(bruits, pw.xz * vec2(0.05, 0.32)).g; vec3 pl = mix(vec3(0.26, 0.14, 0.10), vec3(0.46, 0.28, 0.17), smoothstep(0.34, 0.62, w + (f.b - 0.5) * 0.2)); pl = mix(pl, vec3(0.16, 0.08, 0.08), smoothstep(0.62, 0.68, texture(bruits, pw.xz * vec2(0.03, 0.22) + 0.4).r) * 0.7);
		pl = mix(pl, mix(vec3(0.08, 0.34, 0.24), vec3(0.18, 0.52, 0.30), f.g), smoothstep(0.54, 0.62, b.r + (f.b - 0.5) * 0.25)); vec3 mu = mix(vec3(0.13, 0.07, 0.09), vec3(0.34, 0.20, 0.15), smoothstep(0.35, 0.62, texture(bruits, vec2(pw.x + pw.z, pw.y * 0.18) * 0.16).g)); c = mix(pl, mu, smoothstep(0.80, 0.70, n.y)); }
	else if (COLOR.b > 0.36) { // la Bibliotheque : dalles couleur de nuit, filets d'or, tapis d'ivoire (COLOR.r)
		vec2 e = pw.xz / 1.9; vec2 fe = abs(fract(e) - 0.5); float he = fract(sin(dot(floor(e), vec2(12.9, 78.2))) * 43758.5); float je = smoothstep(0.470, 0.482, max(fe.x, fe.y)); vec3 pl = mix(vec3(0.15, 0.13, 0.32), vec3(0.22, 0.19, 0.43), he) * (0.93 + 0.14 * f.g); float et = step(0.82, he) * (1.0 - smoothstep(0.10, 0.13, fe.x + fe.y - 0.34 * abs(fe.x - fe.y))); pl = mix(pl, vec3(0.72, 0.54, 0.24), max(je * 0.75, et));
		float ta = smoothstep(0.42, 0.50, COLOR.r); vec3 tp = mix(vec3(0.74, 0.70, 0.76), vec3(0.82, 0.78, 0.80), f.b); pl = mix(pl, tp, ta); pl = mix(pl, vec3(0.62, 0.42, 0.20), smoothstep(0.36, 0.42, COLOR.r) * (1.0 - smoothstep(0.50, 0.56, COLOR.r)));
		float my = abs(fract(pw.y / 1.1) - 0.5); vec3 mu = mix(vec3(0.20, 0.17, 0.38), vec3(0.32, 0.28, 0.54), fract(sin(floor(pw.y / 1.1) * 37.1 + floor((pw.x + pw.z) / 1.7) * 11.3) * 911.3)); mu = mix(mu, vec3(0.10, 0.08, 0.22), smoothstep(0.45, 0.48, my)); c = mix(pl, mu, smoothstep(0.80, 0.70, n.y)); }
	else if (COLOR.b > 0.31) { // l'interieur du livre : grandes feuilles creme, lignes d'ecriture, coutures, marge rouge, tapis prune (COLOR.r)
		vec2 e = pw.xz / vec2(5.2, 7.0); vec2 fe = fract(e); float he = fract(sin(dot(floor(e), vec2(12.9, 78.2))) * 43758.5); vec3 pl = mix(vec3(0.80, 0.70, 0.56), vec3(0.90, 0.82, 0.68), he * 0.7 + 0.3 * f.g); float li = abs(fract(pw.z / 0.70) - 0.5); float mot = step(0.30, fract(sin(floor(pw.x / 0.55 + he * 9.0) * 17.3 + floor(pw.z / 0.70) * 91.7) * 4375.5));
		float dans = step(0.16, fe.x) * step(fe.x, 0.92) * step(0.08, fe.y) * step(fe.y, 0.92); pl = mix(pl, vec3(0.62, 0.52, 0.66), smoothstep(0.10, 0.06, li) * mot * dans * 0.42); pl = mix(pl, vec3(0.80, 0.36, 0.38), smoothstep(0.012, 0.006, abs(fe.x - 0.12)) * 0.6);
		float bo = min(min(fe.x, 1.0 - fe.x) * 5.2, min(fe.y, 1.0 - fe.y) * 7.0); pl = mix(pl, vec3(0.46, 0.30, 0.40), smoothstep(0.09, 0.03, bo) * 0.75); float ta = smoothstep(0.42, 0.50, COLOR.r); pl = mix(pl, mix(vec3(0.42, 0.22, 0.50), vec3(0.50, 0.28, 0.58), f.b), ta * 0.92); pl = mix(pl, vec3(0.88, 0.68, 0.30), smoothstep(0.36, 0.42, COLOR.r) * (1.0 - smoothstep(0.50, 0.56, COLOR.r)));
		pl = mix(pl, vec3(0.20, 0.12, 0.34), smoothstep(-0.35, -0.9, pw.y)); float my = abs(fract(pw.y / 0.34 + 0.1 * b.r) - 0.5); vec3 mu = mix(vec3(0.72, 0.60, 0.50), vec3(0.88, 0.79, 0.66), fract(sin(floor(pw.y / 0.34 + 0.1 * b.r) * 37.1) * 911.3)); mu = mix(mu, vec3(0.40, 0.26, 0.40), smoothstep(0.38, 0.48, my)); mu = mix(mu, vec3(0.20, 0.12, 0.34), smoothstep(-0.2, -1.0, pw.y)); c = mix(pl, mu, smoothstep(0.80, 0.70, n.y)); }
	else if (COLOR.b > 0.2) { // les mines : dalles de roche, givre en larges plaques, pierre tiedie autour des feux (COLOR.r)
		vec4 gr = texture(bruits, pw.xz * 0.035); vec2 e = pw.xz / vec2(2.3, 1.9) + (b.rg - 0.5) * 0.5; e.x += 0.5 * mod(floor(e.y), 2.0); vec2 fe = abs(fract(e) - 0.5); float he = fract(sin(dot(floor(e), vec2(12.9, 78.2))) * 43758.5); float je = smoothstep(0.440, 0.475, max(fe.x, fe.y));
		float chaud = smoothstep(0.0, 1.0, COLOR.r); vec3 pl = mix(vec3(0.17, 0.18, 0.29), vec3(0.23, 0.25, 0.37), he) * (0.92 + 0.16 * f.g); pl = mix(pl, vec3(0.10, 0.10, 0.19), je * 0.7);
		pl = mix(pl, vec3(0.42, 0.56, 0.74) * (0.94 + 0.12 * f.b), smoothstep(0.50, 0.60, gr.r + (f.b - 0.5) * 0.10 + (b.g - 0.5) * 0.14) * 0.8 * (1.0 - chaud)); pl = mix(pl, pl * vec3(1.9, 1.25, 0.80) + vec3(0.07, 0.03, 0.0), chaud);
		vec3 mu = mix(vec3(0.10, 0.10, 0.19), vec3(0.22, 0.23, 0.36), smoothstep(0.35, 0.62, texture(bruits, vec2(pw.x + pw.z, pw.y * 1.4) * 0.05).g)); c = mix(pl, mu, smoothstep(0.80, 0.70, n.y)); }
	ALBEDO = au_trait(sans_nom(c), pw); ROUGHNESS = 1.0;
}
#include "res://shaders/lumiere.gdshaderinc"
