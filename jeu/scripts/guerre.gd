class_name Guerre extends Node3D
# Les escarmouches : trois petites troupes autour de Haru. Tourner choisit celle qui fait face, l'assaut frappe double, le ralliement releve les blesses.
const BAT := {"marteau": "lance", "lance": "arc", "arc": "marteau"} # qui l'emporte sur qui
const PORTEE := {"arc": 6.2, "marteau": 1.5, "lance": 1.9, "tour": 0.0}
const NOMS := {"arc": "Archers elfes", "marteau": "Marteaux nains", "lance": "Lances gobelines"}
const COUT := {"assaut": 35.0, "rallier": 60.0}
const L := { # vagues : [troupe, nombre, angle en degres autour du centre, 0 = devant Haru]
	"g_clairiere": {"nom": "La clairière des gobelins", "c": Vector3(12, 0, -26), "r": 9.5, "cap": 0.0, "niv": 1, "force": 0.8, "xp": 500, "prix": [["eclats", 30]], "txt": "Une bande d'encre barre le chemin du temple. Idéal pour apprendre.",
		"dire": [["orwen", "Trois troupes. Celle de devant encaisse, les autres attendent leur tour. Tu les fais tourner."], ["orwen", "Le marteau brise la lance. La lance perce l'arc. L'arc fauche le marteau. Un disque vert au-dessus d'eux : c'est la bonne troupe. Rouge : tourne, vite."], ["haru", "Et moi, je fais quoi ?"], ["orwen", "Tu restes au milieu, et tu as l'air sûr de toi."]],
		"vagues": [[["lance", 3, 0]], [["arc", 3, -30]], [["arc", 3, -35], ["marteau", 3, 40]], [["lance", 4, 0], ["arc", 3, 70], ["marteau", 3, -70]]]},
	"g_echos": {"nom": "L'embuscade des Échos", "c": Vector3(-128, 2, 40), "r": 9.0, "cap": 0.6, "niv": 1, "force": 0.95, "xp": 600, "prix": [["eclats", 30], ["resine", 3]], "txt": "On les entend rire dans les arbres. Ils viendront de partout.",
		"dire": [["pik", "C'est calme. C'est trop calme. Mon cousin disait toujours ça, avant d'être très occupé."], ["nilwen", "Ils sont derrière nous. Et devant. Et à gauche."]],
		"vagues": [[["marteau", 3, 0], ["marteau", 3, 180]], [["lance", 4, 150], ["arc", 3, -30]], [["arc", 4, 90], ["lance", 4, -90]], [["lance", 3, 0], ["marteau", 4, 120], ["arc", 4, -120]]]},
	"g_mines": {"nom": "La tourelle des mines", "c": Vector3(-546, 0, 28), "r": 9.0, "cap": 0.9, "niv": 2, "force": 1.05, "xp": 750, "prix": [["eclats", 35], ["minerai", 6]], "tour": Vector2(-0.35, 6.4), "txt": "Un encrier géant crache sur tout ce qui bouge. Ne reste pas dans les cercles.",
		"dire": [["pepin", "C'est PAS moi qui l'ai construite, celle-là !"], ["haru", "Elle vise où l'on s'arrête. Alors on ne s'arrête pas."]],
		"vagues": [[["lance", 4, 30], ["marteau", 3, -40]], [["arc", 4, 60], ["arc", 4, -60]], [["marteau", 5, 20], ["lance", 4, -100]]]},
	"g_bazar": {"nom": "La porte du Bazar", "c": Vector3(88, 1, -12), "r": 9.5, "cap": -1.5, "niv": 2, "force": 1.15, "xp": 850, "prix": [["eclats", 60]], "change": 7.5, "txt": "Ces masques-là trichent : ils échangent leurs armes en plein combat.",
		"dire": [["grumo", "Je vous prie de m'excuser, mais je crois que ce sont d'anciens collègues. Ils échangent tout. Même leurs armes. Même entre eux."], ["nilwen", "Regarde les disques, Haru. Ils changeront de couleur."]],
		"vagues": [[["arc", 4, 0], ["lance", 4, 80]], [["marteau", 5, -50], ["arc", 4, 50]], [["lance", 5, 0], ["marteau", 5, 130], ["arc", 4, -130]]]},
	"g_lune": {"nom": "Le Grand Général", "c": Vector3(371, 3, -33), "r": 9.0, "cap": 0.0, "niv": 3, "force": 1.25, "xp": 1100, "prix": [["eclats", 60], ["craie", 5], ["coeur", 1]], "general": 800.0, "txt": "Il a un plumet, une cape et une très haute opinion de lui-même.",
		"dire": [["brume", "...Il est là depuis hier. Il crie sur les fleurs."], ["haru", "Il leur crie quoi ?"], ["brume", "...« Garde à vous. »"], ["orwen", "Un général sans armée vaut un homme. Occupe-toi d'abord de ses troupes."]],
		"vagues": [[["marteau", 4, 40], ["arc", 4, -40]], [["lance", 5, 90], ["marteau", 5, -90]], [["arc", 5, 60], ["lance", 5, -60]]]}}
var jeu; var actif := false; var b := ""; var A: Array = []; var E: Array = []; var elan := 0.0; var vague := 0; var ordre := [0, 1, 2]; var front := 0.0; var t := 0.0; var tirs: Array = []; var ronds: Array = []; var mm := {}; var signes: Array = []; var charge := 0.0; var fini := false; var tourne := 0.0; var pertes := 0; var caches: Array = []
func q() -> Dictionary: return L[b] if L.has(b) else jeu.royaume.siege.Q
static func contre(a: String, d: String) -> float: return 1.7 if BAT.get(a, "") == d else (0.55 if BAT.get(d, "") == a else 1.0)
static func gagnees() -> int: return L.keys().filter(func(i: String) -> bool: return Etat.fait(i)).size()
static func par_troupe() -> int: return 3 + maxi(1, Etat.niv("caserne"))
func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE; visible = false
	for n: String in ["mini_arc", "mini_marteau", "mini_lance", "encre_arc", "encre_marteau", "encre_lance", "fleche"]:
		var k := MultiMesh.new(); k.transform_format = MultiMesh.TRANSFORM_3D; k.mesh = Modele.maillage(n, Etat.finesse > 0); k.instance_count = 40; k.visible_instance_count = 0; var i := MultiMeshInstance3D.new(); i.multimesh = k; i.custom_aabb = AABB(Vector3(-900, -50, -400), Vector3(1800, 100, 800)); add_child(i); mm[n] = i
# ------------------------------------------------------------------ debut et fin
func partir(id: String) -> void:
	jeu.fermer(); var x: Dictionary = L[id]; await jeu.sylve._aller(x.c, x.cap); if not jeu.joue: return
	jeu.hud.dire(x.dire if not Etat.fait(id) else [["orwen", "Encore eux. Montre-leur que rien n'a changé."]], func() -> void: commencer(id))
func commencer(id: String, neufs := true) -> void:
	b = id; actif = true; fini = false; visible = true; vague = 0; E.clear(); tirs.clear(); charge = 0.0; elan = 50.0; ordre = [0, 1, 2]; pertes = 0; var x := q(); jeu.camps.vider(); jeu.combat = {"id": "guerre", "c": x.c}; jeu._clore(x.c, x.r); Sons.musique("combat"); front = atan2(-sin(x.cap), -cos(x.cap))
	_montrer()
	if Etat.finesse < 2: # sur Quest, les habitants proches se mettent a l'abri : la place est deja bien remplie
		for e: String in jeu.pnj: if jeu.pnj[e].visible and jeu.pnj[e].global_position.distance_to(x.c) < 40.0: jeu.pnj[e].visible = false; caches.append(jeu.pnj[e])
	if neufs: A.clear(); for g: String in ["marteau", "arc", "lance"]: A.append(_troupe(g, 0, par_troupe(), _place(A.size())))
	if x.has("tour"): _grand("tour", "encre_tour", _autour(x.tour.x, x.tour.y), 700.0)
	if x.has("general"): _grand("lance", "encre_general", _autour(0.0, 6.0), x.general)
	_lever()
func _autour(a: float, r: float) -> Vector3: var x := q(); var k: float = front + a; var p := Vector3(x.c.x + sin(k) * r, 0, x.c.z + cos(k) * r); p.y = jeu.monde.sol(p.x, p.z); return p
func _troupe(g: String, camp: int, n: int, p: Vector3) -> Dictionary:
	var u := []; for i in n: u.append(_soldat(p + _rang(i)))
	return {"type": g, "camp": camp, "n0": n, "u": u, "c": p, "att": randf_range(0.2, 0.9), "but": p, "mue": 0.0}
func _soldat(p: Vector3) -> Dictionary: return {"p": p, "h": randf() * TAU, "pv": 100.0, "a": front, "f": 0.0, "k": 0.0}
func _grand(g: String, m: String, p: Vector3, pv: float) -> void:
	var s := _troupe(g, 1, 1, p); var n := Modele.creer(m); add_child(n); n.position = p; s.u[0].merge({"pv": pv, "pv0": pv, "n": n}, true); s.grand = true; s.nom = {"encre_tour": "LA TOURELLE", "encre_general": "LE GRAND GÉNÉRAL"}[m]; s.sort = 3.0; E.append(s); Fx.gerbe(jeu, p + Vector3.UP, Color("#5a3aa8"), 30, 5.0, 0.14, 0.8)
static func _rang(i: int) -> Vector3: var a := i * 2.4; var r := 0.0 if i == 0 else 0.42 + 0.13 * i; return Vector3(sin(a) * r, 0, cos(a) * r)
func _lever() -> void: # une vague sort du sol
	var x := q(); var V0: Array = x.vagues[vague]
	for v: Array in V0:
		var p := _autour(deg_to_rad(v[2]), x.r - 1.7); E.append(_troupe(v[0], 1, v[1], p)); Fx.gerbe(jeu, p + Vector3.UP * 0.4, Color("#5a3aa8"), 26, 4.5, 0.13, 0.7)
	if x.has("renfort") and x.renfort.has(vague): _grand(x.renfort[vague][0], x.renfort[vague][1], _autour(0.0, 5.5), x.renfort[vague][2])
	if x.has("aide"): jeu.royaume.siege.aide(vague)
	Sons.jouer("encre", _autour(deg_to_rad(V0[0][2]), 5.0)); if vague > 0: jeu.hud.toast("Renforts : vague %d sur %d." % [vague + 1, x.vagues.size()])
func _montrer() -> void:
	for a: Node3D in caches: a.visible = true
	caches.clear()
func arreter() -> void:
	_montrer()
	for s: Dictionary in E: if s.has("grand") and not s.u.is_empty() and is_instance_valid(s.u[0].n): s.u[0].n.queue_free()
	for r: Dictionary in ronds: if is_instance_valid(r.n): r.n.queue_free()
	for s in signes: s.visible = false
	for n: String in mm: mm[n].multimesh.visible_instance_count = 0
	E.clear(); A.clear(); tirs.clear(); ronds.clear(); actif = false; visible = false
func _victoire() -> void:
	fini = true; var x := q(); Sons.jouer("resolu", jeu.heros.global_position); jeu.hud.banniere("VICTOIRE"); jeu.choc(0.0, 0.2)
	for s: Dictionary in A: for u: Dictionary in s.u: u.f = 1.0
	Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP * 2, Color("#ffe08a"), 40, 7.0, 0.1, 1.2)
	await get_tree().create_timer(2.4, false).timeout; if not actif: return
	if not L.has(b): jeu.royaume.siege.apres_bataille(true); return
	var neuve := not Etat.fait(b); Etat.faire(b)
	for k: Array in x.prix:
		if k[0] == "eclats": Etat.eclats += int(k[1]) if neuve else int(k[1] / 2.0)
		elif neuve: Etat.ajouter(k[0], k[1])
	jeu._xp(int(x.xp) if neuve else int(x.xp) / 4); jeu.hud.toast("%s : %s" % [x.nom, ", ".join(x.prix.map(func(k: Array) -> String: return "%d %s" % [k[1], Royaume._nom(k[0]).to_lower()]))] if neuve else "La troupe rentre en chantant."); await _rentrer(true)
func _defaite() -> void:
	fini = true; Sons.jouer("ko", jeu.heros.global_position); jeu.hud.banniere("REPLI !"); await get_tree().create_timer(2.0, false).timeout; if not actif: return
	if not L.has(b): jeu.royaume.siege.apres_bataille(false); return
	jeu.hud.toast("Tout le monde est rentré, un peu cabossé. Regarde bien les disques, et tourne plus tôt."); await _rentrer(false)
func _rentrer(gagne: bool) -> void:
	var n := gagnees(); jeu.arene = []; jeu.combat = {}; jeu.rideau.visible = false; jeu.heros.bloque = true; await jeu.sylve._aller(Royaume.devant("caserne", 4.6), PI + Royaume.cap("caserne")); arreter()
	if gagne and jeu.joue: jeu.royaume.retour_bataille(n)
# ------------------------------------------------------------------ les ordres de Haru
func tourner() -> void:
	if fini: return
	ordre.push_back(ordre.pop_front()); tourne = 0.45
	for i in 3: # une troupe vide ne passe pas devant
		if A[ordre[0]].u.is_empty(): ordre.push_back(ordre.pop_front())
	Sons.jouer("nav", jeu.heros.global_position, 0.9); jeu.choc(0.0, 0.05)
func assaut() -> void:
	if fini or charge > 0.0: return
	if elan < COUT.assaut: _manque(); return
	elan -= COUT.assaut; charge = 2.2; Sons.jouer("gobelin", jeu.heros.global_position, 0.8); Sons.jouer("croissant", jeu.heros.global_position, 0.5); jeu.heros.corps.jouer("coup1", 1.2, 0.05, true); Fx.onde(jeu, jeu.heros.global_position + Vector3.UP * 0.15, 4.5, Color("#ffd23a"), 0.5); jeu.choc(0.0, 0.18)
	for s: Dictionary in A: s.att = minf(s.att, 0.25)
func rallier() -> void:
	if fini: return
	if elan < COUT.rallier: _manque(); return
	elan -= COUT.rallier; Sons.jouer("ronde", jeu.heros.global_position); Fx.onde(jeu, jeu.heros.global_position + Vector3.UP * 0.15, 5.0, Color("#8fe066"), 0.8)
	for i in 3:
		var s: Dictionary = A[i]; for u: Dictionary in s.u: u.pv = 100.0
		for k in 2: if s.u.size() < s.n0: s.u.append(_soldat(jeu.heros.global_position)); Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP * 0.5, Color("#c8ff9a"), 8, 3.0, 0.08)
func _manque() -> void: Sons.jouer("non", jeu.heros.global_position, 0.6)
# ------------------------------------------------------------------ le combat
func _place(i: int) -> Vector3: var a: float = front + TAU / 3.0 * i; return jeu.heros.global_position + Vector3(sin(a), 0, cos(a)) * (2.3 if i == 0 else 1.9)
func but() -> Vector3: var m := _proche(jeu.heros.global_position, E); return m.c if not m.is_empty() else jeu.heros.global_position + Vector3(sin(front), 0, cos(front))
func _proche(p: Vector3, D: Array) -> Dictionary:
	var m := {}; var d := 1e9
	for s: Dictionary in D: if not s.u.is_empty() and p.distance_to(s.c) < d: d = p.distance_to(s.c); m = s
	return m
func _physics_process(dt: float) -> void:
	if not actif: return
	t += dt; tourne = maxf(0.0, tourne - dt); charge = maxf(0.0, charge - dt); jeu.heros.invincible = 0.5; var h: Vector3 = jeu.heros.global_position
	if not fini:
		elan = minf(100.0, elan + 9.0 * dt); var m := _proche(h, E); if not m.is_empty(): front = lerp_angle(front, atan2(m.c.x - h.x, m.c.z - h.z), 1 - exp(-6 * dt))
		if A[ordre[0]].u.is_empty() and tourne <= 0.0 and A.any(func(s: Dictionary) -> bool: return not s.u.is_empty()): tourner()
	for i in 3: _mener(A[ordre[i]], _place(i), E, dt)
	for s: Dictionary in E: _mener(s, s.c, A, dt)
	_sorts(dt); _tirs(dt); E = E.filter(func(s: Dictionary) -> bool: return not s.u.is_empty()); _dessin(dt)
	if fini: return
	if A.all(func(s: Dictionary) -> bool: return s.u.is_empty()): _defaite()
	elif not E.any(func(s: Dictionary) -> bool: return not s.has("grand")) and vague + 1 < q().vagues.size(): vague += 1; _lever()
	elif E.is_empty(): _victoire()
func _mener(s: Dictionary, place: Vector3, D: Array, dt: float) -> void:
	if s.u.is_empty(): s.c = place; return
	var c := Vector3.ZERO; for u: Dictionary in s.u: c += u.p
	s.c = c / s.u.size(); var m := _proche(s.c, D); var v := 7.5 if s.camp == 0 else 2.5; var but := place; var vers := front if s.camp == 0 else 0.0
	if not m.is_empty() and not fini:
		var d: Vector3 = (m.c - s.c) * Vector3(1, 0, 1); var l := d.length(); vers = atan2(d.x, d.z); var po: float = PORTEE[s.type] + (1.2 if m.has("grand") else 0.0) + (0.9 if s.has("grand") else 0.0)
		if s.camp == 1: but = s.c if s.type == "tour" or l < po + 0.2 else s.c + d.normalized() * minf(1.5, l - po)
		elif charge > 0.0 and l < 8.0: but = m.c - d.normalized() * minf(po * 0.8, 3.5)
		elif s.type != "arc" and l < po + 1.3 and l > po: but = s.c + d.normalized() * (l - po + 0.2) # un pas de plus pour toucher
		s.att -= dt; if s.att <= 0.0 and l < po + 0.75: s.att = 0.95; _frappe(s, m)
	for i in s.u.size():
		var u: Dictionary = s.u[i]; var o: Vector3 = Vector3.ZERO if s.has("grand") else _rang(i); var w: Vector3 = but + o; var d2: Vector3 = (w - u.p) * Vector3(1, 0, 1); var pas := minf(d2.length(), v * dt * (1.0 if d2.length() > 0.6 else 0.55)); if d2.length() > 0.03: u.p += d2.normalized() * pas
		var x := q(); var e := Vector2(u.p.x - x.c.x, u.p.z - x.c.z); if e.length() > x.r - 0.4: e = e.normalized() * (x.r - 0.4); u.p.x = x.c.x + e.x; u.p.z = x.c.z + e.y
		u.p.y = jeu.monde.sol(u.p.x, u.p.z); var bouge: bool = pas > 0.6 * dt; u.h += dt * (15.0 if bouge or fini and s.camp == 0 else 3.0); u.b = move_toward(u.get("b", 0.0), 1.0 if bouge or fini and s.camp == 0 else 0.0, dt * 6); u.a = lerp_angle(u.a, atan2(d2.x, d2.z) if d2.length() > 1.2 else vers, 1 - exp(-12 * dt)); u.f = maxf(0.0, u.f - dt * 3.2); u.k = maxf(0.0, u.k - dt * 4.0)
func _frappe(s: Dictionary, m: Dictionary) -> void:
	var g := contre(s.type, m.type); var f: float = s.u.size() * 7.5 * g * (2.0 if s.camp == 0 and charge > 0.0 else 1.0); if s.camp == 1: f *= q().force * (0.8 if not s.has("grand") else 4.5)
	for u: Dictionary in s.u: u.f = 1.0
	if s.camp == 0: elan = minf(100.0, elan + (3.0 if g > 1.0 else 1.0)); if g > 1.0 and not Etat.fait("lecon_troupe"): Etat.faire("lecon_troupe"); jeu.hud.toast("Bonne troupe : elle frappe bien plus fort !")
	if s.type == "arc":
		Sons.jouer("arc", s.c, 0.5)
		for u: Dictionary in s.u: tirs.append({"a": u.p + Vector3.UP * 0.5, "b": m.u[randi() % m.u.size()].p + Vector3.UP * 0.5, "k": 0.0})
	else: var son := "touche" if s.type == "lance" else "clang"; Sons.jouer(son, s.c, 0.4)
	await get_tree().create_timer(0.22, false).timeout; if not actif or m.u.is_empty(): return
	blesser(m, f); Fx.chiffre(jeu, m.c + Vector3.UP * (1.3 if not m.has("grand") else 3.0), str(roundi(f)), (Color("#ffe08a") if g > 1.0 else Color("#ffffff") if g == 1.0 else Color("#b9b0d0")) if s.camp == 0 else Color("#ff8fa8"), 0.75 if g <= 1.0 else 1.05)
func blesser(m: Dictionary, f: float) -> void: # la premiere ligne prend les coups
	while f > 0.0 and not m.u.is_empty():
		var u: Dictionary = m.u[0]; u.k = 1.0; if u.pv > f: u.pv -= f; return
		f -= u.pv; m.u.pop_front(); if m.camp == 0: pertes += 1
		if u.has("n"): Fx.gerbe(jeu, u.p + Vector3.UP * 1.2, Color("#5a3aa8"), 60, 8.0, 0.2, 1.1); Sons.jouer("effacer", u.p); jeu.secouer(0.3); u.n.queue_free(); jeu.hud.toast("%s s'effondre !" % m.nom.capitalize())
		else: Fx.gerbe(jeu, u.p + Vector3.UP * 0.4, Color("#5a3aa8") if m.camp == 1 else Color("#fff6d8"), 10, 3.5, 0.10, 0.5); Sons.jouer("pouf", u.p, 0.6)
func _sorts(dt: float) -> void: # la tourelle crache, le general change d'arme, les masques du Bazar trichent
	for s: Dictionary in E:
		if fini or s.u.is_empty(): continue
		if q().has("change") and not s.has("grand"):
			s.mue += dt; if s.mue > q().change: s.mue = randf() * 1.5; s.type = BAT[s.type]; Fx.gerbe(jeu, s.c + Vector3.UP * 0.6, Color("#ff9ad0"), 18, 4.0, 0.1, 0.5); Sons.jouer("masque", s.c, 0.6)
		if not s.has("sort"): continue
		s.sort -= dt; if s.sort > 0.0: continue
		if s.type == "tour": s.sort = 3.4; s.u[0].f = 1.0; Sons.jouer("crache", s.c); _rond(jeu.heros.global_position + jeu.heros.velocity * Vector3(0.5, 0, 0.5), 2.3)
		else: s.sort = 8.0; s.type = BAT[s.type]; s.u[0].f = 1.0; Sons.jouer("golem", s.c, 0.7); Fx.onde(jeu, s.c + Vector3.UP * 0.2, 3.5, Color("#ff4f7b"), 0.6); for k in 2: _rond(jeu.heros.global_position + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5)), 1.9)
	for r: Dictionary in ronds:
		r.t -= dt; if r.t > 0.0: continue
		r.n.queue_free(); Fx.gerbe(jeu, r.p + Vector3.UP * 0.2, Color("#5a3aa8"), 34, 6.0, 0.16, 0.7); Sons.jouer("boum", r.p, 0.7); jeu.secouer(0.15)
		for s: Dictionary in A: var n: int = s.u.filter(func(u: Dictionary) -> bool: return u.p.distance_to(r.p) < r.r).size(); if n > 0: blesser(s, n * 55.0)
	ronds = ronds.filter(func(r: Dictionary) -> bool: return r.t > 0.0)
func _rond(p: Vector3, r: float) -> void: p.y = jeu.monde.sol(p.x, p.z); ronds.append({"p": p, "r": r, "t": 1.35, "n": Fx.cercle(jeu, p + Vector3.UP * 0.06, r, Color("#ff4f7b"))})
func _tirs(dt: float) -> void:
	for x: Dictionary in tirs: x.k += dt / 0.24
	tirs = tirs.filter(func(x: Dictionary) -> bool: return x.k < 1.0)
# ------------------------------------------------------------------ ce qu'on voit
func _dessin(dt: float) -> void:
	var N := {}; for n: String in mm: N[n] = 0
	for s: Dictionary in A + E:
		for u: Dictionary in s.u:
			var saut: float = absf(sin(u.h)) * 0.22 * u.get("b", 0.0); var res: float = 1.0 + 0.05 * sin(u.h * 2.0) * (1.0 - u.get("b", 0.0)) - 0.25 * u.k; var bs := Basis(Vector3.UP, u.a) * Basis(Vector3.RIGHT, 0.55 * sin(u.f * PI)); var p: Vector3 = u.p + Vector3.UP * saut + bs.z * 0.30 * sin(u.f * PI)
			if u.has("n"): u.n.global_transform = Transform3D(bs * Basis.from_scale(Vector3(2.0 - res, res, 2.0 - res)), p); Modele.param(u.n, "teinte", Color(1, 1, 1, u.k * 0.5)); continue
			var k: String = ("mini_" if s.camp == 0 else "encre_") + s.type; if N[k] < 40: mm[k].multimesh.set_instance_transform(N[k], Transform3D(bs * Basis.from_scale(Vector3(2.0 - res, res, 2.0 - res) * 1.12), p)); N[k] += 1
	for x: Dictionary in tirs: if N.fleche < 40: var p: Vector3 = x.a.lerp(x.b, x.k) + Vector3.UP * sin(x.k * PI) * 0.9; var d: Vector3 = (x.b - x.a) + Vector3.UP * cos(x.k * PI) * 2.8; mm.fleche.multimesh.set_instance_transform(N.fleche, Transform3D(Basis.looking_at(d.normalized() if d.length() > 0.1 else Vector3.FORWARD).rotated(Vector3.UP, 0.0), p)); N.fleche += 1
	for n: String in mm: mm[n].multimesh.visible_instance_count = N[n]
	var i := 0; var tete: String = A[ordre[0]].type
	for s: Dictionary in A + E:
		if s.u.is_empty() or s.type == "tour" or (s.camp == 0 and s != A[ordre[0]]): continue # les deux qui attendent sont dessinees en bas a droite
		if i >= signes.size(): var w := Sprite3D.new(); w.texture = load("res://images/troupes.svg"); w.region_enabled = true; w.billboard = BaseMaterial3D.BILLBOARD_ENABLED; w.no_depth_test = true; w.render_priority = 5; w.pixel_size = 0.0045; add_child(w); signes.append(w)
		var z: Sprite3D = signes[i]; i += 1; z.visible = true; z.region_rect = Rect2(["arc", "marteau", "lance"].find(s.type) * 128, 0, 128, 128); z.position = s.c + Vector3.UP * (1.75 if not s.has("grand") else 4.0); z.pixel_size = (0.0045 if s.camp == 1 else 0.0034) * (1.3 if s.has("grand") else 1.0)
		var g := contre(tete, s.type); z.modulate = Color("#fff0c8") if s.camp == 0 else (Color("#8ff06a") if g > 1.0 else Color("#ff6a80") if g < 1.0 else Color("#ffd98a"))
	for k in range(i, signes.size()): signes[k].visible = false
func dessiner(h: Hud, W: float, H: float) -> void: # la jauge d'elan, les trois ordres, l'ordre des troupes
	var y := H - (74.0 if not h.vr else 118.0); h.barre(Rect2(W / 2 - 230, y, 460, 24), elan / 100.0, 0, Color("#ffb02e"), Color(1, 1, 1, 0.35)); h.ecris(Vector2(0, y - 14), "ÉLAN", 22, Hud.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, W, 9, true)
	for c: float in [COUT.assaut, COUT.rallier]: h.draw_line(Vector2(W / 2 - 230 + 4.6 * c, y), Vector2(W / 2 - 230 + 4.6 * c, y + 24), Hud.ENCRE, 3)
	var o := [["lourd", "Tourner", 0.0], ["coup", "Assaut", COUT.assaut], ["croissant", "Rallier", COUT.rallier]]
	var lt := 0.0; for k: Array in o: lt += maxf(38, h.f.get_string_size(h.nom_touche(k[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 20) + h.f.get_string_size(k[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x + 46
	var x := W / 2 - lt / 2 + 18
	for k: Array in o: x += h.touche(Vector2(x, y - 92), h.nom_touche(k[0])) + 10; h.ecris(Vector2(x, y - 64), k[1], 25, Hud.PAPIER if elan >= k[2] else Color(1, 1, 1, 0.45), HORIZONTAL_ALIGNMENT_LEFT, -1, 8); x += h.f.get_string_size(k[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x + 36
	var ic: Texture2D = load("res://images/troupes.svg"); var c0 := Vector2(W - (130.0 if not h.vr else 210.0), H - (130.0 if not h.vr else 190.0))
	for i in 3: # la troupe de devant, en grand, puis les deux qui attendent
		var s: Dictionary = A[ordre[i]]; var r: float = [50.0, 32.0, 32.0][i]; var c: Vector2 = c0 + [Vector2(0, -38), Vector2(56, 46), Vector2(-56, 46)][i]; h.draw_texture_rect_region(ic, Rect2(c - Vector2(r, r), Vector2(r, r) * 2), Rect2(["arc", "marteau", "lance"].find(s.type) * 128, 0, 128, 128), Color(1, 1, 1, 1.0 if not s.u.is_empty() else 0.3)); h.ecris(c + Vector2(-40, r + 16), str(s.u.size()), 24, Hud.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, 80, 9, true)
	for s: Dictionary in E: if s.has("grand") and not s.u.is_empty(): var v: float = s.u[0].pv / s.u[0].pv0; h.barre(Rect2(W / 2 - 260, 84, 520, 20), v, 0, Color("#ff5f8f"), Color(1, 1, 1, 0.3)); h.ecris(Vector2(0, 70), s.nom, 24, Hud.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, W, 9, true)
