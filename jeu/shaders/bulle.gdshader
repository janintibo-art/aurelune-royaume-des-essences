shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
instance uniform vec4 couleur : source_color = vec4(0.7, 0.95, 0.4, 0.7);
void fragment() { // une bulle : presque rien au centre, un lisere vif au bord
	float r = 1.0 - max(dot(NORMAL, VIEW), 0.0); ALBEDO = couleur.rgb; ALPHA = couleur.a * (0.05 + 0.95 * pow(r, 2.6));
}
