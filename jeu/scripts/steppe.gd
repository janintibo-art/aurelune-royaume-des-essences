class_name Steppe extends Node
# La Steppe des Cornes : le campement des orcs, leurs trois tambours muets et l'aieul qu'ils ont perdu.
const SALLE := Vector3(268, 5.4, -89); const FEU := Vector3(262, 3.4, -7); const BARRIERE := Vector3(264.8, 4.8, -71.0); const TAMBOURS := ["t_tam1", "t_tam2", "t_tam3"]
const GENS := {"oumra": [Vector3(267.4, 3.4, -13.4), -0.7], "tarak": [Vector3(268.6, 3.4, 1.4), -2.2], "bolo": [Vector3(254.6, 3.4, -4.6), 1.5], "yulka": [Vector3(258.6, 3.4, 0.6), 2.6]}
const CIBLES := [[247.6, -27.6, 0.0], [271.8, 5.0, 0.0], [240.6, 12.0, 0.0], [215.4, -40.4, 0.0], [255.8, 39.6, 0.0], [231.6, -71.6, 0.0]]   # le Grand Lancer
var jeu; var m: Monde; var R := {}; var chef: Tonnerre; var pierres: Array[Node3D] = []; var cornes: Dictionary; var artif := 0.0; var fete := false; var saut := 0.0
static func ici(p: Vector3) -> bool: return p.x >= 200.0 and p.x <= 298.0
func _vers(x: float, z: float) -> float: return atan2(FEU.x - x, FEU.z - z)
func _meuble(n: String, x: float, z: float, a: float, t: Vector3) -> Node3D: m.boite(Vector3(x, m.sol(x, z) + t.y / 2, z), t, a); return m.poser(n, x, z, a)
func _rond(n: String, x: float, z: float, a: float, r: float, h: float) -> Node3D: m._cyl(Vector3(x, m.sol(x, z), z), r, h); return m.poser(n, x, z, a)
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func nombre() -> int: return TAMBOURS.filter(func(f: String) -> bool: return Etat.fait(f)).size()
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	# la porte, deux cornes hautes comme une maison
	var a0 := PI / 2 - 0.06; R.arche = m.poser("arche_cornes", 206.4, -37.2, a0); for k in [-1, 1]: m._cyl(Vector3(206.4 - 0.06 * k * 3.4, 2.2, -37.2 + k * 3.4), 0.8, 4.0)
	# le campement autour du feu
	for q: Array in [["grande_yourte", 271.4, -18.0, 3.5], ["yourte", 249.8, 0.8, 2.4], ["yourte2", 274.6, -5.0, 2.0], ["yourte2", 254.4, 4.8, 2.0], ["yourte", 253.0, -20.4, 2.4]]: _rond(q[0], q[1], q[2], _vers(q[1], q[2]), q[3], 3.0)
	_rond("feu_camp", FEU.x, FEU.z, 0.0, 0.95, 0.6); m.poser("marmite", 253.2, -5.6); m._cyl(Vector3(253.2, 3.4, -5.6), 1.0, 1.4); _rond("totem", 266.6, -21.8, _vers(266.6, -21.8), 0.45, 3.4); _rond("totem", 257.6, -22.6, _vers(257.6, -22.6), 0.45, 3.4)
	for q: Array in [[251.6, -11.0], [248.4, -15.8], [258.4, 7.2], [268.0, 7.6], [209.0, -41.6], [208.6, -32.6], [257.6, -62.0], [272.0, -62.6]]: _rond("etendard", q[0], q[1], q[0], 0.12, 4.0)
	for q: Array in [[276.4, -12.6, 1.4], [277.0, 0.6, 1.8], [246.4, -8.0, 1.5], [247.4, -11.2, 1.7], [272.6, 2.6, 0.9]]: _meuble("barriere_steppe", q[0], q[1], q[2], Vector3(2.7, 1.1, 0.3))
	# le champ, les terriers, les pierres
	for q: Array in [[219.0, 3.4, 0.5], [236.4, 14.6, 1.2], [222.4, 18.8, 0.2]]: _meuble("barriere_steppe", q[0], q[1], q[2], Vector3(2.7, 1.1, 0.3))
	R.crane = m.poser("crane_geant", 213.6, -80.6, 1.0); m.boite(Vector3(213.6, m.sol(213.6, -80.6) + 0.8, -80.6), Vector3(2.0, 1.6, 3.4), 1.0)
	for q: Array in [[219.6, -83.6], [226.6, -82.0], [229.4, -74.8], [215.4, -72.0]]: m.poser("butte", q[0], q[1], q[0], 1.3)
	for i in 7: var a := i * TAU / 7.0 + 0.45; var x := 262.0 + cos(a) * 10.6; var z := -54.0 + sin(a) * 10.6; if m.bord(x, z).x < -0.6 and Vector2(x - 262, z + 44).length() > 3.6 and Vector2(x - 252, z + 48).length() > 5.0 and Vector2(x - 264, z + 65).length() > 4.6: _rond("pierre_dressee", x, z, atan2(262.0 - x, -54.0 - z), 0.6, 2.6)
	for i in 5: # celles du Grand Cercle, qu'il n'a jamais apprises par coeur
		var a := i * TAU / 5.0 + PI / 2 + PI / 5.0; var x := SALLE.x + cos(a) * 8.4; var z := SALLE.z + sin(a) * 8.4; var n := _rond("pierre_dressee", x, z, atan2(SALLE.x - x, SALLE.z - z), 0.62, 2.8); n.scale = Vector3.ONE * 1.25; pierres.append(n)
	R.barriere = []; for k in [-1, 0, 1]: var n := m.poser("croute", BARRIERE.x + k * 2.5, BARRIERE.z + absf(k) * 0.5, 0.15 * k); R.barriere.append(n)
	R.mur = m.boite(BARRIERE + Vector3.UP * 2.0, Vector3(9.0, 5.0, 0.8), 0.15)
	# les trois tambours
	for q: Array in [[0, 217.6, 14.2, 1.95], [1, 218.4, -86.4, 0.35], [2, 272.8, -54.2, -PI / 2]]:
		var n := _meuble("grand_tambour", q[1], q[2], q[3], Vector3(2.4, 3.0, 1.0)); R["tam%d" % q[0]] = n; jeu.objets.cibles.append({"n": n, "y": 1.7, "r": 1.35, "si": func() -> bool: return not Etat.fait(TAMBOURS[q[0]]), "f": _frappe.bind(int(q[0]))})
		inter.append({"p": n.position + Vector3(sin(q[3]), 0, cos(q[3])) * 1.3, "r": 1.9, "txt": "Regarder le tambour", "si": func() -> bool: return true, "f": _regarder.bind(int(q[0]))})
	for i in CIBLES.size():
		var q: Array = CIBLES[i]; var n := m.poser("cible_paille", q[0], q[1], _face(i)); R["cib%d" % i] = n; jeu.objets.cibles.append({"n": n, "y": 1.25, "r": 0.95, "si": func() -> bool: return jeu.quetes.etat("lancer") == 1 and not Etat.fait("gl_%d" % i), "f": _cible.bind(i)})
	if Etat.finesse > 0: var l := OmniLight3D.new(); l.omni_range = 14.0; l.light_energy = 1.4; l.light_color = Color("#ff9a4a"); l.shadow_enabled = false; l.position = FEU + Vector3.UP * 1.4; m.noeuds.steppe.add_child(l); R.lum = l
	for e: String in GENS:
		var a := Acteur.new(e); a.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(a); jeu.pnj[e] = a; var p: Vector3 = GENS[e][0]; a.position = m.au_sol(p); a.rotation.y = GENS[e][1]
		inter.append({"qui": e, "r": 2.5, "txt": "Parler à " + Hud.QUI[e][0], "si": func() -> bool: return true, "f": _parler.bind(e)})
	inter.append({"p": Vector3(224.4, m.sol(224.4, -76.4), -76.4), "r": 2.2, "txt": "Fouiller la butte", "si": func() -> bool: return jeu.quetes.etat("baguettes") == 1 and Etat.a("baguettes") == 0, "f": func() -> void: Etat.ajouter("baguettes"); Sons.jouer("coffre", jeu.heros.global_position); Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP * 0.4, Color("#a8743a"), 24, 5.0, 0.13); jeu.garder()})
	R.butte = m.poser("butte", 224.4, -76.4, 0.4, 1.7)
	cornes = {"p": SALLE, "r": 4.2, "txt": "Empoigner les cornes !", "si": func() -> bool: return is_instance_valid(chef) and chef.vivant and chef.phase == 3 and chef.mode == "nu", "f": func() -> void: chef.empoigner()}; inter.append(cornes)
	inter.append({"p": SALLE + Vector3(0, 0, 1.4), "r": 3.4, "txt": "Parler à Vieux-Tonnerre", "si": func() -> bool: return Etat.fait("t_fin") and jeu.arene.is_empty(), "f": func() -> void: jeu.hud.dire([["vieux", "Mmmh. L'herbe est bonne, de ce côté."], ["haru", "Tu te souviens de la chanson, maintenant ?"], ["vieux", "Trois tambours. Le premier dit : lève-toi. Le deuxième dit : on t'attend. Le troisième, je ne le dis pas. Je le garde."]] if randf() < 0.6 else [["vieux", "Petit homme aux bonnes mains. Reste assis. On regarde le vent."]])})
	jeu.recolte(Vector2(238.0, -40.6), "fleur_lune", "fleur", "Cueillir la fleur de lune"); jeu.recolte(Vector2(261.0, 41.6), "fleur_lune", "fleur", "Cueillir la fleur de lune"); jeu.recolte(Vector2(232.4, -83.0), "minerai", "minerai", "Casser la roche étoilée")
func _face(i: int) -> float: return [2.6, -1.6, -2.0, 0.8, 1.1, -2.4][i]
# ------------------------------------------------------------------ les tambours et les cibles
func _regarder(i: int) -> void:
	if Etat.fait(TAMBOURS[i]): jeu.hud.dire([["", "La peau vibre encore un peu, comme un cœur au repos."]]); return
	jeu.hud.dire([[["haru", "Un tambour grand comme une armoire. J'appuie dessus... rien."], ["nilwen", "L'encre l'a étouffé. Il lui faudrait un vrai choc. Pas une lame : quelque chose qui vole."]], [["haru", "Celui-ci est couvert d'encre sèche. On dirait une croûte."], ["nilwen", "Un choc ne suffira pas. Il faut un choc qui brûle."]], [["haru", "La peau est épaisse comme le bras."], ["nilwen", "Un caillou n'y ferait rien. Vois-tu ces gros rochers ? Voilà ce qu'il attend."]]][i])
func _frappe(o: Dictionary, i: int) -> void:
	var p: Vector3 = R["tam%d" % i].global_position + Vector3.UP * 1.7; var ess: String = o.ess if o.ess != "" else Objets.G[o.g].get("ess", "")
	if i == 1 and ess != "brulant" and not Objets.G[o.g].has("explose"): _sourd(p); jeu.hud.toast("L'encre sèche avale le choc. Et si ce que tu lances était BRÛLANT ?"); return
	if i == 2 and not Objets.G[o.g].has("fort"): _sourd(p); jeu.hud.toast("À peine un murmure. Il faut quelque chose de vraiment lourd."); return
	Etat.faire(TAMBOURS[i]); Sons.jouer("tambour", p, 1.0, 0.75); Sons.jouer("resolu", jeu.heros.global_position); jeu.choc(0.05, 0.35); Fx.onde(jeu, p - Vector3.UP * 1.4, 14.0, Color("#ffb84a"), 1.1); Fx.gerbe(jeu, p, Color("#5a3aa8"), 46, 8.0, 0.16, 1.1); Fx.gerbe(jeu, p, Color("#ffe27a"), 30, 6.0, 0.10, 1.2); jeu._xp(90); jeu.hud.banniere("TAMBOUR %d SUR 3" % nombre()); jeu.garder()
	for k in 3: jeu.plus_tard(0.55 + 0.45 * k, func() -> void: Sons.jouer("tambour", p, 0.7 - 0.12 * k, 0.75 + 0.1 * k); _tremble(R["tam%d" % i]))
	_tremble(R["tam%d" % i]); if nombre() == 3: jeu.plus_tard(2.6, _ouvrir)
func _sourd(p: Vector3) -> void: Sons.jouer("pouf", p); Fx.gerbe(jeu, p, Color("#5a3aa8"), 10, 2.5, 0.10)
func _tremble(n: Node3D) -> void: var w := n.create_tween(); w.tween_property(n, "scale", Vector3(1.06, 0.97, 1.0), 0.05); w.tween_property(n, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
func _ouvrir() -> void:
	if Etat.fait("t_cercle"): return
	Etat.faire("t_cercle"); Sons.jouer("fonte", BARRIERE); jeu.secouer(0.2); for n: Node3D in R.barriere: Fx.gerbe(jeu, n.global_position + Vector3.UP * 1.6, Color("#5a3aa8"), 30, 5.0, 0.14, 1.0); n.visible = false
	R.mur.set_deferred("disabled", true); jeu.hud.toast("Au nord des Pierres dressées, l'encre se retire. Le Grand Cercle est ouvert."); jeu.garder()
func _cible(_o: Dictionary, i: int) -> void:
	Etat.faire("gl_%d" % i); var n: Node3D = R["cib%d" % i]; var p := n.global_position + Vector3.UP * 1.25; Sons.jouer("parfait", p); Fx.gerbe(jeu, p, Color("#ffd23a"), 26, 5.0, 0.12, 0.9); _tremble(n); var k: int = jeu.quetes.nombre("lancer"); Fx.chiffre(jeu, p + Vector3.UP * 0.8, "%d / %d" % [k, CIBLES.size()], Color("#ffe27a"), 1.2); if k >= CIBLES.size(): jeu.hud.toast("Toutes les cibles sont touchées ! Retourne voir Tarak.")
	jeu.garder()
func cible_suivante() -> Vector3:
	var h: Vector3 = jeu.heros.global_position; var b := Vector3.ZERO; var d := 1e9
	for i in CIBLES.size(): if not Etat.fait("gl_%d" % i) and R["cib%d" % i].global_position.distance_to(h) < d: b = R["cib%d" % i].global_position; d = b.distance_to(h)
	return b
# ------------------------------------------------------------------ l'etat du monde
func naitre() -> void:
	if is_instance_valid(chef): jeu.ennemis.erase(chef); chef.queue_free()
	chef = Tonnerre.new(); chef.jeu = jeu; chef.process_mode = PROCESS_MODE_PAUSABLE; chef.centre_salle = SALLE; chef.position = SALLE + Vector3(0, 0, -5.0); jeu.add_child(chef); chef.mur(true); if Etat.fait("t_fin"): chef.apaiser()
func remettre() -> void:
	naitre(); fete = false; for e: String in GENS: jeu.pnj[e].jouer("repos")
	var o := Etat.fait("t_cercle"); R.mur.set_deferred("disabled", o); for n: Node3D in R.barriere: n.visible = not o
func mecanismes(dt: float) -> void:
	var p: Vector3 = jeu.heros.global_position; if not ici(p): return
	if is_instance_valid(chef): chef.visible = p.distance_to(SALLE) < 60.0; cornes.p = chef.global_position + chef.devant() * 2.8
	for i in CIBLES.size(): var c: bool = Etat.fait("gl_%d" % i); R["cib%d" % i].rotation.x = -0.12 if c else 0.0
	if R.has("lum"): R.lum.light_energy = 1.3 + 0.25 * sin(jeu.t * 9.0) + 0.15 * sin(jeu.t * 23.0)
	artif -= dt; if artif <= 0.0: artif = 0.35 if not fete else 0.2; if p.distance_to(FEU) < 40.0: Fx.gerbe(jeu, FEU + Vector3.UP * 0.7, Color("#ffb04a"), 2 if not fete else 5, 1.4, 0.07, 1.2, 2.4); if fete and randf() < 0.3: Fx.gerbe(jeu, FEU + Vector3(randf_range(-7, 7), randf_range(3, 6), randf_range(-7, 7)), [Color("#ffcb52"), Color("#ff7a3a"), Color("#35e0c0")].pick_random(), 14, 3.5, 0.10, 1.5, 1.5)
	garnir -= dt; if garnir <= 0.0: garnir = 2.0; _garnir(p)
	if nombre() == 3 and not Etat.fait("t_cercle") and jeu.hud.lignes.is_empty(): _ouvrir()
	if fete: saut += dt; if saut > 0.9: saut = 0.0; Sons.jouer("tambour", FEU, 0.5, randf_range(0.8, 1.2))
	if fete and p.distance_to(FEU) > 40.0: fete = false; remettre()
var garnir := 0.0
func _garnir(p: Vector3) -> void: # devant un tambour muet, ce qu'il faut lancer revient toujours
	for i in 3:
		var q: Vector3 = R["tam%d" % i].global_position; if Etat.fait(TAMBOURS[i]) or p.distance_to(q) > 26.0: continue
		var bons: Array = jeu.objets.L.filter(func(o: Dictionary) -> bool: return o.p0.distance_to(q) < 30.0 and [true, Objets.G[o.g].get("ess", "") == "brulant" or Objets.G[o.g].has("explose"), Objets.G[o.g].has("fort")][i])
		if bons.is_empty() or bons.any(func(o: Dictionary) -> bool: return o.etat != "casse" and o.n.global_position.distance_to(q) < 34.0): continue
		bons.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.p0.distance_to(q) < b.p0.distance_to(q)); jeu.objets._neuf(bons[0]); Fx.gerbe(jeu, bons[0].p0 + Vector3.UP * 0.4, Color("#ffe27a"), 16, 3.0, 0.08); Sons.jouer("pouf", bons[0].p0)
func bouche(p: Vector3) -> bool: return not Etat.fait("t_cercle") and absf(p.z - BARRIERE.z) < 1.4 and absf(p.x - BARRIERE.x) < 5.0
func air() -> String: return "steppe"
func refuge() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; var L := [Vector3(209.5, 0, -37.0)]
	if Etat.fait("t_oumra"): L.append_array([Vector3(262, 0, -3.0), Vector3(262, 0, -47.0), Vector3(229.4, 0, -4.0), Vector3(225, 0, -66.0)])
	if Etat.fait("t_cercle"): L.append(Vector3(265.4, 0, -73.4))
	var b: Vector3 = L[0]; for q: Vector3 in L: if q.distance_to(p) < b.distance_to(p): b = q
	return Vector3(b.x, m.sol(b.x, b.z) + 0.3, b.z)
# ------------------------------------------------------------------ histoire
func histoire(p: Vector3) -> bool:
	if not Etat.fait("t_appel") and not Etat.fait("t_vu") and Etat.fait("b_fin") and Etat.niveau >= 10 and jeu.avant.monde == 0 and p.distance_to(Vector3(166, p.y, -39.5)) < 8.0: return _dire("t_appel", [["nilwen", "Tu entends ? Vers l'est. Comme un galop."], ["haru", "Ou un tambour. Très loin, et tout seul."], ["nilwen", "Le Défilé mène à la Steppe des Cornes. Chez les orcs. On n'est pas obligés d'y aller."], ["haru", "Tu as déjà fait trois pas dans cette direction."]], func() -> void: jeu.hud.toast("La Steppe des Cornes, à l'est du Bazar : une région à explorer quand tu veux."))
	if not ici(p) or jeu.avant.monde != 0: return false
	if not Etat.fait("t_vu") and p.x > 209.0: return _dire("t_vu", [["haru", "Le ciel est... énorme."], ["nilwen", "La Steppe des Cornes. Je n'y suis jamais venue. Les elfes disent que les orcs mangent les voyageurs."], ["haru", "Et les orcs, ils disent quoi des elfes ?"], ["nilwen", "Que nous mangeons de l'herbe. Bon. Ils ont raison à moitié."], ["nilwen", "Il y a de la fumée à l'est. Et regarde par terre : ici, tout se ramasse, et tout se lance."]], func() -> void: jeu.hud.banniere("LA STEPPE DES CORNES"))
	if not Etat.fait("t_oumra") and p.distance_to(FEU) < 13.0: return _arrivee()
	if not Etat.fait("t_oumra"): return false
	if nombre() == 2 and Etat.fait("t_tam1") and Etat.fait("t_tam2") and not Etat.fait("poigne") and p.distance_to(GENS.oumra[0]) < 6.0: return _poigne()
	if not Etat.fait("t_pierres") and p.distance_to(Vector3(262, 4.4, -54)) < 10.0: return _dire("t_pierres", [["haru", "Des pierres debout, avec des bandes rouges."], ["nilwen", "Une par ancêtre, sans doute. Et ces gros rochers, posés là..."], ["haru", "J'ai essayé d'en soulever un du regard. Ça n'a pas marché."] if not Etat.fait("poigne") else ["haru", "Cette fois, je sais m'y prendre. Les genoux, puis le souffle."]])
	if is_instance_valid(chef) and chef.vivant and Etat.fait("t_cercle") and p.distance_to(SALLE) < 11.4:
		if not Etat.fait("t_chef"): return _dire("t_chef", [["haru", "C'est lui ? C'est... une colline avec des cornes."], ["nilwen", "Il dort debout. Regarde son dos : un tambour, noir comme l'encre. Il bat tout seul."], ["vieux", "Lève-toi. Cours. Lève-toi. Cours."], ["haru", "Ce n'est pas lui qui parle. C'est le tambour."]])
		jeu.combat = {"id": "vieux"}; jeu.camps.vider(); jeu._clore(SALLE, 12.6); jeu.ennemis.append(chef); chef.reveil(); Sons.musique("gardien_vieux"); jeu.hud.banniere("VIEUX-TONNERRE"); jeu.secouer(0.3); jeu.garder(); return true
	return false
func _arrivee() -> bool: return _dire("t_oumra", [["tarak", "Halte ! Qui va là ! Enfin... si ça ne vous dérange pas."], ["nilwen", "Bonjour. Vous n'allez pas nous manger ?"], ["bolo", "Vous manger ? Il y a du ragoût ! Qui mange des gens quand il y a du ragoût ?"], ["oumra", "Paix, Bolo. Je suis Oumra. Ici, on accueille d'abord et on demande après."], ["oumra", "Vous arrivez dans une steppe muette. Nos trois grands tambours ne sonnent plus, et nos bêtes courent sans savoir où."], ["haru", "C'est l'Encre ?"], ["oumra", "Elle a bu le son. Le plus vieux des nôtres, Vieux-Tonnerre, s'est enfermé dans le Grand Cercle. Il gardait la chanson. Maintenant, il fonce dans tout ce qui bouge."], ["yulka", "On a tapé dessus avec tout ! Même avec Tarak !"], ["tarak", "...J'étais volontaire."], ["oumra", "Un tambour muet ne veut pas qu'on le frappe. Il veut qu'on lui LANCE quelque chose. Essaie, au champ de citrouilles, puis aux terriers. Et reviens me voir."]], func() -> void: jeu._xp(60); jeu.hud.toast("Ramasse un objet, vise, et lance-le avec le bouton d'attaque."))
func _poigne() -> bool: return _dire("poigne", [["oumra", "Deux tambours. J'ai entendu, et la marmite de Bolo aussi : elle a dansé."], ["haru", "Le troisième, aux Pierres dressées, ne bouge pas. J'ai besoin de quelque chose de plus lourd."], ["oumra", "Tu as besoin de mains. Donne. ...Petites, mais elles ont recousu des choses, ces mains-là."], ["oumra", "Écoute. On ne soulève pas une pierre. On lui demande de se lever, et on se lève avec elle. Les genoux. Le dos. Le souffle."], ["haru", "Les genoux. Le dos. Le souff... OH !"], ["yulka", "IL A SOULEVÉ TARAK !"], ["tarak", "Je confirme. Je suis en l'air."], ["oumra", "Voilà. C'est la Poigne. Les gros rochers t'obéiront, et les petites bêtes sonnées aussi. Repose mon champion, maintenant."]], func() -> void: Sons.jouer("apprendre", jeu.heros.global_position); jeu.hud.banniere("TU APPRENDS LA POIGNE"); jeu.hud.toast("Tu peux soulever les gros rochers, et empoigner un ennemi sonné pour le lancer sur les autres."); Fx.onde(jeu, jeu.heros.global_position, 4.0, Color("#ffb84a"), 0.9); jeu._xp(120))
func sceau() -> void:
	Etat.faire("t_fin"); Etat.ajouter("coeur"); Etat.ajouter("page"); for e in jeu.vivants(): if e is Ennemi: e.partir()
	jeu.ennemis.erase(chef); jeu._xp(620); jeu.semer_eclats(SALLE + Vector3(0, 1, 2), 26); jeu.arene = []; jeu.rideau.visible = false; jeu.combat = {}; Sons.musique("steppe"); if not await jeu.patiente(2.6): return
	jeu.hud.dire([["vieux", "...Il n'y a plus de bruit."], ["haru", "Le tambour est cassé. Tu peux arrêter de courir."], ["vieux", "Des mains. Quelqu'un m'a tenu. On ne m'avait pas tenu depuis que j'étais petit."], ["nilwen", "Il a été petit ?"], ["vieux", "Une fois. Pas longtemps."], ["vieux", "Va dire à Oumra que la chanson est revenue. Toute. Même la partie que je chante faux."]], func() -> void: jeu.garder())
func _fete() -> void:
	fete = true; for e: String in GENS: jeu.pnj[e].jouer("joie")
	_dire("t_fete", [["oumra", "Silence, tous. ...Vous entendez ?"], ["yulka", "BOUM ! Ça vient du Cercle ! C'est lui ! BOUM !"], ["oumra", "Cent ans que je connais cette chanson, et je croyais l'avoir perdue. Merci, petit homme."], ["bolo", "Ragoût pour tout le monde ! Double pour l'elfe, elle est maigre !"], ["nilwen", "Je... D'accord. Mais juste un bol."], ["bolo", "Il n'y a pas de « juste un bol »."], ["oumra", "Prends ceci. Vieux-Tonnerre perd une corne tous les cent ans. Celle-ci t'attendait."], ["haru", "Elle vibre quand je la touche."], ["oumra", "Elle dit : on t'attend. Chez nous, c'est comme ça qu'on dit au revoir."]], func() -> void: Etat.ajouter("tonnerre"); Etat.ajouter("eclats", 25); jeu._xp(150); jeu.hud.toast("Corne de Vieux-Tonnerre : équipe-la depuis ton sac."); jeu.garder())
func _parler(e: String) -> void:
	if not Etat.fait("t_oumra"): _arrivee(); return
	if e == "oumra" and Etat.fait("t_fin") and not Etat.fait("t_fete"): _fete(); return
	if e == "oumra" and Etat.fait("t_tam1") and Etat.fait("t_tam2") and not Etat.fait("poigne"): _poigne(); return
	if jeu.quetes.parler(e) or jeu.royaume.parler(e): return
	var fin := Etat.fait("t_fete"); var L: Array = {
		"oumra": [["oumra", "Le champ de citrouilles, au sud-ouest. Les terriers, au nord-ouest. Lance, écoute, recommence."]] if nombre() < 2 else ([["oumra", "Le troisième tambour est aux Pierres dressées, juste au nord. Pour lui, prends un rocher."]] if nombre() < 3 else ([["oumra", "Le Grand Cercle est ouvert. Ne lui en veux pas. Il court parce qu'il a peur de s'arrêter."]] if not fin else [["oumra", "La steppe n'est jamais vide. Elle écoute, voilà tout."]])),
		"tarak": [["tarak", "On me dit que je suis impressionnant. Je ne sais jamais quoi répondre. Alors je dis merci, et je rougis. Ça ne se voit pas, sur le vert."]],
		"bolo": [["bolo", "Corne contre cuillère, cuillère contre corne ! Chez Bolo, on troque et on se ressert !"]],
		"yulka": [["yulka", "Tarak dit que je suis trop petite pour les grands tambours. Alors je tape sur les petits. Et sur Tarak."]] if not fin else [["yulka", "J'ai joué avec Vieux-Tonnerre ! Il fait les graves et moi je fais TOUT LE RESTE !"]]}[e]
	jeu.hud.dire(L, (func() -> void: jeu.hud.ouvrir("etabli:bolo")) if e == "bolo" else Callable())
func objectif() -> String:
	if not Etat.fait("t_oumra"): return "Rejoins la fumée, à l'est de la steppe"
	if not Etat.fait("t_tam1"): return "Réveille le tambour du champ de citrouilles : lance-lui quelque chose"
	if not Etat.fait("t_tam2"): return "Réveille le tambour des terriers, couvert d'encre sèche"
	if not Etat.fait("poigne"): return "Retourne voir Oumra, au campement"
	if not Etat.fait("t_tam3"): return "Réveille le tambour des Pierres dressées avec un gros rocher"
	if not Etat.fait("t_fin"): return "Entre dans le Grand Cercle, et calme Vieux-Tonnerre"
	return "Annonce la nouvelle à Oumra"
func but() -> Vector3:
	if not Etat.fait("t_oumra"): return FEU
	if not Etat.fait("t_tam1"): return R.tam0.global_position
	if not Etat.fait("t_tam2"): return R.tam1.global_position
	if not Etat.fait("poigne"): return GENS.oumra[0]
	if not Etat.fait("t_tam3"): return R.tam2.global_position
	return SALLE if not Etat.fait("t_fin") else GENS.oumra[0]
