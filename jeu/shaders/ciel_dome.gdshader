shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled, skip_vertex_transform;
#include "res://shaders/ciel.gdshaderinc"
varying vec3 vm;
void vertex() { vm = VERTEX; VERTEX = mat3(VIEW_MATRIX) * VERTEX; }
void fragment() { ALBEDO = ciel(normalize(vm)); }
