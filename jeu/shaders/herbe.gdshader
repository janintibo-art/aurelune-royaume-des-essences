shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
#include "res://shaders/page.gdshaderinc"
global uniform float gris; // l'Encre : le decor perd ses couleurs, pas ceux qui la visitent
vec3 sans_nom(vec3 c) { return mix(c, vec3(0.92, 0.90, 1.06) * (0.10 + 0.80 * dot(c, vec3(0.30, 0.55, 0.15))), gris); }
#include "res://shaders/sol.gdshaderinc"
uniform float seuil = 0.40; uniform float doux = 0.12; uniform float bord = 0.0;
varying vec3 pc; varying float h;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; pc = o; h = COLOR.r; float t = TIME * 1.5 + o.x * 0.30 + o.z * 0.22; vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 v = vec2(sin(t) + 0.4 * sin(t * 2.7), cos(t * 0.7)) * 0.10 * VERTEX.y; vec2 e = w.xz - heros.xz; float k = smoothstep(0.75, 0.1, length(e)) * step(abs(w.y - heros.y), 1.0); v += normalize(e + 0.001) * k * 0.28 * step(0.02, VERTEX.y);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w + vec3(v.x, -k * VERTEX.y * 0.5, v.y), 1.0)).xyz; NORMAL = normalize(vec3(0.0, 1.0, 0.0));
}
void fragment() { ALBEDO = au_trait(sans_nom(couleur_herbe(pc) * mix(0.86, 1.28, smoothstep(0.2, 1.0, h))), pc); NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); ROUGHNESS = 1.0; }
#include "res://shaders/lumiere.gdshaderinc"
