class_name Encre extends Node
# Le troisieme monde : l'Encre, l'Aurelune ou plus rien n'a de nom. Une chose y est un fantome ; un mot lui donne un corps, et COLLANT en donne aussi un a ce qui la touche.
# On n'y change rien : on en rapporte ce qui etait perdu.
const NOMS := ["Fripon", "Ronflard", "Câline", "Bigorneau", "Moustique", "Anselme"]
const LIEUX := {"ens_1": [Vector3(-4.5, 0.0, 9.5), "n_aube"], "ens_2": [Vector3(-1.0, 2.6, -2.7), "n_aube"], "ens_3": [Vector3(-128.5, 0.0, -3.4), "n_sylv"], "ens_4": [Vector3(-138.0, 3.9, -0.2), "n_sylv"], "ens_5": [Vector3(-563.0, 0.0, -8.0), "n_bras"], "ens_6": [Vector3(-576.0, 0.0, -9.0), "n_bras"]}
var jeu; var m: Monde; var F: Array[Chose] = []; var R := {}; var C := {}; var pages := {}; var vus := {}; static var trait_: ShaderMaterial
func fantome(id: String, page: String, p: Vector3, forme: String, demi: Vector3, a := 0.0) -> Chose:
	var c := Chose.new(); c.jeu = jeu; c.genre = "fantome"; c.id = id; c.forme = forme; c.demi = demi; c.rayon = maxf(1.2, minf(2.4, demi.x)); c.position = p; c.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(c); jeu.choses.append(c); c.corps.rotation.y = a; c.set_meta("page", page); F.append(c); C[id] = c; return c
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	# le Trou d'encre : trois dalles, une caisse sur sa plaque, une grille
	for i in 3: var c := fantome("trou%d" % i, "n_res", Vector3(-910, -0.2, -23.4 - 8.6 * i), "dalle_oubli", Vector3(2.7, 0.2, 4.2)); c.corps.position.y = 0.2
	fantome("trou_caisse", "n_res", Vector3(-906.4, 0.67, -17.2), "caisse", Vector3(0.67, 0.67, 0.67)); R.plaque = m.poser("dalle_poids", -906.4, -17.2)
	R.grille = m.poser("grille_reserve", -910, -47.4); R.grille_col = m.boite(Vector3(-910, 3, -47.4), Vector3(13, 6, 0.6)); for i in 3: R.grille.find_child("tag%d" % i, true, false).visible = false
	# les noms perdus, et de quoi les atteindre
	fantome("aube0", "n_aube", Vector3(-1.0, 0.3, 0.0), "bloc_oubli", Vector3.ONE); fantome("aube1", "n_aube", Vector3(-1.0, 1.6, -2.7), "bloc_oubli", Vector3.ONE)
	for i in 3: fantome("sylv%d" % i, "n_sylv", Vector3(-138.0, m.sol(-138, 4) + 0.3 + 1.3 * i, 4.0 - 2.1 * i), "bloc_oubli", Vector3.ONE)
	for i in 4: var d := Vector3(sin(i * PI / 2), 0, cos(i * PI / 2)) * 1.3; fantome("bras%d" % i, "n_bras", Vector3(-576, m.sol(-576, -9) + 1.3, -9) + d, "grille_oubli", Vector3(1.3, 1.3, 0.12) if i % 2 == 0 else Vector3(0.12, 1.3, 1.3), i * PI / 2)
	for id: String in LIEUX:
		var q: Vector3 = LIEUX[id][0]; var n := Modele.creer("etiquette"); q.y += m.sol(q.x, q.z) if id != "ens_4" else m.sol(-138, 4); n.position = q + Vector3.UP * 0.5; m.noeuds[Regions.de(q.x)].add_child(n); n.visible = false; R[id] = n
		inter.append({"p": q, "m": 2, "r": 1.1 if id == "ens_6" else 1.9, "txt": "Relever ce nom perdu", "si": func() -> bool: return jeu.avant.ici == LIEUX[id][1] and not Etat.fait(id) and jeu.heros.is_on_floor() and absf(jeu.heros.global_position.y - q.y) < 0.9, "f": _nom.bind(id)})
	# deux habitants de l'Encre
	for q: Array in [["pik", "pik_encre", Vector3(5.6, 0, 5.4), -1.2], ["haru", "sans_nom", Vector3(-566.0, 0, -7.6), 2.6]]:
		var a := Acteur.new(q[0]); a.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(a); jeu.pnj[q[1]] = a; a.position = Vector3(q[2].x, m.sol(q[2].x, q[2].z), q[2].z); a.rotation.y = q[3]; a.teindre(Color(0.42, 0.38, 0.56, 0.75) if q[0] == "pik" else Color(0.10, 0.06, 0.18, 0.95)); a.param("encre", 0.6 if q[0] == "pik" else 1.0); a.visible = false
		if q[1] == "sans_nom": var o := StandardMaterial3D.new(); o.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; o.albedo_color = Color("#120b22"); for x in a.mailles: x.material_override = o
	inter.append({"qui": "pik_encre", "m": 2, "r": 2.4, "txt": "Parler au petit marchand", "si": func() -> bool: return jeu.pnj.pik_encre.visible, "f": _pik}); inter.append({"qui": "sans_nom", "m": 2, "r": 2.6, "txt": "S'asseoir à côté de lui", "si": func() -> bool: return jeu.pnj.sans_nom.visible, "f": _sans_nom})
func page_suivante() -> Vector3: # la page noire du prochain nom perdu
	for id: String in LIEUX:
		if not Etat.fait(id): return Avant.PAGES[LIEUX[id][1]].page
	return Bazar.MAT
func nombre() -> int: return LIEUX.keys().filter(func(id: String) -> bool: return Etat.fait(id)).size()
func solide(c: Chose) -> bool: # un mot, ou une voisine qui colle
	if c.get_meta("page") == "n_res" and Etat.fait("r_trou"): return true
	if c.essence != "": return true
	if c.get_meta("page") == "n_bras" and C.bras0.essence == "collant": return true
	for o in F: if o != c and o.essence == "collant" and o.visible and c.touche_a(o): return true
	return false
func montrer() -> void: # apres chaque changement de monde
	var a: Avant = jeu.avant; var dans: bool = a.monde == 2
	for c in F:
		var la: bool = dans and c.get_meta("page") == a.ici or c.id in ["trou0", "trou1", "trou2"] and Etat.fait("r_trou"); c.visible = la; c.actif = la and not c.id in ["trou0", "trou2"] and not (Etat.fait("r_trou") and c.get_meta("page") == "n_res"); c.set_meta("la", la); c.matiere(la and solide(c), true)
	if dans and a.ici == "n_bras" and not Etat.fait("ens_6"): C.bras0.sceller("collant")
	for id: String in LIEUX: R[id].visible = dans and a.ici == LIEUX[id][1] and not Etat.fait(id)
	for k: String in vus: if jeu.pnj.has(k): jeu.pnj[k].visible = vus[k]
	vus.clear()
	if dans: for k: String in jeu.pnj: vus[k] = jeu.pnj[k].visible; jeu.pnj[k].visible = false
	jeu.pnj.pik_encre.visible = dans and a.ici == "n_aube"; jeu.pnj.sans_nom.visible = dans and a.ici == "n_bras"
	if Etat.fait("r_trou"): m.ponts["r_trou"] = [Rect2(-912.7, -45.0, 5.4, 26.0), 0.0]
	else: m.ponts.erase("r_trou")
	_grille(1.0)
func _grille(k: float) -> void:
	var c: Chose = C.trou_caisse; var pese: bool = jeu.avant.monde == 2 and c.visible and solide(c) and c.poids() > 0; var o: bool = Etat.fait("r_trou") or pese; var y := -6.4 if o else 0.0
	if k < 1.0 and absf(R.grille.position.y - y) > 6.3 and jeu.heros.global_position.x < -830.0: Sons.jouer("porte", jeu.heros.global_position + Vector3(0, 0, -6)); jeu.secouer(0.12)
	R.grille.position.y = lerpf(R.grille.position.y, y, k); R.grille_col.set_deferred("disabled", o); R.plaque.find_child("plateau", true, false).position.y = 0.0 if pese else 0.07; R.plaque.visible = not Etat.fait("r_trou")
var dit := {}
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func mecanismes(dt: float) -> void:
	var a: Avant = jeu.avant; var p: Vector3 = jeu.heros.global_position; if Reserve.ici(p): _grille(1 - exp(-2.4 * dt))
	if a.monde != 2: return
	for id: String in LIEUX: if R[id].visible: R[id].rotation.y = jeu.t * 1.1
	if a.ici != "n_res" or jeu.voyage: return
	var c: Chose = C.trou_caisse; if c.essence == "leger": _indice("leger", "La caisse a un corps, mais elle flotte : la plaque ne sent rien.")
	elif solide(c) and C.trou1.essence != "" and C.trou1.essence != "collant": _indice("seule", "Une seule dalle a un corps. Quel mot ferait tenir ses voisines avec elle ?")
	if p.z < -48.6 and jeu.heros.is_on_floor(): _traverse()
func _traverse() -> void:
	Etat.faire("r_trou"); jeu._xp(120); await jeu.avant.basculer(0, "")
	Sons.jouer("resolu", jeu.heros.global_position); jeu.hud.dire([["haru", "On est rentrés. Et le pont... il est revenu avec nous."], ["nilwen", "De l'Avant, on garde ce qu'on y fait. De l'Encre, on rapporte ce qui était perdu."], ["haru", "Écoute. Quelqu'un tape du marteau, là-bas."]], func() -> void: jeu.garder())
func _nom(id: String) -> void:
	var n: String = NOMS[nombre()]; Etat.faire(id); R[id].visible = false; var p: Vector3 = R[id].global_position; Fx.gerbe(jeu, p, Color("#ffe27a"), 34, 5.0, 0.09, 1.1); Fx.onde(jeu, p, 3.0, Color("#ffe27a"), 0.6); Sons.jouer("mot", p); jeu._xp(60); jeu.hud.toast("Un nom retrouvé : « %s » (%d sur 6)" % [n, nombre()])
	if nombre() == 6: jeu.hud.dire([["haru", "« Anselme ». C'est le dernier. L'étiquette sent la violette."], ["nilwen", "Comme les mains de Mère Babiole."]])
func _pik() -> void:
	if Etat.fait("n_pik") and jeu.lune.pik_encre(): return
	if Etat.fait("n_pik"): jeu.hud.dire([["pik_encre", "Je range mes affaires. J'en ai pour une minute. Tu lui diras, à l'autre moi, qu'il a de la chance ?"]]); return
	jeu.sylve._dire("n_pik", [["pik_encre", "Rien à vendre. Je garde la place."], ["haru", "Pour qui ?"], ["pik_encre", "Pour quand on m'invitera."], ["nilwen", "Haru. Ici, personne n'est jamais tombé du ciel. Personne ne lui a parlé."], ["haru", "Viens à Aubeclaire, Pik. Il y a de la place."], ["pik_encre", "...Tu connais mon nom ?"], ["pik_encre", "Attends. Attends, je note. « Quelqu'un est venu. » Voilà. Ça tient sur la ligne."]], func() -> void: jeu.pnj.pik_encre.jouer("joie"))
func _sans_nom() -> void:
	if Etat.fait("n_moi"): jeu.hud.dire([["???", "Tu es revenu t'asseoir. C'est étrange. Personne ne revient."]]); return
	jeu.sylve._dire("n_moi", [["haru", "Vous êtes... de ma taille."], ["???", "Ici, j'ai gagné. Plus rien ne se perd. Plus rien ne change."], ["haru", "Et vous êtes content ?"], ["???", "Je ne sais plus à qui le dire."], ["haru", "Dites-le-moi."], ["???", "...Va-t'en. S'il te plaît. Avant que je m'habitue."]])
func histoire(_p: Vector3) -> bool:
	var a: Avant = jeu.avant; var s: Sylve = jeu.sylve
	if a.ici == "n_res" and not Etat.fait("n_vu"): return s._dire("n_vu", [["nilwen", "Haru ? Il n'y a plus de couleurs. Plus un bruit."], ["haru", "C'est le même couloir. Mais tout est barré, comme des mots qu'on a rayés."], ["nilwen", "Ma main passe à travers cette caisse. Elle n'a plus de corps."], ["haru", "Elle n'a plus de nom. Alors il suffit peut-être de lui donner un mot."], ["nilwen", "Et le pont ? La première dalle et la dernière sont trop usées pour porter un mot. Il ne reste que celle du milieu."]], func() -> void: jeu.hud.banniere("L'ENCRE"))
	if a.ici == "n_aube" and not Etat.fait("n_aube_vu"): return s._dire("n_aube_vu", [["haru", "Aubeclaire... Il n'y a personne à la forge. Pas de feu, pas une enseigne."], ["nilwen", "C'est l'Aurelune où tu n'es jamais venu."], ["haru", "Il y a un nom qui brille, là. On va le ramener chez lui."]])
	if a.ici == "n_sylv" and not Etat.fait("n_sylv_vu"): return s._dire("n_sylv_vu", [["nilwen", "Sylverine. Même la fontaine s'est arrêtée au milieu d'une goutte."], ["haru", "Un nom tout en haut, et trois marches rayées qui se touchent."]])
	if a.ici == "n_bras" and not Etat.fait("n_bras_vu"): return s._dire("n_bras_vu", [["haru", "Le foyer est éteint. Et il y a quelqu'un, assis devant."], ["nilwen", "Regarde cette cage : une seule de ses grilles porte un mot. Elle tient ses voisines."]])
	return true
func objectif() -> String:
	var a: Avant = jeu.avant
	if a.ici == "n_lun": return "Ces trois marches n'ont plus de nom. Donne-leur un corps, et saute" if not Etat.fait("f_mq3") else "Reviens en Aurelune quand tu veux"
	if a.ici == "n_res": return "Traverse le Trou d'encre : donne un corps à ce qui n'a plus de nom"
	var r: int = LIEUX.keys().filter(func(id: String) -> bool: return LIEUX[id][1] == a.ici and not Etat.fait(id)).size()
	return "Reviens en Aurelune quand tu veux" if r == 0 else "Relève les noms perdus (encore %d ici)" % r
func but() -> Vector3:
	var a: Avant = jeu.avant; if a.ici == "n_lun": return Felure.MARQUES[2]
	if a.ici == "n_res": return Vector3(-910, 0, -46)
	for id: String in LIEUX: if LIEUX[id][1] == a.ici and not Etat.fait(id): return R[id].global_position
	return Avant.PAGES[a.ici].page
