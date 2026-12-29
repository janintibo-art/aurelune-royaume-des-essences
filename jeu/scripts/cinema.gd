class_name Cinema extends Node3D
# L'ouverture : l'atelier du grand-pere, l'encre qui coule vers le haut, la chute vers Aurelune. Rien ne bouge la tete dans le casque.
const LIEU := Vector3(0, 500, 900); const CIEL := Vector3(4, 128, 26)
# duree, camera de / vers, regard de / vers, focale, texte, ce qui commence
const PLANS := [
	[7.0, Vector3(2.3, 2.15, 2.0), Vector3(1.55, 1.8, 1.35), Vector3(-0.3, 1.0, -1.3), Vector3(-0.1, 1.0, -1.4), 58.0, "Dans notre monde, un soir de pluie. L'atelier de reliure de son grand-père.", ""],
	[6.0, Vector3(-0.95, 1.75, -0.65), Vector3(-0.55, 1.50, -0.95), Vector3(0.05, 0.82, -1.45), Vector3(0.05, 0.84, -1.48), 46.0, "Haru recolle la dernière page d'un livre très ancien. Un livre sans titre.", "page"],
	[4.8, Vector3(0.62, 1.28, -2.02), Vector3(0.40, 1.30, -1.86), Vector3(-0.02, 1.24, -0.72), Vector3(-0.02, 1.26, -0.72), 38.0, "« Au-re-lune... Drôle de nom, pour un royaume. »", "lit"],
	[6.0, Vector3(-1.35, 1.05, -0.75), Vector3(-1.10, 1.42, -0.70), Vector3(0, 1.05, -1.45), Vector3(0, 1.45, -1.40), 50.0, "L'encre se met à couler. Vers le haut.", "encre"],
	[5.2, Vector3(1.95, 1.65, 0.95), Vector3(1.25, 1.35, 0.10), Vector3(0, 1.15, -1.2), Vector3(0, 0.95, -1.4), 56.0, "Et le livre l'avale.", "avale"],
	[6.5, Vector3(0.3, -1.35, 3.7), Vector3(0.1, -1.6, 3.2), Vector3(-0.7, 0.75, -0.2), Vector3(-0.9, 0.6, -0.7), 60.0, "Là-haut, une lune fêlée.", "ciel"],
	[6.0, Vector3(1.6, 3.4, 3.0), Vector3(1.0, 4.4, 2.2), Vector3(0, 0.1, -0.6), Vector3(0, -0.4, -0.8), 62.0, "En bas, un pays qui n'est sur aucune carte.", "chute"]]
const EPILOGUE := [
	[6.5, Vector3(2.3, 2.15, 2.0), Vector3(1.7, 1.85, 1.5), Vector3(-0.3, 1.0, -1.3), Vector3(-0.1, 1.0, -1.2), 58.0, "Dans notre monde, il pleut toujours. Il ne s'est passé qu'une heure.", ""],
	[6.0, Vector3(1.5, 1.45, 0.9), Vector3(1.25, 1.42, 0.7), Vector3(-0.2, 1.05, -0.7), Vector3(-0.25, 1.05, -0.7), 48.0, "« Tu t'es encore endormi sur un livre, toi. »", "papi"],
	[7.0, Vector3(-1.45, 1.40, -1.15), Vector3(-1.25, 1.38, -1.12), Vector3(0.0, 1.12, -0.6), Vector3(0.0, 1.14, -0.6), 44.0, "« Papi... Sorel va bien. Il range encore par couleur. »", "haru"],
	[8.0, Vector3(0.75, 1.35, 0.75), Vector3(0.45, 1.33, 0.50), Vector3(-0.75, 1.18, -0.25), Vector3(-0.75, 1.20, -0.25), 40.0, "Le vieil homme n'a rien dit, longtemps. Puis il a ri, comme un garçon de seize ans.", "rit"],
	[7.5, Vector3(1.4, 1.65, 0.6), Vector3(1.8, 1.95, 1.6), Vector3(0, 0.95, -1.2), Vector3(-0.2, 1.0, -1.1), 54.0, "Sur la table, le livre est resté ouvert. Avec un marque-page, on ne perd plus la page.", "ouvert"]]
var plans: Array = PLANS; var epilogue := false; var papi: Acteur
var jeu; var fin: Callable; var k := -1; var t := 0.0; var T := 0.0; var salle: Node3D; var haru: Acteur; var livre: Node3D; var page: Node3D; var lampe: OmniLight3D; var lueur: OmniLight3D; var encre: CPUParticles3D; var vole: Array[Node3D] = []; var demande := 0.0; var fini := false; var texte := ""; var ciel := false; var vent: CPUParticles3D; var brume := []
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; salle = Node3D.new(); add_child(salle); salle.position = LIEU; salle.add_child(Modele.creer("atelier")); livre = Modele.creer("livre"); salle.add_child(livre); livre.position = Vector3(0, 0.80, -1.45); page = Modele.creer("page"); salle.add_child(page); page.position = Vector3(0.18, 0.98, -1.12); page.rotation = Vector3(0.5, 0.3, 0)
	haru = Acteur.new("haru"); add_child(haru); haru.position = LIEU + Vector3(0, 0, -0.66); haru.rotation.y = PI
	lampe = _lum(Vector3(0.62, 1.18, -1.55), Color("#ffc67a"), 1.5, 5.5); lueur = _lum(Vector3(0, 1.15, -1.45), Color("#9a7cff"), 0.0, 5.0)
	encre = _grains(Color("#2b1550"), 130, 0.022, 2.4, Vector3(0, 0.9, 0)); encre.position = Vector3(0, 0.90, -1.45); encre.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; encre.emission_box_extents = Vector3(0.26, 0.01, 0.18); encre.initial_velocity_min = 0.2; encre.initial_velocity_max = 0.7; salle.add_child(encre)
	for i in 9: var p := Modele.creer("page"); salle.add_child(p); p.visible = false; vole.append(p)
	if epilogue: # une heure plus tard : la page est recollee, et quelqu'un est monte voir
		plans = EPILOGUE; page.position = Vector3(0.16, 0.885, -1.46); page.rotation = Vector3(0, 0, -0.10); papi = Acteur.new("papi"); add_child(papi); papi.position = LIEU + Vector3(-0.85, 0, -0.25); papi.rotation.y = 1.9; haru.rotation.y = PI
	jeu.ambiance.profil("atelier", true); Sons.musique("atelier"); jeu.hud.noir = 1.0; suivant()
func _lum(p: Vector3, c: Color, f: float, r: float) -> OmniLight3D: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = f; l.omni_range = r; l.omni_attenuation = 0.8; l.position = p; salle.add_child(l); return l
func _grains(c: Color, n: int, r: float, vie: float, g: Vector3) -> CPUParticles3D:
	var q := CPUParticles3D.new(); q.amount = n; q.lifetime = vie; q.gravity = g; q.emitting = false; q.direction = Vector3.UP; q.spread = 12.0; q.scale_amount_min = 0.4; q.scale_amount_max = 1.4; var s := SphereMesh.new(); s.radius = r; s.height = r * 2.4; s.radial_segments = 14; s.rings = 7; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = c; m.disable_fog = true; s.material = m; q.mesh = s; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return q
func passer() -> void: # il faut le demander deux fois
	if demande > 0.0 and T > 0.4: _finir(true)
	else: demande = 3.0
func suivant() -> void:
	k += 1; t = 0.0
	if k >= plans.size(): _finir(false); return
	var p: Array = plans[k]; texte = p[6]
	match p[7]:
		"page": page.create_tween().tween_property(page, "position", Vector3(0.16, 0.885, -1.46), 3.2).set_trans(Tween.TRANS_SINE).set_delay(1.0); page.create_tween().tween_property(page, "rotation", Vector3(0, 0, -0.10), 3.2).set_trans(Tween.TRANS_SINE).set_delay(1.0); create_tween().tween_callback(Sons.jouer.bind("mot", LIEU)).set_delay(4.1); create_tween().tween_property(lueur, "light_energy", 0.35, 1.2).set_delay(4.2)
		"papi": haru.create_tween().tween_property(haru, "rotation:y", -1.0, 1.0).set_delay(1.4); papi.jouer("parle"); Sons.jouer("tinte", LIEU, 0.4)
		"haru": haru.jouer("parle"); haru.mine(2); papi.jouer("repos")
		"rit": haru.jouer("repos"); create_tween().tween_callback(func() -> void: papi.jouer("joie"); papi.mine(2); Sons.jouer("tinte", LIEU, 0.5)).set_delay(3.6)
		"ouvert": papi.jouer("repos"); haru.jouer("repos"); create_tween().tween_property(lueur, "light_energy", 1.3, 3.0); create_tween().tween_callback(jeu.hud.fondu.bind(1.0)).set_delay(6.6)
		"lit": haru.jouer("parle"); Sons.jouer("tinte", LIEU, 0.6)
		"encre": haru.jouer("garde"); encre.emitting = true; Sons.jouer("encre", LIEU); Sons.jouer("ronce", LIEU, 0.35, 0.6); create_tween().tween_property(lueur, "light_energy", 1.6, 4.0); create_tween().tween_property(lampe, "light_energy", 0.5, 4.5)
		"avale":
			haru.jouer("chute", 1.2, 0.3); haru.mine(1); Sons.jouer("porte", LIEU, 0.8); Sons.jouer("magie", LIEU); var w := haru.create_tween(); w.tween_property(haru, "position", LIEU + Vector3(0, 0.45, -0.75), 2.6).set_trans(Tween.TRANS_SINE); w.tween_property(haru, "position", LIEU + Vector3(0, 0.95, -1.45), 1.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			var x := haru.create_tween(); x.tween_interval(2.6); x.tween_callback(Sons.jouer.bind("croissant", LIEU)); x.tween_property(haru, "scale", Vector3.ONE * 0.02, 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); create_tween().tween_property(lueur, "light_energy", 4.0, 4.2); create_tween().tween_callback(jeu.hud.fondu.bind(1.0)).set_delay(4.5)
		"ciel": _ciel()
		"chute": create_tween().tween_callback(jeu.hud.fondu.bind(1.0)).set_delay(5.2)
func _ciel() -> void:
	ciel = true; salle.visible = false; jeu.ambiance.profil("val", true); jeu.monde.voir(Vector3(0, 0, 0)); jeu.ambiance.env.fog_density = 0.5; haru.scale = Vector3.ONE; haru.position = CIEL; haru.jouer("chute", 1.0, 0.0); haru.mine(1); haru.rotation = Vector3(-0.9, 0.5, 0.3); jeu.hud.fondu(0.0); Sons.musique("chute"); Sons.jouer("esquive", CIEL, 0.9, 0.5)
	vent = _grains(Color(1, 1, 1), 70, 0.018, 1.1, Vector3.ZERO); vent.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; vent.emission_box_extents = Vector3(9, 1, 9); vent.initial_velocity_min = 16.0; vent.initial_velocity_max = 26.0; vent.spread = 1.0; add_child(vent); vent.position = CIEL + Vector3.DOWN * 11; vent.emitting = true
	for i in vole.size(): vole[i].reparent(self); vole[i].visible = true
func camera() -> Transform3D: # pour l'ecran
	var p: Array = plans[clampi(k, 0, plans.size() - 1)]; var u := smoothstep(0.0, 1.0, clampf(t / float(p[0]), 0, 1)); var o := CIEL if ciel else LIEU; var c: Vector3 = p[1].lerp(p[2], u) + o; var v: Vector3 = p[3].lerp(p[4], u) + o; if ciel: c += Vector3(sin(T * 9.0), cos(T * 7.0), 0) * 0.02
	return Transform3D(Basis.looking_at(v - c), c)
func focale() -> float: return plans[clampi(k, 0, plans.size() - 1)][5]
func siege() -> Vector4: return Vector4(CIEL.x - 0.6, CIEL.y + 0.8, CIEL.z + 3.0, 0.0) if ciel else Vector4(LIEU.x + 1.0, LIEU.y + 1.45, LIEU.z + 0.75, 0.45) # pour le casque : assis dans l'atelier, puis flottant pres de Haru
func _process(dt: float) -> void:
	if fini: return
	T += dt; t += dt; demande -= dt; if T < 1.6: jeu.hud.noir = 1.0 - T / 1.6
	if epilogue: vole.map(func(q: Node3D) -> void: q.visible = false)
	elif k == 3 or k == 4: lampe.light_energy = maxf(0.2, lampe.light_energy + randf_range(-0.25, 0.25)); livre.position.y = 0.80 + 0.02 * absf(sin(T * 20.0)); if k == 4 and jeu.vr == null: jeu.secousse = 0.0
	for i in vole.size():
		var p := vole[i]
		if ciel: var h := fposmod(T * (5.0 + i * 0.7) + i * 3.1, 16.0) - 8.0; p.position = CIEL + Vector3(cos(i * 2.4) * (1.8 + 0.3 * i), h, sin(i * 2.4) * (1.6 + 0.3 * i) - 0.8)
		elif k >= 3 and not epilogue: p.visible = true; var a := T * (0.8 + 0.1 * i) + i * 0.7; p.position = Vector3(cos(a) * (0.6 + 0.12 * i), 0.7 + 0.16 * i + 0.2 * sin(a * 1.7), -1.2 + sin(a) * (0.4 + 0.08 * i))
		p.rotation += Vector3(1.1, 0.7 + 0.1 * i, 0.5) * dt
	if ciel: haru.position = CIEL + Vector3(0.1 * sin(T * 1.7), 0.15 * sin(T * 2.3), 0); haru.rotation += Vector3(0.10, 0.35, 0.05) * dt
	elif k < 2 or epilogue and k == 0: haru.jouer("repos")
	if t >= float(plans[clampi(k, 0, plans.size() - 1)][0]): suivant()
	if fini: return
	if jeu.cam: jeu.cam.global_transform = camera(); jeu.cam.fov = focale()
func _finir(coupe: bool) -> void:
	if fini: return
	fini = true; texte = ""; if jeu.cam: jeu.cam.fov = 55
	jeu.hud.voile = 1.0; jeu.hud.fondu(0.0); jeu.ambiance.profil("val", true); jeu.ambiance.env.fog_density = 0.55; jeu.cine = null; queue_free(); fin.call(coupe)
