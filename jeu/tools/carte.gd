extends "res://tools/photo.gd"
# photographie le monde vu du ciel, nord en haut : images/carte.png et images/carte_racines.png, 6 points par metre
func _ready() -> void:
	Etat.fichier = "user://photo.json"; Etat.finesse = 1; j = load("res://jeu.tscn").instantiate(); add_child(j); await im(10); partie(["nilwen", "epee", "c_prairie", "pont", "s_elowen"]); j.joue = false; j.set_process(false); j.set_physics_process(false); j.heros.visible = false; j.nilwen.visible = false; j.hud.visible = false
	for n in j.pnj.values(): n.visible = false
	for n in j.batis.values(): n.visible = false
	for id: String in Regions.L: j.monde.attendre(id)
	for n in j.monde.noeuds.values(): _pres(n)
	j.camps.vider(); _pres(j); await cliche(Carnet.MONDE, "carte", ["val", "sylve", "bazar"]); j.ambiance.profil("racines", true); j.ambiance.env.ambient_light_energy = 1.1; await cliche(Carnet.DONJON, "carte_racines", ["racines"]); j.ambiance.profil("mines", true); j.ambiance.env.ambient_light_energy = 1.3; await cliche(Carnet.MINES, "carte_mines", ["mines"]); j.ambiance.profil("fourneau", true); j.ambiance.env.ambient_light_energy = 1.3; await cliche(Carnet.FOURNEAU, "carte_fourneau", ["fourneau"]); j.ambiance.profil("reserve", true); j.ambiance.env.ambient_light_energy = 1.3; await cliche(Carnet.RESERVE, "carte_reserve", ["reserve"]); j.ambiance.profil("lune", true); j.ambiance.env.ambient_light_energy = 1.0; await cliche(Carnet.LUNE, "carte_lune", ["lune"]); j.ambiance.profil("felure", true); j.ambiance.env.ambient_light_energy = 1.3; await cliche(Carnet.FELURE, "carte_felure", ["felure"]); j.ambiance.profil("cote", true); j.ambiance.env.ambient_light_energy = 0.9; await cliche(Carnet.COTE, "carte_cote", ["cote"]); j.ambiance.profil("abysse", true); j.ambiance.env.ambient_light_energy = 1.3; await cliche(Carnet.ABYSSE, "carte_abysse", ["abysse"]); j.ambiance.profil("ciel", true); j.ambiance.env.ambient_light_energy = 0.9; await cliche(Carnet.CIEL, "carte_ciel", ["ciel"]); j.ambiance.profil("livre", true); j.ambiance.env.ambient_light_energy = 1.0; await cliche(Carnet.LIVRE, "carte_livre", ["livre"]); get_tree().quit()
func _pres(n: Node) -> void:
	for g in n.find_children("*", "GeometryInstance3D", true, false): g.visibility_range_end_margin = 0.0; g.visibility_range_end = 5000.0
func cliche(R: Rect2, nom: String, L: Array) -> void: # « -- carte_lune » : seulement celle-la
	if not OS.get_cmdline_user_args().is_empty() and not nom in OS.get_cmdline_user_args(): return
	for k: String in j.monde.noeuds: j.monde.noeuds[k].visible = k in L; j.monde.noeuds[k].process_mode = PROCESS_MODE_INHERIT
	var v := SubViewport.new(); v.size = Vector2i(R.size * 6.0); v.msaa_3d = Viewport.MSAA_8X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = R.size.y; c.keep_aspect = Camera3D.KEEP_HEIGHT; c.far = 200; v.add_child(c); c.global_transform = Transform3D(Basis(Vector3.RIGHT, Vector3(0, 0, -1), Vector3.UP), Vector3(R.get_center().x, 90, R.get_center().y)); c.make_current()
	j.ambiance.env.background_mode = Environment.BG_COLOR; j.ambiance.env.background_color = Color("#fff3d2"); j.ambiance.env.fog_enabled = false; j.ambiance.env.volumetric_fog_enabled = false; await im(30); var i := v.get_texture().get_image(); i.convert(Image.FORMAT_RGBA8); var w := i.get_width(); var h := i.get_height()
	for y in h: # facon vieille carte : couleurs ramenees vers le papier, bords dechires
		for x in w:
			var q := i.get_pixel(x, y); var p := Color("#4a3560").lerp(Color("#fff3d2"), clampf(q.get_luminance() * 1.25, 0, 1)); var b := minf(minf(x, w - x), minf(y, h - y)) + 9.0 * sin(x * 0.045) + 6.0 * sin(y * 0.07 + 2.0) + 4.0 * sin(x * 0.17 + y * 0.13); q = q.lerp(p, 0.42).lerp(Color("#fff3d2"), smoothstep(70.0, 14.0, b) * 0.9); q.a = smoothstep(8.0, 13.0, b); i.set_pixel(x, y, q)
	i.save_png("res://images/%s.png" % nom); print("PHOTO ", nom); v.queue_free()
