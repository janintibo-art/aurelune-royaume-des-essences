class_name Royaume extends Node
# Chapitre 7 : le Royaume. Les Terrasses d'Aubeclaire, ses six batiments sur trois niveaux, ses habitants a convaincre, ses reserves.
const C0 := Vector3(38, 0, 24); const RAYON := 8.6; const PLACE := Vector3(-4, 0, 4); const ENTREE := Vector3(36.2, 0, 11.0)
const L := { # a : l'angle autour de la place ; prix : par niveau ; donne : ce qui s'accumule, un par « tous » secondes, « max » par niveau
	"caserne": {"nom": "Caserne", "a": -45.0, "qui": "orwen", "prix": [{"eclats": 20, "minerai": 2}, {"eclats": 40, "resine": 4}, {"eclats": 70, "masque": 6}], "effet": "Un soldat de plus dans chaque troupe", "donne": [], "tous": 0.0, "max": 0},
	"fabrique": {"nom": "Atelier des nains", "a": 2.0, "qui": "pepin", "prix": [{"eclats": 20, "minerai": 3}, {"eclats": 40, "minerai": 6}, {"eclats": 70, "minerai": 8, "coeur": 1}], "effet": "Chaque épée s'affûte un cran de plus", "donne": ["minerai"], "tous": 80.0, "max": 4},
	"vivier": {"nom": "Vivier", "a": 48.0, "qui": "clapot", "prix": [{"eclats": 20, "perle": 2}, {"eclats": 40, "perle": 5}, {"eclats": 70, "perle": 8}], "effet": "+5 magie", "donne": ["perle"], "tous": 110.0, "max": 3},
	"observatoire": {"nom": "Observatoire", "a": 95.0, "qui": "brume", "prix": [{"eclats": 20, "craie": 2}, {"eclats": 40, "craie": 5}, {"eclats": 70, "craie": 8}], "effet": "Une page d'évolution", "donne": ["encre_claire"], "tous": 170.0, "max": 1},
	"potager": {"nom": "Potager", "a": 142.0, "qui": "tilia", "prix": [{"eclats": 20, "fleur": 3}, {"eclats": 40, "bolet": 5}, {"eclats": 70, "piment": 5}], "effet": "+12 vie", "donne": ["fleur", "bolet"], "tous": 45.0, "max": 5},
	"epicerie": {"nom": "Comptoir", "a": 190.0, "qui": "grumo", "prix": [{"eclats": 15, "masque": 2}, {"eclats": 30, "masque": 5}, {"eclats": 60, "masque": 8}], "effet": "Le Comptoir remplit sa caisse plus vite", "donne": ["eclats"], "tous": 12.0, "max": 25}}
const ENGRENAGES := [Vector3(-512.6, 0, 40.0), Vector3(-543.4, 0, 24.2), Vector3(-571.6, 0, -11.4), Vector3(-624.4, 0, -8.6)]
const SEMIS := [Vector3(36.9, 0, 20.6), Vector3(41.3, 0, 22.65), Vector3(39.2, 0, 27.4), Vector3(34.5, 0, 24.9)]
const EPREUVE := {"id": "r_duel", "c": Vector3(-128, 2, 40), "r": 9.6, "niv": 21, "vagues": [["archer", "archer", "garde"], ["garde", "brute", "archer"]]}
var jeu; var guerre: Guerre; var siege: Siege; var m: Monde; var R := {}; var murs := {}; var t := 0.0
static func ici(p: Vector3) -> bool: return Vector2(p.x - C0.x, p.z - C0.z).length() < 13.0
static func lieu(b: String) -> Vector3: var a := deg_to_rad(L[b].a); return Vector3(C0.x + cos(a) * RAYON, 0, C0.z + sin(a) * RAYON)
static func cap(b: String) -> float: var p := lieu(b); return atan2(C0.x - p.x, C0.z - p.z)
static func devant(b: String, d := 3.1, cote := 0.0) -> Vector3: var a := cap(b); return lieu(b) + Vector3(sin(a), 0, cos(a)) * d + Vector3(cos(a), 0, -sin(a)) * cote
static func de(e: String) -> String: # le batiment de quelqu'un
	for b: String in L: if L[b].qui == e: return b
	return ""
func parti(e: String) -> bool: return de(e) != "" and Etat.fait("r_" + e)
func batis() -> int: return L.keys().filter(func(b: String) -> bool: return Etat.niv(b) > 0).size()
func _dire(id: String, l: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, l, fin)
func monter() -> void:
	guerre = Guerre.new(); guerre.jeu = jeu; jeu.add_child(guerre); siege = Siege.new(); siege.jeu = jeu; jeu.add_child(siege); siege.monter()
	m = jeu.monde; var inter: Array = jeu.inter
	R.barriere = [m.poser("cloture", 35.2, 8.8, 0.25), m.poser("cloture", 37.4, 8.4, 0.12), m.poser("panneau", 33.6, 6.4, -2.6)]; murs.barriere = m.boite(Vector3(35.6, 1.0, 9.6), Vector3(9.0, 3.0, 0.4), 0.2)
	inter.append({"p": Vector3(34.4, 0, 7.0), "r": 2.4, "txt": "Lire la pancarte", "si": func() -> bool: return not Etat.fait("r_appel"), "f": func() -> void: jeu.hud.dire([["", "« Terrain à bâtir. Plus tard. Quand on sera plus que quatre. Signé : Dagna. »"]])})
	for b: String in L:
		var p := lieu(b); murs[b] = m._cyl(p, 2.25, 3.4); inter.append({"p": devant(b, 2.9), "r": 2.3, "txt": L[b].nom, "royaume": b, "si": func() -> bool: return Etat.fait("r_appel"), "f": func() -> void: ouvrir(b)})
	for q: Vector2 in [Vector2(33.4, 9.6), Vector2(39.2, 12.8), Vector2(38.0, 35.4), Vector2(26.8, 27.8)]: var n := m.poser("lanterne", q.x, q.y, q.x); R["lan%d" % int(q.x)] = n
	R.mat = m.poser("mat_royaume", C0.x, C0.z, 0.0); m._cyl(C0, 0.55, 3.0)
	for i in ENGRENAGES.size(): var p := m.au_sol(ENGRENAGES[i]); var n := m.poser("engrenage", p.x, p.z, i * 1.3); R["eng%d" % i] = n; inter.append({"p": p, "r": 2.0, "txt": "Ramasser l'engrenage", "si": func() -> bool: return n.visible, "f": _engrenage.bind(i)})
	for i in SEMIS.size(): var p: Vector3 = SEMIS[i]; var n := m.poser("fleur_craie", p.x, p.z, i * 1.3, 1.5); R["semis%d" % i] = n; inter.append({"p": p, "r": 1.7, "txt": "Planter une fleur de craie", "si": func() -> bool: return jeu.quetes.etat("r_q_brume") == 1 and not Etat.fait("semis_%d" % i), "f": _semer.bind(i)})
	inter.append({"p": m.au_sol(EPREUVE.c), "r": 3.0, "txt": "Commencer l'épreuve d'Orwen", "si": func() -> bool: return jeu.quetes.etat("r_q_orwen") == 1 and not Etat.fait("r_duel"), "f": func() -> void: jeu._lancer_combat(EPREUVE)})
	placer()
func remettre() -> void:
	guerre.arreter(); siege.remettre(); t = 0.0; placer()
	for e: String in ["orwen", "tilia"]: if not parti(e): _ramener(e, Sylve.ELFES[e])
	if not parti("pepin"): _ramener("pepin", Mines.NAINS.pepin)
	if not parti("grumo"): _ramener("grumo", Bazar.GENS.grumo)
	if not parti("brume"): _ramener("brume", Lune.GENS.brume)
	if not parti("clapot"): _ramener("clapot", Cote.GENS.clapot)
func arrive(f: String) -> void: # quelqu'un vient de dire oui
	if not f.begins_with("r_") or de(f.substr(2)) == "": return
	await get_tree().create_timer(2.6, false).timeout
	if not Etat.fait(f): return
	var e := f.substr(2); Fx.gerbe(jeu, jeu.pnj[e].global_position + Vector3.UP * 0.8, Color("#fff6d8"), 24, 4.0, 0.12, 0.8); Sons.jouer("tinte", jeu.pnj[e].global_position); placer(); jeu.hud.toast("%s s'installe aux Terrasses d'Aubeclaire." % Hud.QUI[e][0])
func _ramener(e: String, q: Array) -> void: jeu.pnj[e].position = m.au_sol(q[0]); jeu.pnj[e].rotation.y = q[1]
func placer() -> void: # les batiments, et les habitants devant leur porte
	var o := Etat.fait("r_appel"); for n: Node3D in R.barriere: n.visible = not o
	murs.barriere.set_deferred("disabled", o); R.mat.visible = o
	for b: String in L: batir_vue(b, false)
	for b: String in L:
		var e: String = L[b].qui; if not parti(e): continue
		var a: Acteur = jeu.pnj[e]; a.position = m.au_sol(devant(b, 3.0, 1.7)); a.rotation.y = cap(b)
	for i in SEMIS.size(): R["semis%d" % i].visible = Etat.fait("semis_%d" % i)
func batir_vue(b: String, neuf: bool) -> void:
	var n := Etat.niv(b); var p := lieu(b); if R.has(b): R[b].queue_free()
	var x := m.poser(b if n > 0 else "panneau_terrain", p.x, p.z, cap(b)); R[b] = x; x.visible = Etat.fait("r_appel"); murs[b].set_deferred("disabled", n < 1)
	for k in [2, 3]: var q := x.find_child("n%d" % k, true, false); if q: q.visible = n >= k
	for w in Modele.maillages(x): w.visibility_range_end = [40.0, 52.0, 75.0][Etat.finesse]
	if neuf: x.scale = Vector3(1, 0.02, 1); x.create_tween().tween_property(x, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); Fx.gerbe(jeu, p + Vector3.UP, Color("#efe6cf"), 50, 7, 0.2, 0.9); Fx.gerbe(jeu, p + Vector3.UP * 2, Color("#ffe08a"), 30, 8, 0.1, 1.2); Sons.jouer("bati", p); jeu.secouer(0.2)
# ------------------------------------------------------------------ les reserves
func reserve(b: String) -> int: return int(Etat.royaume.get(b, {}).get("s", 0.0))
func plafond(b: String) -> int: return int(L[b].max) * Etat.niv(b)
func mecanismes(dt: float) -> void:
	if not jeu.joue: return
	for b: String in Etat.royaume: # les reserves se remplissent partout ou l'on est, jusqu'a leur plafond
		var q: Dictionary = L[b]; if q.donne.is_empty() or Etat.niv(b) < 1: continue
		Etat.royaume[b].s = minf(plafond(b), float(Etat.royaume[b].s) + dt / q.tous * (1.0 + 0.5 * (Etat.niv(b) - 1)))
	t -= dt; if t > 0.0: return
	t = 0.4; for i in ENGRENAGES.size(): R["eng%d" % i].visible = jeu.quetes.etat("r_q_pepin") == 1 and not Etat.fait("eng_%d" % i)
func recolter(b: String) -> void:
	var n := reserve(b); if n < 1: return
	Etat.royaume[b].s = float(Etat.royaume[b].s) - n; var D: Array = L[b].donne
	for i in D.size(): var k := n / D.size() + (1 if i < n % D.size() else 0); if k > 0: Etat.ajouter(D[i], k)
	Sons.jouer("coffre", jeu.heros.global_position, 0.7); Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP, Color("#ffe08a"), 16, 4.0); jeu.garder()
# ------------------------------------------------------------------ le menu d'un batiment
func ouvrir(b: String) -> void:
	if not parti(L[b].qui): jeu.hud.dire([["nilwen", TERRAINS[b]]]); return
	if Etat.niv(b) > 0 and reserve(b) > 0: recolter(b)
	jeu.hud.ouvrir("batir:" + b)
const TERRAINS := {"caserne": "Il nous faudrait quelqu'un qui sache monter la garde. Quelqu'un de très raide. Je connais quelqu'un. J'ai grandi avec.", "fabrique": "Un atelier de nains... Il y a un petit, à Braseval, qui fait exploser des lampes. Il s'ennuie, je crois.",
	"vivier": "Il y aurait la place pour un bassin. Pas profond. Clapot pourrait y mettre les deux pieds.", "observatoire": "D'ici, on verrait bien la lune. Il faudrait quelqu'un qui en vienne. Quelqu'un qui parle doucement, comme Brume.",
	"potager": "La terre est bonne. Tilia en ferait des merveilles. Mais elle ne quittera jamais les petits de Sylverine.", "epicerie": "Un comptoir ! Pas Pik, il a déjà son étal. Un gobelin poli. Oui, Haru : ça existe, il s'appelle Grumo."}
func options(b: String) -> Array:
	var o := []; var n := Etat.niv(b)
	if n < 3: o.append([("Bâtir" if n == 0 else "Agrandir : niveau %d" % (n + 1)), func() -> void: batir(b)])
	if b == "potager" and n > 0: o.append(["Acheter à Tilia", func() -> void: jeu.hud.ouvrir("etabli:tilia")])
	if b == "fabrique" and n > 0: o.append(["Travailler à l'établi", func() -> void: jeu.hud.ouvrir("etabli:forge")])
	if b == "caserne" and n > 0: o.append(["Partir en bataille (%d sur 5)" % Guerre.gagnees(), func() -> void: jeu.hud.ouvrir("batailles")])
	o.append(["Plus tard", func() -> void: jeu.fermer()]); return o
func batailles() -> Array: # le menu des champs de bataille, dans l'ordre
	var o := []; var K := Guerre.L.keys()
	for i in K.size():
		var id: String = K[i]; var libre: bool = _ouverte(id); o.append([Guerre.L[id].nom if libre else "?", func() -> void: _partir(id)])
	o.append(["Plus tard", func() -> void: jeu.fermer()]); return o
func _ouverte(id: String) -> bool: var K := Guerre.L.keys(); var i := K.find(id); return Etat.niv("caserne") >= Guerre.L[id].niv and (i == 0 or Etat.fait(K[i - 1]))
func _partir(id: String) -> void:
	if not _ouverte(id): Sons.jouer("non", jeu.heros.global_position); jeu.hud.toast("Il faut une Caserne de niveau %d." % Guerre.L[id].niv if Etat.niv("caserne") < Guerre.L[id].niv else "Gagne d'abord la bataille précédente."); return
	guerre.partir(id)
func dessiner_batailles(h: Hud, r: Rect2) -> void:
	var K := Guerre.L.keys(); var MI := HORIZONTAL_ALIGNMENT_CENTER; if h.choix >= K.size(): return
	var id: String = K[h.choix]; var q: Dictionary = Guerre.L[id]; var s: String = q.txt if _ouverte(id) else ("Demande une Caserne de niveau %d." % q.niv if Etat.niv("caserne") < q.niv else "Gagne d'abord la bataille précédente.")
	h.draw_multiline_string(h.f, r.position + Vector2(60, 90), s, MI, r.size.x - 120, 26, -1, Hud.ENCRE); h.ecris(r.position + Vector2(0, 176), "Déjà gagnée" if Etat.fait(id) else ("%d soldats par troupe" % Guerre.par_troupe()), 24, Color("#2f8a5a"), MI, r.size.x)
func retour_bataille(n: int) -> void:
	var a := {1: [["orwen", "Aucun blessé grave. Un seul chapeau perdu. C'est presque une victoire."], ["pik", "On a GAGNÉ ! Vous avez vu mes cousins ? Ils couraient dans le bon sens !"]], 2: [["orwen", "Une embuscade, et personne n'a couru. Même pas les gobelins. ...Surtout pas les gobelins."]], 3: [["pepin", "Je peux garder un morceau de la tourelle ? Un petit. Non. Un moyen."]], 4: [["grumo", "J'ai retrouvé sept masques, et trois amis dessous. Ils demandent s'il y a de la soupe."]], 5: [["orwen", "Le Général a laissé son plumet. Pik dort avec."]]}
	if a.has(n) and not Etat.fait("r_retour%d" % n): Etat.faire("r_retour%d" % n); jeu.hud.dire(a[n])
func batir(b: String) -> void:
	var n := Etat.niv(b); if n >= 3: return
	var p: Dictionary = L[b].prix[n]; if not Etat.peut(p): Sons.jouer("non", jeu.heros.global_position); jeu.hud.toast("Il te manque : " + ", ".join(p.keys().filter(func(k: String) -> bool: return Etat.a(k) < int(p[k])).map(func(k: String) -> String: return "%d %s" % [int(p[k]) - Etat.a(k), _nom(k).to_lower()])) + "."); return
	Etat.payer(p); Etat.royaume[b] = {"n": n + 1, "s": float(Etat.royaume.get(b, {}).get("s", 0.0))}; jeu.hud.fermer(); jeu.get_tree().paused = false; batir_vue(b, true)
	if b == "observatoire": Etat.ajouter("page")
	Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); jeu._xp(150 * (n + 1)); jeu.hud.banniere("AUBECLAIRE GRANDIT"); jeu.hud.toast("%s, niveau %d : %s." % [L[b].nom, n + 1, L[b].effet.to_lower()]); Etat.change.emit(); jeu.garder()
	var a: Acteur = jeu.pnj[L[b].qui]; a.jouer("joie"); jeu.get_tree().create_timer(2.2, false).timeout.connect(func() -> void: a.jouer("repos"))
static func _nom(k: String) -> String: return "Éclats de lune" if k == "eclats" else Butin.OBJETS[k].nom
func dessiner(h: Hud, b: String, r: Rect2) -> void:
	var n := Etat.niv(b); var pl := r.size.x; var E := Hud.ENCRE; var MI := HORIZONTAL_ALIGNMENT_CENTER; h.ecris(r.position + Vector2(0, 96), L[b].nom, 40, E, MI, pl, 0, true)
	for i in 3: var q := r.position + Vector2(pl / 2 + (i - 1) * 46, 128); h.losange(q, 15, 1.0 if i < n else 0.22)
	h.ecris(r.position + Vector2(0, 186), "À chaque niveau : " + L[b].effet.left(1).to_lower() + L[b].effet.substr(1), 25, Color("#2f8a5a"), MI, pl)
	if not L[b].donne.is_empty(): h.ecris(r.position + Vector2(0, 222), ("Réserve : %d sur %d. " % [reserve(b), plafond(b)] if n > 0 else "") + "Produit : " + " et ".join(L[b].donne.map(func(k: String) -> String: return _nom(k).to_lower())), 23, E, MI, pl)
	if n >= 3: h.ecris(r.position + Vector2(0, 268), "Il ne peut pas être plus beau.", 25, Color(E, 0.7), MI, pl); return
	var p: Dictionary = L[b].prix[n]; var x := r.position.x + pl / 2 - p.size() * 82.0
	for k: String in p: h.carnet.icone(Vector2(x + 34, r.position.y + 272), k, 54); h.ecris(Vector2(x + 68, r.position.y + 281), "%d / %d" % [Etat.a(k), p[k]], 25, Color("#2f8a5a") if Etat.a(k) >= int(p[k]) else Color("#d8332f"), HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true); x += 164
# ------------------------------------------------------------------ les gens
func parler(e: String) -> bool: # vrai si l'habitant est deja installe ici
	if not parti(e): return false
	var b := de(e); jeu.hud.dire([[e, _mot(e, Etat.niv(b))]], func() -> void: ouvrir(b)); return true
func _mot(e: String, n: int) -> String: return {
	"tilia": ["De la vraie terre ! Pas des racines qui grognent. Il me faut trois planches et un arrosoir.", "Les bolets ont ri toute la nuit. C'est bon signe. Prends ce qui est mûr.", "Fenn m'a écrit. La soupe est « presque pas brûlée ». Je suis si fière.", "Cette citrouille m'a regardée. On s'est comprises."],
	"pepin": ["J'ai dessiné l'atelier ! Là, c'est la porte. Là, c'est là où ça explose.", "Rien n'a explosé aujourd'hui. Je cherche pourquoi.", "Les engrenages tournent ! Personne ne sait ce qu'ils font, mais ils tournent !", "Torvald est venu voir. Il a dit « hum ». Un « hum » de TORVALD !"],
	"grumo": ["Pardon de demander. Serait-il possible d'avoir un toit ? Un petit. S'il vous plaît.", "Un client m'a dit merci. J'ai pleuré dans le tiroir-caisse. Tout est noté.", "On m'a volé une pomme. J'ai couru après le voleur pour lui rendre sa monnaie.", "Il y a la queue, le matin. Ils se disent bonjour. C'est moi qui leur ai appris."],
	"brume": ["...Les fleurs aiment bien, ici. Elles demandent où je dors.", "...La lune est petite, d'en bas. Je lui fais signe. Elle répond, des fois.", "...Quelqu'un est venu regarder avec moi. On n'a rien dit. C'était bien.", "...Je connais tous les noms, maintenant. Le tien, je l'ai dit aux étoiles."],
	"clapot": ["C'est là, mon bassin ? C'est grand. C'est... c'est profond comment ?", "J'ai mesuré. Deux pieds et demi. J'ai mis la moitié, par politesse.", "La roue tourne avec l'eau ! L'eau TRAVAILLE ! Elle est moins bête que je croyais.", "J'ai mis la tête. Exprès. Il y a des bruits, dessous. C'est joli. Le dis à personne."],
	"orwen": ["Il me faut une tour. Haute. Je ne garde pas bien les choses que je ne vois pas.", "Rien à signaler. C'est la première fois que ça me fait plaisir.", "Un nain m'a battu au bras de fer. Une gobeline aussi. Je m'entraîne.", "De là-haut, je vois Sylverine. Et Nilwen quand elle rentre tard. Je ne dis rien."]}[e][n]
func quete_but(id: String) -> Vector3:
	var p: Vector3 = jeu.heros.global_position; var b := ENTREE if id == "r_q_brume" else ENGRENAGES[0]; var d := 1e9; var S: Array = SEMIS if id == "r_q_brume" else ENGRENAGES
	for i in S.size(): if not Etat.fait(("semis_%d" if id == "r_q_brume" else "eng_%d") % i) and p.distance_to(S[i]) < d: d = p.distance_to(S[i]); b = S[i]
	return b
func _engrenage(i: int) -> void:
	Etat.faire("eng_%d" % i); var n: int = jeu.quetes._compte("eng_"); R["eng%d" % i].visible = false; Fx.gerbe(jeu, ENGRENAGES[i] + Vector3.UP * 0.5, Color("#ffe9a8"), 18, 4.0, 0.08, 0.9); Sons.jouer("clang", jeu.heros.global_position); jeu._xp(80); jeu.hud.toast("Un engrenage ! (%d sur 4)%s" % [n, " Rapporte-les à Pépin." if n == 4 else ""]); jeu.garder()
func _semer(i: int) -> void:
	Etat.faire("semis_%d" % i); var n: int = jeu.quetes._compte("semis_"); var q: Node3D = R["semis%d" % i]; q.visible = true; q.scale = Vector3.ONE * 0.05; q.create_tween().tween_property(q, "scale", Vector3.ONE * 1.5, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Fx.gerbe(jeu, SEMIS[i] + Vector3.UP * 0.3, Color("#e6ecff"), 18, 3.0, 0.08, 0.9); Sons.jouer("tinte", SEMIS[i]); jeu._xp(80); jeu.hud.toast("Elle a l'air de se plaire. (%d sur 4)%s" % [n, " Va le dire à Brume, sur la lune." if n == 4 else ""]); jeu.garder()
# ------------------------------------------------------------------ l'histoire
func histoire(p: Vector3) -> bool:
	if not Etat.fait("w_lettre") or jeu.avant.monde != 0 or p.x < -30.0 or p.x > 58.0: return false
	if not Etat.fait("r_appel"): return p.distance_to(PLACE) < 13.0 and not jeu.lune.fete and _appel()
	if not Etat.fait("r_terre"): return ici(p) and _terre()
	if not Etat.fait("r_moitie") and batis() >= 3: return ici(p) and _moitie()
	return siege.histoire(p)
func _appel() -> bool: return _dire("r_appel", [["dagna", "Ah, te voilà. On a un problème."], ["haru", "L'Encre ?"], ["dagna", "Pire. Du courrier."], ["pik", "Trente et une lettres ! Et une carotte ! Ils veulent tous savoir la même chose !"],
	["nilwen", "« Cher Relieur. On dit qu'à Aubeclaire, une naine, une elfe, un gobelin et un humain dînent à la même table. Reste-t-il des chaises ? »"], ["haru", "On a trois maisons."], ["dagna", "Trois maisons et demie. J'ai compté l'étal."], ["pik", "Il est très confortable, l'étal."],
	["nilwen", "Il y a le grand terrain, derrière la Lanterne. Celui avec ta pancarte, Dagna. « Quand on sera plus que quatre. »"], ["dagna", "...Je l'avais mise pour qu'on me fiche la paix."], ["haru", "On est plus que quatre."], ["dagna", "Oui. Bon. J'enlève la barrière. Mais ce n'est plus un village que tu bâtis, petit. Il va falloir trouver un autre mot."]], func() -> void: placer(); Sons.jouer("bati", ENTREE); jeu.hud.banniere("CHAPITRE 7 : LE ROYAUME"); jeu.hud.toast("Le terrain des Terrasses est ouvert, derrière la Grande Lanterne."))
func _terre() -> bool: return _dire("r_terre", [["haru", "Six terrains. Vides."], ["nilwen", "Pas vides. En attente."], ["haru", "Tu parles comme Elowen."], ["nilwen", "Je sais. Ça m'a échappé."], ["nilwen", "On connaît du monde, maintenant. À Sylverine, à Braseval, au Bazar, sur la lune, au port. Certains s'ennuient. D'autres n'osent pas demander."], ["haru", "Alors on va leur demander, nous."]], func() -> void: jeu.hud.toast("Six habitants à convaincre : ils portent un « ! » jaune. Approche un terrain pour savoir qui chercher."))
func _moitie() -> bool: return _dire("r_moitie", [["grumo" if parti("grumo") else "dagna", "Trois maisons neuves, et déjà une dispute pour savoir laquelle est la plus droite."], ["nilwen", "C'est comme ça qu'on sait que c'est un vrai village."], ["haru", "Nilwen. Là-haut, sur la colline. Il y avait quelqu'un, non ?"], ["nilwen", "Je ne vois personne."], ["haru", "Tout en noir. Tout rond. Il prenait des notes."]])
func objectif() -> String:
	if not Etat.fait("r_appel"): return "Rentre à Aubeclaire : Dagna a reçu du courrier"
	if not Etat.fait("r_terre"): return "Va voir le terrain des Terrasses, derrière la Grande Lanterne"
	var inv := _a_inviter(); if inv != "": return "Convaincs %s de venir à Aubeclaire (%d sur 6)" % [Hud.QUI[inv][0], L.keys().filter(func(b: String) -> bool: return parti(L[b].qui)).size()]
	var b := _a_batir(); if b != "": return "Bâtis : %s, aux Terrasses" % L[b].nom
	if Guerre.gagnees() < 3: return "Gagne trois batailles depuis la Caserne (%d sur 3)" % Guerre.gagnees() if Etat.niv("caserne") > 1 or Guerre.gagnees() < 2 else "Agrandis la Caserne pour partir plus loin"
	if not Etat.fait("y_fete"): return siege.objectif()
	if Guerre.gagnees() < 5: return "Gagne les dernières batailles depuis la Caserne (%d sur 5)" % Guerre.gagnees()
	return "Agrandis ton royaume : chaque bâtiment a trois niveaux"
func _a_inviter() -> String: # le plus proche, pour ne pas faire courir
	var p: Vector3 = jeu.heros.global_position; var r := ""; var d := 1e9
	for b: String in L: var e: String = L[b].qui; if not parti(e) and p.distance_to(jeu.pnj[e].global_position) < d: d = p.distance_to(jeu.pnj[e].global_position); r = e
	return r
func _a_batir() -> String:
	for b: String in L: if parti(L[b].qui) and Etat.niv(b) == 0: return b
	return ""
func but() -> Vector3:
	if not Etat.fait("r_appel"): return PLACE
	if not Etat.fait("r_terre"): return ENTREE
	var inv := _a_inviter(); if inv != "": return jeu.pnj[inv].global_position
	var b := _a_batir(); if b != "": return devant(b)
	if Guerre.gagnees() < 3: return devant("caserne")
	return siege.but() if not Etat.fait("y_fete") else devant("caserne")
