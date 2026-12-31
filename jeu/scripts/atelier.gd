class_name Atelier extends Node3D
# Le terrain d'entrainement d'Aubeclaire : trois mannequins de paille, dont un qui rend les coups sans faire mal. Rien a gagner, rien a perdre.
const CENTRE := Vector3(-8.0, 0, 14.8); const ECRITEAU := Vector3(-7.4, 0, 12.0); const LOIN := 13.0
const POSTES := [["mannequin", Vector3(-11.4, 0, 14.9), 2.5], ["mannequin", Vector3(-8.2, 0, 16.9), 3.0], ["mannequin_r", Vector3(-5.0, 0, 15.6), -2.7]]
const LANCERS := [["jarre", Vector3(-9.6, 0, 13.4)], ["citrouille", Vector3(-6.4, 0, 14.0)], ["caillou", Vector3(-9.8, 0, 16.4)]]
var jeu; var actif := false; var decor: Array[Node3D] = []; var murs: Array[CollisionShape3D] = []; var paille: Array[Ennemi] = []; var a_lancer: Array[Dictionary] = []; var garnir := 0.0
var serie := 0.0; var calme := 0.0; var mieux := 0.0   # les degats qui s'enchainent, et la meilleure serie
func _ready() -> void: process_mode = PROCESS_MODE_PAUSABLE
func monter() -> void:
	for q: Array in POSTES: decor.append(jeu.monde.poser(q[0], q[1].x, q[1].z, q[2])); murs.append(jeu.monde.boite(q[1] + Vector3.UP * 0.9, Vector3(0.5, 1.8, 0.5)))
	jeu.monde.poser("panneau", ECRITEAU.x, ECRITEAU.z, 2.9)
	jeu.inter.append({"p": ECRITEAU, "r": 1.9, "txt": "S'entraîner", "si": func() -> bool: return not actif and Etat.fait("aubeclaire") and Etat.fait("epee") and not jeu.royaume.guerre.actif, "f": commencer})
	jeu.inter.append({"p": ECRITEAU, "r": 1.9, "txt": "Finir l'entraînement", "si": func() -> bool: return actif, "f": finir})
func commencer() -> void:
	actif = true; serie = 0.0; mieux = 0.0; calme = 0.0; garnir = 0.0; for i in POSTES.size():
		decor[i].visible = false; murs[i].set_deferred("disabled", true); var e := Ennemi.new(); e.jeu = jeu; e.genre = POSTES[i][0]; e.poste = jeu.monde.au_sol(POSTES[i][1]); e.position = e.poste + Vector3.UP * 0.1; e.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(e); jeu.ennemis.append(e); paille.append(e)
	Sons.jouer("resolu", CENTRE); jeu.hud.toast("Ta magie se remplit toute seule. Les gants rouges rendent les coups, sans faire mal.")
func finir(vite := false) -> void:
	if not actif: return
	actif = false; for e in paille:
		if not is_instance_valid(e): continue
		if vite: jeu.ennemis.erase(e); e.queue_free()
		else: e.partir()
	paille.clear(); for o in jeu.objets.L.duplicate(): if o.tmp and not is_same(jeu.objets.tenu, o): jeu.objets._oter(o)
	a_lancer.clear(); for i in decor.size(): decor[i].visible = true; murs[i].set_deferred("disabled", false)
	if not vite: jeu.hud.toast("Fin de l'entraînement." if mieux < 1.0 else "Fin de l'entraînement. Ta meilleure série : %d dégâts." % roundi(mieux))
func _process(dt: float) -> void:
	if not actif: return
	var h: Heros = jeu.heros
	if not jeu.joue or h.mode == "ko" or jeu.voyage or jeu.avant.monde != 0 or not jeu.arene.is_empty() or jeu.royaume.guerre.actif or h.global_position.distance_to(CENTRE) > LOIN: finir(); return
	Etat.magie = minf(Etat.magie_max(), Etat.magie + 22.0 * dt); var pris := 0.0
	for e in paille: if is_instance_valid(e): pris += maxf(0.0, e.pv0 - e.pv); e.pv = e.pv0
	if pris > 0.0: serie = pris if calme <= 0.0 else serie + pris; calme = 3.0; mieux = maxf(mieux, serie)
	calme -= dt; garnir -= dt
	if garnir <= 0.0: # de quoi lancer, toujours
		garnir = 2.5; a_lancer = a_lancer.filter(func(o: Dictionary) -> bool: return jeu.objets.L.has(o) and o.etat != "casse")
		for q: Array in LANCERS:
			var p: Vector3 = jeu.monde.au_sol(q[1]); if a_lancer.any(func(o: Dictionary) -> bool: return o.g == q[0]) or p.distance_to(h.global_position) < 1.3: continue
			var o: Dictionary = jeu.objets.ajouter(q[0], p, true); a_lancer.append(o); o.n.scale = Vector3.ONE * 0.01; o.n.create_tween().tween_property(o.n, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func a_essayer() -> String: # une paire que Haru peut faire, et qu'il n'a jamais vue
	for k: String in Ennemi.REACTIONS: if not Etat.fait("re_" + k) and Etat.essences.has(k.get_slice("+", 0)) and Etat.essences.has(k.get_slice("+", 1)): return k
	return ""
func objectif() -> String:
	var k := a_essayer(); if k != "": return "À essayer : %s puis %s" % [Chose.NOMS[k.get_slice("+", 0)], Chose.NOMS[k.get_slice("+", 1)]]
	return "Entraînement : varie tes coups" if Etat.essences.size() < 2 else "Entraînement : tu connais toutes les réactions de tes mots"
func dessiner(h: Hud, W: float, H: float) -> void:
	h.ecris(Vector2(0, H - (60.0 if not h.vr else 116.0)), "Série : %d dégâts      Meilleure : %d" % [roundi(serie if calme > 0.0 else 0.0), roundi(mieux)], 26, Hud.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, W, 9, true)
