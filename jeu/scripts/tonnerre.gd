class_name Tonnerre extends RoiGivre
# Vieux-Tonnerre, l'aieul des Cornus. Un : il charge, on le fait foncer dans une pierre. Deux : un tambour d'encre lui bat dans le dos, seul un objet lance l'atteint. Trois : assomme, on lui empoigne les cornes.
const OR := Color("#ffb84a")
var coups := 0; var prises := 0; var charges := 0; var souffle := 0.0; var bat := 0.0; var dons := 0.0; var pris := 0.0; var geste: Dictionary
func _ready() -> void:
	pv = 3600.0; pv0 = 3600.0; large = 1.7; mal_onde = 21.0; modele = Modele.creer("roi_cornu"); add_child(modele)
	for n in ["corps", "coeur", "brasG", "brasD", "piedG", "piedD"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].transform
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; col = CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.55; s.height = 3.2; col.shape = s; col.position.y = 1.6; b.add_child(col); add_child(b)
	trace = _marque(BoxMesh.new()); (trace.mesh as BoxMesh).size = Vector3(3.2, 0.04, 14.0); var y := TorusMesh.new(); y.inner_radius = 0.90; y.outer_radius = 1.0; y.rings = 40; y.ring_segments = 5; anneau = _marque(y); anneau.material_override.albedo_color = Color(1.0, 0.75, 0.35, 0.8)
func apaiser() -> void: vivant = false; mode = "paix"; if P.coeur: P.coeur.visible = false
func centre() -> Vector3: return global_position + Vector3.UP * 1.9
func reveil() -> void: aller("reveil"); Sons.jouer("golem", global_position, 1.0, 0.6)
func sceller(e: String) -> void:
	if not vivant or mode in ["dort", "reveil"] or e == "": return
	Sons.jouer("sceau", global_position); essence = e; ess_t = 5.0; Modele.param(P.corps, "teinte", Color(Chose.COULEURS[e], 0.4))
	_dire({"lourd": "LOURD : il charge moins vite.", "leger": "Il pèse autant qu'un orage. LÉGER ne prend pas.", "froid": "Le givre fond sur sa laine.", "brulant": "Sa laine fume un peu. Il a l'air de trouver ça agréable.", "collant": "Il arrache la glu avec un bout de prairie."}.get(e, "Ça ne lui fait presque rien."))
func fendre() -> void: assommer(null)
func assommer(n: Node3D) -> void: # une pierre, ou un gros rocher en pleine charge
	if ouvert > 0.0 or not vivant: return
	v = Vector3.ZERO; charges = 0; aller("nu"); ouvert = 6.5 if phase < 3 else 7.5; bouge = 1.0; jeu.choc(0.08, 0.45); Sons.jouer("golem_poing", global_position); Sons.jouer("boum", global_position); var p := global_position + devant() * 2.6 + Vector3.UP * 1.6; Fx.eclair(jeu, p, OR, 2.0); Fx.gerbe(jeu, p, Color("#d8c8a8"), 34, 8.0, 0.18, 1.0); Fx.chiffre(jeu, global_position + Vector3.UP * 4.6, "Assommé !", Color("#ffe27a"), 1.3)
	if n: var r := n.rotation; var w := n.create_tween(); w.tween_property(n, "rotation", r + Vector3(0.14, 0, 0.10), 0.06); w.tween_property(n, "rotation", r, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if phase < 3: jeu.astuce("vt_nu", "Il voit des étoiles : frappe, vite !")
	else: _dire("Ses cornes sont à ta portée. Empoigne-les !")
func _refermer() -> void: ouvert = 0.0; Sons.jouer("golem", global_position, 0.8, 0.7); aller("nova"); t = 0.25
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	if phase == 3: Sons.jouer("clang", global_position); _dire("Nilwen : « Il n'a plus d'encre, Haru, seulement peur. Assomme-le contre une pierre, et tiens-le ! »"); return
	if phase == 2: Sons.jouer("rebond", global_position); _dire("L'épée rebondit sur le tambour d'encre. Lance-lui quelque chose dans le dos !"); return
	var nu := ouvert > 0.0; var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.06); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 1.6, str(maxi(1, roundi(x))), Color("#ffd0a0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: bouge = 0.6
	else: _dire("Sa laine est épaisse comme un mur. Place-toi devant une pierre dressée, et laisse-le charger !")
	if pv <= pv0 * 2.0 / 3.0:
		pv = pv0 * 2.0 / 3.0; phase = 2; ouvert = 0.0; dit = 0.0; suite = 0; dons = 1.0; aller("rythme"); jeu.hud.banniere("LE TAMBOUR D'ENCRE BAT"); Sons.jouer("golem", global_position, 1.0, 0.6); jeu.secouer(0.3); _dire("Ce tambour, sur son dos... C'est lui qui le fait courir. Lance-lui tout ce que tu trouves, par derrière !")
func objet(o: Dictionary) -> void: # quelque chose vient de le toucher
	if not vivant or mode in ["dort", "reveil"]: return
	var gros: bool = Objets.G[o.g].has("fort")
	if mode == "glisse" and gros: assommer(null); return
	if phase != 2:
		if phase == 1 and ouvert > 0.0: recevoir(o.f * Objets.G[o.g].f, global_position, true)
		else: Sons.jouer("clang", global_position); _dire("Il secoue la tête. Il faudrait quelque chose de bien plus dur : une pierre dressée, par exemple.")
		return
	var d: Vector3 = o.n.global_position - o.v * 0.05 - global_position; if d.normalized().dot(devant()) > 0.30 and souffle <= 0.0 and not gros: Sons.jouer("clang", global_position); Fx.chiffre(jeu, centre() + Vector3.UP * 1.6, "Paré par les cornes", Color("#b9c4d8"), 0.9); _dire("Ses cornes écartent tout. Passe derrière lui, ou attends qu'il s'essouffle."); return
	if bat > 0.0: return
	bat = 1.2; coups += 1; pv -= pv0 / 9.0; bouge = 1.0; jeu.choc(0.07, 0.35); Sons.jouer("tambour", global_position, 1.0, 0.7); Fx.eclair(jeu, P.coeur.global_position, Color("#b98aff"), 2.0); Fx.gerbe(jeu, P.coeur.global_position + Vector3.UP, Color("#5a3aa8"), 34, 7.0, 0.14, 1.0); Fx.chiffre(jeu, global_position + Vector3.UP * 5.0, "%d / 3" % coups, Color("#ffe08a"), 1.2)
	if coups < 3: souffle = 0.0; aller("nova"); return # il se cabre : le coup suivant se merite
	phase = 3; pv = pv0 / 3.0; dit = 0.0; suite = 0; ouvert = 0.0; onde_r = -1.0; P.coeur.visible = false; Sons.jouer("masque", global_position); Fx.gerbe(jeu, global_position + Vector3.UP * 3.4, Color("#5a3aa8"), 60, 9.0, 0.18, 1.3); for e in jeu.vivants(): if e is Ennemi: e.partir()
	aller("souffle"); souffle = 1.6; jeu.hud.banniere("PRENDS-LE PAR LES CORNES"); jeu.hud.dire([["nilwen", "Le tambour a crevé ! Mais il court toujours. Il a si peur qu'il ne sait plus s'arrêter."], ["haru", "Oumra dit qu'on ne calme pas un Cornu avec une épée."], ["nilwen", "Alors assomme-le contre une pierre, et montre-lui que quelqu'un le tient."]])
func empoigner() -> void: # les deux mains sur les cornes
	if mode != "nu" or phase != 3: return
	prises += 1; ouvert = 0.0; aller("prise"); pris = 1.7; var h: Heros = jeu.heros; h.invincible = 2.4; h.corps.rotation.y = atan2(global_position.x - h.global_position.x, global_position.z - h.global_position.z); h.corps.jouer("coup3", 0.7, 0.05, true); Sons.jouer("golem_pas", global_position); Fx.chiffre(jeu, h.global_position + Vector3.UP * 2.6, "Ho ! Tout doux !" if prises == 1 else "Je te tiens.", Color("#ffe27a"), 1.2); jeu.secouer(0.25)
func _physics_process(dt: float) -> void:
	temps += dt; dit -= dt; bat -= dt; souffle -= dt; bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt); _pics(dt); _onde(dt); if not vivant or mode == "dort": return
	t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var libre: bool = not jeu.heros.bloque and jeu.heros.mode != "ko"; var lent := 0.7 if essence == "lourd" else 1.0
	if ess_t > 0.0:
		ess_t -= dt
		if ess_t <= 0.0: essence = ""; Modele.param(P.corps, "teinte", Color(0, 0, 0, 0))
	if phase == 2: _garnir(dt)
	if ouvert > 0.0:
		ouvert -= dt
		if ouvert <= 0.0: _refermer()
		return
	global_position.y = centre_salle.y; if mode in ["suit", "nova"] and l > 0.3: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp((-3.0 if phase != 2 else -1.7) * dt))
	match mode:
		"reveil": if t > 2.2: aller("suit")
		"suit":
			v = v.lerp(devant() * 2.4 * signf(l - 7.0) * float(absf(l - 7.0) > 0.8), 1 - exp(-3 * dt)); _avance(dt); if fmod(t, 0.6) < dt and v.length() > 0.6: Sons.jouer("golem_pas", global_position, 0.5)
			if t > [0.0, 1.5, 1.3, 1.0][phase] and libre: suite += 1; aller([[], ["vise", "nova", "vise"], ["nova", "rythme", "vise", "nova", "rocs"], ["vise", "vise", "nova"]][phase][suite % [1, 3, 5, 3][phase]]); charges = 1 if phase == 3 and mode == "vise" else 0
		"vise": # il gratte le sol, une bande rouge, et il part
			var k := t / ((1.15 if charges != 2 else 0.6) / lent); if k < 0.72: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-8 * dt))
			trace.visible = true; trace.global_transform = Transform3D(Basis(Vector3.UP, lacet), Vector3(global_position.x, centre_salle.y + 0.07, global_position.z) + devant() * 7.0); trace.material_override.albedo_color.a = 0.15 + 0.45 * k; if fmod(t, 0.28) < dt: Fx.gerbe(jeu, global_position - devant() * 1.2, Color("#d8b070"), 8, 4.0, 0.14); Sons.jouer("golem_pas", global_position, 0.6)
			if k >= 1.0: aller("glisse"); v = devant() * 18.0 * lent; Sons.jouer("golem", global_position, 0.8, 1.2)
		"glisse":
			var a := global_position; _avance(dt); if fmod(t, 0.07) < dt: Fx.gerbe(jeu, global_position + Vector3.UP * 0.2, Color("#d8b070"), 8, 4.0, 0.16)
			if not tape and l < 2.5 and h.y < global_position.y + 2.2: tape = true; jeu.heros.recevoir(30.0, global_position, true)
			for n: Node3D in jeu.steppe.pierres: var q := (n.global_position - global_position) * Vector3(1, 0, 1); if q.length() < 2.7 and q.normalized().dot(devant()) > 0.25: assommer(n); return
			for o in jeu.objets.pres.duplicate(): if o.etat == "pose" and Vector2(o.n.position.x - global_position.x, o.n.position.z - global_position.z).length() < 2.1 and Objets.G[o.g].casse: o.ami = true; jeu.objets._eclater(o)
			if t > 1.15 or a.distance_to(global_position) < dt * 3.0 and t > 0.2:
				v = Vector3.ZERO
				if charges == 1: charges = 2; aller("vise")
				else: aller("souffle"); souffle = 1.5; jeu.astuce("vt_charge", "Il charge tout droit, et rien ne l'arrête... sauf une pierre dressée.")
		"nova": # il se cabre, retombe : l'onde court au ras du sol
			if t < 0.9: anneau.visible = true; anneau.global_transform = Transform3D(Basis.from_scale(Vector3(2.4, 0.3, 2.4)), global_position + Vector3.UP * 0.1)
			elif not tape: tape = true; onde_r = 2.0; Sons.jouer("golem_poing", global_position); Sons.jouer("tambour", global_position, 0.9, 0.6); jeu.secouer(0.3); Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#d8b070"), 36, 8.0, 0.18)
			if t > 1.8: aller("souffle"); souffle = 2.2 if phase == 2 else 0.6
		"souffle": if t > 0.2 and souffle <= 0.0: aller("suit")
		"rythme": # le tambour appelle les siens
			if fmod(t, 0.4) < dt: Sons.jouer("tambour", global_position, 0.8, 0.8); Fx.onde(jeu, global_position + Vector3.UP * 3.0, 2.4, Color("#b98aff"), 0.3)
			if not tape and t > 1.2: tape = true; if jeu.vivants().filter(func(e: Node3D) -> bool: return e is Ennemi).size() < 2: jeu.naitre("tambourin" if suite < 3 else "cornu", jeu.monde.au_sol(centre_salle + Vector3(-6.0 if h.x > centre_salle.x else 6.0, 0, -4.0))); jeu.ennemis[-1].niv = 15
			if t > 1.7: aller("suit")
		"rocs":
			if not tape: tape = true; Sons.jouer("golem", global_position, 0.8); for i in 6: var p := h + (Vector3.ZERO if i == 0 else Vector3(cos(i * 2.1 + temps), 0, sin(i * 2.1 + temps)) * randf_range(1.8, 4.6)); p.y = centre_salle.y; if Vector2(p.x - centre_salle.x, p.z - centre_salle.z).length() < 12.5: _pic(p, 1.0 + 0.15 * i)
			if t > 1.9: aller("souffle"); souffle = 1.4
		"prise":
			pris -= dt; lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-9 * dt)); jeu.heros.global_position = jeu.heros.global_position.move_toward(Vector3(global_position.x, jeu.heros.global_position.y, global_position.z) + d.normalized() * 3.2, dt * 6.0); if fmod(t, 0.3) < dt: jeu.secouer(0.12); Fx.gerbe(jeu, global_position + devant() * 2.4, Color("#d8b070"), 8, 3.0, 0.12)
			if pris <= 0.0:
				pv = pv0 / 3.0 * (1.0 - prises / 2.0); if prises >= 2: _fin(); return
				Fx.chiffre(jeu, global_position + Vector3.UP * 4.6, "Il s'est dégagé... mais il a hésité.", Color("#ffe08a"), 1.0); aller("nova")
func _garnir(dt: float) -> void: # de quoi lancer, tant que le tambour bat
	dons -= dt; if dons > 0.0: return
	dons = 5.0; if jeu.objets.L.filter(func(o: Dictionary) -> bool: return o.etat in ["pose", "tenu"] and Vector2(o.n.position.x - centre_salle.x, o.n.position.z - centre_salle.z).length() < 12.0).size() >= 4: return
	for i in 10:
		var a := randf() * TAU; var p: Vector3 = jeu.monde.au_sol(centre_salle + Vector3(cos(a), 0, sin(a)) * randf_range(4.0, 10.0)); if p.distance_to(global_position) < 3.6 or p.distance_to(jeu.heros.global_position) < 2.0 or not jeu.objets._libre(p): continue
		jeu.objets.ajouter(["citrouille", "jarre"].pick_random(), p, true); Fx.gerbe(jeu, p + Vector3.UP * 0.4, Color("#ffd98a"), 14, 3.0, 0.1); jeu.objets.tri = 0.0; return
func _pic(p: Vector3, d: float) -> void: var n := Modele.creer("caillou"); n.scale = Vector3.ONE * 2.4; jeu.add_child(n); n.global_position = p + Vector3.UP * 9.0; n.visible = false; var c := Fx.cercle(jeu, p + Vector3.UP * 0.06, 1.25, Color(1, 0.3, 0.4, 0.9)); pics.append({"n": n, "c": c, "p": p, "t": d})
func _avance(dt: float) -> void:
	global_position += v * dt; var q := (global_position - centre_salle) * Vector3(1, 0, 1); if q.length() > 10.4: q = q.normalized() * 10.4; global_position.x = centre_salle.x + q.x; global_position.z = centre_salle.z + q.z
func _poses(dt: float) -> void:
	var k := 1 - exp(-7.0 * dt); modele.rotation.y = lacet; var q := temps * 1.5; var va := clampf(v.length() * 0.4, 0.0, 1.0) if mode in ["suit", "glisse"] else 0.0; var vi := 6.0 if mode != "glisse" else 19.0; var s := 0.55 * sin(temps * vi) * va
	var E := {"corps": Vector3(0.05 * sin(q), 0.10 * sin(temps * 0.6), 0), "brasG": Vector3(s, 0, 0), "piedD": Vector3(s, 0, 0), "brasD": Vector3(-s, 0, 0), "piedG": Vector3(-s, 0, 0)}; var y := 0.03 * sin(q) + 0.12 * absf(sin(temps * vi * 0.5)) * va; var inc := 0.0
	match mode:
		"dort", "paix": E.corps.x = 0.34 + 0.03 * sin(q * 0.6); y = -0.55; E.brasG.x = -0.9; E.brasD.x = -0.9; E.piedG.x = 0.8; E.piedD.x = 0.8
		"vise": E.corps.x = 0.35; E.brasG.x = 0.6 * maxf(0.0, sin(temps * 14.0))
		"glisse": E.corps.x = 0.42
		"nova": inc = -0.42 * smoothstep(0.0, 0.7, t) if t < 0.85 else 0.0; if t < 0.85: E.brasG.x = -0.9; E.brasD.x = -0.7
		"rythme", "rocs": E.corps.x = -0.25 + 0.15 * sin(temps * 15.7)
		"souffle": E.corps = Vector3(0.28 + 0.08 * sin(temps * 6.0), 0, 0)
		"nu": E.corps = Vector3(0.50, 0, 0.18 * sin(temps * 5.0)); y = -0.25
		"prise": E.corps = Vector3(0.45, 0.30 * sin(temps * 9.0) * clampf(pris, 0.0, 1.0), 0.15 * sin(temps * 7.0)); y = -0.15
	for n: String in E: P[n].basis = Basis(P[n].basis.get_rotation_quaternion().slerp(Quaternion.from_euler(E[n]), k))
	P.coeur.scale = Vector3.ONE * (1.0 + (0.10 * maxf(0.0, sin(temps * 15.7)) if mode == "rythme" else 0.04 * sin(temps * 4.0)))
	modele.position.y = lerpf(modele.position.y, y + absf(inc) * 1.1, k * 1.4); modele.rotation.x = lerp_angle(modele.rotation.x, inc, minf(1.0, (0.1 if inc != 0.0 else 0.35) * dt * 60.0)); modele.scale = Vector3.ONE * (1.0 + 0.03 * bouge * sin(temps * 40.0))
func _fin() -> void:
	vivant = false; pv = 0.0; aller("paix"); v = Vector3.ZERO; onde_r = -1.0; anneau.visible = false; jeu.tirs.vider(); _exit_tree(); pics.clear(); Sons.jouer("niveau", global_position); Fx.onde(jeu, global_position, 12.0, OR, 1.6); Fx.gerbe(jeu, global_position + Vector3.UP * 2.0, Color("#ffe9b0"), 70, 8.0, 0.13, 1.6, -1.5); jeu.vaincu(self)
