class_name Cote extends Node
# Chapitre 6 : la Cote des Brumes. L'echelle de la falaise, Port-Brume et ses Loutrins, la mer que l'on gele, le phare, le Seuil englouti.
const HAUT := Vector3(-7.4, 0, 65.4); const PIED := Vector3(496.6, 1, 46.4); const ARRIVEE := Vector3(500, 1, 42.0); const PORT := Vector3(528, 1, 22); const GREVE := Vector3(506, 0.6, -4); const LAME := Vector3(500.8, 0.6, -7.4); const PHARE := Vector3(594.4, 3, 11.4); const MECHE := Vector3(589.6, 3, 16.6); const SEUIL := Vector3(586, 1, -69.0)
const GENS := {"bouee": [Vector3(538.4, 1, 17.6), -2.2], "nacre": [Vector3(521.4, 1, 15.6), 0.7], "clapot": [Vector3(536.6, 1, 28.6), 2.4], "sel": [Vector3(590.0, 3, 9.6), -0.6]}
const CABANES := [["cabane", 520.4, 31.0], ["cabane2", 517.6, 20.8], ["cabane3", 530.4, 11.6], ["cabane2", 531.6, 33.0]]
const REMOUS := { # une place : il reste la ; deux places : le courant l'emporte, et le ramene
	"g1": [Vector2(515.8, -13.4)], "g2": [Vector2(518.3, -15.7)], "i1": [Vector2(530.2, -24.7), Vector2(538.0, -29.3)],
	"s1": [Vector2(554.2, -39.3), Vector2(563.2, -45.2)], "s2": [Vector2(574.1, -52.3), Vector2(566.1, -47.1)],
	"p1": [Vector2(555.0, 21.6)], "p2": [Vector2(558.4, 21.0)], "p3": [Vector2(561.8, 20.4)], "m1": [Vector2(574.6, 18.4), Vector2(578.4, 17.3)], "n1": [Vector2(568.4, 13.6), Vector2(569.6, -1.6)],
	"e1": [Vector2(595.4, 3.4), Vector2(599.2, -8.6)], "e2": [Vector2(604.0, -23.4), Vector2(600.2, -11.8)], "f1": [Vector2(602.4, -35.4), Vector2(593.4, -49.0)]}
const CASIERS := [Vector3(512.6, 0.6, -9.0), Vector3(525.6, 0.6, -24.0), Vector3(568.0, 0.6, 23.0), Vector3(572.0, 0.6, -10.4), Vector3(608.4, 0.8, -31.6)]
var jeu; var m: Monde; var C := {}; var R := {}; var dit := {}
var abysse: Abysse
static func ici(p: Vector3) -> bool: return p.x > 460.0 and p.x < 650.0 or Abysse.ici(p)
static func dehors(p: Vector3) -> bool: return p.x > 460.0 and p.x < 650.0
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func _vers(x: float, z: float) -> float: return atan2(PORT.x - x, PORT.z - z)
func _bute(x: float, z: float, r: float, h: float) -> void: m._cyl(m.au_sol(Vector3(x, 0, z)), r, h)
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	# en haut, au sud des Ruines : le bord de la falaise
	R.tete = m.poser("echelle", HAUT.x, HAUT.z + 1.2, PI, 1.0, -8.3); inter.append({"p": m.au_sol(HAUT), "r": 2.6, "txt": "Descendre l'échelle", "si": func() -> bool: return Etat.fait("w_appel"), "f": func() -> void: jeu.sylve._aller(ARRIVEE, 0.9)})
	# en bas : le pied de la falaise
	m.poser("echelle", PIED.x, PIED.z + 1.6, 0.0); inter.append({"p": m.au_sol(PIED), "r": 2.6, "txt": "Remonter aux Ruines du Seuil", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(Vector3(-4.6, 0, 61.0), 0.2)})
	# Port-Brume
	for q: Array in CABANES: m.poser(q[0], q[1], q[2], _vers(q[1], q[2])); _bute(q[1], q[2], 2.05, 3.2)
	for i in 3: var x := 541.6 + i * 4.0; var n := m.poser("ponton", x, 22.0, PI / 2); n.position.y = 0.55; m.boite(Vector3(x, 0.40, 22.0), Vector3(4.02, 0.30, 2.6))
	m.ponts["ponton"] = [Rect2(539.6, 20.7, 12.1, 2.6), 0.55]
	for q: Array in [["fanal", 540.4, 24.0, 0.0], ["fanal", 551.4, 20.4, 2.0], ["fanal", 523.4, 25.6, 1.0], ["fanal", 512.4, 32.0, 2.4], ["fanal", 514.2, 9.6, 0.6], ["fanal", 578.4, -52.0, 0.8], ["fanal", 593.6, -52.0, 2.6]]:
		var f := m.poser(q[0], q[1], q[2], q[3]); if q[1] > 545.0 and q[1] < 560.0: f.position.y = 0.55
		_bute(q[1], q[2], 0.14, 2.4)
	for q: Array in [["sechoir", 525.2, 32.4, 0.5], ["sechoir", 537.0, 12.6, -0.7], ["sechoir", 514.6, 25.4, 1.3]]: m.poser(q[0], q[1], q[2], q[3]); m.boite(m.au_sol(Vector3(q[1], 0, q[2])) + Vector3.UP, Vector3(2.8, 2.0, 0.9), q[3])
	for q: Array in [["barque", 541.6, 28.2, 2.2, -0.35], ["barque", 547.0, 19.3, 1.5, -1.25], ["barque", 511.6, -11.0, 0.7, -0.35], ["barque", 566.0, 23.6, 1.9, -0.3]]: var b := m.poser(q[0], q[1], q[2], q[3]); b.position.y = maxf(b.position.y - 0.1, -1.15); m.boite(b.position + Vector3.UP * 0.5, Vector3(1.6, 1.0, 3.6), q[3])
	for q: Array in [["casier", 540.0, 14.2, 0.4], ["casier", 540.6, 15.2, 1.6], ["tonneau", 534.8, 9.8, 0.0], ["tonneau", 523.0, 34.6, 0.0], ["tonneau", 516.0, 23.8, 0.0], ["marmite", 526.4, 24.0, 0.0]]: m.poser(q[0], q[1], q[2], q[3]); _bute(q[1], q[2], 1.0 if q[0] == "marmite" else 0.5, 1.1)
	# la greve et son epave
	m.poser("epave", 501.0, -9.6, 0.9); m.boite(Vector3(501.6, 1.8, -10.4), Vector3(3.0, 4.0, 7.4), 0.9); R.lame = m.poser("glacon", LAME.x, LAME.z + 1.6, 0.4, 1.5); _bute(LAME.x, LAME.z + 1.6, 0.8, 1.6)
	inter.append({"p": m.au_sol(LAME + Vector3(0, 0, 1.6)), "r": 2.8, "txt": "Lire l'Essence de la vague figée", "si": func() -> bool: return Etat.fait("w_greve_c") and not Etat.essences.has("froid"), "f": _lire})
	# le phare : la meche est au pied, le feu monte tout seul
	R.phare = m.poser("phare", PHARE.x, PHARE.z, atan2(PORT.x - PHARE.x, PORT.z - PHARE.z)); _bute(PHARE.x, PHARE.z, 2.5, 12.0); C.meche = jeu._chose("brasero", "w_phare", m.au_sol(MECHE) + Vector3.UP * 0.55); C.meche.pris.connect(_allumer)
	R.rayon = Node3D.new(); m.noeuds["cote"].add_child(R.rayon); R.rayon.position = R.phare.position + Vector3.UP * 10.35; for k in 2: R.rayon.add_child(_faisceau(k * PI))
	# le Seuil englouti
	m.poser("porte_mer", SEUIL.x, SEUIL.z - 0.6)
	for k in [-1, 1]: m.boite(Vector3(SEUIL.x + k * 3.6, 4.0, SEUIL.z - 0.6), Vector3(2.4, 8.0, 1.8))
	m.boite(Vector3(SEUIL.x, 4.0, SEUIL.z - 1.4), Vector3(6.0, 8.0, 0.5)); inter.append({"p": SEUIL + Vector3(0, 0, 1.2), "r": 3.0, "txt": "Descendre dans le temple", "si": func() -> bool: return Etat.fait("w_parvis"), "f": _descendre})
	abysse = Abysse.new(); abysse.jeu = jeu; jeu.add_child(abysse); abysse.monter()
	# la mer
	for id: String in REMOUS:
		var L: Array = REMOUS[id].map(func(q: Vector2) -> Vector3: return Vector3(q.x, Monde.EAU, q.y)); var c: Chose = jeu._chose("remous", "w_r_" + id, L[0]); C[id] = c; if L.size() > 1: c.suivre(L, 1.5)
	for q: Array in [["s1", "s2"], ["e1", "e2"]]:
		for k in 2: C[q[k]].arrete = _rendez_vous.bind(C[q[1 - k]], q[0])
	for e: String in GENS:
		var x := Acteur.new(e); x.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(x); jeu.pnj[e] = x; x.position = m.au_sol(GENS[e][0]); x.rotation.y = GENS[e][1]
		inter.append({"qui": e, "r": 2.4, "txt": "Parler à " + Hud.QUI[e][0], "si": func() -> bool: return x.visible, "f": _parler.bind(e)})
	for i in CASIERS.size(): var p := m.au_sol(CASIERS[i]); var n := m.poser("casier", p.x, p.z, i * 1.3); R["casier%d" % i] = n; inter.append({"p": p, "r": 2.0, "txt": "Ramasser le casier", "si": func() -> bool: return n.visible, "f": _casier.bind(i)})
	for q: Vector2 in [Vector2(510.6, 45.4), Vector2(524.0, 12.0), Vector2(513.0, 0.4), Vector2(502.0, 4.2), Vector2(526.6, -18.6), Vector2(548.8, -30.0), Vector2(543.4, -37.8), Vector2(565.8, 18.4), Vector2(597.0, 18.6), Vector2(568.2, -6.4), Vector2(604.2, -28.4), Vector2(592.8, -56.0)]: jeu.recolte(q, "nacre_or", "perle", "Ramasser la nacre")
	# FROID ouvre aussi quelque chose dans chaque ancien pays
	for q: Array in [["val", [Vector2(14.6, -67.8), Vector2(35.2, -66.3)]]]:
		var L: Array = q[1].map(func(v: Vector2) -> Vector3: return Vector3(v.x, Monde.EAU, v.y)); C["o_" + q[0]] = jeu._chose("remous", "w_o_" + q[0], L[0]); C["o_" + q[0]].suivre(L, 1.8)
	for q: Array in [["sylve", [Vector2(-97.6, 41.4), Vector2(-95.6, 44.2)]], ["mines", [Vector2(-611.4, -23.6), Vector2(-609.8, -26.4)]], ["bazar", [Vector2(154.6, -50.4), Vector2(151.6, -48.8)]]]:
		for i in 2: var c: Chose = jeu._chose("geyser", "w_o_%s%d" % [q[0], i], m.au_sol(Vector3(q[1][i].x, 0, q[1][i].y))); c.pic = [3.0, 4.0][i]; c.rythme = [0.70, 0.82][i]; c.t = i * 2.4; C["o_%s%d" % [q[0], i]] = c
func _faisceau(a: float) -> MeshInstance3D: # un long cone de lumiere
	var me := CylinderMesh.new(); me.top_radius = 4.6; me.bottom_radius = 0.35; me.height = 60.0; me.radial_segments = 16; me.cap_top = false; me.cap_bottom = false; var n := MeshInstance3D.new(); n.mesh = me; n.basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI / 2 + 0.02); n.position = Basis(Vector3.UP, a) * Vector3(0, 0, 30.4); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ma.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; ma.cull_mode = BaseMaterial3D.CULL_DISABLED; ma.albedo_color = Color(1.0, 0.86, 0.55, 0.13); ma.disable_fog = true; n.material_override = ma; return n
var rdv := {}
func _rendez_vous(c: Chose, v: Chose, k: String) -> bool: # deux courants qui se croisent s'attendent au bout : on a toujours le temps de passer de l'un a l'autre
	var moi := c.position.distance_to(c.route[1]) < 0.05; var lui := v.position.distance_to(v.route[1]) < 0.05
	if not moi:
		if not lui: rdv.erase(k)
		return false
	if not lui: return not rdv.has(k)
	if not rdv.has(k): rdv[k] = jeu.t
	return jeu.t - rdv[k] < 3.0
# ------------------------------------------------------------------ l'etat du monde
func remettre() -> void:
	rdv = {}; abysse.remettre(); dit = {}; placer(); for e: String in GENS: jeu.pnj[e].jouer("repos")
	for id: String in REMOUS: var c: Chose = C[id]; var q: Vector2 = REMOUS[id][0]; c.position = Vector3(q.x, Monde.EAU, q.y); c.etape = 1 if REMOUS[id].size() > 1 else 0
func placer() -> void:
	var o := Etat.fait("w_phare"); R.tete.visible = Etat.fait("w_appel"); R.lame.visible = not Etat.essences.has("froid"); R.rayon.visible = o; R.phare.find_child("flamme", true, false).visible = o
func meteo() -> String: return "cote" if Etat.fait("w_phare") else "brumes"
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func mecanismes(dt: float) -> void:
	abysse.mecanismes(dt); _papi(dt); var p: Vector3 = jeu.heros.global_position; if not dehors(p): return
	R.rayon.rotation.y += dt * 0.35; var li: bool = jeu.quetes.etat("casiers") == 1
	for i in CASIERS.size(): R["casier%d" % i].visible = li and not Etat.fait("cas_%d" % i)
	if Etat.essences.has("froid") and jeu.visee is Chose and jeu.visee.genre == "remous": _indice("derive" if jeu.visee.route.size() > 1 else "gele", "Le courant emporte ce remous : gèle-le, et laisse-toi porter." if jeu.visee.route.size() > 1 else "Gèle un remous pour marcher dessus. Le troisième glaçon fait fondre le premier." if Etat.sceaux() < 3 else "Gèle un remous pour marcher dessus. Le plus ancien fond quand tu en gèles trop.")
func air() -> String: return "abysse" if Abysse.ici(jeu.heros.global_position) else "cote"
func refuge() -> Vector3: # la terre deja atteinte la plus proche
	var p: Vector3 = jeu.heros.global_position; var b := ARRIVEE; if Abysse.ici(p): return abysse.refuge()
	for q: Vector3 in [Vector3(524, 0, 24), Vector3(511.6, 0, 2.4), Vector3(568, 0, 20), Vector3(588.0, 0, 13.0), Vector3(546, 0, -33), Vector3(606, 0, -30), Vector3(585.0, 0, -51.6)]: if Vector2(q.x - p.x, q.z - p.z).length() < Vector2(b.x - p.x, b.z - p.z).length(): b = q
	return m.au_sol(b) + Vector3.UP * 0.3
func _casier(i: int) -> void:
	Etat.faire("cas_%d" % i); var n: int = jeu.quetes._compte("cas_"); Fx.gerbe(jeu, R["casier%d" % i].global_position + Vector3.UP * 0.4, Color("#ffe9a8"), 18, 4.0, 0.08, 0.9); Sons.jouer("eclat", jeu.heros.global_position); jeu._xp(60); jeu.hud.toast("Un casier ! (%d sur 5)%s" % [n, " Ramène-les à Clapot." if n == 5 else ""]); jeu.garder()
func casier_suivant() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if not dehors(p): return HAUT
	var b: Vector3 = jeu.pnj.clapot.global_position; var d := 1e9
	for i in CASIERS.size(): if not Etat.fait("cas_%d" % i) and p.distance_to(CASIERS[i]) < d: d = p.distance_to(CASIERS[i]); b = CASIERS[i]
	return b
func nacre_suivante() -> Vector3: # la plus proche encore a ramasser
	var p: Vector3 = jeu.heros.global_position; if not dehors(p): return HAUT
	var b := Vector3(524, 1, 12); var d := 1e9
	for r: Dictionary in jeu.recoltes: if r.id == "perle" and r.t <= 0.0 and p.distance_to(r.n.position) < d: d = p.distance_to(r.n.position); b = r.n.position
	return b
# ------------------------------------------------------------------ histoire
func apres(id: String) -> void:
	if id == "w_parvis_c": _parvis()
	elif id == "w_greve_c": jeu.hud.dire([["nilwen", "Haru, là, dans l'épave ! Une vague. Une vraie vague, arrêtée net."], ["haru", "Elle n'a pas fondu, depuis tout ce temps ?"], ["nilwen", "On dirait qu'elle attend qu'on la lise."]])
func _appel() -> bool: return _dire("w_appel", [["nilwen", "Haru. Écoute."], ["haru", "Le vent ?"], ["nilwen", "Non. Ça respire. Ça avance, et ça recule."], ["dagna", "C'est la mer, elfe. J'avais oublié qu'on en avait une."], ["haru", "Il y a la MER, ici ?"],
	["dagna", "Il y avait. La lune s'est fêlée, et les marées sont parties avec. Cinquante ans de sable. Maintenant que vous l'avez recollée..."], ["nilwen", "...elle rentre à la maison, elle aussi."], ["dagna", "Il y a une échelle, au sud des Ruines du Seuil. Emportez une écharpe. Et si vous trouvez du sel, j'en veux."]], func() -> void: placer(); jeu.hud.banniere("CHAPITRE 6 : LA CÔTE DES BRUMES"))
func _lire() -> void: jeu._apprendre("froid", [["haru", "C'est écrit à l'intérieur, tout au fond. Les lettres ne tremblent pas... FROID."], ["nilwen", "Un mot méchant ?"], ["haru", "Non. C'est juste de l'eau qui prend son temps."], ["nilwen", "Regarde, au bord : ces taches claires qui tournent. La mer respire par là. Pose-le dessus, et marche avant qu'elle change d'avis."]])
func _allumer() -> void:
	Etat.faire("w_phare"); placer(); jeu._xp(400); Sons.jouer("flamme", PHARE); Sons.jouer("resolu", PHARE); Fx.gerbe(jeu, R.phare.position + Vector3.UP * 10.4, Color("#ffd27a"), 50, 9.0, 0.16, 1.6, 1.0); jeu.pnj.sel.jouer("joie")
	jeu.hud.dire([["sel", "Non ! Ne... Oh."], ["sel", "..."], ["sel", "Il s'est allumé."], ["haru", "Il ne fallait pas ?"], ["sel", "Il y a cinquante ans, je me suis endormi. Une heure. La lampe s'est éteinte, et le lendemain la mer n'était plus là."], ["nilwen", "Vous avez cru que c'était votre faute ?"], ["sel", "Je note le temps qu'il fait. C'est plus facile que le temps qui passe."],
		["haru", "C'était la lune. Elle s'était fêlée. Vous auriez pu rester éveillé toute votre vie, ça n'aurait rien changé."], ["sel", "...Alors je peux aller dormir ?"], ["nilwen", "On garde la lampe. Allez-y."], ["sel", "Regardez, là-bas, au nord. Dans la lumière. C'est le Seuil englouti. Trois cloches, et la Vieille Marée. Dites-lui que le phare est rallumé. Elle s'inquiète pour les bateaux."]], func() -> void: jeu.pnj.sel.jouer("repos"); jeu.hud.toast("La brume s'ouvre : le Seuil englouti est au nord."); jeu.garder())
func _descendre() -> void: await jeu.sylve._aller(Abysse.ENTREE, 0.0); jeu.hud.banniere("LE TEMPLE DES MARÉES")
func _parvis() -> bool: return _dire("w_parvis", [["haru", "Une porte dans la mer. Et derrière, un escalier. Sec."], ["nilwen", "Quelqu'un retient l'eau. Depuis longtemps, je crois."]])
func histoire(p: Vector3) -> bool: # vrai si quelque chose commence
	if not Etat.fait("l_fin") or jeu.avant.monde != 0: return false
	if Abysse.ici(p): return abysse.histoire(p)
	if not dehors(p) and Etat.fait("w_appel"): return _lettre(p)
	if not dehors(p): return p.x > -30.0 and p.x < 58.0 and p.distance_to(Vector3(-4, 0, 4)) < 13.0 and not jeu.lune.fete and _appel()
	if not Etat.fait("w_vu"): return _dire("w_vu", [["haru", "Je ne vois pas la mer."], ["nilwen", "Moi non plus. Mais elle, elle nous a entendus."], ["haru", "Chez moi, on y allait l'été. Papi restait habillé, les pieds dans l'eau, et il regardait loin. Je croyais qu'il s'ennuyait."]], func() -> void: jeu.hud.banniere("LA CÔTE DES BRUMES"))
	if not Etat.fait("w_port") and Vector2(p.x - PORT.x, p.z - PORT.z).length() < 11.5: return _dire("w_port", [["clapot", "Des gens ! Des gens secs !"], ["nacre", "Clapot, on ne dit pas ça aux gens. Bonjour, les secs. Vous achetez, ou vous avez perdu quelque chose ?"], ["haru", "Euh... On vient voir la mer."],
		["nacre", "Vous tombez bien, elle est rentrée la semaine dernière. Elle a ramené cinquante ans d'affaires. Je plonge, je trouve, et j'en rends la moitié."], ["nilwen", "La moitié ?"], ["nacre", "L'autre moitié, c'est le prix de la plongée. Mais on ne va plus loin que le ponton : avec cette brume, on ne voit pas ses moustaches."], ["clapot", "Et moi j'ai pas peur. C'est l'eau qui est trop grande."], ["nacre", "Voyez le Capitaine Bouée, au bout du village. Il sait tout de la mer. Il lui fait la tête."]], func() -> void: jeu.hud.banniere("PORT-BRUME, LE VILLAGE DES LOUTRINS"))
	if not Etat.fait("w_greve_c") and Etat.fait("w_bouee") and Vector2(p.x - GREVE.x, p.z - GREVE.z).length() < 7.0: jeu._lancer_combat({"id": "w_greve_c", "c": GREVE, "r": 9.6, "niv": 19, "vagues": [["bernicle", "bernicle"], ["harponneur", "bernicle", "harponneur"]]}); return true
	if not Etat.fait("w_parvis") and p.z < -51.5 and absf(p.x - SEUIL.x) < 9.0:
		if Etat.fait("w_parvis_c"): return _parvis()
		if not Etat.fait("w_phare"): return not Etat.fait("w_parvis0") and _dire("w_parvis0", [["haru", "Il y a quelque chose, là. De grandes ombres. On n'y voit rien."], ["nilwen", "On marcherait droit dans l'eau. Il nous faudrait de la lumière. Beaucoup de lumière."], ["haru", "Un phare, par exemple ?"]])
		jeu._lancer_combat({"id": "w_parvis_c", "c": Vector3(586, 1, -60), "r": 10.6, "niv": 22, "vagues": [["harponneur", "voilette", "harponneur"], ["voilette", "bernicle", "bernicle", "voilette"]]}); return true
	return false
func _sifflet() -> void:
	_dire("w_fin", [["bouee", "L'eau est montée, cette nuit. Et ce matin, elle est redescendue. Je n'ai rien dit. J'ai noté."], ["haru", "Capitaine. On m'a demandé de vous rendre quelque chose."], ["bouee", "..."], ["bouee", "Il a une bosse. Il n'avait pas de bosse."], ["nilwen", "Elle l'a reçu sur la tête."],
		["bouee", "Elle l'a..."], ["haru", "Elle vous entendait. Tous les soirs. Elle tenait le fond de la mer, elle ne pouvait pas se lever. Elle dit que la mer ne vole rien. Elle garde. Il suffit de redemander."], ["bouee", "J'ai arrêté de siffler. J'ai cru que ça ne servait à rien."], ["nilwen", "Sifflez, Capitaine."],
		["bouee", "...Il n'y a plus d'air dans ce vieux coffre."], ["haru", "Un petit."]], func() -> void:
			Sons.jouer("tinte", GENS.bouee[0], 1.0, 1.5); jeu.secouer(0.1); placer(); jeu.pnj.bouee.jouer("joie"); for i in 5: Fx.gerbe(jeu, Vector3(556 + i * 2.0, Monde.EAU + 0.4, 14 + i * 2.5), Color("#e9fbff"), 26, 7.0, 0.18, 1.2)
			Sons.jouer("golem", Vector3(562, 0, 20), 0.8, 0.5); jeu._xp(900); jeu.hud.dire([["clapot", "LA TORTUE ! Y A UNE TORTUE ! ELLE EST GRANDE COMME LE PORT !"], ["bouee", "Tu as pris du poids, ma vieille."], ["bouee", "Gardez le sifflet, vous deux. On n'en a plus besoin, elle et moi. On a dit qu'on se verrait le matin."]], func() -> void: jeu.pnj.bouee.jouer("repos"); Etat.ajouter("sifflet"); jeu.hud.banniere("LES MARÉES SONT REVENUES"); jeu.hud.toast("Chapitre 6 terminé. Papi t'attend aux Ruines du Seuil."); jeu.garder()))
# Papi vient lire sa lettre, assis au bord de l'Aurelune
const BANC := Vector3(2.8, 0, 63.4); var papi: Acteur
func _papi(_dt: float) -> void:
	var la: bool = Etat.fait("w_fin") and jeu.avant.monde == 0
	if la and papi == null: papi = Acteur.new("papi"); papi.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(papi); papi.position = m.au_sol(BANC); papi.rotation.y = 0.3; papi.jouer("repos")
	if papi: papi.visible = la
func _lettre(p: Vector3) -> bool:
	if not Etat.fait("w_fin") or Etat.fait("w_lettre") or p.distance_to(BANC) > 3.6: return false
	return _dire("w_lettre", [["papi", "Ah, te voilà. La porte de l'atelier était ouverte, alors... J'avais oublié comme l'air sent la pomme, ici."], ["haru", "Papi. La mer m'a donné ça. Pour toi."], ["papi", "Une bouteille ? Je n'ai jamais..."], ["papi", "Oh."],
		["papi", "« Maman, je rentre bientôt. J'ai un ami. » J'avais seize ans. Je m'étais dit : toutes les mers doivent bien se toucher quelque part."], ["haru", "Elle ne l'a jamais lue."], ["papi", "Non. Mais je suis rentré. Elle m'attendait dans la cuisine. Je n'ai rien su lui dire. Tout était là-dedans."], ["nilwen", "Vous voulez qu'on la remette à l'eau ?"],
		["papi", "...Non. On la lira à voix haute, ce soir, tous les deux. Les gens entendent mieux qu'on ne croit."], ["papi", "Et puis tu vas écrire la tienne, Haru. Pas longue. « Je rentre bientôt. J'ai une amie. »"]], func() -> void: Etat.ajouter("bouteille", -1, false); Etat.ajouter("page"); jeu._xp(500); jeu.hud.toast("Une page blanche de plus, pour écrire la suite."))
func _parler(e: String) -> void:
	if e == "bouee" and not Etat.fait("w_bouee"):
		_dire("w_bouee", [["bouee", "J'ai pris ma retraite."], ["haru", "De quoi ?"], ["bouee", "De l'eau."], ["nilwen", "Mais vous habitez au bord."], ["bouee", "C'est elle qui habite au bord de chez moi."], ["haru", "Nacre dit que vous savez tout de la mer."],
			["bouee", "Je sais que la Vieille Marée sonnait les trois cloches, matin et soir, et que l'eau montait, et que l'eau descendait. C'était mon amie. Je la sifflais, elle venait."], ["bouee", "Un soir, elle n'est pas venue. J'ai sifflé un an. Et puis j'ai jeté le sifflet."], ["haru", "La mer est revenue, pourtant."], ["bouee", "L'eau, oui. Pas les cloches. Une mer sans marée, c'est une grande flaque qui boude."],
			["nilwen", "Où est-ce qu'on la trouve ?"], ["bouee", "Au Seuil englouti, si le phare voulait bien vous le montrer. Mais Sel ne l'allume plus. Et pour aller voir Sel, il faudrait marcher sur l'eau."], ["bouee", "Il y a une vieille épave, sur la grève, à l'ouest. Le jour où tout s'est arrêté, une vague s'est arrêtée dedans. Allez la voir. Moi, je fais la tête."]]); return
	if e == "bouee" and Etat.fait("w_maree") and not Etat.fait("w_fin"): _sifflet(); return
	if jeu.quetes.parler(e) or jeu.royaume.parler(e): return
	var f := Etat.fait("w_fin"); var h := Etat.fait("w_phare"); var L: Array = {"bouee": [["bouee", "Vous sentez ? Ça sent l'algue. Je n'aime pas ça. Je sors tous les matins pour vérifier que je n'aime pas ça."]] if not f else [["bouee", "Elle est venue sous le ponton, ce matin. On n'a rien dit. À nos âges, on n'a plus besoin de siffler fort."]],
		"nacre": [["nacre", "J'ai remonté onze bottes gauches. Onze. Quelque part, au fond, il y a quelqu'un de très organisé."]] if not f else [["nacre", "Avec la marée, tout revient deux fois par jour ! J'ai dû passer à un tiers. Je deviens honnête, c'est affreux."]],
		"clapot": [["clapot", "Je peux mettre un pied. Un seul. L'autre surveille."]] if not Etat.fait("q_clapot") else [["clapot", "J'ai mis les DEUX pieds. Et le ventre ! Le ventre, c'est le plus froid."]],
		"sel": [["sel", "Brume au matin. Brume à midi. Brume au soir. Visiteurs : deux. Ne touchez pas à la lampe."]] if not h else [["sel", "Vent d'ouest, léger. Ciel clair. Dormi : neuf heures. C'est la première fois que je note ça."]]}[e]
	jeu.hud.dire(L, func() -> void: if e == "nacre": jeu.hud.ouvrir("etabli:nacre"))
func objectif() -> String:
	var p: Vector3 = jeu.heros.global_position; if Abysse.ici(p): return abysse.objectif()
	if Etat.fait("w_fin") and not Etat.fait("w_lettre"): return "Papi t'attend aux Ruines du Seuil : apporte-lui la bouteille"
	if Etat.fait("w_maree") and not Etat.fait("w_fin"): return "Rends son sifflet au Capitaine Bouée, à Port-Brume"
	if Etat.fait("w_fin"): return jeu.lune.objectif() if not dehors(p) else "La marée monte, la marée descend. Port-Brume a toujours quelque chose à te demander"
	if not Etat.fait("w_appel"): return "Rentre à Aubeclaire : on entend quelque chose, au loin"
	if not ici(p): return "Descends l'échelle de la falaise, au sud des Ruines du Seuil"
	if not Etat.fait("w_port"): return "Suis la plage jusqu'au village"
	if not Etat.fait("w_bouee"): return "Parle au Capitaine Bouée, près du ponton"
	if not Etat.essences.has("froid"): return "Va voir l'épave, sur la grève, à l'ouest" if not Etat.fait("w_greve_c") else "Lis la vague figée, contre l'épave"
	if not Etat.fait("w_phare"): return "Rejoins le phare : gèle les remous, au bout du ponton" if p.x < 584.0 or p.z < 4.0 else "Rallume le phare : BRÛLANT, sur la mèche"
	if not Etat.fait("w_parvis"): return "Traverse jusqu'au Seuil englouti, au nord"
	return "Descends dans le temple"
func but() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if Abysse.ici(p): return abysse.but()
	if Etat.fait("w_fin") and not Etat.fait("w_lettre"): return PIED if dehors(p) else BANC
	if Etat.fait("w_maree") and not Etat.fait("w_fin"): return GENS.bouee[0] if dehors(p) else HAUT
	if Etat.fait("w_fin"): return jeu.lune.but() if not dehors(p) else PORT
	if not Etat.fait("w_appel"): return Vector3(-5, 0, 4)
	if not ici(p): return HAUT
	if not Etat.fait("w_port"): return PORT
	if not Etat.fait("w_bouee"): return GENS.bouee[0]
	if not Etat.essences.has("froid"): return GREVE if not Etat.fait("w_greve_c") else LAME
	if not Etat.fait("w_phare"): return MECHE if p.x > 572.0 or p.x > 560.0 and p.z > 12.0 else (Vector3(568, 0, 20) if p.x > 552.0 else Vector3(551, 0.5, 22))
	return SEUIL
