shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
uniform sampler2D forme : source_color, filter_linear_mipmap; uniform float seuil = 0.46; uniform float doux = 0.07; uniform float bord = 0.10; uniform float vent = 1.0;
#include "res://shaders/page.gdshaderinc"
varying vec3 pf;
global uniform float gris; // l'Encre : le decor perd ses couleurs, pas ceux qui la visitent
vec3 sans_nom(vec3 c) { return mix(c, vec3(0.92, 0.90, 1.06) * (0.10 + 0.80 * dot(c, vec3(0.30, 0.55, 0.15))), gris); }
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; pf = w; float t = TIME * 1.3 + w.x * 0.35 + w.z * 0.27;
	VERTEX += vec3(sin(t) + 0.5 * sin(t * 2.7 + w.y * 2.0), 0.35 * sin(t * 1.9 + w.y), cos(t * 0.8)) * 0.045 * vent; VERTEX.xz += (UV - 0.5) * 0.10 * sin(TIME * 3.1 + w.x * 3.0 + w.y * 2.0) * vent;
}
void fragment() {
	vec4 f = texture(forme, UV); vec3 n = NORMAL; if (!FRONT_FACING) NORMAL = -n; NORMAL = normalize(n);
	vec3 co = au_trait(COLOR.rgb, pf); ALBEDO = sans_nom(co * mix(0.80, 1.06, f.r)); ALPHA = f.a; ALPHA_SCISSOR_THRESHOLD = 0.42; ROUGHNESS = 1.0; BACKLIGHT = co * 0.25;
}
#include "res://shaders/lumiere.gdshaderinc"
