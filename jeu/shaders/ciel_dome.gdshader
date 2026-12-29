shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled, skip_vertex_transform;
global uniform float gris; // l'Encre : le decor perd ses couleurs, pas ceux qui la visitent
vec3 sans_nom(vec3 c) { return mix(c, vec3(0.92, 0.90, 1.06) * (0.10 + 0.80 * dot(c, vec3(0.30, 0.55, 0.15))), gris); }
#include "res://shaders/ciel.gdshaderinc"
varying vec3 vm;
void vertex() { vm = VERTEX; VERTEX = mat3(VIEW_MATRIX) * VERTEX; }
void fragment() { ALBEDO = sans_nom(ciel(normalize(vm))); }
