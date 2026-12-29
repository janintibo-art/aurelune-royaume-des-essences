class_name Fourneau extends Node
# Le Grand Fourneau, donjon du chapitre 3. Trois soufflets, chacun demande BRULANT et une autre Essence en meme temps. Au bout, le Roi-Givre.
const COMBATS := [
	{"id": "f_forge", "c": Vector3(-722, 0, 2), "r": 7.8, "niv": 9, "vagues": [["givrelin", "grelon"], ["grelon", "givrelin", "grelon"]]},
	{"id": "f_haut", "c": Vector3(-786, 6, -25), "r": 7.8, "niv": 10, "vagues": [["noctuelle", "givrelin", "noctuelle"], ["grelon", "colosse"]]}]
const MAMIE := Vector3(-742.6, 0, -6.4); const PORTE := Vector3(-750, 0, -13.6); const SALLE := Vector3(-750, 0, -43)
var jeu; var m: Monde; var C := {}; var R := {}; var braise_t := 1.0; var roi: RoiGivre; var pas := 0.0
static func ici(p: Vector3) -> bool: return Regions.de(p.x) == "fourneau"
func sources() -> Array: return [C.rs0, C.rs1, C.rs2]
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	inter.append({"p": Vector3(-750, 0, 34.0), "r": 2.4, "txt": "Ressortir au lac de cristal", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(Vector3(-638.4, 0, -18.0), PI / 2 + PI)}); m.poser("tunnel_nain", -750, 35.8, PI)
	for q: Array in [[-750, 20.4, 0.0], [-738.0, 1.1, PI / 2], [-762.0, 1.1, PI / 2]]: m.poser("etai", q[0], q[1], q[2])
	for q: Vector2 in [Vector2(-756.4, 25.0), Vector2(-743.6, 25.0)]: m.poser("brasero", q.x, q.y).find_child("flamme", true, false).visible = false; m._cyl(Vector3(q.x, 0, q.y), 0.55, 1.1)
	# la grande porte, et la forgeronne dans son cristal
	R.porte = m.poser("porte_soufflets", PORTE.x, PORTE.z); R.porte_col = m.boite(Vector3(PORTE.x, 4, PORTE.z), Vector3(7, 9, 1.2))
	var a := Acteur.new("mamie"); a.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(a); jeu.pnj["mamie"] = a; a.position = MAMIE; a.rotation.y = atan2(-750 - MAMIE.x, 4 - MAMIE.z); R.mur_mamie = m.boite(MAMIE + Vector3.UP * 1.5, Vector3(1.9, 3, 1.9)); R.mamie = a
	var g := Modele.creer("prison", false); jeu.add_child(g); g.position = MAMIE; g.rotation.y = 0.3; R.prison = g; var ma := StandardMaterial3D.new(); ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ma.albedo_color = Color(0.62, 0.90, 1.0, 0.36); ma.roughness = 0.1; ma.rim_enabled = true; ma.rim = 1.0; ma.emission_enabled = true; ma.emission = Color("#3f8fd0"); ma.emission_energy_multiplier = 0.25; ma.cull_mode = BaseMaterial3D.CULL_DISABLED
	for w in Modele.maillages(g): w.material_override = ma; w.material_overlay = null; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inter.append({"p": MAMIE, "r": 2.6, "txt": "Regarder la forgeronne", "si": func() -> bool: return Etat.fait("f_mamie") and not Etat.fait("mamie_libre"), "f": _regarder})
	# 1. le pilon : la vapeur le leve, LOURD le fait tomber
	C.ch1 = _chaudiere("ch1", -721.0, 8.6, PI); m.poser("portique", -716.2, 2.0, -PI / 2); for k: float in [-1.0, 1.0]: m.boite(Vector3(-716.2, 3.4, 2.0 + k * 1.35), Vector3(0.7, 6.8, 0.5))
	C.pilon = jeu._chose("pilon", "pilon", Vector3(-716.2, 1.18, 2.0)); C.pilon.rotation.y = -PI / 2; C.pilon.pret = func() -> bool: return C.ch1.essence == "brulant"
	C.pilon.pose_fort.connect(func() -> void: _souffler(1))
	R.s1 = _soufflet(-721.4, -4.8, 0.35)
	# 2. la nacelle : la vapeur pousse, LEGER la laisse monter
	C.ch2 = _chaudiere("ch2", -776.6, -4.8, 0.2); C.nacelle = jeu._chose("nacelle", "nacelle", Vector3(-783.9, 0.42, 2.0)); C.nacelle.pret = func() -> bool: return C.ch2.essence == "brulant"
	R.s2 = _soufflet(-791.6, 4.0, 2.0); inter.append({"p": Vector3(-791.0, 6, 3.6), "r": 2.7, "txt": "Débloquer le soufflet", "si": func() -> bool: return not Etat.fait("f_souf2"), "f": func() -> void: _souffler(2)})
	# 3. la tuyere : ses braises rebondissent jusqu'au gong
	C.tuyere = jeu._chose("tuyere", "tuyere", Vector3(-793.4, 6.7, -25.0)); C.tuyere.rotation.y = PI / 2; C.caisse = jeu._chose("caisse", "caisse3", Vector3(-786.0, 6.67, -20.4)); C.caisse.bornes = Rect2(-790.6, -31.0, 10.6, 12.0)
	R.gong = m.poser("gong", -781.0, -31.0, atan2(-5.0, 6.0)); m.boite(Vector3(-781.0, 7.2, -31.4), Vector3(2.0, 2.4, 0.5), atan2(-5.0, 6.0)); jeu.tirs.cloche("f_gong", R.gong, func() -> void: _souffler(3)); R.s3 = _soufflet(-789.6, -30.6, 0.6)
	# la salle du trone
	for q: Array in [["rs0", -757.5, -39.5], ["rs1", -742.5, -39.5], ["rs2", -750.0, -49.0]]: C[q[0]] = jeu._chose("source", q[0], Vector3(q[1], 0.05, q[2]))
	R.four = m.poser("grand_fourneau", -750, -58.6); m.boite(Vector3(-750, 4, -60.4), Vector3(10.4, 8, 6.4))
	R.lum = jeu.mines._lampe(Vector3(-750, 4.5, -52.0), 24.0, 2.2, "fourneau"); R.lum2 = jeu.mines._lampe(Vector3(-750, 4.0, -6.0), 18.0, 1.3, "fourneau")
func _chaudiere(id: String, x: float, z: float, a: float) -> Chose: var c: Chose = jeu._chose("chaudiere", id, Vector3(x, m.sol(x, z) + 0.75, z)); c.rotation.y = a; return c
func _soufflet(x: float, z: float, a: float) -> Node3D: var n := m.poser("soufflet", x, z, a); m.boite(Vector3(x, m.sol(x, z) + 0.7, z), Vector3(1.7, 1.4, 2.3), a); return n
func _souffler(i: int) -> void:
	var id := "f_souf%d" % i; if Etat.fait(id): return
	Etat.faire(id); var n: Node3D = R["s%d" % i]; Sons.jouer("souffle", n.position); Sons.jouer("flamme", n.position); jeu.secouer(0.25); Fx.onde(jeu, n.position + Vector3.UP * 0.4, 4.5, Chose.COULEURS.brulant, 0.8); Fx.gerbe(jeu, n.position + Vector3.UP, Color("#ffd36b"), 36, 6, 0.10, 1.0)
	if i == 3: var f: Node3D = R.gong.find_child("fleur", true, false); Sons.jouer("cloche", R.gong.position); Fx.gerbe(jeu, R.gong.position + Vector3.UP * 1.7, Color("#d8f7ff"), 26, 5, 0.12); var w := f.create_tween(); for k in 5: w.tween_property(f, "rotation:x", 0.4 * (1 if k % 2 == 0 else -1) / (k + 1.0), 0.16)
	jeu._xp(60); var c := nombre(); jeu.hud.toast("Le soufflet respire ! (%d sur 3)" % c if c < 3 else "Les trois soufflets respirent : la grande porte s'ouvre !"); get_tree().create_timer(0.8, false).timeout.connect(func() -> void: Sons.jouer("resolu", jeu.heros.global_position); jeu.garder())
func nombre() -> int: return int(Etat.fait("f_souf1")) + int(Etat.fait("f_souf2")) + int(Etat.fait("f_souf3"))
func remettre() -> void: naitre(); _porte(1.0); jeu.pnj.mamie.jouer("repos"); braise_t = 1.0
func naitre() -> void:
	if is_instance_valid(roi): jeu.ennemis.erase(roi); roi.queue_free()
	roi = RoiGivre.new(); roi.jeu = jeu; roi.process_mode = PROCESS_MODE_PAUSABLE; roi.centre_salle = SALLE; roi.position = Vector3(-750, 0, -53.2); jeu.add_child(roi); roi.vivant = not Etat.fait("sceau3"); roi.visible = roi.vivant; roi.mur(roi.vivant)
func _porte(k: float) -> void:
	var o := nombre() == 3; var y := -5.6 if o else 0.0; if o and k < 1.0 and R.porte.position.y > -0.05: Sons.jouer("porte", R.porte.position); jeu.secouer(0.15)
	R.porte.position.y = lerpf(R.porte.position.y, y, k); R.porte_col.disabled = o; for i in 3: R.porte.find_child("feu%d" % i, true, false).visible = Etat.fait("f_souf%d" % (i + 1))
func mecanismes(dt: float) -> void:
	_porte(1 - exp(-2.2 * dt)); var allume := Etat.fait("sceau3")
	for i in [1, 2, 3]: var n: Node3D = R["s%d" % i]; var ok := Etat.fait("f_souf%d" % i); n.find_child("feu", true, false).visible = ok; n.find_child("haut", true, false).scale.y = 0.78 + 0.22 * sin(jeu.t * 2.6 + i) if ok else 0.52
	R.gong.find_child("givre", true, false).visible = not Etat.fait("f_souf3"); R.four.find_child("flamme", true, false).visible = allume; R.four.find_child("givre", true, false).visible = not allume; if allume: R.four.find_child("flamme", true, false).scale = Vector3(1, 1.0 + 0.08 * sin(jeu.t * 8.0), 1)
	if R.lum: R.lum.visible = allume; R.lum2.visible = nombre() == 3; R.lum.light_energy = 2.2 + 0.25 * sin(jeu.t * 7.0)
	R.prison.visible = not Etat.fait("mamie_libre"); R.mamie.visible = R.prison.visible
	if C.tuyere.essence == "brulant" and jeu.arene.is_empty(): # une braise toutes les deux secondes
		braise_t -= dt
		if braise_t <= 0.0: braise_t = 2.1; jeu.tirs.tirer(C.tuyere.position + Vector3(1.75, 0.35, 0), Vector3(8.5, 0, 0), 9.0, null, false, true)
	else: braise_t = 0.7
func bouche(p: Vector3) -> bool: return nombre() < 3 and absf(p.z - PORTE.z) < 1.3 and absf(p.x - PORTE.x) < 4.0
func refuge() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if p.z < -27.0 and p.x > -768.0: return Vector3(-750, 0.3, -8)
	if p.x < -768.0 and p.y > 4.0: return Vector3(-788.6, 6.3, -0.4)
	return Vector3(-750, 0.3, 27) if p.z > 14.0 or p.y < 4.0 and p.x < -738.0 and not Etat.fait("f_mamie") else Vector3(-750, 0.3, 6)
func _regarder() -> void:
	if not Etat.fait("sceau3"): jeu.hud.dire([["haru", "Un mot flotte dans la glace, tout près de son cœur. Il est trop pâle. Je n'arrive pas à le lire."], ["nilwen", "Rallumons d'abord le Fourneau."]]); return
	jeu.hud.dire([["haru", "Le Fourneau brûle, et cette glace ne fond pas."]])
# ------------------------------------------------------------------ histoire
func histoire(p: Vector3) -> bool:
	var s: Sylve = jeu.sylve
	if not Etat.fait("f_vu"): return s._dire("f_vu", [["nilwen", "Le Grand Fourneau. Il chauffait toute la montagne."], ["haru", "Et maintenant il gèle tout le reste. Écoute... pas un bruit."]])
	for c: Dictionary in COMBATS: if not Etat.fait(c.id) and p.distance_to(c.c) < c.r - 1.6: jeu._lancer_combat(c); return true
	if not Etat.fait("f_mamie") and Vector2(p.x + 750, p.z).length() < 9.0: return s._dire("f_mamie", [["haru", "Il y a quelqu'un, là. Dans le cristal."], ["nilwen", "Ambrine. La grand-mère de Dagna. Elle a encore la main tendue vers le feu."], ["haru", "Elle... sourit ?"], ["nilwen", "Les nains disent qu'elle souriait toujours en travaillant."], ["haru", "Trois feux éteints sur cette porte, et trois tuyaux. À l'est, à l'ouest, et un qui part là-haut."]])
	if not Etat.fait("f_dit1") and Etat.fait("f_forge") and p.x > -729.0: return s._dire("f_dit1", [["haru", "Ce gros marteau écrase le tuyau du soufflet. Il faudrait lui donner un bon coup."], ["nilwen", "Pour frapper, il doit d'abord monter. Et la chaudière est froide."]])
	if not Etat.fait("f_dit2") and p.x < -771.0 and p.y < 3.0: return s._dire("f_dit2", [["haru", "Un monte-charge, sur une bouche de vapeur."], ["nilwen", "La vapeur seule ne lèvera pas tout ce bois. À moins de tricher un peu sur son poids."]])
	if not Etat.fait("f_dit3") and Etat.fait("f_haut") and p.x < -774.0 and p.z < -15.0: return s._dire("f_dit3", [["haru", "Le dernier soufflet attend le gong, et le gong est pris dans le givre."], ["nilwen", "Cette tuyère crachait des braises, autrefois. Droit devant elle."], ["haru", "Et une caisse en bois. Attention, ça brûle, une caisse en bois."]])
	if roi.vivant and nombre() == 3 and p.z < -33.5 and p.x > -767.0: jeu.combat = {"id": "roi"}; jeu.camps.vider(); jeu._clore(SALLE, 13.4); jeu.ennemis.append(roi); roi.reveil(); Sons.musique("gardien"); jeu.hud.banniere("LE ROI-GIVRE"); jeu.secouer(0.3); jeu.garder(); return true
	return false
func sceau() -> void:
	Etat.faire("sceau3"); Etat.ajouter("coeur"); Etat.ajouter("page"); jeu.tirs.vider(); for e in jeu.vivants(): if e is Ennemi: e.recevoir(9999, e.global_position, true)
	for c: Chose in sources(): c.sceller(""); jeu.posees.erase(c)
	jeu._xp(520); jeu.semer_eclats(roi.centre(), 24); jeu.arene = []; jeu.rideau.visible = false; jeu.combat = {}; Sons.musique("fourneau"); await get_tree().create_timer(2.8, false).timeout
	Sons.jouer("flamme", R.four.position); jeu.secouer(0.4); Fx.onde(jeu, Vector3(-750, 0.2, -52), 14.0, Chose.COULEURS.brulant, 1.4); Fx.gerbe(jeu, Vector3(-750, 3, -54), Color("#ffd36b"), 80, 9, 0.16, 1.6, -2.0); await get_tree().create_timer(1.2, false).timeout
	jeu.hud.dire([["nilwen", "Il brûle ! Haru, il brûle !"], ["???", "Encore vous. Vous rallumez tout ce que j'éteins."], ["haru", "Alors arrête d'éteindre."], ["???", "...Je voulais seulement que plus rien ne change."], ["haru", "Il y a une page, dans ses cendres. Elle est chaude. Et l'encre... elle bouge."], ["nilwen", "Garde-la. Allons voir Ambrine."]], func() -> void: jeu.garder())
func objectif() -> String:
	if Etat.fait("sceau3"): return "Retourne près d'Ambrine, dans la grande salle"
	if nombre() == 3: return "Passe la grande porte, et affronte ce qui dort sur le feu"
	return "Réveille les trois soufflets du Grand Fourneau (%d sur 3)" % nombre()
func but() -> Vector3:
	if Etat.fait("sceau3"): return MAMIE
	if nombre() == 3: return SALLE
	if not Etat.fait("f_souf1"): return C.pilon.position
	if not Etat.fait("f_souf2"): return C.nacelle.position if jeu.heros.global_position.y < 4.0 else R.s2.position
	return R.gong.position if jeu.heros.global_position.y > 4.0 else C.nacelle.position
