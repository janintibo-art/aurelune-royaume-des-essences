extends "res://tools/photo.gd"
# temps de calcul de l'image a la taille des deux yeux d'un casque (vue de cote a cote 4128 x 2208), sans rien enregistrer
func _ready() -> void:
	Etat.fichier = "user://photo.json"; Etat.fichier_reglages = "user://essai_reglages.json"; j = load("res://jeu.tscn").instantiate(); add_child(j); await im(20); var sv := SubViewport.new(); sv.size = Vector2i(4128, 2208); sv.msaa_3d = Viewport.MSAA_4X; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(sv); var c := Camera3D.new(); c.fov = 90; sv.add_child(c); c.make_current(); RenderingServer.viewport_set_measure_render_time(sv.get_viewport_rid(), true); get_viewport().disable_3d = true
	for n in OS.get_cmdline_user_args():
		Etat.neuf(); await call("s_" + n); c.global_transform = j.cam.global_transform; await im(30); var g := 0.0; var p := 0.0
		for i in 60: await im(1); var x := RenderingServer.viewport_get_measured_render_time_gpu(sv.get_viewport_rid()); g += x / 60; p = maxf(p, x)
		print("BANC %s : %.1f ms en moyenne, %.1f au plus" % [n, g, p])
	get_tree().quit()
