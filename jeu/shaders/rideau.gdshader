shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D bruits : repeat_enable, filter_linear_mipmap; uniform vec4 couleur : source_color = vec4(0.25, 0.10, 0.45, 1.0); uniform vec4 vif : source_color = vec4(1.0, 0.35, 0.6, 1.0); instance uniform float force = 1.0;
void fragment() {
	float n = texture(bruits, UV * vec2(4.0, 0.35) + vec2(0.0, TIME * 0.10)).g; float m = texture(bruits, UV * vec2(9.0, 0.5) + vec2(0.0, TIME * 0.22)).r; float v = n * 0.55 + m * 0.45; float h = 1.0 - UV.y; float k = v - h * 0.62 - 0.10;
	float a = smoothstep(0.0, 0.03, k); ALBEDO = mix(vif.rgb, mix(couleur.rgb, couleur.rgb * 0.35, smoothstep(0.1, 0.4, k)), smoothstep(0.02, 0.07, k)); ALPHA = a * (0.62 + 0.3 * smoothstep(0.1, 0.35, k)) * force * smoothstep(3.0, 9.0, -VERTEX.z); // jamais entre l'oeil et Haru
}
