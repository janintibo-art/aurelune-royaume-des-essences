shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
instance uniform float plein = 1.0;
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { vec2 b = min(UV, 1.0 - UV) * vec2(11.0, 1.0); float bord = step(min(b.x, b.y), 0.16); vec3 c = UV.x < plein ? mix(vec3(0.95, 0.25, 0.25), vec3(0.35, 0.85, 0.35), smoothstep(0.2, 0.7, plein)) : vec3(0.18, 0.12, 0.28); ALBEDO = mix(c, vec3(0.08, 0.05, 0.16), bord); }
