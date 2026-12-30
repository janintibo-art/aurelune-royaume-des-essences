shader_type spatial;
render_mode diffuse_burley, specular_disabled;
uniform float seuil = 0.50; uniform float doux = 0.03; uniform float bord = 0.45; uniform float lueur = 0.0; uniform float grain = 0.0; uniform sampler2D bruits : repeat_enable, filter_linear_mipmap;
instance uniform vec4 teinte : source_color = vec4(0.0);      // essence posee, coup recu : couleur et force
instance uniform float encre = 0.0;                          // possede : le bas du corps noircit
#include "res://shaders/page.gdshaderinc"
global uniform float gris; // l'Encre : le decor perd ses couleurs, pas ceux qui la visitent
vec3 sans_nom(vec3 c) { return mix(c, vec3(0.92, 0.90, 1.06) * (0.10 + 0.80 * dot(c, vec3(0.30, 0.55, 0.15))), gris); }
varying vec3 pl;
varying vec3 pw;
void vertex() { pl = VERTEX; pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = COLOR.rgb; c = mix(c, vec3(0.055, 0.03, 0.10), encre * 0.85 * smoothstep(0.9, 0.1, pl.y + 0.08 * sin(pl.x * 22.0 + TIME * 2.0) + 0.08 * sin(pl.z * 19.0 - TIME * 1.6)));
	if (grain > 0.0) { vec2 q = vec2(pw.x + pw.z * 0.7, pw.y * 1.6 + (pw.x - pw.z) * 0.25); vec4 b = texture(bruits, q * 0.16); float s = texture(bruits, q * vec2(0.035, 0.30)).g; c *= 1.0 + grain * ((b.g - 0.5) * 0.9 + (s - 0.5) * 0.8 - 0.30 * smoothstep(0.62, 0.70, b.b)); c = mix(c, c * vec3(0.72, 0.70, 0.92), grain * 0.9 * smoothstep(0.55, 0.62, b.r)); }
	if (grain > 0.0) c = au_trait(sans_nom(c), pw);
	float r = 1.0 - max(dot(NORMAL, VIEW), 0.0);
	ALBEDO = mix(c, teinte.rgb, teinte.a * (0.25 + 0.75 * r)); ROUGHNESS = 1.0; EMISSION = c * lueur + teinte.rgb * teinte.a * (0.15 + 0.9 * r * r);
}
#include "res://shaders/lumiere.gdshaderinc"
