class_name Mines extends Node
# Chapitre 3 : les mines des nains. Le tunnel gele, la galerie des wagonnets, Braseval.
const COMBATS := [{"id": "m_galerie", "niv": 8, "c": Vector3(-546, 0, 28), "r": 10.5, "vagues": [["givrelin", "givrelin"], ["givrelin", "noctuelle", "givrelin"]]}]
const NAINS := {"torvald": [Vector3(-566.2, 0, -18.4), -0.7], "mirza": [Vector3(-560.6, 0, -10.6), -1.9], "pepin": [Vector3(-577.4, 0, -5.4), 2.2]}
const LAMPES := [Vector2(-508.6, 35.6), Vector2(-529.4, 31.9), Vector2(-553.6, 21.4), Vector2(-555.1, 7.2), Vector2(-594.2, -17.0)]
const WAGONS := [Vector2(-507.0, 43.6), Vector2(-537.6, 35.2), Vector2(-574.4, 1.2), Vector2(-612.4, -3.8), Vector2(-629.0, -28.0), Vector2(-86.0, -59.6)]
const PIMENTS := [Vector2(-541.0, 21.2), Vector2(-552.6, 31.4), Vector2(-573.0, -29.2), Vector2(-609.4, -6.4), Vector2(-611.4, -28.4), Vector2(-630.0, -6.0), Vector2(-616.0, -36.6), Vector2(-641.0, -15.4)]
const FOURNEAU := Vector3(-641.6, 6, -18.4)
const FROIDS := [["m_feu1", Vector2(-546, 28), 13.0], ["m_feu2", Vector2(-620, -16), 17.0]]   # le froid mord tant que ce brasero est eteint
const ENTREE := Vector3(-92, 5.7, -71.2); const FOYER := Vector3(-570, 2.6, -14)
var jeu; var m: Monde; var C := {}; var R := {}; var gele := 0.0; var dit := 0.0
static func ici(p: Vector3) -> bool: return Regions.de(p.x) in ["mines", "fourneau"]
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	_glace("m_glace1", Vector3(-92, 5.7, -70.9), 0.0); _glace("m_glace2", Vector3(-526, 0, 35), atan2(-18.0, -6.0)); _brasero("m_feu1", -538.4, 22.6)
	inter.append({"p": ENTREE, "r": 2.4, "txt": "Entrer dans les mines", "si": func() -> bool: return Etat.fait("m_glace1"), "f": func() -> void: await jeu.sylve._aller(Vector3(-512, 0, 41), 0.3); jeu.hud.banniere("CHAPITRE 3 : LE FEU SOUS LA GLACE" if not Etat.fait("m_vu") else "LES MINES DES NAINS")})
	inter.append({"p": Vector3(-512, 0, 45.4), "r": 2.4, "txt": "Ressortir vers la forêt", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(Vector3(-92, 0, -66.5), PI)})
	m.poser("tunnel_nain", -512, 47.4, PI)
	# la galerie : le wagonnet roule sur ses rails jusqu'au pied de la corniche
	var a := Vector3(-538, 0, 27); var b := Vector3(-549.95, 0, 19.75); var cap := atan2(b.x - a.x, b.z - a.z); var n := ceili(a.distance_to(b) / 3.0)
	for i in n + 1: var p := a.lerp(b, float(i) / n); m.poser("rail", p.x, p.z, cap)
	C.wagon = jeu._chose("wagonnet", "wagon", Vector3(a.x, 0.9, a.z)); C.wagon.rotation.y = cap; C.wagon.but = Vector3(b.x, 0.9, b.z); C.wagon.pret = func() -> bool: return Etat.fait("m_feu1")
	for q: Array in [[-520.5, 36.8, 1.25], [-532.5, 32.8, 1.25], [-554.5, 11.8, 0.56], [-559.5, 4.0, 0.56]]: m.poser("etai", q[0], q[1], q[2])
	# Braseval, autour de son feu
	R.foyer = m.poser("foyer", FOYER.x, FOYER.z); R.lum = _lampe(FOYER + Vector3.UP * 3.2, 17.0, 1.7); R.lum1 = _lampe(C.m_feu1.position + Vector3.UP * 1.6, 9.0, 1.4); m._cyl(FOYER, 2.5, 1.4)
	for q: Array in [["maison_naine", -582, -8], ["maison_naine2", -580, -23], ["maison_naine", -561, -26], ["maison_naine2", -556.5, -13]]: var v := atan2(FOYER.x - q[1], FOYER.z - q[2]); m.poser(q[0], q[1], q[2], v); m.boite(Vector3(q[1], FOYER.y + 1.5, q[2]), Vector3(5.0, 3.0, 3.8) if q[0] == "maison_naine2" else Vector3(4.0, 3.0, 3.4), v)
	for e: String in NAINS:
		var n1 := Acteur.new(e); n1.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(n1); jeu.pnj[e] = n1; var p: Vector3 = NAINS[e][0]; n1.position = Vector3(p.x, m.sol(p.x, p.z), p.z); n1.rotation.y = NAINS[e][1]; inter.append({"qui": e, "r": 2.3, "txt": "Parler à " + Hud.QUI[e][0], "si": func() -> bool: return Etat.fait("m_braseval"), "f": _parler.bind(e)})
	m.poser("comptoir", -561.6, -10.0, -1.9); m.boite(Vector3(-561.6, FOYER.y + 0.6, -10.0), Vector3(2.7, 1.4, 1.1), -1.9); m.poser("enclume", -563.6, -20.4, 0.6); m._cyl(Vector3(-563.6, FOYER.y, -20.4), 0.5, 0.9)
	for i in LAMPES.size(): var q: Vector2 = LAMPES[i]; var c: Chose = jeu._chose("lampe", "lampe_%d" % i, Vector3(q.x, m.sol(q.x, q.y) + 0.8, q.y)); C[c.id] = c; c.pris.connect(_eclairer.bind(c))
	for i in WAGONS.size(): var q: Vector2 = WAGONS[i]; m.poser("wagonnet", q.x, q.y, i * 1.3, 0.92, 0.62); var c: Chose = jeu._chose("gel", "wag_%d" % i, Vector3(q.x, m.sol(q.x, q.y) + 0.5, q.y)); c.rotation.y = i * 1.3; C[c.id] = c; c.pris.connect(_degeler.bind(c)); m._cyl(Vector3(q.x, m.sol(q.x, q.y), q.y), 0.7, 0.9)
	for q: Vector2 in PIMENTS: jeu.recolte(q, "piment", "piment", "Cueillir le piment-braise")
	# le lac de cristal : ses sources soulevent, son brasero rechauffe
	R.lac = m.poser("lac_glace", -620, -16, 0.0, 1.0, 0.02); _brasero("m_feu2", -607.5, -11.5); R.lum2 = _lampe(C.m_feu2.position + Vector3.UP * 1.6, 9.0, 1.4)
	for q: Array in [["src1", -618.0, -29.8], ["src2", -633.0, -17.8]]: C[q[0]] = jeu._chose("source", q[0], Vector3(q[1], m.sol(q[1], q[2]) + 0.05, q[2]))
	for q: Array in [[-592.0, -14.6, PI / 2 + 0.1], [-600.5, -15.4, PI / 2 + 0.1]]: m.poser("etai", q[0], q[1], q[2])
	m.poser("porte_fourneau", -642.5, -18.4, PI / 2); m.boite(Vector3(-644.2, 8.5, -18.4), Vector3(1.4, 6, 7)); inter.append({"p": FOURNEAU, "r": 2.8, "txt": "Entrer dans le Grand Fourneau", "si": func() -> bool: return true, "f": _entrer})
func _entrer() -> void: await jeu.sylve._aller(Vector3(-750, 0, 29.5), 0.0); jeu.hud.banniere("LE GRAND FOURNEAU")
func _eclairer(c: Chose) -> void: Etat.faire(c.id); Sons.jouer("flamme", c.global_position, 0.7); Fx.gerbe(jeu, c.global_position + Vector3.UP * 0.7, Color("#ffd36b"), 16, 4, 0.08, 0.8); jeu.hud.toast("Une lampe de Pépin se rallume. (%d sur 5)" % jeu.quetes._compte("lampe_")); jeu._xp(10); jeu.garder()
func _degeler(c: Chose) -> void: Etat.faire(c.id); Sons.jouer("fonte", c.global_position); Fx.gerbe(jeu, c.global_position, Color("#d8f7ff"), 24, 4.5, 0.11, 0.9, -3.0); jeu.hud.toast("%s est dégelé ! (%d sur 6)" % [["Mireille", "Tonton", "La Grosse", "Petit-Pois", "Gérard", "L'autre"][int(c.id.right(1))], jeu.quetes._compte("wag_")]); jeu._xp(15); jeu.garder()
func _parler(e: String) -> void:
	if e == "torvald" and not Etat.fait("m_torvald"):
		jeu.sylve._dire("m_torvald", [["torvald", "Halte. Un humain, une elfe, et... trois bestioles qui brillent. La semaine est complète."], ["haru", "On vient rallumer le Grand Fourneau."], ["torvald", "Ha ! Rien que ça. Vingt hivers qu'il dort sous la glace, et Mamie Ambrine avec lui."], ["torvald", "Elle a soufflé dessus toute sa vie. La nuit du gel, elle est restée souffler. Voilà."], ["nilwen", "Et ce feu-ci ?"], ["torvald", "La dernière braise. Quand elle mourra, on remontera vivre au soleil. Comme des champignons."], ["haru", "Comment on entre dans le Fourneau ?"], ["torvald", "Par le lac de cristal, à l'ouest. La porte est tout en haut. Il y avait des sources chaudes, elles nous soulevaient comme des plumes... Elles dorment, elles aussi."]], func() -> void: jeu.hud.toast("Le lac de cristal est à l'ouest de Braseval.")); return
	if jeu.quetes.parler(e) or jeu.royaume.parler(e): return
	var L: Array = {"torvald": [["torvald", "Le lac est à l'ouest. Marche sur la glace claire, jamais sur la sombre. Je plaisante. Elles se valent."]], "mirza": [["mirza", "Asseyez-vous près de la marmite ! Tout est à échanger, sauf la marmite."]],
		"pepin": [["pepin", "Ma prochaine lampe volera. Ou elle explosera. Ou les deux, dans cet ordre."]] if jeu.quetes.etat("lampes") != 1 else [["pepin", "Il y en a une dans l'entrée, une dans le tunnel, une près des rails, une dans la montée, et une vers le lac !"]]}[e]
	jeu.hud.dire(L, func() -> void: if e == "mirza": jeu.hud.ouvrir("etabli:mirza"))
func _lampe(p: Vector3, r: float, f: float, ou := "mines") -> OmniLight3D:
	if Etat.finesse < 2: return null
	var l := OmniLight3D.new(); l.position = p; l.omni_range = r; l.light_energy = f; l.light_color = Color("#ffb43c"); l.shadow_enabled = false; m.noeuds[ou].add_child(l); return l
func _glace(id: String, p: Vector3, a: float) -> void: var c: Chose = jeu._chose("glace", id, p + Vector3.UP * 1.7); c.rotation.y = a; C[id] = c; c.pris.connect(_fondue.bind(c))
func _brasero(id: String, x: float, z: float) -> void: var c: Chose = jeu._chose("brasero", id, Vector3(x, m.sol(x, z) + 0.55, z)); C[id] = c; c.pris.connect(_allume.bind(c))
func _fondue(c: Chose) -> void:
	Etat.faire(c.id); Sons.jouer("fonte", c.global_position); for k in 3: Fx.gerbe(jeu, c.global_position + Vector3.UP * (k - 1), Color("#d8f7ff"), 20, 4.5, 0.12, 0.9, -3.0)
	get_tree().create_timer(1.0, false).timeout.connect(func() -> void: Sons.jouer("resolu", jeu.heros.global_position); jeu.garder())
func _allume(c: Chose) -> void:
	Etat.faire(c.id); Sons.jouer("flamme", c.global_position); Fx.onde(jeu, c.global_position - Vector3.UP * 0.4, 6.0, Chose.COULEURS.brulant, 0.9); Fx.gerbe(jeu, c.global_position + Vector3.UP * 0.8, Color("#ffd36b"), 30, 6, 0.09, 0.9)
	jeu.hud.toast("Le froid recule, et le givre du wagonnet fond." if c.id == "m_feu1" else "Le froid recule autour du lac.")
	jeu.garder()
func remettre() -> void:
	if Etat.fait("m_fin"): Etat.faire("m_torvald")
	gele = 0.0; dit = 0.0; for e: String in NAINS: jeu.pnj[e].jouer("repos")
func mecanismes(dt: float) -> void:
	var h: Vector3 = jeu.heros.global_position; dit -= dt; if not ici(h): gele = 0.0; return
	if Fourneau.ici(h): gele = 0.0; jeu.fourneau.mecanismes(dt); return
	var f: Node3D = R.foyer.find_child("flamme", true, false); f.scale = Vector3(0.45, 0.32 + 0.04 * sin(jeu.t * 7.0), 0.45)
	if R.lum2: R.lum2.visible = Etat.fait("m_feu2")
	if R.lum1: R.lum1.visible = Etat.fait("m_feu1"); R.lum1.light_energy = 1.4 + 0.18 * sin(jeu.t * 9.0); R.lum.light_energy = 1.7 + 0.2 * sin(jeu.t * 6.0)
	var froid := false; for q: Array in FROIDS: if jeu.avant.monde == 0 and not Etat.fait(q[0]) and Vector2(h.x, h.z).distance_to(q[1]) < q[2]: froid = true
	gele = clampf(gele + (dt * 0.25 if froid else -dt * 0.8), 0.0, 1.0)
	if gele >= 1.0 and jeu.joue and not jeu.heros.bloque and jeu.arene.is_empty() and jeu.hud.lignes.is_empty() and Etat.vie > Etat.vie_max() * 0.35: # il affaiblit, il ne tue pas
		Etat.vie = maxf(Etat.vie_max() * 0.35, Etat.vie - Etat.vie_max() * 0.02 * dt); if dit <= 0.0: dit = 14.0; jeu.hud.toast("Le froid te mord. Il faudrait du feu, et vite.")
func bouche(p: Vector3) -> bool: # Nilwen ne traverse pas la glace
	if Fourneau.ici(p): return jeu.fourneau.bouche(p)
	for id: String in ["m_glace1", "m_glace2"]: if not Etat.fait(id) and Vector2(p.x - C[id].position.x, p.z - C[id].position.z).length() < 1.7: return true
	return false
func air() -> String: var p: Vector3 = jeu.heros.global_position; return "fourneau" if Fourneau.ici(p) else "braseval" if Vector2(p.x - FOYER.x, p.z - FOYER.z).length() < 19.0 else "mines"
func refuge() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; var b := Vector3(-512, 0, 40); if Fourneau.ici(p): return jeu.fourneau.refuge()
	if Etat.fait("m_braseval") and p.distance_to(Vector3(-566, 2.6, -2)) < p.distance_to(b): b = Vector3(-566, 0, -2)
	if Etat.fait("m_lac") and p.x < -603.0: b = Vector3(-608, 0, -17)
	return Vector3(b.x, m.sol(b.x, b.z) + 0.3, b.z)
# ------------------------------------------------------------------ histoire
func forge() -> bool: # Dagna, apres l'Arbre-Mere : l'Essence de sa forge
	if not Etat.fait("s_fin") or Etat.essences.has("brulant"): return false
	if not Etat.fait("bati_forge"): jeu.hud.dire([["dagna", "Les mines ? Rien ne fond, là-bas, sans un vrai feu de nain. Et moi, je n'ai pas de forge."], ["dagna", "Huit éclats de lune, et je t'allume de quoi faire pleurer un glacier."]]); return true
	jeu._apprendre("brulant", [["dagna", "Les mines de Braseval. J'y suis née, petit. J'en suis partie il y a vingt ans."], ["haru", "Pourquoi ?"], ["dagna", "Une nuit, tout a gelé. Le Grand Fourneau, et ma grand-mère avec. Elle s'appelait Ambrine. Je n'ai pas su la sortir de là."], ["nilwen", "Dagna... Tu ne nous l'as jamais dit."], ["dagna", "On ne me l'a jamais demandé. Regarde plutôt mon feu. Il vient du sien. Dis-moi ce que tu lis."], ["haru", "Le mot craque et danse... BRÛLANT."], ["dagna", "Alors emporte-le. Et rends-le-lui."]]); return true
func histoire(p: Vector3) -> bool:
	var s: Sylve = jeu.sylve
	if not ici(p):
		if Etat.fait("s_fin") and not Etat.fait("m_tunnel") and p.distance_to(ENTREE) < 7.0: return s._dire("m_tunnel", [["nilwen", "L'entrée des mines. Cette glace n'a pas fondu de tout l'été."], ["haru", "Elle a un mot, tout au fond : ENDORMI. " + ("Mais j'ai mieux que ça, maintenant." if Etat.essences.has("brulant") else "Il faudrait quelque chose de brûlant.")], ["nilwen", "Vise-la, et recule." if Etat.essences.has("brulant") else "Dagna est née ici. Elle saura, elle."]])
		return false
	if Fourneau.ici(p): return jeu.fourneau.histoire(p)
	if not Etat.fait("m_vu"): return s._dire("m_vu", [["haru", "Mon souffle fait des nuages."], ["nilwen", "Les nains n'ont jamais eu froid de leur vie. Ce froid-là n'est pas naturel."]])
	for c: Dictionary in COMBATS: if not Etat.fait(c.id) and p.distance_to(c.c) < c.r - 1.6: return s._dire(c.id + "_dit", [["nilwen", "Des encriers pris dans la glace ! Ton épée va glisser dessus."], ["haru", "Pas si je les réchauffe d'abord."]], func() -> void: jeu._lancer_combat(c)) if not Etat.fait(c.id + "_dit") else _lancer(c)
	if not Etat.fait("m_wagon") and Etat.fait("m_galerie") and Vector2(p.x + 546, p.z - 28).length() < 12.0: return s._dire("m_wagon", [["haru", "Le passage est là-haut. Et ce wagonnet s'arrête juste dessous."], ["nilwen", "Il ferait une belle marche. Mais ses roues sont prises dans le givre."]])
	if not Etat.fait("m_braseval") and p.distance_to(FOYER) < 15.0: return s._dire("m_braseval", [["haru", "Un village entier, sous la montagne..."], ["nilwen", "Braseval. Le feu du milieu ne devait jamais s'éteindre. Regarde-le. Il tremble."]], func() -> void: jeu.hud.banniere("BRASEVAL"))
	if not Etat.fait("m_lac") and p.x < -601.0: return s._dire("m_lac", [["nilwen", "Un lac entier, pris d'un seul coup. On voit encore les vagues."], ["haru", "Il y a des bouches de laiton, là, dans la glace. Le mot est à moitié effacé : ENDORMI..."], ["nilwen", "Des sources chaudes. Réveille-les, et tiens-toi bien !"]], func() -> void: jeu.hud.banniere("LAC DE CRISTAL"))
	return false
func _lancer(c: Dictionary) -> bool: jeu._lancer_combat(c); return true
func objectif() -> String:
	if Etat.fait("mamie_libre"): return jeu.avant.apres() if Etat.fait("m_fin") else "Rejoins le feu de Braseval"
	if Fourneau.ici(jeu.heros.global_position): return jeu.fourneau.objectif()
	if not Etat.essences.has("brulant"): return "Parle à Dagna, à Aubeclaire" if Etat.fait("bati_forge") else "Rebâtis la forge de Dagna, à Aubeclaire"
	if not Etat.fait("m_glace1"): return "Fais fondre la glace, à la falaise des nains"
	if not ici(jeu.heros.global_position): return "Entre dans les mines, à la falaise des nains"
	if not Etat.fait("m_glace2"): return "Fais fondre la glace du tunnel"
	if not Etat.fait("m_feu1"): return "Rallume le brasero de la galerie"
	return "Rejoins Braseval, par la corniche" if not Etat.fait("m_braseval") else ("Parle à Torvald, près du feu de Braseval" if not Etat.fait("m_torvald") else "Rejoins le Grand Fourneau, au-dessus du lac de cristal")
func but() -> Vector3:
	if Etat.fait("mamie_libre"): return jeu.avant.but() if Etat.fait("m_fin") else FOYER
	if Fourneau.ici(jeu.heros.global_position): return jeu.fourneau.but()
	if not Etat.essences.has("brulant"): return jeu.pnj.dagna.global_position
	if not Etat.fait("m_glace1") or not ici(jeu.heros.global_position): return ENTREE
	if not Etat.fait("m_glace2"): return C.m_glace2.position
	if not Etat.fait("m_feu1"): return C.m_feu1.position
	return Vector3(-551, 2.6, 17) if not Etat.fait("m_braseval") and jeu.heros.global_position.z > 17.0 else (FOYER if not Etat.fait("m_torvald") else (Vector3(-604, 0, -16) if jeu.heros.global_position.x > -603.0 else FOURNEAU))
