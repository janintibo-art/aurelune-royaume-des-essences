class_name Bazar extends Node
# Chapitre 4 : la route de l'est, le Bazar des gobelins et ses habitants.
const CROUTE := Vector3(30, 0, -23.25); const PORTE := Vector3(54, 0, -20.7); const MAT := Vector3(128, 3, -10); const ETAL := Vector3(3.0, 0, 8.0)
const GENS := {"babiole": [Vector3(125.2, 3, -5.4), 0.4], "poisse": [Vector3(121.8, 3, 2.4), 2.4], "ourlet": [Vector3(137.0, 3, -3.6), -2.2], "zita": [Vector3(119.6, 3, -16.8), 0.9], "grumo": [Vector3(51.4, 0, -19.6), -1.7]}
var jeu; var m: Monde; var C := {}; var R := {}; var ou := "?"; var guet := 0.0
static func ici(p: Vector3) -> bool: return (p.x > 40.0 and p.x < 200.0) or Reserve.ici(p)
var reserve: Reserve
func _vers(x: float, z: float) -> float: return atan2(MAT.x - x, MAT.z - z)
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	# la route : la croute d'encre, puis le portique de Grumo
	var c: Chose = jeu._chose("croute", "b_croute", CROUTE + Vector3.UP * 1.7); c.rotation.y = atan2(20.0, 2.5); C.croute = c; c.pris.connect(_fondue.bind(c))
	R.porte = m.poser("porte_bazar", PORTE.x, PORTE.z, atan2(22.0, 2.0)); R.barriere = R.porte.find_child("barriere", true, false); R.porte_col = m.boite(PORTE + Vector3.UP * 2.5, Vector3(8.0, 5.0, 0.7), atan2(22.0, 2.0))
	for q: Array in [[49.2, -23.6], [48.2, -23.0], [57.6, -17.9]]: m.poser("tonneau", q[0], q[1], q[0]); m._cyl(Vector3(q[0], m.sol(q[0], q[1]), q[1]), 0.5, 1.1)
	# la Halte des caravanes, et les epaves
	for q: Array in [["chariot", 93.5, -20.5, 0.5], ["chariot", 81.5, -4.6, 2.3], ["chariot_casse", 153.5, -45.5, 0.8], ["chariot_casse", 167.0, -44.0, 2.4], ["chariot_casse", 157.0, -31.8, -0.5], ["chariot", 168.4, -33.8, 1.2]]: _meuble(q[0], q[1], q[2], q[3], Vector3(3.4, 2.6, 2.1))
	# le Bazar, autour de son mat
	R.mat = m.poser("mat_bazar", MAT.x, MAT.z); m._cyl(MAT, 1.7, 0.3); m._cyl(MAT, 0.9, 8.0); m.boite(MAT + Vector3(0, 0.8, 1.1), Vector3(1.2, 1.6, 0.8))
	for q: Array in [["etal_colle", 119.6, 4.2], ["etal_tissu", 140.0, -1.4], ["etal_pik", 117.6, -18.8], ["etal_bazar", 131.0, 4.8], ["etal_bazar", 129.4, -26.0], ["etal", 143.6, -10.4]]: _meuble(q[0], q[1], q[2], _vers(q[1], q[2]), Vector3(3.4, 2.0, 2.1) if q[0] != "etal" else Vector3(2.7, 1.2, 1.2))
	for q: Array in [["tente", 138.0, 5.4], ["tente2", 113.8, -1.6], ["tente2", 122.0, -26.6], ["tente", 136.4, -26.4]]: m.poser(q[0], q[1], q[2], _vers(q[1], q[2])); m._cyl(Vector3(q[1], m.sol(q[1], q[2]), q[2]), 1.9, 2.6)
	for q: Array in [[125.0, 6.6], [135.2, 1.6], [115.6, -14.6], [142.6, -15.6], [125.8, -23.6]]: m.poser("bazar_vrac", q[0], q[1], q[0] * 3.0); m._cyl(Vector3(q[0], m.sol(q[0], q[1]), q[1]), 0.95, 1.0)
	m.poser("marmite", 122.8, 0.4); m._cyl(Vector3(122.8, m.sol(122.8, 0.4), 0.4), 1.0, 1.4)
	for i in 6: # les guirlandes, du mat aux perches
		var a := i * TAU / 6.0 + 0.55; var d := Vector3(cos(a), 0, sin(a)); var g := m.poser("guirlande", MAT.x + d.x * 4.2, MAT.z + d.z * 4.2, -a); g.position.y = MAT.y + 3.9; var p := MAT + d * 7.25; m.poser("banniere", p.x, p.z, -a + PI / 2, 1.05); m._cyl(Vector3(p.x, m.sol(p.x, p.z), p.z), 0.12, 3.6)
	if Etat.finesse > 0: R.lum = _lampe(MAT + Vector3.UP * 5.0, 22.0, 1.3)
	C.enseigne = jeu._chose("enseigne", "b_enseigne", MAT + Vector3(-3.4, 0.4, 0)); C.enseigne.rotation.y = -PI / 2; C.enseigne.but = MAT + Vector3(-0.75, 5.0, 0); C.enseigne.ambres = [C.enseigne.but]
	# la Mare de glu : une caisse, un wagonnet, et le Perchoir
	for i in 5: var z := 30.3 - i * 3.0; var ra := m.poser("rail", 100.0, z); ra.position.y = 0.03
	C.wagon = jeu._chose("wagonnet", "b_wagon", Vector3(100.0, 0.9, 30.3)); C.wagon.but = Vector3(100.0, 0.9, 18.4)
	C.caisse = jeu._chose("caisse", "b_caisse", Vector3(101.62, 0.67, 30.3)); C.caisse.bornes = Rect2(94.0, 14.2, 10.6, 6.6); C.caisse.prises = [C.wagon]
	m.poser("mur", 160.5, -83.2, 0.3); m.poser("mur", 171.5, -83.2, -0.3); R.entree = m.poser("porte", 166, -84.2)
	for e: String in GENS:
		var a := Acteur.new(e); a.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(a); jeu.pnj[e] = a; var p: Vector3 = GENS[e][0]; a.position = Vector3(p.x, m.sol(p.x, p.z), p.z); a.rotation.y = GENS[e][1]
		inter.append({"qui": e, "r": 2.6 if e == "grumo" else 2.3, "txt": "Parler à " + Hud.QUI[e][0], "si": func() -> bool: return e == "grumo" or Etat.fait("b_porte"), "f": _parler.bind(e)})
	# l'etal vide de Pik, a Aubeclaire
	jeu.encre = Encre.new(); jeu.encre.jeu = jeu; jeu.add_child(jeu.encre); jeu.encre.monter()
	reserve = Reserve.new(); reserve.jeu = jeu; jeu.add_child(reserve); reserve.monter()
	R.ardoise = m.poser("ardoise", 2.0, 7.4, -1.4); inter.append({"p": Vector3(1.8, 0, 7.6), "r": 2.3, "txt": "Lire l'ardoise de Pik", "si": func() -> bool: return R.ardoise.visible, "f": _ardoise})
	inter.append({"p": Vector3(123.6, 3, -0.8), "r": 2.4, "txt": "Lire l'Essence de la glu", "si": func() -> bool: return Etat.fait("b_poisse") and not Etat.essences.has("collant"), "f": _lire})
	# les ascenseurs : deux vieilles corniches qu'on n'atteint qu'avec la glu
	for q: Array in [["asc1", Vector3(8.4, 0, 41.3), Vector2(11.0, 38.2), Rect2(10.77, 37.6, 0.9, 4.2)], ["asc2", Vector3(-129.5, 0, 49.0), Vector2(-124.5, 46.0), Rect2(-127.1, 44.6, 4.6, 4.8)]]: _ascenseur(q[0], q[1], q[2], q[3])
	inter.append({"p": MAT + Vector3(0, 0, 1.6), "r": 1.7, "txt": "Lire le registre des dettes", "si": func() -> bool: return true, "f": _registre})
func _ascenseur(id: String, p: Vector3, c: Vector2, b: Rect2) -> void: # LEGER leve le rocher, trop haut pour y sauter ; la caisse collee le suit
	var r: Chose = jeu._chose("rocher", id + "_r", Vector3(p.x, m.sol(p.x, p.z) + 2.0, p.z)); r.corps.scale = Vector3(0.95, 1.75, 1.15); r._forme(); (r.boite.shape as BoxShape3D).size = Vector3(3.4, 4.0, 2.6); r.demi = Vector3(1.7, 2.0, 1.3); C[id + "_r"] = r
	var k: Chose = jeu._chose("caisse", id + "_c", Vector3(c.x, m.sol(c.x, c.y) + 0.67, c.y)); k.seul = "collant"; k.bornes = b; k.prises = [r]; C[id + "_c"] = k
func _meuble(n: String, x: float, z: float, a: float, t: Vector3) -> void: m.poser(n, x, z, a); m.boite(Vector3(x, m.sol(x, z) + t.y / 2, z), t, a)
func _lampe(p: Vector3, r: float, f: float) -> OmniLight3D: var l := OmniLight3D.new(); l.omni_range = r; l.light_energy = f; l.light_color = Color("#ffc26a"); l.shadow_enabled = false; l.position = p; m.noeuds.bazar.add_child(l); return l
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
# ------------------------------------------------------------------ l'etat du monde
func place_pik() -> String: return "mat" if fete or Etat.fait("r_fin") and not Etat.fait("b_fin") else "val" if not Etat.fait("m_fin") or Etat.fait("b_fin") else ("absent" if not Etat.fait("b_croute") else ("porte" if not Etat.fait("b_porte") else ("bazar" if not Etat.fait("b_enseigne") else ("mat" if not Etat.fait("b_aveu") else ("grille" if Etat.fait("r_vu") and reserve.nombre() < 3 else "absent")))))
func placer() -> void:
	ou = place_pik(); var p: Acteur = jeu.pnj.pik; R.ardoise.visible = Etat.fait("m_fin") and not Etat.fait("b_fin"); if ou == "val": p.visible = true; if Etat.fait("pik"): p.position = Vector3(1.8, 0, 7.6); p.rotation.y = -1.4
	if ou != "val": var q: Vector3 = {"bazar": Vector3(114.6, 0, -13.4), "mat": Vector3(125.6, 0, -8.6), "grille": Vector3(-908.4, 0, -15.4)}.get(ou, Vector3(48.6, 0, -21.9)); p.visible = ou != "absent"; p.position = Vector3(q.x, m.sol(q.x, q.z), q.z); p.rotation.y = {"porte": 1.4, "grille": 0.0}.get(ou, 0.8)
	var o := Etat.fait("b_porte"); R.porte_col.set_deferred("disabled", o); R.barriere.rotation.z = -1.3 if o else 0.0
func remettre() -> void:
	fete = false
	for e: String in GENS: jeu.pnj[e].jouer("repos")
	placer(); marche = 0.0; if Etat.fait("b_enseigne"): var e: Chose = C.enseigne; e.position = e.but; e.corps.rotation.x = 0.0; e.actif = false; e.set_physics_process(false)
	else: C.enseigne.actif = true; C.enseigne.set_physics_process(true)
	allumer(); reserve.remettre()
func allumer() -> void: if R.has("lum"): R.lum.light_energy = 0.5 if not Etat.fait("b_enseigne") else 2.2 if Etat.fait("b_fin") else 1.4
var marche := 0.0; var fete := false; var artif := 0.0
func mecanismes(dt: float) -> void:
	reserve.mecanismes(dt); jeu.encre.mecanismes(dt)
	if not Etat.fait("b_enseigne") and C.enseigne.ancre: _recollee()
	if fete: # les confettis, tant que Haru reste ; ensuite chacun rentre chez soi
		artif -= dt; if artif <= 0.0: artif = 0.7 if Etat.finesse == 2 else 1.4; var a := randf() * TAU; var q := MAT + Vector3(cos(a) * randf_range(3, 9), randf_range(3.5, 6.5), sin(a) * randf_range(3, 9)); Fx.gerbe(jeu, q, [Color("#ffcb52"), Color("#ff7ac0"), Color("#7ff0ff"), Color("#b9e34a")][randi() % 4], 14, 3.5, 0.10, 1.6, 2.0)
		if jeu.heros.global_position.distance_to(MAT) > 42.0 and jeu.hud.lignes.is_empty(): _fin_fete()
	if marche > 0.0: marche -= dt; return
	guet -= dt; if guet > 0.0: return
	guet = 0.5; if place_pik() != ou and (ou != "val" or jeu.heros.global_position.distance_to(jeu.pnj.pik.global_position) > 12.0): placer()
func _fondue(c: Chose) -> void:
	Etat.faire(c.id); Sons.jouer("fonte", c.global_position); for k in 3: Fx.gerbe(jeu, c.global_position + Vector3.UP * (k - 1), Color("#5a3aa8"), 20, 4.5, 0.12, 0.9, -3.0)
	get_tree().create_timer(1.0, false).timeout.connect(func() -> void: Sons.jouer("resolu", jeu.heros.global_position); jeu.garder())
func _lire() -> void: jeu._apprendre("collant", [["haru", "Le mot est au fond de la marmite. Il fait des bulles... COLLANT."], ["poisse", "Tu sais LIRE ma colle ? Moi, je sais seulement la touiller."], ["haru", "Chez mon grand-père, ça sentait pareil. Il disait : la colle, ce n'est pas pour empêcher de partir."], ["nilwen", "C'est pour quoi, alors ?"], ["haru", "Pour que ça tienne quand on tourne la page."], ["poisse", "L'enseigne est couchée contre le mât. Fais-la monter, et colle-la là-haut !"]])
func _recollee() -> void:
	Etat.faire("b_enseigne"); var e: Chose = C.enseigne; e.actif = false; e.set_physics_process(false); jeu.posees.erase(e); Modele.param(e.corps, "teinte", Color(0, 0, 0, 0)); create_tween().tween_property(e, "position", e.but, 0.4); Sons.jouer("resolu", e.position); Fx.onde(jeu, MAT + Vector3.UP * 0.3, 9.0, Chose.COULEURS.collant, 0.9); allumer(); jeu._xp(60)
	var p: Acteur = jeu.pnj.pik; ou = "mat"; marche = 3.4; p.visible = true; p.position = m.au_sol(Vector3(116.6, 0, -12.6)); _marcher(p, Vector3(125.6, 0, -8.6), 2.6, _aveu)
func _marcher(p: Acteur, b: Vector3, d: float, fin: Callable) -> void:
	var a := p.position; p.rotation.y = atan2(b.x - a.x, b.z - a.z); p.jouer("marche"); var w := p.create_tween(); w.tween_method(func(k: float) -> void: p.position = m.au_sol(a.lerp(b, k)), 0.0, 1.0, d); w.tween_callback(func() -> void: p.jouer("repos"); fin.call())
func _aveu() -> void:
	if not jeu.joue or Etat.fait("b_aveu"): return
	_dire("b_aveu", [["zita", "PIK ! C'est Pik ! Je t'ai gardé ta place !"], ["babiole", "Tiens donc. Trois ans. Tu nous dois au moins un bonjour."], ["pik", "C'est moi."], ["babiole", "Oui, on voit bien que c'est toi."], ["pik", "Non. Les masques. C'est moi. Je les ai vendus. Trois sous pièce, un prix d'ami."], ["grumo", "...Oh."], ["pik", "Un client sans visage. Il payait bien. Je croyais que c'était pour une fête."], ["babiole", "Et tu es parti sans rien dire."], ["pik", "Je ne savais pas quoi écrire dans le registre. Ça ne tenait pas sur la ligne."], ["zita", "Moi, j'ai gardé ta place. Tu me dois trois ans."], ["pik", "Les pages arrachées sont dans la Grande Réserve. J'y vais. C'est ma dette, pas la vôtre."], ["haru", "Pik, attends !"], ["nilwen", "Il court vite, pour quelqu'un qui a les jambes si courtes."], ["babiole", "La Réserve, c'est au bout du cimetière des chariots. Ramène-le, garant. Le registre, on verra après."]], func() -> void: jeu._xp(80); marche = 3.6; _marcher(jeu.pnj.pik, Vector3(139.0, 0, -21.6), 2.6, func() -> void: marche = 0.0; placer()); jeu.hud.banniere("LE SECRET DE PIK"); jeu.garder())
func _fete() -> void: # la fete des dettes
	fete = true; placer(); allumer(); _invites(); Sons.jouer("bati", MAT); for i in 5: Fx.gerbe(jeu, MAT + Vector3(randf_range(-5, 5), randf_range(3, 6), randf_range(-5, 5)), [Color("#ffcb52"), Color("#ff7ac0"), Color("#7ff0ff")][i % 3], 20, 4.0, 0.11, 1.8, 2.0)
	_dire("b_fin", [["pik", "Écoutez-moi tous ! J'ai... j'ai préparé un discours. Je l'ai vendu. Alors voilà : pardon."], ["pik", "Zita. Ton nom. Je l'ai porté dans ma poche, il est un peu chiffonné."], ["zita", "Z, I, T, A. C'est moi, ça ? C'est joli !"], ["zita", "Tu me dois quand même trois ans."], ["pik", "Je sais. Je paierai. Jusqu'au bout."], ["babiole", "Non. Efface pas ta dette, Pik. Paie un peu. Reviens demain."], ["pik", "Demain ?"], ["babiole", "Et après-demain. C'est à ça que ça sert, une dette. À revenir."],
		["mamie", "Belle louche. Deux éclats."], ["babiole", "Dix."], ["mamie", "Deux, et je vous dis qu'elle est tordue."], ["babiole", "Douze, et je vous dis que vous aussi."], ["dagna", "Ça fait une heure. Elles n'ont jamais été aussi heureuses, ni l'une ni l'autre."], ["mamie", "Enfin quelqu'un."],
		["nilwen", "Haru. Viens voir le registre. Les pages sont revenues, et il y a une ligne..."], ["haru", "« Client : (effacé). Pris : cent masques. Doit : un nom. Adresse : la lune. »"], ["nilwen", "Et ce tampon, dessous ? Une petite aiguille, et du fil."], ["haru", "C'est celui de l'atelier. C'est le tampon de mon grand-père."], ["???", "Demande-lui, à lui, qui a arraché ma page."], ["haru", "..."]], func() -> void: jeu._xp(300); Etat.ajouter("eclats", 20); jeu.avant.montrer(); _invites(); jeu._lune(); jeu.garder(); Sons.jouer("niveau", jeu.heros.global_position); jeu.hud.ouvrir("fin4"))
func _invites() -> void: # Dagna et Mamie Ambrine ont fait la route
	for q: Array in [["mamie", Vector3(127.2, 0, -4.6)], ["dagna", Vector3(128.6, 0, -6.0)]]: var a: Acteur = jeu.pnj[q[0]]; a.visible = true; a.position = m.au_sol(q[1]); var v: Vector3 = jeu.pnj.babiole.position - a.position; a.rotation.y = atan2(v.x, v.z); a.jouer("repos")
func _fin_fete() -> void: fete = false; placer(); jeu.avant.placer(); var d: Acteur = jeu.pnj.dagna; d.position = Vector3(-11.5, 0, -1.5); d.rotation.y = 1.2
func air() -> String: return "reserve" if Reserve.ici(jeu.heros.global_position) else "bazar" if Etat.fait("b_porte") or jeu.heros.global_position.x > 58.0 else "prairie"
func refuge() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if Reserve.ici(p): return reserve.refuge()
	var L := [Vector3(44, 0, -21.6)]
	if Etat.fait("b_porte"): L.append(Vector3(78, 0, -15.6)); L.append(Vector3(113.5, 0, -10.8))
	var b: Vector3 = L[0]; for q: Vector3 in L: if q.distance_to(p) < b.distance_to(p): b = q
	return Vector3(b.x, m.sol(b.x, b.z) + 0.3, b.z)
# ------------------------------------------------------------------ histoire
func _ardoise() -> void:
	var boutique := func() -> void: jeu.hud.ouvrir("etabli:pik")
	if Etat.fait("b_ardoise"): jeu.hud.dire([["", "« Servez-vous. Laissez l'argent dans la boîte. Je vous fais confiance. Pik. »"]], boutique); return
	_dire("b_ardoise", [["", "« Servez-vous. Laissez l'argent dans la boîte. Je vous fais confiance. Pik. »"], ["nilwen", "Pik fait confiance aux gens ? Il est arrivé quelque chose."], ["haru", "Il y a une ligne barrée, dessous. « Si je ne reviens pas... »"], ["nilwen", "Des traces de petites bottes. Elles vont vers l'est, après la clairière. Chez les siens."], ["haru", "Il ne parle jamais de chez lui."], ["nilwen", "Non. Jamais."]], func() -> void: jeu.hud.banniere("CHAPITRE 4 : LE BAZAR DES NOMS PERDUS"))
func histoire(p: Vector3) -> bool: # vrai si quelque chose commence
	if not Etat.fait("b_croute_vue") and p.distance_to(CROUTE) < 7.0 and C.croute.visible: return _dire("b_croute_vue", [["haru", "De l'encre. Mais sèche, toute craquelée."], ["nilwen", "La route de l'est passait là. " + ("Du feu devrait en venir à bout." if Etat.essences.has("brulant") else "Il faudrait quelque chose de très chaud. Nous reviendrons.")]])
	if not ici(p): return false
	if Reserve.ici(p): return reserve.histoire(p)
	if not Etat.fait("b_porte"):
		if p.distance_to(GENS.grumo[0]) < 5.0:
			if Etat.fait("b_ardoise"): _garant(); return true
			if not Etat.fait("b_ferme"): return _dire("b_ferme", [["grumo", "Mille excuses. Le Bazar est fermé aux inconnus."], ["haru", "On n'est pas des inconnus, on est..."], ["grumo", "Je ne vous connais pas. C'est, je le crains, la définition."], ["nilwen", "Il nous faudrait quelqu'un du pays. Pik, peut-être."]])
		return false
	if Etat.fait("b_enseigne") and not Etat.fait("b_aveu") and marche <= 0.0 and p.distance_to(MAT) < 20.0: _aveu(); return true # partie quittee pendant que Pik marchait
	if Etat.fait("r_fin") and not Etat.fait("b_fin") and p.distance_to(MAT) < 13.0: _fete(); return true
	if not Etat.fait("b_vu") and p.distance_to(MAT) < 20.0: return _dire("b_vu", [["haru", "C'est immense ! Et... c'est très calme, pour un marché."], ["nilwen", "Regarde les enseignes. Elles sont toutes blanches."], ["pik", "Avant, on s'entendait à peine crier. C'était merveilleux."], ["pik", "Allez voir Mère Babiole, près du mât. Moi, je... je vais rester un peu en arrière."]], func() -> void: jeu.hud.banniere("LE GRAND BAZAR"))
	return false
func _garant() -> void:
	_dire("b_porte", [["grumo", "Halte. Mille excuses, je dis toujours halte."], ["haru", "Tu portais un masque d'encre, toi aussi ?"], ["grumo", "Trois ans. On m'a dit que je criais. J'en suis confus. Depuis, je dis s'il vous plaît."], ["grumo", "Vous pouvez passer. Le petit monsieur derrière le tonneau, non."], ["pik", "Quel petit monsieur ? Il n'y a personne. C'est un tonneau qui parle."], ["grumo", "Pik. Ta page du registre est vide depuis trois ans. Personne ne passe avec une page vide."], ["haru", "Et si quelqu'un se porte garant ?"], ["grumo", "Alors sa dette devient la vôtre. Chez nous, on ne dit pas merci, on dit « je te dois ». Une dette, c'est un lien."], ["haru", "Écris mon nom. Haru. Je réponds de lui."], ["pik", "..."], ["nilwen", "Il se tait. Haru, tu l'as cassé."]], func() -> void:
		Sons.jouer("porte", PORTE); R.barriere.create_tween().tween_property(R.barriere, "rotation:z", -1.3, 0.9).set_trans(Tween.TRANS_BACK); R.porte_col.set_deferred("disabled", true); jeu._xp(60); jeu.hud.toast("Ta première dette est écrite au registre du Bazar."); jeu.garder())
func _registre() -> void: jeu.hud.dire([["haru", "Des noms, des dettes, des traits de plume... Et des trous. Des pages entières de trous."], ["nilwen", "L'Encre n'a pas mangé les objets. Elle a mangé qui devait quoi à qui."]] if not Etat.fait("b_fin") else [["haru", "« Pik doit : trois ans. Payé : un peu. Revient demain. »"]])
func _parler(e: String) -> void:
	if e == "grumo" and not Etat.fait("b_porte"): jeu.hud.dire([["grumo", "Le Bazar est fermé aux inconnus. Mille excuses. Vraiment."]]); return
	if e == "babiole" and not Etat.fait("b_babiole"): _babiole(); return
	if e == "poisse" and Etat.fait("b_babiole") and not Etat.fait("b_poisse"): _dire("b_poisse", [["poisse", "Touche pas, ça col... Trop tard."], ["haru", "Ma manche !"], ["poisse", "C'est de la bonne. Elle tient les toits, les roues, et un cousin que je n'aimais pas trop."], ["poisse", "Mais depuis que l'Encre est passée, elle ne prend plus. Comme si les choses ne voulaient plus se toucher."], ["nilwen", "Haru, regarde au fond de la marmite. Il y a un mot."]]); return
	if jeu.quetes.parler(e) or jeu.royaume.parler(e): return
	var L: Array = {"babiole": [["babiole", "Le registre, petit. Quand une ligne s'efface, deux personnes se perdent d'un coup."]],
		"grumo": [["grumo", "Je vous en prie. Après vous. Attention à la marche. Il n'y a pas de marche, mais attention."]],
		"poisse": [["poisse", "Touche pas, ça col... Trop tard. Attends, j'ai du solvant. Le solvant colle aussi."]],
		"ourlet": [["ourlet", "Je n'habille pas les gens, je les révèle. Vous, par exemple, vous êtes... attendez, de quel côté êtes-vous ?"]],
		"zita": [["zita", "C'est l'étal de Pik. Je vends des cailloux en attendant."], ["haru", "En attendant quoi ?"], ["zita", "Ben, Pik."]]}[e]
	if e == "zita" and Etat.fait("b_fin"): L = [["zita", "Pik revient demain. Il l'a dit. Et après-demain aussi, c'est écrit au registre."]]
	jeu.hud.dire(L)
func _babiole() -> void:
	_dire("b_babiole", [["babiole", "Haru, garant de Pik. L'encre est encore fraîche. Approche, que je voie la tête d'un imprudent."], ["haru", "Qu'est-ce qui est arrivé au Bazar ?"], ["babiole", "Un matin, les enseignes étaient blanches. Le lendemain, la moitié du registre. Puis les gens ont oublié à qui ils devaient. Alors ils ont arrêté de se parler."], ["babiole", "Moi, j'ai oublié le nom de mon mari. Quarante ans de dettes entre nous. Je sais qu'il chantait faux."], ["nilwen", "Je suis désolée."], ["babiole", "Ne sois pas désolée, sois utile. La grande enseigne est tombée du mât. Si elle remonte, ils lèveront peut-être le nez."], ["haru", "Recoller les choses, c'est mon métier."], ["babiole", "Alors va voir Poisse. Elle fait la meilleure colle du monde. Ne lui serre pas la main."]], func() -> void: jeu._xp(40))
func pik() -> bool: # ce qu'il dit loin de sa boutique
	if ou == "val": return false
	if ou == "porte": jeu.hud.dire([["pik", "Chut ! Je suis un tonneau."]]); return true
	if fete: jeu.hud.dire([["pik", "J'ai payé un peu. Ça fait drôle. C'est comme avoir les poches vides, mais en bien."]]); return true
	if Etat.fait("r_fin") and ou == "mat": jeu.hud.dire([["pik", "Je répète. « Chers tous. » Non. « Salut. » Non plus."]]); return true
	if ou == "grille": jeu.hud.dire([["pik", "Trois crochets, trois étiquettes. Je compte. J'attends. Je n'aime pas attendre."]]); return true
	if jeu.quetes.parler("pik"): return true
	jeu.hud.dire([["pik", "Tu as vu la petite, à mon étal ? Elle vend des cailloux. Elle les a rangés par taille."], ["pik", "Je lui avais dit « je reviens tout de suite ». C'était il y a trois ans."]], func() -> void: jeu.hud.ouvrir("etabli:pik")); return true
func objectif() -> String:
	if Reserve.ici(jeu.heros.global_position): return reserve.objectif()
	if not Etat.fait("b_ardoise"): return "Passe voir l'étal de Pik, à Aubeclaire"
	if not Etat.fait("b_croute"): return "Suis les traces de Pik, à l'est de la clairière des gobelins"
	if not Etat.fait("b_porte"): return "Suis la route de l'est jusqu'au portique"
	if not Etat.fait("b_babiole"): return "Parle à Mère Babiole, près du grand mât du Bazar"
	if not Etat.fait("b_poisse"): return "Parle à Poisse, qui fait la colle du Bazar"
	if not Etat.essences.has("collant"): return "Lis l'Essence dans la marmite de Poisse"
	if not Etat.fait("b_enseigne"): return "Recolle la grande enseigne en haut du mât : LÉGER, puis COLLANT"
	if Etat.fait("b_fin"): return "Explore Aurelune. La lune est encore fêlée" if jeu.encre.nombre() >= 6 else "Il reste des noms dans l'Encre, près des pages noires (%d sur 6)" % jeu.encre.nombre()
	if Etat.fait("r_fin"): return "Rejoins tout le monde au pied du grand mât"
	return "Rejoins la Grande Réserve, après le cimetière des chariots"
func but() -> Vector3:
	if Reserve.ici(jeu.heros.global_position): return reserve.but()
	if Etat.fait("b_fin"): return jeu.encre.page_suivante()
	if Etat.fait("r_fin"): return MAT
	if not Etat.fait("b_ardoise"): return Vector3(1.8, 0, 7.6)
	if not Etat.fait("b_croute"): return CROUTE
	if not Etat.fait("b_porte"): return GENS.grumo[0]
	return jeu.pnj.babiole.global_position if not Etat.fait("b_babiole") else (jeu.pnj.poisse.global_position if not Etat.fait("b_poisse") else (Vector3(122.8, 3, 0.4) if not Etat.essences.has("collant") else (C.enseigne.position if not Etat.fait("b_enseigne") else Vector3(166, 5, -82.4))))
