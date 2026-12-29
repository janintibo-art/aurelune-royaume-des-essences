shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
instance uniform vec4 couleur : source_color = vec4(1.0, 0.4, 0.3, 1.0); instance uniform float plein = 0.0;   // cercle au sol : bord net, remplissage qui grandit
void fragment() { float r = length(UV - 0.5) * 2.0; float b = smoothstep(0.84, 0.88, r) * smoothstep(1.0, 0.97, r); float f = step(r, plein) * 0.45 * step(r, 0.97); ALBEDO = couleur.rgb; ALPHA = (max(b, f) + 0.10 * step(r, 0.97)) * couleur.a; }
