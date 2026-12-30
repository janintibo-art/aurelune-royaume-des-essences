class_name Siege extends Node
# La fin du chapitre 7 : la visite du Point Final, le siege d'Aubeclaire, le duel, le couronnement.
const C := Vector3(-2, 0, 3); const CLOCHE := Vector3(2.6, 0, -1.8); const BANC := Vector3(34.3, 0, 18.7)
const Q := {"nom": "Le siège d'Aubeclaire", "c": C, "r": 8.0, "cap": 0.0, "force": 1.2, "aide": true, "renfort": {3: ["lance", "encre_general", 700.0]},
	"vagues": [[["lance", 4, 0], ["arc", 4, 120]], [["marteau", 5, -60], ["marteau", 4, 60]], [["arc", 5, 0], ["lance", 5, 140], ["marteau", 4, -140]], [["lance", 4, 70], ["arc", 4, -70]]]}
var jeu; var m: Monde; var R := {}; var chef: PointFinal; var parle := 0
func monter() -> void:
	m = jeu.monde; R.cloche = m.poser("cloche_place", CLOCHE.x, CLOCHE.z, -0.5); R.mur = m._cyl(CLOCHE, 0.9, 2.6); R.banc = m.poser("point_final", BANC.x, BANC.z, 0.61); R.banc.scale = Vector3.ONE * 0.62; R.mur2 = m._cyl(BANC, 0.6, 2.0)
	jeu.inter.append({"p": CLOCHE, "r": 2.6, "txt": "Sonner la cloche", "si": func() -> bool: return Etat.fait("y_point"), "f": sonner})
	jeu.inter.append({"p": BANC, "r": 2.4, "txt": "Parler à Points de Suspension", "si": func() -> bool: return Etat.fait("y_fete"), "f": bavarder}); placer()
func placer() -> void:
	var a := Etat.fait("y_point"); R.cloche.visible = a; R.mur.set_deferred("disabled", not a); var b := Etat.fait("y_fete"); R.banc.visible = b; R.mur2.set_deferred("disabled", not b)
func remettre() -> void: _oter(); placer()
func _oter() -> void:
	if is_instance_valid(chef): jeu.ennemis.erase(chef); chef.queue_free()
	chef = null
func _naitre(p: Vector3) -> void: _oter(); chef = PointFinal.new(); chef.jeu = jeu; chef.c0 = C; chef.process_mode = Node.PROCESS_MODE_PAUSABLE; chef.position = m.au_sol(p); jeu.add_child(chef); chef.lacet = 0.0
func pret() -> bool: return jeu.royaume.batis() >= 6 and Guerre.gagnees() >= 3
func histoire(p: Vector3) -> bool:
	if Etat.fait("y_final") and not Etat.fait("y_fete"): return Royaume.ici(p) and _fete()
	if Etat.fait("y_point") or not pret() or p.distance_to(C) > 9.0 or jeu.lune.fete: return false
	_visite(); return true
func _visite() -> void:
	_naitre(C + Vector3(0, 0, -3.0)); var h: Vector3 = jeu.heros.global_position; chef.lacet = atan2(h.x - chef.position.x, h.z - chef.position.z); Fx.gerbe(jeu, chef.position + Vector3.UP * 1.4, Color("#2b1f4a"), 40, 5.0, 0.16, 0.9); Sons.jouer("pouf", chef.position); jeu.heros.tourner_vers(chef.position)
	jeu.royaume._dire("y_point", [["point", "Bonjour. Ne vous dérangez pas. Je viens pour la fin."], ["pik", "La fin de quoi ?"], ["point", "De l'histoire. La lune est refermée, la mer est revenue, le petit-fils a retrouvé son grand-père. C'est très réussi. Un point, et je range."], ["haru", "Vous êtes l'Encre ?"], ["point", "Moi ? Je suis de la maison. Le Point Final. On ne me reçoit jamais très bien, je ne sais pas pourquoi."],
		["dagna", "On vient de poser les tuiles, mon bonhomme. Repasse dans cent ans."], ["point", "Je crains que ce ne soit pas ainsi que cela marche, madame. Regardez : ils sont tous là, heureux, autour d'une place. C'est toujours ici qu'on me fait venir."], ["nilwen", "Et si l'on n'est pas d'accord ?"], ["point", "Alors j'insiste. Poliment. J'ai amené du monde. Sonnez cette cloche quand vous serez prêts : je déteste surprendre les gens."]],
		func() -> void: Fx.gerbe(jeu, chef.global_position + Vector3.UP * 1.4, Color("#2b1f4a"), 40, 5.0, 0.16, 0.9); Sons.jouer("pouf", chef.global_position); _oter(); placer(); Sons.jouer("cloche", CLOCHE); jeu.hud.banniere("LE POINT FINAL"); jeu.hud.toast("Prépare-toi, puis sonne la cloche de la place."))
func sonner() -> void:
	Sons.jouer("cloche", CLOCHE); var b: Node3D = R.cloche.find_child("cloche", true, false)
	var w := b.create_tween(); for a: float in [0.5, -0.4, 0.3, -0.2, 0.0]: w.tween_property(b, "rotation:x", a, 0.25)
	if Etat.fait("y_final"): jeu.hud.toast("Quelqu'un crie : « La soupe est prête ? »"); return
	jeu.heros.bloque = true; await get_tree().create_timer(1.2, false).timeout; jeu.heros.bloque = false; if not jeu.joue: return
	if Etat.fait("y_siege"): _duel(); return
	jeu.hud.dire([["orwen", "Formation. Les nains devant. Non, l'autre devant."], ["tilia", "La soupe est au chaud ! Personne ne meurt, c'est de la bonne !"], ["grumo", "Je me permets de signaler qu'ils sont très nombreux. Et qu'ils n'ont pas fait la queue."], ["haru", "Aubeclaire ! On tient la place !"]], _siege)
func _siege() -> void:
	var h: Vector3 = jeu.heros.global_position; if h.distance_to(C) > 6.0: jeu.heros.global_position = m.au_sol(C + Vector3(0, 0, 2.5)) + Vector3.UP * 0.1
	jeu.royaume.guerre.commencer("siege"); jeu.hud.banniere("LE SIÈGE D'AUBECLAIRE")
func aide(v: int) -> void: # a chaque vague, un batiment donne un coup de main, selon son niveau
	var g: Guerre = jeu.royaume.guerre; var n := 0
	match v:
		1:
			n = Etat.niv("fabrique"); for s: Dictionary in g.E.duplicate(): Fx.gerbe(jeu, s.c + Vector3.UP * 0.5, Color("#ffb84a"), 30, 6.0, 0.15); g.blesser(s, 90.0 * n)
			Sons.jouer("boum", C); jeu.secouer(0.3); jeu.hud.toast("Pépin : « La catapulte ! Elle a marché ! ELLE A MARCHÉ ! »")
		2:
			n = Etat.niv("potager"); for s: Dictionary in g.A: for k in n: if s.u.size() < s.n0: s.u.append(g._soldat(jeu.heros.global_position))
			for s: Dictionary in g.A: for u: Dictionary in s.u: u.pv = 100.0
			Sons.jouer("ronde", C); Fx.onde(jeu, jeu.heros.global_position + Vector3.UP * 0.2, 5.0, Color("#8fe066"), 0.9); jeu.hud.toast("Tilia : « Une louche pour chacun ! Et on finit son bol ! »")
		3:
			n = Etat.niv("vivier") + Etat.niv("observatoire"); g.elan = 100.0; for s: Dictionary in g.E.duplicate(): if not s.has("grand"): Fx.gerbe(jeu, s.c + Vector3.UP * 0.5, Color("#bfe8ff"), 30, 6.0, 0.15); g.blesser(s, 40.0 * n)
			Sons.jouer("plouf", C); jeu.hud.toast("Clapot ouvre les vannes, et Brume montre du doigt : « ...Là. »")
func apres_bataille(gagne_: bool) -> void:
	jeu.royaume.guerre.arreter(); jeu.arene = []; jeu.combat = {}; jeu.rideau.visible = false; Sons.musique(jeu._air())
	if not gagne_: jeu.hud.toast("La place a cédé, mais personne n'est parti. Sonne la cloche pour recommencer."); return
	Etat.faire("y_siege"); jeu._xp(900); Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); jeu.garder(); jeu.hud.dire([["pik", "Ils s'en vont ! ILS S'EN VONT !"], ["orwen", "Ils ne s'en vont pas. Ils s'écartent."], ["point", "C'était très bien mené. J'ai rempli trois pages. Et maintenant, si vous permettez, je vais m'en occuper moi-même."]], _duel)
func _duel() -> void:
	var h: Vector3 = jeu.heros.global_position; if h.distance_to(C) > 6.0: jeu.heros.global_position = m.au_sol(C + Vector3(0, 0, 3.5)) + Vector3.UP * 0.1; jeu.pivot = jeu.heros.global_position
	jeu.camps.vider(); _naitre(C + Vector3(0, 0, -4.0)); jeu.combat = {"id": "point"}; jeu._clore(C, 8.6); jeu.ennemis.append(chef); chef.aller("suit"); Sons.jouer("golem", chef.position, 1.0, 0.6); Sons.musique("gardien_point"); jeu.hud.banniere("LE POINT FINAL"); jeu.secouer(0.3)
func rate() -> void: _oter() # Haru est tombe : la cloche attend
func gagne() -> void:
	Etat.faire("y_final"); jeu.arene = []; jeu.combat = {}; jeu.rideau.visible = false; jeu.tirs.vider(); jeu.heros.combat = 0.0; Sons.musique("couronne"); jeu._xp(1500); jeu.semer_eclats(C + Vector3.UP, 20); jeu.garder(); await get_tree().create_timer(2.4, false).timeout; if not jeu.joue or not is_instance_valid(chef): return
	jeu.hud.dire([["point", "..."], ["point", "Tiens. Je n'avais jamais été trois."], ["nilwen", "Ça veut dire que ça continue."], ["point", "Mais qui racontera la suite ? Personne n'a rien prévu. Il n'y a plus de pages."], ["haru", "On en fera. Il suffit que quelqu'un ait envie de savoir."], ["point", "...J'ai fermé onze mille histoires. On m'a toujours raccompagné à la porte. Personne ne m'a jamais dit ce qui se passait après."],
		["dagna", "Après, on mange. Vous aimez la soupe ?"], ["point", "Je ne sais pas. Je pars toujours avant le repas."]], func() -> void: Fx.gerbe(jeu, chef.global_position + Vector3.UP * 1.4, Color("#fff6d8"), 40, 5.0, 0.14, 0.9); _oter(); jeu.hud.toast("Tout le monde t'attend aux Terrasses."))
func _fete() -> bool:
	for q: Array in [["dagna", Vector3(36.2, 0, 21.6), 0.6], ["pik", Vector3(40.0, 0, 21.4), -0.6]]: var a: Acteur = jeu.pnj[q[0]]; a.position = m.au_sol(q[1]); a.rotation.y = q[2]; a.jouer("repos")
	R.banc.visible = true; Sons.musique("couronne")
	return jeu.royaume._dire("y_fete", [["orwen", "Silence. Un peu plus à gauche, Pik. Voilà. Alignés."], ["dagna", "Bon. On a six bâtiments, un mât, une soupe et une armée. Il paraît que ça s'appelle un royaume. Il nous faut un roi."], ["haru", "Je n'y connais rien. Moi, je recolle des livres."], ["nilwen", "Alors recolle-nous. Tu l'as déjà fait."],
		["grumo", "J'ai fondu la couronne moi-même. Avec des masques. Il y a une petite bosse, là. Je vous prie de m'excuser."], ["haru", "Je veux bien la porter le lundi. Mardi, c'est Dagna. Mercredi, Clapot."], ["clapot", "MOI ?"], ["brume", "...Il y a sept jours. On est plus que sept."], ["pik", "On ajoutera des JOURS !"], ["point", "Pardon. J'ai une question, pour le registre. À la fin de la phrase... je mets quoi ?"], ["haru", "Trois points."], ["point", "Trois points. C'est noté..."]], func() -> void: _finir())
func _finir() -> void:
	Etat.ajouter("couronne"); Etat.ajouter("page", 2); Etat.ajouter("eclats", 60); jeu._xp(1200); placer(); Sons.jouer("niveau", jeu.heros.global_position)
	for b: String in Royaume.L: Fx.gerbe(jeu, Royaume.lieu(b) + Vector3.UP * 4.0, Color.from_hsv(randf(), 0.55, 1.0), 40, 6.0, 0.12, 1.8, -2.0)
	for e: String in ["tilia", "pepin", "grumo", "clapot", "pik", "dagna"]: jeu.pnj[e].jouer("joie")
	jeu.garder(); await get_tree().create_timer(3.0, false).timeout; if not jeu.joue: return
	for e: String in ["tilia", "pepin", "grumo", "clapot", "pik", "dagna"]: jeu.pnj[e].jouer("repos")
	jeu.pnj.dagna.position = Vector3(-11.5, 0, -1.5); jeu.pnj.dagna.rotation.y = 1.2; jeu.pnj.pik.position = Vector3(1.8, 0, 7.6); jeu.pnj.pik.rotation.y = -1.4; jeu.hud.ouvrir("fin7")
const MOTS := ["J'ai demandé à Pépin ce que faisait sa machine. Il m'a répondu : « On verra. » J'ai dû m'asseoir...", "Grumo m'a rendu la monnaie sur un sourire. Je ne sais pas comment l'inscrire...", "Le mardi, c'est Dagna qui règne. Elle a interdit les discours. Je n'ai jamais été aussi heureux...", "On me demande parfois si le travail me manque. Je réponds que je suis en pleine phrase...", "Et ensuite ? Non, ne me dites pas. Si. Dites-moi..."]
func bavarder() -> void: jeu.hud.dire([["point", MOTS[parle % MOTS.size()]]]); parle += 1
func objectif() -> String:
	if is_instance_valid(chef) and jeu.combat.get("id", "") == "point": return ["Frappe quand sa plume est plantée", "Saute ses parenthèses, frappe sa plume plantée", "Pose sur chaque point l'Essence écrite au-dessus"][chef.phase - 1]
	if Etat.fait("y_final"): return "Rejoins les autres aux Terrasses"
	if Etat.fait("y_siege"): return "Sonne la cloche : le Point Final t'attend"
	if Etat.fait("y_point"): return "Sonne la cloche quand tu es prêt à défendre Aubeclaire"
	return "Un inconnu est sur la place d'Aubeclaire"
func but() -> Vector3: return Royaume.C0 if Etat.fait("y_final") else (CLOCHE if Etat.fait("y_point") else C)
