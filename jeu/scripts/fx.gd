class_name Fx extends RefCounted
# Eclats, poussieres, chiffres : tout disparait tout seul
static var petits := {}
static func _maille(n: String) -> Mesh:
	if not petits.has(n): petits[n] = Modele.maillage(n, false)
	return petits[n]
static func gerbe(ou: Node, p: Vector3, c: Color, n := 14, v := 4.0, taille := 0.09, duree := 0.5, grav := -9.0) -> void:
	if not ou.is_inside_tree(): return
	var g := CPUParticles3D.new(); g.one_shot = true; g.explosiveness = 1.0; g.amount = n; g.lifetime = duree; g.direction = Vector3.UP; g.spread = 85; g.initial_velocity_min = v * 0.4; g.initial_velocity_max = v; g.gravity = Vector3(0, grav, 0); g.damping_min = 2; g.damping_max = 4; g.scale_amount_min = 0.5; g.scale_amount_max = 1.3
	var k := Curve.new(); k.add_point(Vector2(0, 1)); k.add_point(Vector2(1, 0)); g.scale_amount_curve = k; var s := SphereMesh.new(); s.radius = taille; s.height = taille * 2; s.radial_segments = 8; s.rings = 4; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = c; s.material = m; g.mesh = s; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ou.add_child(g); g.global_position = p; g.emitting = true; ou.get_tree().create_timer(duree + 0.3, false).timeout.connect(g.queue_free)
static func eclair(ou: Node, p: Vector3, c: Color, t := 0.6) -> void: # etoile d'impact
	if not ou.is_inside_tree(): return
	var m := MeshInstance3D.new(); var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var n := 7
	for i in n: var a := TAU * i / n + randf() * 0.3; var r := randf_range(0.6, 1.0); im.surface_add_vertex(Vector3(cos(a), sin(a), 0) * r); im.surface_add_vertex(Vector3(cos(a + 0.35), sin(a + 0.35), 0) * 0.28); im.surface_add_vertex(Vector3(cos(a - 0.35), sin(a - 0.35), 0) * 0.28)
	for i in n: im.surface_add_vertex(Vector3.ZERO); im.surface_add_vertex(Vector3(cos(TAU * i / n), sin(TAU * i / n), 0) * 0.34); im.surface_add_vertex(Vector3(cos(TAU * (i + 1) / n), sin(TAU * (i + 1) / n), 0) * 0.34)
	im.surface_end(); m.mesh = im; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.albedo_color = c; ma.cull_mode = BaseMaterial3D.CULL_DISABLED; ma.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; ma.billboard_keep_scale = true; ma.no_depth_test = true; m.material_override = ma; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ou.add_child(m); m.global_position = p; m.scale = Vector3.ONE * t * 0.4
	var w := m.create_tween(); w.tween_property(m, "scale", Vector3.ONE * t, 0.06); w.tween_property(m, "scale", Vector3.ONE * 0.01, 0.12); w.tween_callback(m.queue_free)
static func chiffre(ou: Node, p: Vector3, t: String, c: Color, g := 1.0) -> void:
	if not ou.is_inside_tree(): return
	var l := Label3D.new(); l.text = t; l.modulate = c; l.outline_modulate = Color(0.12, 0.05, 0.16); l.font_size = 72; l.outline_size = 22; l.pixel_size = 0.0055 * g; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.render_priority = 5; l.outline_render_priority = 4; ou.add_child(l); l.global_position = p + Vector3(randf_range(-0.3, 0.3), 0.2, 0)
	var w := l.create_tween(); w.tween_property(l, "global_position", l.global_position + Vector3.UP * 0.7, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); w.tween_interval(0.25); w.tween_property(l, "modulate:a", 0.0, 0.2); w.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.2); w.tween_callback(l.queue_free)
static func cercle(ou: Node, p: Vector3, r: float, c: Color) -> MeshInstance3D: # cercle au sol
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2.ONE * 2.0; m.mesh = q; var ma := ShaderMaterial.new(); ma.shader = load("res://shaders/anneau.gdshader"); m.material_override = ma; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ou.add_child(m); m.global_position = p + Vector3.UP * 0.08; m.scale = Vector3(r, 1, r); m.set_instance_shader_parameter("couleur", c); return m
static func onde(ou: Node, p: Vector3, r: float, c: Color, d := 0.35) -> void:
	var m := cercle(ou, p, 0.2, c); var w := m.create_tween(); w.tween_property(m, "scale", Vector3(r, 1, r), d).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); w.parallel().tween_method(func(a: float) -> void: m.set_instance_shader_parameter("couleur", Color(c, a)), 1.0, 0.0, d); w.tween_callback(m.queue_free)
static func arc_lame(ou: Node3D, c: Color, a0: float, a1: float, h0: float, h1: float, r := 1.75, d := 0.16) -> void: # trainee de l'epee, autour du heros
	var m := MeshInstance3D.new(); var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := 18
	for i in n + 1:
		var t := float(i) / n; var a := lerpf(a0, a1, t); var h := lerpf(h0, h1, t); var e := sin(PI * minf(1.0, t * 0.75 + 0.02)); im.surface_set_color(Color(c, t * 0.85)); im.surface_add_vertex(Vector3(sin(a) * r, h, cos(a) * r)); im.surface_set_color(Color(1, 1, 1, t * 0.55)); im.surface_add_vertex(Vector3(sin(a) * (r - 0.75 * e), h, cos(a) * (r - 0.75 * e)))
	im.surface_end(); m.mesh = im; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.vertex_color_use_as_albedo = true; ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ma.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = ma; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ou.add_child(m)
	var w := m.create_tween(); w.tween_interval(d * 0.5); w.tween_property(ma, "albedo_color:a", 0.0, d); w.tween_callback(m.queue_free)
