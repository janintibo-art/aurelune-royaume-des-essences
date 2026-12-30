extends Node3D
# photographie les visages pour les dialogues : images/p_nom.png
func _ready() -> void:
	var v := SubViewport.new(); v.size = Vector2i(384, 384); v.transparent_bg = true; v.msaa_3d = Viewport.MSAA_8X; v.own_world_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var l := DirectionalLight3D.new(); l.basis = Basis.looking_at(-Vector3(-0.5, 0.7, 0.8)); l.light_energy = 1.0; v.add_child(l); var w := WorldEnvironment.new(); w.environment = Environment.new(); w.environment.background_mode = Environment.BG_CLEAR_COLOR; w.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; w.environment.ambient_light_color = Color("#a9b9f2"); w.environment.ambient_light_energy = 0.8; v.add_child(w); var c := Camera3D.new(); c.fov = 22; v.add_child(c)
	for q: Array in [["haru", 1.35, 1.9], ["nilwen", 1.44, 1.85], ["dagna", 1.10, 1.95], ["pik", 1.00, 2.5], ["orwen", 1.60, 1.9], ["tilia", 1.44, 1.9], ["elowen", 1.44, 1.95], ["fenn", 1.02, 1.8], ["torvald", 1.13, 2.15], ["mirza", 1.10, 1.95], ["pepin", 0.93, 1.95], ["ambrine", 1.10, 1.95], ["mamie", 1.10, 1.95], ["babiole", 0.80, 2.2], ["grumo", 1.33, 2.4], ["poisse", 0.95, 2.4], ["commissaire", 2.75, 4.2], ["ourlet", 1.02, 2.3], ["zita", 0.67, 2.2], ["pomme", 0.93, 2.7], ["virgule", 0.85, 2.3], ["tic", 0.74, 2.5], ["toc", 0.74, 2.5], ["brume", 1.0, 2.5], ["sorel", 1.36, 1.9], ["papi", 1.36, 1.9], ["bouee", 1.05, 2.3], ["nacre", 1.0, 2.2], ["clapot", 0.74, 2.3], ["sel", 1.05, 2.2], ["bobine", 0.93, 2.6], ["ravel", 1.09, 2.4], ["duvet", 0.72, 2.4], ["gribouille", 1.30, 2.0], ["ebauche", 1.48, 1.95], ["pate", 0.76, 2.8], ["point", 1.75, 6.6]]:
		var m := Modele.creer(q[0] if q[0] != "point" else "point_final"); v.add_child(m); m.rotation.y = 0.30; c.look_at_from_position(Vector3(0, q[1] + 0.03, q[2]), Vector3(0, q[1], 0))
		for i in 8: await get_tree().process_frame
		v.get_texture().get_image().save_png("res://images/p_%s.png" % q[0]); m.free()
	print("PHOTO"); get_tree().quit()
