shader_type spatial;
render_mode diffuse_burley, specular_disabled, shadows_disabled;
uniform sampler2D trait : source_color, filter_linear_mipmap_anisotropic; uniform float seuil = 0.40; uniform float doux = 0.03; uniform float bord = 0.35;
instance uniform vec4 teinte : source_color = vec4(0.0); instance uniform float encre = 0.0; instance uniform float mine = 0.0;
void fragment() {
	vec4 t = texture(trait, vec2((clamp(UV.x, 0.01, 0.99) + floor(mine + 0.5)) * 0.25, UV.y)); vec3 c = mix(COLOR.rgb, t.rgb, t.a * step(0.5, COLOR.a));
	ALBEDO = mix(c, teinte.rgb, teinte.a * 0.4); ROUGHNESS = 1.0; EMISSION = teinte.rgb * teinte.a * 0.2;
}
#include "res://shaders/lumiere.gdshaderinc"
