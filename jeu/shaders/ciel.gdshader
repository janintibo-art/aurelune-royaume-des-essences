shader_type sky;
global uniform float gris; // l'Encre : le decor perd ses couleurs, pas ceux qui la visitent
vec3 sans_nom(vec3 c) { return mix(c, vec3(0.92, 0.90, 1.06) * (0.10 + 0.80 * dot(c, vec3(0.30, 0.55, 0.15))), gris); }
#include "res://shaders/ciel.gdshaderinc"
void sky() { COLOR = sans_nom(AT_CUBEMAP_PASS ? mix(bas, milieu, smoothstep(-0.2, 0.7, EYEDIR.y)) : ciel(EYEDIR)); }
