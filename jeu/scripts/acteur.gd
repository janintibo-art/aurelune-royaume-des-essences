class_name Acteur extends Node3D
# Un personnage anime : modele, poses, objets tenus, clignement des yeux
const BOUCLES := ["repos", "marche", "course", "garde", "chute", "parle", "joie"]
var modele: Node3D; var ap: AnimationPlayer; var sk: Skeleton3D; var pose := ""; var humeur := 0.0; var cligne := 2.0; var mailles: Array[MeshInstance3D] = []
func _init(nom: String) -> void:
	modele = Modele.creer(nom); add_child(modele); ap = modele.find_child("AnimationPlayer", true, false); sk = modele.find_child("Skeleton3D", true, false); mailles = Modele.maillages(modele); if Etat.finesse < 2: for w in mailles: w.visibility_range_end = [36.0, 48.0][Etat.finesse]
	cligne = randf_range(1, 4)
	for b: String in BOUCLES: ap.get_animation(b).loop_mode = Animation.LOOP_LINEAR
	jouer("repos")
func jouer(n: String, vitesse := 1.0, fondu := 0.12, encore := false) -> void:
	if n == pose and not encore: ap.speed_scale = vitesse; return
	pose = n; ap.speed_scale = vitesse
	if encore: ap.stop(true)
	ap.play(n, fondu)
func tenir(nom: String, os: String, p := Vector3.ZERO, r := Vector3.ZERO) -> Node3D:
	var a := BoneAttachment3D.new(); a.bone_name = os; sk.add_child(a); var m := Modele.creer(nom); m.position = p; m.rotation = r; a.add_child(m); return m
func param(p: String, v: Variant) -> void:
	for m in mailles: m.set_instance_shader_parameter(p, v)
func eclairer(c: Color, d := 0.16) -> void: param("teinte", c); create_tween().tween_callback(func() -> void: param("teinte", teinte)).set_delay(d)
var teinte := Color(0, 0, 0, 0)
func teindre(c: Color) -> void: teinte = c; param("teinte", c)
func mine(m: float) -> void: humeur = m; param("mine", m)
func _process(dt: float) -> void:
	cligne -= dt
	if cligne < 0.0 and humeur == 0.0: param("mine", 1.0); cligne = randf_range(2.0, 5.0); create_tween().tween_callback(func() -> void: param("mine", humeur)).set_delay(0.11)
