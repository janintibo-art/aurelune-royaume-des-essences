extends Node3D
# montre des personnages : -- fichier.jpg nom[:pose:temps[:mine]] ... (tourne=angle, dist=metres)
func _ready() -> void:
	add_child(Ambiance.new()); var a := OS.get_cmdline_user_args(); var n := 0; var L: Array = []; var tour := 0.0; var dist := 0.0; var haut := 0.85; var ec := 1.15
	for s in a.slice(1):
		if s.begins_with("tourne="): tour = deg_to_rad(float(s.substr(7)))
		elif s.begins_with("dist="): dist = float(s.substr(5))
		elif s.begins_with("haut="): haut = float(s.substr(5))
		elif s.begins_with("ecart="): ec = float(s.substr(6))
		else: L.append(s)
	var sol := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); sol.mesh = pm; var sm := StandardMaterial3D.new(); sm.albedo_color = Color("#7cc65a"); sol.material_override = sm; add_child(sol)
	for s in L:
		var p: PackedStringArray = s.split(":"); var m := Modele.creer(p[0]); m.position.x = (n - (L.size() - 1) / 2.0) * ec; m.rotation.y = tour; add_child(m); n += 1
		var ap: AnimationPlayer = m.find_child("AnimationPlayer", true, false)
		if ap and p.size() > 1: ap.play(p[1]); ap.seek(float(p[2]) if p.size() > 2 else 0.0, true); ap.pause()
		if p.size() > 3: Modele.param(m, "mine", float(p[3]))
	var c := Camera3D.new(); c.fov = 32; add_child(c); var d := dist if dist > 0 else maxf(L.size() * 1.25, 3.0); c.look_at_from_position(Vector3(0, haut + d * 0.10, d), Vector3(0, haut, 0))
	for i in 12: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_jpg(a[0], 0.92); print("PHOTO"); get_tree().quit()
