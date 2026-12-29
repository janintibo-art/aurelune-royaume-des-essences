shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
varying float a;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float h = fract(sin(dot(o.xz, vec2(12.9, 78.2))) * 43758.5); float t = TIME * (0.4 + h * 0.5) + h * 40.0; o += vec3(sin(t) + 0.5 * sin(t * 2.3), 0.5 * sin(t * 1.4 + h * 9.0), cos(t * 0.8)) * 1.1; a = 0.15 + 0.85 * pow(max(0.0, sin(TIME * (1.0 + h) + h * 60.0)), 2.0);
	vec3 r = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z)); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + (r * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y), 1.0);
}
void fragment() { float d = length(UV - 0.5) * 2.0; ALBEDO = mix(vec3(0.55, 1.0, 0.55), vec3(1.0, 0.95, 0.6), smoothstep(0.5, 0.0, d)) * a * (smoothstep(1.0, 0.0, d) * 0.5 + smoothstep(0.35, 0.15, d)); }
