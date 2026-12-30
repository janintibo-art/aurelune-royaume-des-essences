extends Node3D
# photographie les vingt-sept Lumignons dans leurs trois allures : images/lumignons.png (neuf par ligne, 128 px)
func _ready() -> void:
	var v := SubViewport.new(); v.size = Vector2i(256, 256); v.transparent_bg = true; v.msaa_3d = Viewport.MSAA_8X; v.own_world_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var l := DirectionalLight3D.new(); l.basis = Basis.looking_at(-Vector3(-0.5, 0.7, 0.8)); l.light_energy = 1.0; v.add_child(l); var w := WorldEnvironment.new(); w.environment = Environment.new(); w.environment.background_mode = Environment.BG_CLEAR_COLOR; w.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; w.environment.ambient_light_color = Color("#a9b9f2"); w.environment.ambient_light_energy = 0.8; v.add_child(w); var c := Camera3D.new(); c.fov = 22; v.add_child(c)
	var P := Image.create(1152, 1152, false, Image.FORMAT_RGBA8); var ks: Array = Lumi.L.keys()
	for f in 3:
		for i in ks.size():
			var m := Lumi.modele(ks[i], f); v.add_child(m); m.rotation.y = 0.30; var z: float = [2.25, 2.3, 2.45][f]; c.look_at_from_position(Vector3(0, 0.46, z), Vector3(0, 0.41, 0))
			for k in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw; var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.resize(128, 128, Image.INTERPOLATE_LANCZOS); P.blit_rect(im, Rect2i(0, 0, 128, 128), Vector2i((i % 9) * 128, (i / 9 + f * 3) * 128)); m.free()
	P.save_png("res://images/lumignons.png"); print("PHOTO lumignons"); get_tree().quit()
