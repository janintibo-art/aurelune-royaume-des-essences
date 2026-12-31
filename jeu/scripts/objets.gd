class_name Objets extends Node3D
# Tout ce qui traine et peut servir : on ramasse, on lance, on casse. Une Essence posee sur ce que l'on porte part avec.
# r : rayon ; h : hauteur ; f : force (fois celle de Haru) ; casse : se brise ; ess : ce qu'il transmet ; fort : il faut la Poigne ; zone : rayon de l'eclat
const G := {
	"jarre": {"nom": "la jarre", "r": 0.34, "h": 0.74, "f": 1.6, "casse": true, "c": "#d07a48", "butin": 1.0},
	"caillou": {"nom": "le caillou", "r": 0.30, "h": 0.42, "f": 1.5, "casse": false, "c": "#9aa0ae", "butin": 0.0},
	"citrouille": {"nom": "la citrouille", "r": 0.34, "h": 0.60, "f": 1.7, "casse": true, "c": "#f08a2c", "butin": 1.3},
	"ruche": {"nom": "la ruche", "r": 0.35, "h": 0.74, "f": 0.8, "casse": true, "c": "#ffd23a", "butin": 0.6, "zone": 3.0, "etourdit": 2.6, "dit": "Les abeilles sont furieuses ! Tout ce qui est autour en voit trente-six chandelles."},
	"geode": {"nom": "la géode", "r": 0.33, "h": 0.60, "f": 1.2, "casse": true, "c": "#bfefff", "butin": 1.0, "zone": 2.4, "ess": "froid", "dit": "Une géode gèle tout ce qui est près de l'éclat."},
	"tonnelet": {"nom": "le tonnelet", "r": 0.33, "h": 0.66, "f": 3.0, "casse": true, "c": "#ff9a3a", "butin": 0.4, "zone": 3.6, "explose": true, "dit": "De la poudre d'encre ! Lance-le, ou frappe-le et éloigne-toi vite."},
	"pot_glu": {"nom": "le pot de glu", "r": 0.31, "h": 0.54, "f": 0.9, "casse": true, "c": "#ffb02e", "butin": 0.5, "zone": 2.6, "ess": "collant", "dit": "La glu de Poisse colle tout le monde au même endroit."},
	"lampion_sol": {"nom": "le lampion", "r": 0.28, "h": 0.62, "f": 1.0, "casse": true, "c": "#ff7a3a", "butin": 0.5, "zone": 2.4, "ess": "brulant", "dit": "Un lampion met le feu à tout ce qu'il touche."},
	"etoile_tombee": {"nom": "l'étoile tombée", "r": 0.36, "h": 0.66, "f": 1.2, "casse": true, "c": "#ffe27a", "butin": 0.8, "zone": 2.4, "ess": "leger", "dit": "Une étoile tombée soulève tout ce qui l'entoure."},
	"oursin": {"nom": "l'oursin", "r": 0.40, "h": 0.66, "f": 2.4, "casse": true, "c": "#c05ac0", "butin": 0.8},
	"ballot": {"nom": "le ballot de plumes", "r": 0.34, "h": 0.64, "f": 0.6, "casse": true, "c": "#ffffff", "butin": 0.8, "zone": 2.8, "etourdit": 2.2, "dit": "Des plumes partout ! Ils éternuent, ils n'y voient plus rien."},
	"pot_encre": {"nom": "le pot d'encre", "r": 0.31, "h": 0.60, "f": 1.6, "casse": true, "c": "#6a4ad8", "butin": 1.0, "zone": 2.2, "etourdit": 1.6},
	"boulet": {"nom": "le gros rocher", "r": 0.58, "h": 1.05, "f": 3.8, "casse": false, "c": "#b0a08c", "butin": 0.0, "fort": true, "zone": 2.2}}
const PAR_REGION := {"val": ["jarre", "caillou", "citrouille"], "sylve": ["ruche", "caillou", "jarre"], "mines": ["geode", "tonnelet", "caillou"], "bazar": ["pot_glu", "tonnelet", "lampion_sol", "jarre"], "steppe": ["citrouille", "jarre", "caillou", "tonnelet", "boulet"], "lune": ["etoile_tombee", "caillou", "etoile_tombee"], "cote": ["oursin", "jarre", "tonnelet"], "ciel": ["ballot", "etoile_tombee", "ballot"], "blanc": ["pot_encre", "ballot", "pot_encre"]}
# les villages et les haltes : [genre, x, z]
const POSES := [["jarre", -8.6, 3.4], ["jarre", -9.4, 4.0], ["citrouille", 5.4, 9.6], ["citrouille", 4.6, 10.3], ["caillou", 2.6, 27.6], ["jarre", 8.4, -45.4], ["jarre", 9.2, -45.0], ["caillou", 6.8, 53.0],
	["caillou", 212.6, -40.0], ["jarre", 213.4, -34.6], ["caillou", 244.8, -23.6], ["caillou", 269.8, -0.6], ["caillou", 270.6, 0.4], ["caillou", 269.0, 3.6], ["citrouille", 252.0, -7.2], ["citrouille", 251.6, -6.2], ["jarre", 266.0, -17.6], ["boulet", 258.6, -13.6],
	["citrouille", 224.0, 6.4], ["citrouille", 225.2, 11.4], ["citrouille", 229.8, 15.8], ["citrouille", 233.6, 8.6], ["citrouille", 226.8, 1.8], ["citrouille", 221.8, 11.2],
	["lampion_sol", 224.6, -79.4], ["lampion_sol", 216.4, -76.0], ["caillou", 228.6, -70.4], ["caillou", 252.8, 38.0],
	["boulet", 264.6, -50.2], ["boulet", 260.4, -57.0], ["boulet", 267.4, -58.0], ["boulet", 262.8, -88.0], ["boulet", 273.4, -90.6], ["jarre", 266.0, -80.0], ["jarre", 270.6, -80.4]]
const PES := 18.0; const REPOUSSE := 260.0
var jeu; var L: Array[Dictionary] = []; var pres: Array[Dictionary] = []; var tenu: Dictionary = {}; var faites := {}; var tri := 0.0; var bras: Porteur; var cibles: Array[Dictionary] = []; var essais := 0
# ------------------------------------------------------------------ poser
func ajouter(g: String, p: Vector3, tmp := false) -> Dictionary:
	var n := Modele.creer(g); add_child(n); n.position = p; n.rotation.y = p.x * 3.1 + p.z; for w in Modele.maillages(n): w.visibility_range_end = [32.0, 38.0, 48.0][Etat.finesse]
	var o := {"g": g, "n": n, "p0": p, "etat": "pose", "t": 0.0, "v": Vector3.ZERO, "ess": "", "ami": true, "tmp": tmp, "y": 0.0, "f": 0.0, "de": 0}; L.append(o); return o
func _libre(p: Vector3) -> bool: # un bout de terrain plat, sec, sans rien dessus
	var m: Monde = jeu.monde; if m.bord(p.x, p.z).x > -0.9 or m.pres_eau(p.x, p.z, 1.0) or absf(m.sol(p.x + 0.5, p.z) - m.sol(p.x - 0.5, p.z)) > 0.35: return false
	var s := SphereShape3D.new(); s.radius = 0.42; var q := PhysicsShapeQueryParameters3D.new(); q.shape = s; q.transform.origin = p + Vector3.UP * 0.85; q.collision_mask = 1; if not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty(): return false
	for o in L: if o.etat != "casse" and o.p0.distance_to(p) < 1.2: return false
	for i: Dictionary in jeu.inter: if i.has("p") and Vector2(i.p.x - p.x, i.p.z - p.z).length() < 2.2: return false # jamais devant un coffre ou une page
	return true
func _garnir(id: String) -> void: # quand une region est prete : quelques objets autour de chaque camp
	faites[id] = true; var R: Array = PAR_REGION.get(id, []); var k := 0
	for q: Array in POSES: if Regions.de(q[1]) == id: ajouter(q[0], jeu.monde.au_sol(Vector3(q[1], 0, q[2])))
	if R.is_empty(): return
	for c: String in Camps.L:
		var C: Dictionary = Camps.L[c]; if Regions.de(C.c.x) != id: continue
		var n := 0
		for i in 14:
			if n >= 4: break
			var a := i * 2.4 + k; var r: float = C.r * (0.45 + 0.5 * fmod(i * 0.37 + k * 0.21, 1.0)); var p: Vector3 = jeu.monde.au_sol(C.c + Vector3(cos(a) * r, 0, sin(a) * r)); if not _libre(p): continue
			ajouter(R[(n + k) % R.size()], p); n += 1
		k += 1
func arene(c: Vector3, r: float) -> void: # un combat commence : il y a toujours de quoi faire
	if L.filter(func(o: Dictionary) -> bool: return o.etat == "pose" and Vector2(o.n.position.x - c.x, o.n.position.z - c.z).length() < r).size() >= 3: return
	var R: Array = PAR_REGION.get(Regions.de(c.x), []); if R.is_empty(): return
	var n := 0
	for i in 12:
		if n >= 3: break
		var a := i * 2.4 + 0.7; var p: Vector3 = jeu.monde.au_sol(c + Vector3(cos(a), 0, sin(a)) * r * 0.74); if not _libre(p) or p.distance_to(jeu.heros.global_position) < 1.6: continue
		var o := ajouter(R[(n + essais) % 3], p, true); o.n.scale = Vector3.ONE * 0.01; o.n.create_tween().tween_property(o.n, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); n += 1
	essais += 1
func remettre() -> void:
	lacher(false)
	for o in L.duplicate():
		if o.tmp: _oter(o)
		else: _neuf(o)
func _oter(o: Dictionary) -> void: L.erase(o); pres.erase(o); if is_instance_valid(o.n): o.n.queue_free()
func _neuf(o: Dictionary) -> void: o.etat = "pose"; o.t = 0.0; o.ess = ""; o.v = Vector3.ZERO; o.n.visible = true; o.n.position = o.p0; o.n.rotation = Vector3(0, o.p0.x * 3.1 + o.p0.z, 0); Modele.param(o.n, "teinte", Color(0, 0, 0, 0))
# ------------------------------------------------------------------ prendre
func a_portee() -> Dictionary: # ce que Haru peut attraper, au format des autres choses avec quoi l'on agit
	var h: Heros = jeu.heros; if not tenu.is_empty() or h.mode != "libre" or h.bloque or jeu.avant.monde != 0 or jeu.royaume.guerre.actif: return {}
	var m := {}; var b := 1e9; var p := h.global_position; var u := h.devant()
	for o in pres:
		if o.etat == "vol" and not o.ami and o.n.position.distance_to(p + Vector3.UP) < 2.6: return {"obj": o, "txt": "Attraper " + G[o.g].nom + " au vol", "f": prendre.bind(o)}
		if o.etat != "pose": continue
		var d: Vector3 = o.n.position - p; var y := d.y; d.y = 0.0; var l: float = d.length() - G[o.g].r; if l > 1.05 or absf(y) > 0.9 or (l > 0.35 and d.normalized().dot(u) < 0.25): continue
		if l < b: b = l; m = {"obj": o, "txt": "Ramasser " + G[o.g].nom if not G[o.g].has("fort") or Etat.fait("poigne") else "Trop lourd pour l'instant", "f": prendre.bind(o)}
	if Etat.fait("poigne"):
		for e: Node3D in jeu.vivants():
			if not e is Ennemi or not e.saisissable(): continue
			var d: Vector3 = (e.global_position - p) * Vector3(1, 0, 1); if d.length() - e.large < 1.7 and d.normalized().dot(u) > 0.1: return {"obj": {"e": e}, "txt": "Empoigner : " + e.q0.nom, "f": empoigner.bind(e)}
	return m
func prendre(o: Dictionary) -> void:
	var h: Heros = jeu.heros
	if G[o.g].has("fort") and not Etat.fait("poigne"): Sons.jouer("non", h.global_position); jeu.hud.toast("Beaucoup trop lourd. Il faudrait la force d'un orc... ou qu'un orc t'apprenne."); return
	var vol: bool = o.etat == "vol"; o.etat = "tenu"; o.t = 0.0; o.ami = true; tenu = o; h.combat = maxf(h.combat, 1.0); Sons.jouer("saut", h.global_position, 0.5); _porter(true)
	if vol: Sons.jouer("parfait", h.global_position); Fx.chiffre(jeu, h.global_position + Vector3.UP * 2.2, "Attrapé !", Color("#8ff6ff"), 1.0); h.gagner_unisson(14.0)
	if not Etat.fait("astuce_porter"): jeu.astuce("porter", "Pose une Essence sur ce que tu portes : l'ennemi touché la recevra." if not Etat.essences.is_empty() else "Vise un ennemi et lance !")
	if G[o.g].has("dit"): jeu.astuce("obj_" + o.g, G[o.g].dit)
func empoigner(e: Ennemi) -> void:
	e.empoigne(); tenu = {"e": e, "etat": "tenu", "t": 0.0, "ess": e.essence}; Sons.jouer("golem_pas", jeu.heros.global_position, 0.7); Fx.chiffre(jeu, jeu.heros.global_position + Vector3.UP * 2.6, "Hop là !", Color("#ffe27a"), 1.0); _porter(true)
func _porter(oui: bool) -> void:
	if bras == null or not is_instance_valid(bras) or bras.get_parent() != jeu.heros.corps.sk: bras = Porteur.new(); jeu.heros.corps.sk.add_child(bras); bras.regler(jeu.heros.corps)
	bras.veut = 1.0 if oui else 0.0
func charger() -> void: # l'Essence choisie passe dans ce que l'on porte ; la meme la retire
	var e: String = Etat.courante(); if tenu.has("e"): Sons.jouer("non", jeu.heros.global_position); return
	if e in ["", "encore", "lie"]: Sons.jouer("non", jeu.heros.global_position); jeu.hud.toast("Cette Essence ne se lance pas. Choisis-en une autre."); return
	if tenu.ess == e: e = ""
	tenu.ess = e; Modele.param(tenu.n, "teinte", Color(Chose.COULEURS[e], 0.55) if e != "" else Color(0, 0, 0, 0)); Sons.jouer("sceau" if e != "" else "effacer", jeu.heros.global_position); if e != "": Fx.gerbe(jeu, tenu.n.global_position + Vector3.UP * 0.3, Chose.COULEURS[e], 14, 3.0, 0.08)
func mains() -> Vector3: # ou se tient ce que l'on porte
	var h: Heros = jeu.heros; return h.global_position + (h.devant() * 0.85 + Vector3.UP * 0.62 if h.doux else Vector3.UP * 1.72)
func poser() -> void: # doucement, a ses pieds
	if tenu.is_empty(): return
	var o := tenu; tenu = {}; _porter(false)
	if o.has("e") and is_instance_valid(o.e) and o.e.mode == "tenu": o.e.global_position = jeu.heros.global_position + jeu.heros.devant() * 1.1 + Vector3.UP * 0.1; o.e.lache()
	if o.has("e"): return
	var p: Vector3 = jeu.heros.global_position + jeu.heros.devant() * 0.8; o.etat = "vol"; o.t = 0.0; o.ami = true; o.pose = true; o.v = Vector3.ZERO; o.n.global_position = Vector3(p.x, minf(mains().y, jeu.heros.global_position.y + 0.8), p.z)
func lacher(bruit := true) -> void: # un coup recu : on laisse tomber
	if tenu.is_empty(): return
	if bruit and not tenu.has("e"):
		var o := tenu; poser(); o.erase("pose"); o.v = Vector3(randf_range(-2, 2), 2.0, randf_range(-2, 2)); o.muet = true
	else: poser()
# ------------------------------------------------------------------ lancer
func viser(o: Vector3) -> Dictionary: # {"p": ou} : l'ennemi ou la cible dans l'axe ; vide : droit devant
	var h: Heros = jeu.heros; var u := h.devant(); if h.e.dir.length() > 0.3: u = Vector3(h.e.dir.x, 0, h.e.dir.y).normalized()
	var laser: bool = h.e.vise != null; var m := {}; var b := 1e9; var C := []
	for e: Node3D in jeu.vivants(): if not (e is Ennemi and (e.cache or e.mode in ["couche", "tenu"])): C.append([e.centre(), e])
	for k: Dictionary in jeu.tirs.cloches: C.append([k.n.global_position + Vector3.UP * 1.7, null])
	for k in cibles: if k.si.call(): C.append([k.n.global_position + Vector3.UP * k.y, null])
	for q: Array in C:
		var d: Vector3 = q[0] - o; var pl := d * Vector3(1, 0, 1); var l := pl.length(); if l > 17.0 or absf(d.y) > 6.0: continue
		var s := 1e9
		if laser: var w: Vector3 = q[0] - h.e.vise[0]; var t: float = w.dot(h.e.vise[1]); s = (w - h.e.vise[1] * t).length() * 1.6 if t > 0.0 else 1e9; if s > 3.2: s = 1e9
		var a := pl.normalized().angle_to(u); if a < 0.80: s = minf(s, a * 5.0 + l * 0.16 + (2.0 if laser else 0.0))
		if s < b: b = s; m = {"p": q[0], "e": q[1]}
	return m
func lancer() -> void:
	var h: Heros = jeu.heros; var o := tenu; tenu = {}; _porter(false); if o.is_empty(): return
	var a := mains(); var c := viser(a); if c.has("p"): h.tourner_vers(c.p)
	var vers: Vector3 = ((c.p - a) * Vector3(1, 0, 1)).normalized() if c.has("p") else (h.devant() if h.e.dir.length() < 0.3 else Vector3(h.e.dir.x, 0, h.e.dir.y).normalized()); h.corps.rotation.y = atan2(vers.x, vers.z)
	h.mode = "lancer"; h.t = 0.0; h.elan = Vector3.ZERO; h.combat = 4.0; h.corps.jouer("coup3", 1.7, 0.03, true); Sons.jouer("epee3", h.global_position, 0.6)
	if o.has("e"):
		if is_instance_valid(o.e) and o.e.mode == "tenu": o.e.projete(vers, Etat.force()); h.style("empoigne", 1)
		return
	o.etat = "vol"; o.t = 0.0; o.ami = true; o.f = Etat.force() * h._plus() * (1.3 if Etat.equip.charme == "brassard" else 1.0); o.n.global_position = a + vers * 0.3; var lourd: bool = G[o.g].has("fort")
	o.v = _balistique(o.n.global_position, c.p, 15.0 if not lourd else 12.0) if c.has("p") else vers * (12.5 if not lourd else 9.0) + Vector3.UP * 3.2
static func _balistique(a: Vector3, b: Vector3, v: float) -> Vector3: var d := b - a; var pl := d * Vector3(1, 0, 1); var t := clampf(pl.length() / v, 0.12, 1.4); return pl / t + Vector3.UP * ((d.y + 0.5 * PES * t * t) / t)
func jeter(g: String, a: Vector3, b: Vector3, de: Node3D, f: float) -> Dictionary: # un ennemi lance ; on peut l'attraper ou le renvoyer
	var o := ajouter(g, a, true); o.etat = "vol"; o.ami = false; o.f = f; o.de = de.get_instance_id(); o.v = _balistique(a, b, 9.5); pres.append(o); return o
# ------------------------------------------------------------------ ce que fait la lame
func frapper(p: Vector3, vers: Vector3, r: float, a: float) -> void:
	for o in pres.duplicate():
		if o.etat == "vol" and not o.ami:
			var dv: Vector3 = o.n.position - p; if dv.length() < r + 0.8: _renvoyer(o); continue
		if o.etat != "pose": continue
		var d: Vector3 = o.n.position - p; var y := d.y; d.y = 0.0; var l: float = d.length() - G[o.g].r; if l > r - 0.35 or absf(y) > 1.3 or (d.normalized().angle_to(vers) > a and l > 0.3): continue
		taper(o, vers if a < 2.0 else d.normalized())
func taper(o: Dictionary, vers: Vector3) -> void:
	var g: Dictionary = G[o.g]
	if g.has("explose"): o.etat = "meche"; o.t = 0.0; Sons.jouer("flamme", o.n.position); return
	if g.casse: _eclater(o, null, true); return
	if g.has("fort"): Sons.jouer("clang", o.n.position, 0.7); return
	o.etat = "vol"; o.t = 0.0; o.ami = true; o.f = Etat.force(); Sons.jouer("clang", o.n.position, 0.7); var c := viser(o.n.position); o.v = _balistique(o.n.position + Vector3.UP * 0.4, c.p, 15.0) if c.has("p") and (c.p - o.n.position).normalized().angle_to(vers) < 0.9 else vers * 13.0 + Vector3.UP * 4.0; o.n.position.y += 0.4
func _renvoyer(o: Dictionary) -> void:
	o.ami = true; o.t = 0.0; o.f = Etat.force(); var de: Node3D = instance_from_id(o.de) if o.de != 0 else null; o.v = _balistique(o.n.position, de.centre(), 15.0) if is_instance_valid(de) and de.vivant else -o.v
	Sons.jouer("rebond", o.n.position); Fx.onde(jeu, o.n.position, 1.0, Chose.COULEURS.rebond, 0.3); jeu.heros.gagner_unisson(10.0); Fx.chiffre(jeu, o.n.position, "Renvoyé !", Color("#ffe27a"), 0.9)
# ------------------------------------------------------------------ l'eclat
func _eclater(o: Dictionary, cible: Node3D = null, coup := false) -> void:
	if o.etat == "casse": return
	var g: Dictionary = G[o.g]; var p: Vector3 = o.n.global_position + Vector3.UP * 0.3; var c := Color(g.c); var ess: String = o.ess if o.ess != "" else g.get("ess", ""); var ami: bool = o.ami; var muet: bool = o.get("muet", false); o.erase("muet"); o.erase("pose")
	if g.casse: o.etat = "casse"; o.t = 0.0; o.n.visible = false; Fx.gerbe(jeu, p, c, 22, 5.0, 0.12, 0.7, -12.0); var son := "boum" if g.has("explose") else "masque"; Sons.jouer(son, p, 0.8)
	if g.casse and ami and not g.has("explose") and jeu.joue: _butin(o, p)
	if muet: return
	if g.has("explose"): Fx.onde(jeu, p, g.zone, Color("#ff9a3a"), 0.4); Fx.gerbe(jeu, p, Color("#ffb84a"), 40, 9.0, 0.16, 0.8, -3.0); Fx.gerbe(jeu, p, Color("#4a3a6a"), 24, 5.0, 0.22, 1.1, 2.0); jeu.choc(0.05, 0.35); if jeu.heros.global_position.distance_to(o.n.global_position) < g.zone * 0.75: jeu.heros.recevoir(Etat.vie_max() * 0.12, o.n.global_position, true)
	var zone: float = g.get("zone", 0.0); if ess != "" and zone <= 0.0: zone = 1.9
	if zone <= 0.0 or (coup and not g.has("explose") and ess == "" and not g.has("etourdit")): o.ess = ""; return
	var f: float = maxf(o.f, Etat.force()); if ess != "": Fx.onde(jeu, p, zone, Chose.COULEURS[ess], 0.4)
	elif not g.has("explose"): Fx.onde(jeu, p, zone, c, 0.35)
	for e: Node3D in jeu.vivants():
		if (e.centre() - p).length() > zone + e.large + 0.3: continue
		if e != cible: e.recevoir(f * g.f * (0.75 if not coup else 0.5), o.n.global_position, g.has("explose"))
		if e is Ennemi and e.vivant:
			if ess != "" and e.essence != ess: e.sceller(ess)
			elif g.has("etourdit"): e.etourdir(g.etourdit)
	for q in pres.duplicate(): if q != o and q.etat == "pose" and g.has("explose") and q.n.position.distance_to(p) < g.zone: taper(q, (q.n.position - p).normalized()) # tout saute avec
	o.ess = ""
func _butin(o: Dictionary, p: Vector3) -> void: # un eclat, un peu de vie, ou rien du tout
	var b: float = G[o.g].butin; var x := randf(); if b <= 0.0 or o.tmp and x > 0.5: return
	if x < 0.34 * b: jeu.semer_eclats(p, 1)
	elif x < 0.60 * b and Etat.vie < Etat.vie_max(): Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * 0.06); Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP, Color("#a8f0b8"), 12, 2.0, 0.08, 0.7, 2.0); Fx.chiffre(jeu, p + Vector3.UP * 0.5, "+ vie", Color("#a8f0b8"), 0.8)
	elif x < 0.70 * b: Etat.magie = minf(Etat.magie_max(), Etat.magie + 8.0); Fx.gerbe(jeu, p, Color("#8fd0ff"), 12, 2.0, 0.08, 0.7, 2.0)
# ------------------------------------------------------------------ la vie des objets
func _physics_process(dt: float) -> void:
	if not jeu.joue: return
	visible = jeu.avant.monde == 0; var h: Heros = jeu.heros; var p := h.global_position; tri -= dt
	if tri <= 0.0:
		tri = 0.25; for id: String in PAR_REGION: if not faites.has(id) and jeu.monde.pretes.has(id): _garnir(id); break
		pres = L.filter(func(o: Dictionary) -> bool: return o.etat in ["vol", "meche"] or (o.etat != "casse" and absf(o.n.position.x - p.x) < 17.0 and absf(o.n.position.z - p.z) < 17.0))
	for o in L.duplicate():
		if o.etat != "casse": continue
		o.t += dt
		if o.tmp: _oter(o)
		elif o.t > REPOUSSE and p.distance_to(o.p0) > 30.0: _neuf(o)
	if jeu.avant.monde != 0: if not tenu.is_empty(): poser(); return
	_tenir(dt, h)
	for o in pres.duplicate():
		match o.etat:
			"pose": _repos(o, h, p, dt)
			"vol": _vol(o, h, dt)
			"meche":
				o.t += dt; var k := 0.5 + 0.5 * sin(o.t * 30.0); Modele.param(o.n, "teinte", Color(1, 0.8, 0.3, 0.7 * k)); o.n.scale = Vector3.ONE * (1.0 + 0.10 * k)
				if o.t > 0.95: o.n.scale = Vector3.ONE; Modele.param(o.n, "teinte", Color(0, 0, 0, 0)); _eclater(o)
func _tenir(dt: float, h: Heros) -> void:
	if tenu.is_empty(): return
	tenu.t += dt; if tenu.has("e") and (not is_instance_valid(tenu.e) or not tenu.e.vivant or tenu.e.mode != "tenu"): tenu = {}; _porter(false); return
	if h.mode in ["touche", "ko"]: lacher(); return
	if h.mode == "plonge" or jeu.noye or jeu.voyage: poser(); return
	var m := mains(); var k := 1.0 - exp(-22.0 * dt) if tenu.t < 0.2 else 1.0
	if tenu.has("e"):
		var e: Ennemi = tenu.e; e.global_position = e.global_position.lerp(m, k); e.corps.rotation = Vector3(0, h.corps.rotation.y + PI / 2, 0); e.corps.get_child(0).rotation.z = 0.25 * sin(tenu.t * 14.0); if tenu.t > 4.5: Fx.chiffre(jeu, m, "Il s'échappe !", Color("#ffb0a0"), 0.9); poser()
		return
	tenu.n.global_position = tenu.n.global_position.lerp(m, k); tenu.n.rotation = Vector3(0, h.corps.rotation.y, 0)
	if tenu.ess != "" and fmod(tenu.t, 0.25) < dt: Fx.gerbe(jeu, m + Vector3.UP * 0.3, Chose.COULEURS[tenu.ess], 2, 1.2, 0.06, 0.5, 1.0)
func _repos(o: Dictionary, h: Heros, p: Vector3, dt: float) -> void:
	var d: Vector3 = p - o.n.position; var y := d.y; d.y = 0.0; var l := d.length(); var g: Dictionary = G[o.g]; var r: float = g.r
	if l < r + 0.28 and y > -0.6 and y < g.h * 0.8 and l > 0.01: # on le bouscule, il ralentit sans bloquer ; une roulade le casse
		if h.mode == "esquive" and g.casse and not g.has("explose"): _eclater(o, null, true); return
		h.global_position += d / l * minf((r + 0.28 - l) * 0.4, (3.2 if not g.has("fort") else 6.5) * dt); o.n.rotation.x = 0.06 * sin(jeu.t * 18.0)
	elif o.n.rotation.x != 0.0: o.n.rotation.x = 0.0
	for e: Node3D in jeu.vivants(): # une charge renverse tout
		if e is Ennemi and e.fonce() and Vector2(e.global_position.x - o.n.position.x, e.global_position.z - o.n.position.z).length() < r + 0.55 + e.large: _heurt(o, e); return
func _heurt(o: Dictionary, e: Ennemi) -> void:
	if G[o.g].has("explose"): o.ami = true; _eclater(o); return
	if G[o.g].casse: o.ami = true; _eclater(o, null, false)
	if e.has_method("bute"): e.bute(G[o.g].has("fort"))
func _vol(o: Dictionary, h: Heros, dt: float) -> void:
	o.t += dt; var g: Dictionary = G[o.g]; var a: Vector3 = o.n.global_position; o.v.y -= PES * dt; var b: Vector3 = a + o.v * dt; var mi: Vector3 = Vector3.UP * g.h * 0.5
	if not o.has("pose"): o.n.rotation += Vector3(9.0, 3.0, 0) * dt
	if o.ami and not o.has("pose") and not o.has("muet"):
		for k: Dictionary in jeu.tirs.cloches: if (b + mi).distance_to(k.n.global_position + Vector3.UP * 1.7) < 1.25: k.f.call(); _fin_vol(o, a, null); return
		for k in cibles: if k.si.call() and (b + mi).distance_to(k.n.global_position + Vector3.UP * k.y) < k.r + g.r * 0.5: k.f.call(o); _fin_vol(o, a, null); return
		for e: Node3D in jeu.vivants():
			if e is Ennemi and e.mode in ["tenu", "naitre"]: continue
			var q: Vector3 = b + mi - e.centre(); if Vector2(q.x, q.z).length() > g.r + 0.42 + e.large + (0.6 if not e is Ennemi else 0.0) or absf(q.y) > 1.0 + (1.6 if not e is Ennemi else 0.0): continue
			_toucher(o, e); return
	elif not o.ami and Vector2(b.x - h.global_position.x, b.z - h.global_position.z).length() < 0.62 and b.y < h.global_position.y + 1.6 and b.y > h.global_position.y - 0.6: if h.recevoir(o.f, a, false): _fin_vol(o, b, null); return
	var y: float = jeu.monde.sol(b.x, b.z); var m := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + mi, b + mi, 1)) if o.t > 0.05 else {}
	if not m.is_empty() and m.normal.y < 0.5: _fin_vol(o, a, null, m.normal); return
	if not m.is_empty(): y = maxf(y, m.position.y)
	else: var s := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(b + Vector3.UP * 0.5, b + Vector3.DOWN * 0.1, 1)); if not s.is_empty(): y = maxf(y, s.position.y)
	o.n.global_position = b; if o.t > 6.0 or b.y < -20.0: o.etat = "casse"; o.t = 0.0; o.n.visible = false; return
	if b.y > y: return
	if jeu.monde.pres_eau(b.x, b.z, -0.3) and y < jeu.monde.eau(b) and not jeu.monde.sur_pont(b.x, b.z): Sons.jouer("plouf", b); Fx.gerbe(jeu, b, Color("#d9f8ff"), 18, 5.0); o.etat = "casse"; o.t = 0.0; o.n.visible = false; return
	o.n.global_position.y = y; _fin_vol(o, o.n.global_position, null, Vector3.UP)
func _toucher(o: Dictionary, e: Node3D) -> void:
	var g: Dictionary = G[o.g]; var de: Vector3 = o.n.global_position - o.v.normalized(); jeu.choc(0.05, 0.18); jeu.heros.style("jet", 1)
	if e is Tonnerre: e.objet(o); _fin_vol(o, o.n.global_position, e); return
	if e is Ennemi: if e.bouclier: e._briser()
	if e is Ennemi and e.has_method("jet"): e.jet(o.g)
	if is_instance_valid(e) and e.vivant: e.recevoir(o.f * g.f, de, true)
	var ess: String = o.ess if o.ess != "" else g.get("ess", "")
	if is_instance_valid(e) and e.vivant:
		if e is Ennemi and ess == "" and not g.has("etourdit") and not e.mode in ["vole", "ricoche"]: e.etourdir(1.5)
		elif not e is Ennemi and ess != "": e.sceller(ess)
	_fin_vol(o, o.n.global_position, e)
func _fin_vol(o: Dictionary, p: Vector3, e: Node3D, n := Vector3.ZERO) -> void:
	var g: Dictionary = G[o.g]; o.n.global_position = p
	if o.has("pose"): o.erase("pose"); o.etat = "pose"; o.n.rotation = Vector3(0, o.n.rotation.y, 0); o.ess = ""; Modele.param(o.n, "teinte", Color(0, 0, 0, 0)); Sons.jouer("dalle", p, 0.4); return
	if g.casse: Modele.param(o.n, "teinte", Color(0, 0, 0, 0)); _eclater(o, e); return
	if g.has("zone") or o.ess != "": _eclater(o, e); Modele.param(o.n, "teinte", Color(0, 0, 0, 0)); jeu.secouer(0.15); Sons.jouer("boum", p, 0.7)
	if o.has("muet"): o.erase("muet")
	if n == Vector3.UP and o.v.length() < 5.5: o.etat = "pose"; o.v = Vector3.ZERO; o.n.rotation = Vector3(0, o.n.rotation.y, 0); return
	o.f = 0.0 if o.t > 0.0 and n == Vector3.UP else o.f; o.v = (o.v.bounce(n) if n != Vector3.ZERO else -o.v * 0.5) * 0.42; o.t = 0.0; o.muet = true; Sons.jouer("dalle", p, 0.5)
class Porteur extends SkeletonModifier3D: # leve les bras de Haru par-dessus l'animation en cours
	var veut := 0.0; var k := 0.0; var P := {}
	func regler(a: Acteur) -> void:
		var an := a.ap.get_animation("joie"); var s := a.sk
		for i in an.get_track_count():
			if an.track_get_type(i) != Animation.TYPE_ROTATION_3D: continue
			var n := str(an.track_get_path(i)).get_slice(":", 1); if n in ["bras_G", "bras_D", "avant_G", "avant_D"]: P[s.find_bone(n)] = an.rotation_track_interpolate(i, 0.2)
	func _process_modification_with_delta(dt: float) -> void:
		k = move_toward(k, veut, dt * 7.0); if k <= 0.0: return
		var s := get_skeleton(); for b: int in P: if b >= 0: s.set_bone_pose_rotation(b, s.get_bone_pose_rotation(b).slerp(P[b], k))
