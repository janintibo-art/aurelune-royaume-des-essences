class_name Heros extends CharacterBody3D
# Haru : deplacement, combat a l'epee, esquive, Essences, magie
const COUPS := {
	"coup1": {"dur": 0.40, "impact": 0.10, "suite": 0.24, "force": 1.0, "loin": 2.3, "angle": 1.25, "avance": 3.2, "arc": [-1.5, 1.3, 1.0, 0.75]},
	"coup2": {"dur": 0.40, "impact": 0.10, "suite": 0.24, "force": 1.1, "loin": 2.3, "angle": 1.25, "avance": 3.2, "arc": [1.5, -1.3, 0.75, 1.15]},
	"coup3": {"dur": 0.60, "impact": 0.17, "suite": 0.50, "force": 1.7, "loin": 2.5, "angle": 0.9, "avance": 5.0, "arc": [-0.35, 0.30, 1.9, 0.25], "gros": true},
	"lourd": {"dur": 0.82, "impact": 0.43, "suite": 0.75, "force": 2.4, "loin": 2.9, "angle": 1.9, "avance": 4.0, "arc": [-2.3, 1.8, 0.95, 0.85], "gros": true},
	"coup4": {"dur": 0.62, "impact": 0.20, "suite": 0.52, "force": 2.1, "loin": 2.8, "angle": 3.2, "avance": 2.5, "arc": [-3.0, 3.0, 0.9, 0.95], "gros": true},
	"envol": {"dur": 0.52, "impact": 0.13, "suite": 0.34, "force": 1.2, "loin": 2.5, "angle": 1.2, "avance": 3.4, "arc": [-0.4, 0.4, 0.15, 2.1], "gros": true}, # coup puis coup lourd : souleve
	"tour": {"dur": 0.66, "impact": 0.16, "suite": 0.55, "force": 1.5, "loin": 2.9, "angle": 3.2, "avance": 1.5, "arc": [-3.1, 3.1, 0.7, 0.8], "gros": true}, # deux coups puis coup lourd : tout autour
	"estoc": {"dur": 0.42, "impact": 0.11, "suite": 0.30, "force": 1.45, "loin": 3.3, "angle": 0.55, "avance": 8.0, "arc": [-0.25, 0.25, 0.85, 0.85], "gros": true}} # coup en sortie d'esquive
const GESTES := {"coup1": "coup1", "coup2": "coup2", "coup3": "coup3", "coup4": "lourd", "lourd": "lourd", "envol": "coup2", "tour": "lourd", "estoc": "coup3"}
const LAMES := {"relieur": "epee", "aube": "epee_aube", "sentinelle": "epee_pierre", "seve": "epee_seve", "braise": "epee_braise", "glu": "epee_glu", "lune": "epee_lune", "maree": "epee_maree", "ciel": "epee_ciel", "tonnerre": "epee_corne"}; const TENUES := {"veste": "haru", "manteau": "haru_b", "plastron": "haru_c", "caravane": "haru_d", "lunin": "haru_e", "marin": "haru_f", "facteur": "haru_g"}
var jeu; var e := Entree.new(); var corps: Acteur; var epee: Node3D; var mode := "libre"; var t := 0.0; var coup := ""; var frappe := false; var suivant := ""; var bloque := false
var elan := Vector3.ZERO; var invincible := 0.0; var air := 0.0; var saute := 0.0; var sur := Vector3.ZERO; var combat := 0.0; var pas := 0.0; var recup := 0.0; var ronde := 0.0; var ronde_t := 0.0; var parfait := 0.0; var pousse_t := 0.0; var porteur: Node3D; var doux := false; var porte := ["", ""]; var riposte := 0.0; var lueur := 0.0; var aide := 0.0; var unisson := 0.0; var derniers := ["", ""]; var salve := 0; var haut_t := 0.0; var cap_coup := 0.0   # unisson : monte quand on varie les coups
func _ready() -> void:
	collision_layer = 2; collision_mask = 1; floor_max_angle = deg_to_rad(48); floor_snap_length = 0.35; platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_ADD_VELOCITY; var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.30; s.height = 1.5; c.shape = s; c.position.y = 0.76; add_child(c)
	habiller(); epee.visible = Etat.fait("epee"); sur = global_position
func habiller() -> void: # met la tenue et la lame choisies dans le carnet
	var n: String = TENUES[Etat.equip.tenue]; var l: String = LAMES[Etat.equip.arme]; if porte == [n, l]: return
	var vue := epee != null and epee.visible; var a := Acteur.new(n) if porte[0] != n else null
	if a:
		if corps: a.rotation = corps.rotation; a.visible = corps.visible; corps.queue_free()
		corps = a; add_child(a)
	else: epee.get_parent().queue_free()
	epee = corps.tenir(l, "main_D", Vector3(-0.012, -0.055, 0.0)); epee.visible = vue; porte = [n, l]; if jeu.vr: jeu.vr.forger(l)
	if mot != "": corps.teindre(Color(Chose.COULEURS[mot], 0.42))
	if mode != "ko": _libre()
func devant() -> Vector3: return Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y))
func tourner_vers(p: Vector3, k := 1.0) -> void: var d := p - global_position; if Vector2(d.x, d.z).length() > 0.05: corps.rotation.y = lerp_angle(corps.rotation.y, atan2(d.x, d.z), k)
func _physics_process(dt: float) -> void:
	e.vieillir(dt); t += dt; invincible = maxf(0, invincible - dt); combat = maxf(0, combat - dt); parfait = maxf(0, parfait - dt); riposte = maxf(0, riposte - dt); if combat <= 0.0 and unisson < 100.0: unisson = maxf(0, unisson - 5 * dt)
	englue = maxf(0, englue - dt); lueur = maxf(0, lueur - dt); aide = maxf(0, aide - dt); Etat.festin = maxf(0, Etat.festin - dt); ronde = maxf(0, ronde - dt); RenderingServer.global_shader_parameter_set("heros", Vector4(global_position.x, global_position.y, global_position.z, 0))
	var d := e.dir.limit_length(1.0)
	if bloque or mode == "ko": d = Vector2.ZERO; e.coups.clear()
	var vh := Vector3.ZERO; var sol := is_on_floor(); air = 0.0 if sol else air + dt
	if ronde_t > 0.0: ronde_t -= dt; Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * (0.13 if Etat.rang("c2") == 0 else 0.195) * jeu.lumi.soin() * dt)
	fureur = maxf(0.0, fureur - dt); if combat <= 0.0 and Etat.rang("c7") > 0 and Etat.vie > 0.0 and Etat.vie < Etat.vie_max() and not jeu.en_combat(): Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * 0.02 * dt)
	if combat <= 0.0 and Etat.magie < Etat.magie_max(): Etat.magie = minf(Etat.magie_max(), Etat.magie + Etat.souffle() * dt)
	match mode:
		"libre":
			vh = Vector3(d.x, 0, d.y) * (5.6 if Etat.equip.charme != "plume" else 6.1) * (1.0 if jeu.objets.tenu.is_empty() else (0.72 if jeu.objets.tenu.has("e") or jeu.objets.tenu.g == "boulet" else 0.9))
			if d.length() > 0.12: corps.rotation.y = lerp_angle(corps.rotation.y, atan2(d.x, d.y), 1 - exp(-14 * dt))
			_actions(d, sol)
			if mode == "libre": _pose(d, sol, dt)
		"coup": _coup(dt, d); vh = elan * (0.4 if doux else 1.0) # par les yeux de Haru, pas de grand bond
		"esquive":
			vh = elan * (1.0 if t < 0.34 else 0.45)
			if t > 0.52: _libre()
			elif t > 0.30 and epee.visible and e.prendre("coup"): _frapper("estoc")
		"touche":
			vh = elan * exp(-6 * t)
			if t > 0.34: _libre()
		"lancer":
			if t > 0.34: _libre()
		"plonge":
			velocity.y = -21.0; haut_t += dt
			if sol: _impact()
			elif t > 2.0: _libre()
		"unisson": _unir()
		"ko": vh = elan * exp(-5 * t)
	if englue > 0.0 and mode in ["libre", "coup"]: vh *= 0.5
	if portee_t > 0.0: portee_t -= dt; vh += portee
	if mot == "lourd" and mode in ["libre", "coup", "esquive"]: vh *= 0.7
	elif mot != "lourd": vh += souffle
	if mot != "lourd" and mode != "ko" and not bloque: vh += rafale
	rafale = Vector3.ZERO
	_porte_mot(dt, sol)
	var k := 1 - exp((-16.0 if sol else -5.0) * dt); velocity.x = lerpf(velocity.x, vh.x, k if mode == "libre" else 1.0); velocity.z = lerpf(velocity.z, vh.z, k if mode == "libre" else 1.0)
	saute = maxf(0, saute - dt); _pesanteur(dt)
	if mode == "coup" and not sol and jeu.plus_proche(global_position, 7.0, Vector3.ZERO) != null: velocity.y = maxf(velocity.y, -1.5) # on ne plane que face a un ennemi
	move_and_slide(); _pousser(d, dt); _limites()
	if sol and absf(global_position.y - jeu.monde.sol(global_position.x, global_position.z)) < 0.3 and not jeu.monde.pres_eau(global_position.x, global_position.z, 1.4): sur = global_position
	if global_position.y < (sur.y - 7.0 if global_position.x > 650.0 else jeu.monde.eau(global_position) - 0.65): jeu.noyade()
# --- un mot sur soi (chapitre 5) : pose par un miroir de lune, il change le corps de Haru
var mot := ""; var mot_t := 0.0; var mot_saut := 0; var souffle := Vector3.ZERO; var rafale := Vector3.ZERO; const MOT_DUREE := 20.0; const BONDS := [9.0, 11.0, 13.0, 15.0]
func duree_mot() -> float: return MOT_DUREE + (10.0 if Etat.equip.charme == "lunettes" else 0.0)
func porter_mot(e: String) -> void:
	if e == mot and e == "": return
	mot = e; mot_t = duree_mot() if e != "" else 0.0; mot_saut = 0; corps.teindre(Color(Chose.COULEURS[e], 0.42) if e != "" else Color(0, 0, 0, 0)); Sons.jouer("sceau" if e != "" else "effacer", global_position); Fx.gerbe(jeu, global_position + Vector3.UP * 0.9, Chose.COULEURS[e] if e != "" else Color("#cfeaff"), 22, 4.0, 0.09, 0.9); if e != "": Fx.onde(jeu, global_position + Vector3.UP * 0.1, 2.2, Chose.COULEURS[e], 0.5)
func _porte_mot(dt: float, sol: bool) -> void:
	if mot == "": return
	mot_t -= dt; if mot_t <= 0.0 or mode == "ko" or not Lune.ici(global_position): porter_mot(""); return
	if mot == "rebond":
		if sol and velocity.y <= 0.1 and air <= 0.0 and mode == "libre" and not bloque: velocity.y = BONDS[mini(mot_saut, 3)]; mot_saut += 1; air = 0.2; saute = 0.0; Sons.jouer("rebond", global_position, 0.6); Fx.onde(jeu, global_position, 1.3, Chose.COULEURS.rebond, 0.3)
	elif mot == "brulant":
		for x in jeu.vivants(): if x is Ennemi and x.essence == "" and x.apres_r <= 0.0 and x.global_position.distance_to(global_position) < 1.6 + x.large: x.sceller("brulant")
	if fmod(mot_t, 0.22) < dt: Fx.gerbe(jeu, global_position + Vector3.UP * randf_range(0.2, 1.4), Chose.COULEURS[mot], 2, 1.0, 0.06, 0.6, 1.0 if mot in ["leger", "brulant"] else -2.0)
func _pesanteur(dt: float) -> void: # la lune attire moitie moins ; LEGER plane, LOURD retombe
	var g := 17.0 if velocity.y > 0 and e.tenir_saut and saute > 0 else 27.0; if Lune.ici(global_position): g *= 0.5
	if mot == "lourd": g = 27.0
	elif mot == "leger" and velocity.y < 0.0: g *= 0.35
	velocity.y -= g * dt; if mot == "leger" and mode != "plonge": velocity.y = maxf(velocity.y, -0.95)
var englue := 0.0   # les pieds dans la glu : il marche deux fois moins vite
var portee := Vector3.ZERO; var portee_t := 0.0   # une catapulte emmene aussi vers l'avant
func rebondir(v: float) -> void: velocity.y = v; portee_t = 0.0; saute = 0.0; air = 0.2; platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING; Sons.jouer("rebond", global_position); Fx.onde(jeu, global_position, 1.6, Chose.COULEURS.rebond, 0.35); if mode in ["coup", "esquive", "plonge"]: _libre()
func _pousser(d: Vector2, dt: float) -> void: # mesure a la main : le moteur oublie parfois de signaler le contact
	for c: Chose in jeu.choses:
		if c.genre != "caisse": continue
		var r := c.global_position - global_position; var x := absf(r.x) - c.demi.x; var z := absf(r.z) - c.demi.z
		if absf(r.y - c.demi.y) > 0.8 or maxf(x, z) > 0.42 or minf(x, z) > 0.12: continue
		var ax := Vector3(signf(r.x), 0, 0) if x > z else Vector3(0, 0, signf(r.z))
		if Vector3(d.x, 0, d.y).dot(ax) > 0.5:
			pousse_t += dt
			if pousse_t > 0.12: c.poussee(ax)
			return
	pousse_t = 0.0
func _limites() -> void: # on ne grimpe pas les pentes du bord, et on reste dans l'arene pendant un combat
	var p := global_position; var q: Vector2 = jeu.monde.zone(p.x, p.z)
	if q.x > 0.1:
		var g := Vector2(jeu.monde.zone(p.x + 0.2, p.z).x - jeu.monde.zone(p.x - 0.2, p.z).x, jeu.monde.zone(p.x, p.z + 0.2).x - jeu.monde.zone(p.x, p.z - 0.2).x).normalized(); global_position -= Vector3(g.x, 0, g.y) * (q.x - 0.1)
	var ar: Array = jeu.arene if jeu.arene.size() > 0 else jeu.avant.cercle() # ou dans la page de l'Avant
	if ar.size() > 0: var a := Vector2(p.x - ar[0].x, p.z - ar[0].z); if a.length() > ar[1] - 0.5: a = a.normalized() * (ar[1] - 0.5); global_position.x = ar[0].x + a.x; global_position.z = ar[0].z + a.y
func _libre() -> void: mode = "libre"; t = 0.0; elan = Vector3.ZERO; coup = ""
func _pose(d: Vector2, sol: bool, dt: float) -> void:
	if not sol and air > 0.09:
		if velocity.y > 1.0: corps.jouer("saut", 1.0, 0.06)
		else: corps.jouer("chute", 1.0, 0.2)
	elif d.length() > 0.12:
		corps.jouer("course" if d.length() > 0.5 else "marche", clampf(d.length() * 1.15, 0.6, 1.25)); pas -= dt * d.length()
		if pas < 0.0: pas = 0.27; Sons.jouer("pas", global_position, 0.35)
	else: corps.jouer("garde" if combat > 0.0 and epee.visible else "repos")
func _actions(d: Vector2, sol: bool) -> void:
	var tient: bool = not jeu.objets.tenu.is_empty()
	if e.prendre("saut") and (sol or air < 0.12): velocity.y = (8.1 if Etat.equip.charme != "trefle" else 9.4) * (0.75 if mot == "lourd" else 1.0); saute = 0.32; air = 0.2; Sons.jouer("saut", global_position, 0.6); Fx.gerbe(jeu, global_position, Color("#efe6cf"), 6, 2.0, 0.07, 0.35, -2.0)
	if e.prendre("esquive") and sol: _esquiver(d); return
	if jeu.royaume.guerre.actif: # en bataille, Haru donne des ordres
		if e.prendre("coup"): jeu.royaume.guerre.assaut()
		if e.prendre("lourd"): jeu.royaume.guerre.tourner()
		if e.prendre("croissant"): jeu.royaume.guerre.rallier()
		e.coups.clear(); return
	if tient: # les mains prises : on lance, on pose, ou l'on charge d'une Essence
		if e.prendre("coup") or e.prendre("lourd"): jeu.objets.lancer(); return
		if e.prendre("agir"): jeu.objets.poser()
		if e.prendre("sceller") and not Etat.essences.is_empty(): jeu.objets.charger()
		e.coups.erase("croissant")
	elif epee.visible:
		if e.prendre("coup"): _frapper("coup1"); return
		if not sol and air > 0.28 and e.prendre("lourd"): _plonger(); return
		if sol and e.prendre("lourd"): _frapper("lourd"); return
		if e.prendre("croissant"): _croissant(); return
	if e.prendre("changer"):
		Etat.tourner(1); Sons.jouer("nav", global_position, 0.6); if Etat.essences.size() > 2: jeu.astuce("roue", "Garde %s appuyé : la roue des Essences s'ouvre, et tu choisis directement ton mot." % jeu.hud.nom_touche("changer"))
	if e.prendre("sceller") and not Etat.essences.is_empty(): jeu.sceller()
	if e.prendre("lumignons"): lumignons()
func _esquiver(d: Vector2) -> void:
	jeu.objets.poser()
	mode = "esquive"; t = 0.0; suivant = ""; var v := Vector3(d.x, 0, d.y).normalized() if d.length() > 0.2 else devant(); corps.rotation.y = atan2(v.x, v.z); elan = v * (9.2 if Etat.equip.charme != "plume" else 10.6); invincible = 0.40; corps.jouer("roule", 1.55, 0.05, true); Sons.jouer("esquive", global_position, 0.7); Fx.gerbe(jeu, global_position, Color("#efe6cf"), 8, 2.5, 0.08, 0.4, -2.0)
func _frapper(n: String) -> void:
	mode = "coup"; t = 0.0; coup = n; frappe = false; suivant = ""; combat = 4.0; var c: Dictionary = COUPS[n]; var cible: Node3D = jeu.plus_proche(global_position, 4.2, devant() if e.dir.length() < 0.2 else Vector3(e.dir.x, 0, e.dir.y))
	if cible: tourner_vers(cible.centre()); var l: Vector3 = (cible.centre() - global_position) * Vector3(1, 0, 1); elan = devant() * clampf((l.length() - 1.2 - float(cible.get("large"))) / 0.20, 0.0, c.avance * 1.8)
	else:
		if e.dir.length() > 0.2: corps.rotation.y = atan2(e.dir.x, e.dir.y)
		elan = devant() * c.avance
	cap_coup = corps.rotation.y; corps.jouer(GESTES[n], {"coup4": 1.9, "tour": 1.9, "envol": 0.9, "estoc": 1.7}.get(n, 1.0), 0.05, true); Sons.jouer("epee3" if c.has("gros") else ("epee1" if n == "coup1" else "epee2"), global_position, 0.7)
func _coup(dt: float, _d: Vector2) -> void:
	var c: Dictionary = COUPS[coup]
	if t > c.impact + 0.06: elan = elan * exp(-14 * dt)
	elif coup == "lourd" and t < 0.30: elan = Vector3.ZERO
	elif coup == "lourd" and elan == Vector3.ZERO: elan = devant() * c.avance
	if coup == "tour" and t < 0.42 and not doux: corps.rotation.y += dt * TAU / 0.42
	if not frappe and t >= c.impact:
		frappe = true; Fx.arc_lame(corps, {"lourd": Color("#ffd27f"), "envol": Color("#b8ffd8"), "tour": Color("#ffb0e0"), "estoc": Color("#fff3a8")}.get(coup, Color("#7fdcff")), c.arc[0], c.arc[1], c.arc[2], c.arc[3], c.loin * 0.86)
		jeu.nature = coup; var n: int = jeu.frapper(global_position, devant(), c.loin + 0.35 * Etat.rang("l6") + (1.2 if coup == "lourd" and Etat.equip.arme == "sentinelle" else 0.0), c.angle, Etat.force() * c.force * _plus(), c.has("gros")); jeu.nature = ""; style(coup, n); _signature()
		if n > 0 and riposte > 0.0: riposte = 0.0; Fx.chiffre(jeu, global_position + Vector3.UP * 1.9, "Riposte !", Color("#ffb0a0"), 0.9)
		if n > 0: Etat.magie = minf(Etat.magie_max(), Etat.magie + (1.6 if Etat.equip.arme != "seve" else 3.2) * (1.0 + 0.4 * Etat.rang("e6")) * n); jeu.choc(0.07 if c.has("gros") else 0.045, 0.16 if c.has("gros") else 0.08)
	if e.prendre("esquive") and t > c.impact + 0.05:
		if coup == "tour" and not doux: corps.rotation.y = cap_coup
		_esquiver(e.dir); return
	if e.prendre("coup"): suivant = {"coup1": "coup2", "coup2": "coup3", "coup3": "coup4" if Etat.rang("l2") > 0 else "coup1"}.get(coup, "coup1")
	elif e.prendre("lourd"): suivant = {"coup1": "envol", "coup2": "tour"}.get(coup, "lourd")
	if t > c.suite and suivant != "": _frapper(suivant)
	elif t > c.dur: _libre()
func style(n: String, k: int) -> void: # varier les coups fait monter l'unisson ; repeter le meme, presque pas
	if k <= 0 or not Etat.fait("c_prairie"): return
	gagner_unisson((5.0 if not derniers.has(n) else 1.2) * mini(k, 3) * (1.5 if Etat.equip.arme == "relieur" else 1.0)); derniers = [derniers[1], n]
func gagner_unisson(x: float) -> void:
	if not Etat.fait("c_prairie") or unisson >= 100.0: return
	unisson = minf(100.0, unisson + x * (1.0 + 0.2 * Etat.rang("n9"))); if unisson >= 100.0: Sons.jouer("niveau", global_position, 0.5); Fx.onde(jeu, global_position, 2.0, Color("#ffe08a"), 0.5); jeu.astuce("unisson", "L'unisson est prêt ! %s : attaque à deux avec Nilwen." % jeu.hud.nom_touche("croissant"))
func _signature() -> void: # chaque lame a sa facon de finir
	if Etat.rang("l7") > 0 and coup == "coup4": jeu.croissant(global_position + Vector3.UP * 0.8, devant(), Etat.force() * 0.8, true)
	if coup == "coup3":
		match Etat.equip.arme:
			"aube": jeu.croissant(global_position + Vector3.UP * 0.8, devant(), Etat.force() * 0.7, true)
			"braise": for x in jeu.touches: if is_instance_valid(x) and x is Ennemi and x.vivant and x.essence == "": x.sceller("brulant")
			"glu": for x in jeu.touches: if is_instance_valid(x) and x is Ennemi and x.vivant and x.essence == "": x.sceller("collant")
			"lune":
				var c: Node3D = jeu.plus_proche(global_position, 8.0, Vector3.ZERO)
				if c: var p := c.global_position; Fx.gerbe(jeu, p + Vector3.UP * 3.0, Color("#fff3cf"), 16, 3.0, 0.12, 0.5, -14.0); Fx.onde(jeu, p + Vector3.UP * 0.1, 2.4, Color("#cfeaff"), 0.35); Sons.jouer("magie", p, 0.6); jeu.frapper(p, devant(), 2.0, 3.2, Etat.force() * 0.7, false)
			"ciel": for x in jeu.touches: if is_instance_valid(x) and x is Ennemi and x.vivant: jeu.fil.voisin(x); break
			"maree": for x in jeu.touches: if is_instance_valid(x) and x is Ennemi and x.vivant and x.essence == "": x.sceller("froid")
			"tonnerre": var p := global_position + devant() * 1.3; Fx.onde(jeu, p, 3.2, Color("#ffb84a"), 0.3); Sons.jouer("tambour", p, 0.7); jeu.secouer(0.12); jeu.frapper(p, devant(), 2.9, 3.2, Etat.force() * 0.45, true)
			"seve": for x in jeu.vivants(): if x is Ennemi and x.global_position.distance_to(global_position) < 6.0: x.attirer(global_position)
	elif coup == "lourd" and Etat.equip.arme == "sentinelle": Fx.onde(jeu, global_position + devant() * 1.4, 3.0, Color("#ffd27f"), 0.35); jeu.secouer(0.15)
func _plonger() -> void: mode = "plonge"; t = 0.0; haut_t = 0.0; elan = Vector3.ZERO; portee_t = 0.0; combat = 4.0; invincible = maxf(invincible, 0.35); corps.jouer("elan", 2.4, 0.04, true); Sons.jouer("epee3", global_position, 0.7)
func _impact() -> void: # le plongeon : tout ce qui est autour vacille
	var r := 3.1 + (1.2 if Etat.equip.arme == "sentinelle" else 0.0); var f := Etat.force() * (1.6 + minf(1.0, haut_t * 2.0)) * _plus(); mode = "lancer"; t = -0.10; corps.jouer("coup3", 1.7, 0.03, true); Fx.onde(jeu, global_position, r, Color("#ffe0a0"), 0.35); Fx.gerbe(jeu, global_position, Color("#efe6cf"), 18, 5.0, 0.11); Sons.jouer("boum", global_position, 0.7); jeu.secouer(0.16)
	if jeu.lune: jeu.lune.impact(global_position)
	jeu.nature = "plonge"; var n: int = jeu.frapper(global_position, devant(), r, 3.2, f, true); jeu.nature = ""; style("plonge", n); if n > 0: Etat.magie = minf(Etat.magie_max(), Etat.magie + 1.6 * (1.0 + 0.4 * Etat.rang("e6")) * n); jeu.choc(0.07, 0.2)
	if n > 0 and riposte > 0.0: riposte = 0.0; Fx.chiffre(jeu, global_position + Vector3.UP * 1.9, "Riposte !", Color("#ffb0a0"), 0.9)
func _unisson() -> void: # l'attaque a deux : Haru appelle, Nilwen repond
	if Etat.rang("n10") > 0: Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * 0.3); Etat.magie = minf(Etat.magie_max(), Etat.magie + Etat.magie_max() * 0.3)
	unisson = 0.0; mode = "unisson"; t = 0.0; salve = 0; elan = Vector3.ZERO; invincible = 2.0; combat = 4.0; corps.jouer("joie", 1.6, 0.06, true); Sons.jouer("ronde", global_position); Fx.onde(jeu, global_position, 5.0, Color("#ffe08a"), 0.6); Fx.chiffre(jeu, global_position + Vector3.UP * 2.0, "UNISSON !", Color("#ffe08a"), 1.5); jeu.ralenti(); if jeu.nilwen.visible: jeu.nilwen.mode = "tir"; jeu.nilwen.t = 0.0; jeu.nilwen.lache = true; jeu.nilwen.visee = jeu.plus_proche(global_position, 13.0, Vector3.ZERO); jeu.nilwen.a.jouer("arc", 1.4, 0.05, true)
func _unir() -> void:
	if salve < 3 and t > 0.35 + salve * 0.22:
		salve += 1; Sons.jouer("arc", global_position, 0.7); var n := 0
		for x: Node3D in jeu.vivants():
			if x.global_position.distance_to(global_position) > 13.0 or n > 7: continue
			n += 1; jeu.fleche((jeu.nilwen.global_position if jeu.nilwen.visible else global_position) + Vector3.UP * (3.0 + randf()), x, Etat.force() * 0.8, "unisson")
	elif salve == 3 and t > 1.12:
		salve = 4; corps.jouer("lourd", 1.9, 0.05, true); Fx.arc_lame(corps, Color("#ffe08a"), -3.1, 3.1, 0.8, 0.9, 3.4, 0.3); Fx.onde(jeu, global_position, 6.5, Color("#ffe08a"), 0.5); Sons.jouer("croissant", global_position); jeu.secouer(0.3)
		jeu.nature = "unisson"; jeu.frapper(global_position, devant(), 6.0, 3.2, Etat.force() * 2.6, true); jeu.nature = ""
	elif t > 1.6: _libre()
var fureur := 0.0   # l'elan de victoire
func victoire() -> void: # un ennemi de moins
	if Etat.rang("c10") > 0: ronde = maxf(0.0, ronde - 2.0)
	if Etat.rang("l10") > 0:
		if fureur <= 0.0: Fx.onde(jeu, global_position, 1.6, Color("#ff8a5a"), 0.35)
		fureur = 5.0
func _plus() -> float: return (1.25 if fureur > 0.0 else 1.0) * (2.0 if riposte > 0.0 else 1.0) * ((1.0 + 0.2 * Etat.rang("l4")) * (1.3 if Etat.equip.arme == "sentinelle" else 1.0) if coup == "lourd" else 1.0)
func _croissant() -> void:
	if unisson >= 100.0 and jeu.vivants().any(func(x: Node3D) -> bool: return x.mode != "reveil" and x.global_position.distance_to(global_position) < 12.0): _unisson(); return
	if Etat.magie < Etat.cout_croissant(): Sons.jouer("non", global_position); Etat.message.emit("Pas assez de magie : touche des ennemis pour en regagner."); return
	Etat.magie -= Etat.cout_croissant(); combat = 4.0; var c: Node3D = jeu.plus_proche(global_position, 13.0, devant())
	if c: tourner_vers(c.centre())
	mode = "lancer"; t = 0.0; elan = Vector3.ZERO; corps.jouer("coup2", 1.2, 0.05, true); Sons.jouer("croissant", global_position); jeu.croissant(global_position + Vector3.UP * 0.8, devant(), Etat.force() * 1.8 * (1.0 + 0.15 * Etat.rang("e9")))
func lumignons() -> void:
	if not Etat.fait("lumignons"): return
	if ronde > 0.0: Sons.jouer("non", global_position); Etat.message.emit("Les Lumignons reprennent leur souffle : %d s" % ceili(ronde)); return
	ronde = Etat.delai_ronde(); ronde_t = 3.0; Sons.jouer("ronde", global_position); Fx.onde(jeu, global_position, 2.6, Color("#ffe08a"), 0.7); jeu.lumi.grand_geste()
func geste_sceller(p: Vector3) -> void: mode = "lancer"; t = 0.0; elan = Vector3.ZERO; tourner_vers(p); corps.jouer("lancer", 1.3, 0.05, true)
func recevoir(d: float, de: Vector3, gros := false) -> bool:
	if mode == "ko" or bloque: return false
	if invincible > 0.0:
		if mode == "esquive" and parfait <= 0.0: parfait = 1.0; Etat.magie = minf(Etat.magie_max(), Etat.magie + 5); Fx.chiffre(jeu, global_position + Vector3.UP * 1.7, "Esquive parfaite !", Color("#8ff6ff"), 0.8); Sons.jouer("parfait", global_position); jeu.ralenti(); gagner_unisson(14.0); riposte = 3.0 if Etat.rang("l3") > 0 else 0.0; _contretemps()
		return false
	if jeu.lumi.parer(de): invincible = 0.7; combat = 4.0; return false
	d = jeu.lumi.adoucir(d * (1.0 - Etat.garde()) * [0.6, 1.0, 1.4][Etat.dur()]); Etat.vie -= d; combat = 4.0; invincible = 0.7; t = 0.0; elan = ((global_position - de) * Vector3(1, 0, 1)).normalized() * (9.0 if gros else 5.0); tourner_vers(de); corps.eclairer(Color(1, 0.25, 0.2, 0.9)); Fx.eclair(jeu, global_position + Vector3.UP * 0.9, Color("#ff6a4a"), 0.6); Fx.chiffre(jeu, global_position + Vector3.UP * 1.5, str(roundi(d)) if d > 0.0 else "Touché !", Color("#ff8a7a"), 0.9); Sons.jouer("aie", global_position); jeu.choc(0.05, 0.22)
	if Etat.vie <= 0.0 and Etat.rang("c5") > 0 and lueur <= 0.0: lueur = 120.0; Etat.vie = Etat.vie_max() * 0.3; invincible = 1.6; Fx.onde(jeu, global_position, 3.0, Color("#ffe08a"), 0.7); Fx.chiffre(jeu, global_position + Vector3.UP * 1.9, "Dernière lueur !", Color("#ffe08a"), 1.0); Sons.jouer("ronde", global_position)
	elif Etat.vie > 0.0 and Etat.vie < Etat.vie_max() * 0.25 and Etat.rang("n5") > 0 and aide <= 0.0 and jeu.nilwen.visible: aide = 45.0; Etat.vie += Etat.vie_max() * 0.3; Fx.onde(jeu, global_position, 2.4, Color("#8fe6a0"), 0.6); Fx.chiffre(jeu, global_position + Vector3.UP * 1.9, "Tiens bon, Haru !", Color("#a8f0b8"), 0.9); Sons.jouer("apprendre", global_position, 0.6)
	if Etat.vie <= 0.0: Etat.vie = 0.0; mode = "ko"; corps.jouer("ko", 1.0, 0.05, true); corps.mine(1); jeu.defaite()
	else: mode = "touche"; corps.jouer("touche", 1.2, 0.04, true)
	return true
func _contretemps() -> void:
	if Etat.rang("l8") == 0: return
	Fx.onde(jeu, global_position, 3.6, Color("#8ff6ff"), 0.4)
	for x: Node3D in jeu.vivants(): if x is Ennemi and x.global_position.distance_to(global_position) < 3.6 + x.large: x.etourdir(1.6)
func relever() -> void: _libre(); corps.mine(0); invincible = 1.5; corps.jouer("repos")
