class_name Vr extends XROrigin3D
# Casque. Deux vues : la maquette (on se penche sur le royaume, Haru en petit) et « par les yeux de Haru ».
const MAQUETTE := 5.0; const PEAU := 0.8; const YEUX := 1.30; const LOIN := 5.6; const HAUT := 4.2
var jeu; var hud: Hud; var reel := false; var cam: XRCamera3D; var G: XRController3D; var D: XRController3D
var vue: SubViewport; var ecran: MeshInstance3D; var rayon: MeshInstance3D; var gants: Array[Node3D] = []; var lame: Node3D; var voile: MeshInstance3D
var cap := 0.0; var ancre := Vector3.ZERO; var tete0 := Vector3(0, 1.6, 0); var cap0 := 0.0; var avant := {}; var cran := false; var menu_la := false; var noir := 0.0; var tunnel := 0.0; var haut := 0.0; var recentre := 3; var tourne := false; var main0 := Vector3.ZERO; var vite := 0.0; var arme := true; var monte := false; var peau := false
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; process_priority = 10; cam = XRCamera3D.new(); cam.near = 0.05; cam.far = 500; add_child(cam)
	G = XRController3D.new(); G.tracker = "left_hand"; G.pose = "aim"; D = XRController3D.new(); D.tracker = "right_hand"; D.pose = "aim"; add_child(G); add_child(D)
	for c: XRController3D in [G, D]: var n := Node3D.new(); _piece(n, SphereMesh.new(), Vector3(0.062, 0.062, 0.085), Vector3.ZERO, Color("#f6c9a4")); _piece(n, CylinderMesh.new(), Vector3(0.072, 0.030, 0.072), Vector3(0, 0, 0.055), Color("#2f62d8")); _piece(n, CylinderMesh.new(), Vector3(0.078, 0.008, 0.078), Vector3(0, 0, 0.040), Color("#ffc94a")); c.add_child(n); gants.append(n)
	lame = Node3D.new(); lame.add_child(_lame("epee")); D.add_child(lame)
	vue = SubViewport.new(); vue.size = Vector2i(1600, 900); vue.transparent_bg = true; vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vue); vue.add_child(hud)
	ecran = MeshInstance3D.new(); ecran.top_level = true; var q := QuadMesh.new(); q.size = Vector2(1.6, 0.9); ecran.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = vue.get_texture(); m.no_depth_test = true; m.render_priority = 20; m.disable_fog = true; ecran.material_override = m; add_child(ecran)
	rayon = MeshInstance3D.new(); rayon.top_level = true; var cy := CylinderMesh.new(); cy.top_radius = 0.02; cy.bottom_radius = 0.02; cy.height = 1.0; cy.radial_segments = 6; rayon.mesh = cy; var mr := StandardMaterial3D.new(); mr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mr.albedo_color = Color("#8ff6ff"); mr.no_depth_test = true; mr.render_priority = 21; mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; rayon.material_override = mr; rayon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(rayon)
	voile = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.3; s.height = 0.6; s.flip_faces = true; voile.mesh = s; var mv := ShaderMaterial.new(); mv.shader = preload("res://shaders/voile_vr.gdshader"); mv.render_priority = 15; voile.material_override = mv; cam.add_child(voile)
	var x := XRServer.find_interface("OpenXR")
	if reel and x:
		if x.has_signal("pose_recentered"): x.pose_recentered.connect(recentrer)
		if x.has_signal("session_stopping"): x.session_stopping.connect(func() -> void: jeu.garder())
		if x.has_signal("session_visible"): x.session_visible.connect(func() -> void: if jeu.joue and hud.ecran == "" and hud.lignes.is_empty() and not get_tree().paused: jeu.pause())   # le menu du casque est ouvert : le jeu attend
		x.session_begun.connect(_cadence.bind(x))
		if x.has_signal("refresh_rate_changed"): x.refresh_rate_changed.connect(func(_f: float) -> void: _cadence(x))
		if Etat.finesse < 2: var ecr := get_viewport(); ecr.vrs_mode = Viewport.VRS_XR; ecr.msaa_3d = Viewport.MSAA_2X if Etat.finesse == 0 else Viewport.MSAA_4X
	peau = Etat.reglages.vr_peau; world_scale = PEAU if peau else MAQUETTE
func forger(n: String) -> void: # la lame dans la main suit celle de Haru
	for m in lame.get_children(): m.queue_free()
	lame.add_child(_lame(n))
func _lame(n: String) -> Node3D: # dans le fichier la lame part vers +Z ; la manette vise vers -Z : on la retourne, pointe devant et un peu levee
	var ep := Modele.creer(n); ep.rotation.x = PI + 0.62; return ep
func _piece(n: Node3D, m: Mesh, t: Vector3, p: Vector3, c: Color) -> void:
	var i := MeshInstance3D.new(); i.mesh = m; i.scale = t; i.position = p; if m is CylinderMesh: i.rotation.x = PI / 2
	var ma := StandardMaterial3D.new(); ma.albedo_color = c; ma.roughness = 1.0; ma.metallic_specular = 0.0; i.material_override = ma; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(i)
func regard() -> float: return cam.global_basis.get_euler().y
func recentrer() -> void: recentre = 3
func _cadence(x: Object) -> void: # un pas de physique par image du casque, sinon le decor tremble a 72 ou 120 Hz
	if Etat.finesse < 2 and x.get_display_refresh_rate() > 72.5: x.set_display_refresh_rate(72.0)
	var f: float = x.get_display_refresh_rate(); if f >= 60.0: Engine.physics_ticks_per_second = clampi(roundi(f), 60, 144)
func changer_vue() -> void: peau = not peau; Etat.reglages.vr_peau = peau; Etat.garder_reglages(); world_scale = PEAU if peau else MAQUETTE; noir = 1.0; recentre = 3
func vibrer(s: float) -> void:
	if Etat.reglages.vr_pad:
		for i in Input.get_connected_joypads(): Input.start_joy_vibration(i, clampf(s * 1.5, 0.1, 0.6), clampf(s * 2.5, 0.15, 0.8), 0.14)
		return
	D.trigger_haptic_pulse("haptic", 0, clampf(s * 4.0, 0.2, 1.0), 0.10, 0)
func _front(c: XRController3D, b: String, analog := false) -> bool:
	var v: bool = c.get_float(b) > 0.55 if analog else c.is_button_pressed(b); var k := str(c.tracker) + b; var f: bool = v and not avant.get(k, false); avant[k] = v if not analog else (v or (avant.get(k, false) and c.get_float(b) > 0.35)); return f
var loin := LOIN
func _recul(h: Vector3) -> float: # dans la Reserve, les rayonnages montent trop haut : la tete reste dans la salle
	if not (Reserve.ici(h) or Felure.ici(h) or Abysse.ici(h) or Reliure.ici(h) or Plumes.ici(h) or Temples.ici(h)) or peau: return LOIN
	var k := LOIN; while k > 1.6 and jeu.monde.zone(h.x + sin(cap) * (k + 0.5), h.z + cos(cap) * (k + 0.5)).x > -0.3: k -= 0.4
	return maxf(k, 1.6)
func _voulu() -> Vector3:
	var h: Vector3 = jeu.heros.global_position
	if jeu.cine: var s: Vector4 = jeu.cine.siege(); return Vector3(s.x, s.y, s.z)
	if peau: return h + Vector3.UP * YEUX
	var gr: bool = jeu.combat.get("id", "") in ["gardien", "ronce", "sorel", "maree", "point", "grand_ciseau", "la_rature"]; return h + Vector3(sin(cap), 0, cos(cap)) * (loin + (1.6 if gr else 0.0)) + Vector3.UP * (HAUT + haut + (0.8 if gr else 0.0))
var cap_e := 0.0; var tete_e := Vector3.ZERO; var suit := false; var menu0 := false; var cap1 := 0.0 # le panneau : ou il est tourne, d'ou on le regarde
func _process(dt: float) -> void:
	var place := recentre > 0
	if jeu.heros == null: return
	var h: Heros = jeu.heros; var menu: bool = hud.ecran != ""; var hp := h.global_position
	var ws: float = PEAU if peau or jeu.cine else MAQUETTE; if absf(world_scale - ws) > 0.01: world_scale = ws; recentre = 3; noir = 1.0
	if jeu.cine: cap = jeu.cine.siege().w
	if recentre > 0: recentre -= 1; tete0 = cam.position / world_scale; cap0 = cam.basis.get_euler().y; haut = 0.0; loin = _recul(hp); ancre = _voulu()
	# relief derriere Haru : on monte au-dessus
	loin = lerpf(loin, _recul(hp), 1 - exp(-3.0 * dt))
	var p := hp + Vector3(sin(cap), 0, cos(cap)) * loin; var sol: float = maxf(jeu.monde.sol(p.x, p.z), jeu.monde.sol((p.x + hp.x) / 2, (p.z + hp.z) / 2) - 1.0) - hp.y; haut = 0.0 if jeu.cine else lerpf(haut, clampf(sol + 1.6 - HAUT, 0.0, 6.0), 1 - exp(-2.5 * dt))
	var v := _voulu(); var ancre0 := ancre; var vif: bool = tourne or (peau and h.mode in ["esquive", "touche"]); tunnel = move_toward(tunnel, 0.0 if menu or not Etat.reglages.vr_halo else (1.0 if vif and peau else (0.6 if tourne else 0.0)), dt * 5.0)
	if ancre.distance_to(v) > (2.0 if peau or jeu.cine else 14.0): ancre = v; noir = 1.0
	elif peau: ancre = Vector3(v.x, lerpf(ancre.y, v.y, 1 - exp(-12 * dt)), v.z)
	else: ancre = ancre.lerp(v, 1 - exp(-3.2 * dt))
	basis = Basis(Vector3.UP, cap - cap0); global_position = ancre - basis * (tete0 * world_scale)   # la tete recentree se trouve en « ancre », tournee vers cap
	noir = maxf(0.0, noir - dt * 4.0); var cache := maxf(noir, maxf(hud.voile, hud.noir)); voile.material_override.set_shader_parameter("noir", cache); voile.material_override.set_shader_parameter("tunnel", tunnel); voile.visible = maxf(cache, tunnel) > 0.01; voile.scale = Vector3.ONE * world_scale
	for g in gants: g.visible = peau and jeu.joue and not jeu.cine and not Etat.reglages.vr_pad; g.scale = Vector3.ONE * world_scale * 0.8
	lame.visible = peau and not jeu.cine and h.epee.visible and jeu.joue and not menu and hud.lignes.is_empty(); lame.scale = Vector3.ONE * (0.72 if peau else world_scale * 0.42); h.corps.visible = not (peau and jeu.joue); h.doux = peau
	for e in jeu.esprits: e.visible = Etat.fait("lumignons") and not peau
	if peau and h.mode == "libre" and not h.bloque: h.corps.rotation.y = regard() + PI
	# panneau : un menu ouvert reste ou il est, on tourne la tete pour en lire les bords ; en jeu il suit, avec du mou
	ecran.global_position += ancre - ancre0
	var a := regard(); tete_e += ancre - ancre0; cap_e += cap - cap1; cap1 = cap; var ecart := absf(wrapf(a - cap_e, -PI, PI)); var bouge := tete_e.distance_to(cam.global_position) / world_scale
	if place or (menu and not menu0) or bouge > 3.0: cap_e = a; tete_e = cam.global_position; suit = false
	elif ecart > (1.05 if menu else 0.38) or (menu and bouge > 0.6): suit = true # on lui tourne vraiment le dos, ou on s'est deplace
	if suit: cap_e = lerp_angle(cap_e, a, 1 - exp(-6 * dt)); suit = absf(wrapf(a - cap_e, -PI, PI)) > 0.05
	if suit or not menu: tete_e = cam.global_position
	menu0 = menu; var av := Vector3(-sin(cap_e), 0, -cos(cap_e)); var ep := tete_e + (av * 1.5 + Vector3.DOWN * (0.10 if menu or not jeu.joue else 0.20)) * world_scale
	var tr := Transform3D(Basis.looking_at(ep - tete_e, Vector3.UP), ep); var k := 1.0 if ecran.global_position.distance_to(ep) > 3.0 * world_scale else 1 - exp(-6 * dt)
	ecran.global_transform = Transform3D(Basis(ecran.global_basis.orthonormalized().get_rotation_quaternion().slerp(tr.basis.get_rotation_quaternion(), k)), ecran.global_position.lerp(ep, k)).scaled_local(Vector3.ONE * world_scale)
	_tenue(dt, h); _epee(dt); _commandes(dt, h, menu)
var geste := 1.0; var h_t := 0.0; var sens := 1.0
func _tenue(dt: float, h: Heros) -> void: # a la manette Xbox, l'epee se tient devant soi et suit les coups de Haru
	var pad: bool = Etat.reglages.vr_pad
	if lame.top_level != pad: lame.top_level = pad; lame.transform = Transform3D.IDENTITY.scaled(lame.scale)
	if not pad: return
	var frappe: bool = h.mode in ["coup", "lourd"]
	if frappe and (geste >= 1.0 or h.t < h_t): geste = 0.0; sens = -sens
	h_t = h.t if frappe else 1e9; geste = minf(1.0, geste + dt / 0.32); var k := sin(geste * PI) if geste < 1.0 else 0.0; var a := (geste - 0.5) * 2.4 * sens * k
	var b := Basis(Vector3.UP, regard()); var e := world_scale; lame.global_transform = Transform3D(b * Basis(Vector3.UP, a) * Basis(Vector3.UP, 0.22 * (1.0 - k)) * Basis(Vector3.RIGHT, 0.10 - 0.45 * k), cam.global_position + b * Vector3(0.27 - 0.13 * k, -0.40 + 0.10 * k, -0.48 - 0.12 * k) * e).scaled_local(Vector3.ONE * 0.52)
var calme := 0.0
func _epee(dt: float) -> void: # vitesse de la vraie main, en metres par seconde
	var m := (D.position - cam.position) / world_scale
	if recentre > 0 or (reel and not D.get_has_tracking_data()): main0 = m; vite = 0.0; calme = 0.2; return # manette perdue ou vue recentree : pas de coup fantome
	calme -= dt; vite = lerpf(vite, minf(12.0, m.distance_to(main0) / maxf(dt, 0.001)), 0.5); main0 = m
var muet := false; var las0 := Vector2.INF; var dit_pad := false # le rayon se tait quand on navigue au stick, jusqu'a ce que la main bouge
func _taire() -> void: muet = true; las0 = Vector2.INF
func _tourner(sd: Vector2, dt: float, h: Heros) -> void:
	if Etat.reglages.vr_tourne: # en continu : la vue tourne autour de Haru
		var r := sd.x if absf(sd.x) > 0.2 and absf(sd.x) > absf(sd.y) else 0.0; tourne = r != 0.0
		if tourne: var q := -r * dt * 1.7; cap += q; ancre = h.global_position + (ancre - h.global_position).rotated(Vector3.UP, q)
	elif absf(sd.x) > 0.7 and absf(sd.x) > absf(sd.y):
		if not cran: cran = true; cap -= signf(sd.x) * PI / 6; ancre = _voulu(); noir = 0.6 if Etat.reglages.vr_halo else 0.0
	elif absf(sd.x) < 0.3: cran = false
func _pad(dt: float, h: Heros) -> void: # la manette Xbox : les memes boutons qu'a l'ecran ; on vise en regardant
	jeu.manette = true
	if jeu.choisir_mot(dt) or jeu.raccourcis(): return
	_tourner(Input.get_vector("cx-", "cx+", "cy-", "cy+"), dt, h)
	jeu.commun((Input.get_vector("ga", "dr", "av", "ar") + Input.get_vector("jx-", "jx+", "jy-", "jy+")).limit_length(1).rotated(-regard()))
func _commandes(dt: float, h: Heros, menu: bool) -> void:
	var sg := G.get_vector2("primary"); var sd := D.get_vector2("primary"); if sg.length() < 0.18: sg = Vector2.ZERO
	var A := _front(D, "ax_button"); var B := _front(D, "by_button"); var X := _front(G, "ax_button"); var Y := _front(G, "by_button"); var tir := _front(D, "trigger", true); var pr := _front(D, "grip", true); var tg := _front(G, "trigger", true); var pg := _front(G, "grip", true); var M := _front(G, "menu_button"); var cg := _front(G, "primary_click"); var cd := _front(D, "primary_click")
	rayon.visible = false; tourne = false; h.e.vise = null
	if menu:
		h.e.dir = Vector2.ZERO; var jp := Input.get_vector("jx-", "jx+", "jy-", "jy+"); var st := sg if sg.length() > sd.length() else sd; st.y = -st.y; if jp.length() > st.length(): st = jp
		if st.length() > 0.22 or (Etat.reglages.vr_pad and not menu_la): _taire()
		menu_la = true; var brut: Variant = _ecran_brut()
		if muet and brut is Vector2:
			if las0 == Vector2.INF: las0 = brut
			elif las0.distance_to(brut) > 60.0: muet = false
		if tir: muet = false
		var pt: Variant = _ecran_vise(); var dessus := false
		if pt is Vector2: dessus = hud.survol(pt); if dessus: hud.carnet.main = false
		hud.stick(st, dt)
		if A or (tir and dessus): hud.valider()
		elif (X or pr) and Carnet.est(hud.ecran): hud.carnet.tourner(1 if pr else -1)
		elif (cg or cd) and Carnet.est(hud.ecran): jeu.fermer()
		elif (M or B) and jeu.joue: jeu.fermer()
		else:
			for n in ["haut", "bas", "gauche", "droite"]: if Input.is_action_just_pressed(n): _taire()
			jeu.menus()
		return
	menu_la = false; muet = false; var ok_pad: bool = Input.is_action_just_pressed("valide") or Input.is_action_just_pressed("coup")
	if jeu.cine and (A or tir or ok_pad or Input.is_action_just_pressed("pause")): jeu.cine.passer()
	if not jeu.joue: return
	if not hud.lignes.is_empty():
		h.e.dir = Vector2.ZERO
		if A or tir or ok_pad: hud.suite()
		return
	if M and jeu.roue.ouverte: jeu.roue.fermer(false); return
	if M or (Input.is_action_just_pressed("pause") and not Etat.reglages.vr_pad): jeu.pause(); return
	if Etat.reglages.vr_pad: _pad(dt, h); return
	if not dit_pad and jeu.manette and Input.is_action_just_pressed("saut"): dit_pad = true; hud.toast("Manette Xbox : bouton Menu, puis « Manette », pour jouer avec.")
	if jeu.tourne_roue(jeu.roue.suivre(G.is_button_pressed("ax_button"), X, Vector2(sd.x, -sd.y) if sd.length() > sg.length() else Vector2(sg.x, -sg.y), dt), B): return
	if cg or cd: jeu.carnet("sac" if cg else "carte"); return
	h.e.dir = Vector2(sg.x, -sg.y).rotated(-regard()); h.e.tenir_saut = D.is_button_pressed("ax_button")
	if sd.y > 0.8 and absf(sd.x) < 0.4: # vers le haut : changer de monde
		if not monte and Etat.fait("mondes"): jeu.avant.changer()
		monte = true
	elif sd.y < 0.4: monte = false
	_tourner(sd, dt, h)
	if A: h.e.coup("saut" if jeu.proche.is_empty() else "agir")
	if B: h.e.coup("esquive")
	if tir: h.e.coup("coup")
	if tg: h.e.coup("lourd")
	if pg: h.e.coup("croissant")
	if Y: h.e.coup("lumignons")
	if pr: h.e.coup("sceller")
	if tir or calme > 0.0: arme = false # la gachette a deja frappe : le meme geste ne compte pas deux fois
	elif vite < 1.1: arme = true
	elif vite > 2.3 and arme and h.epee.visible and Etat.reglages.vr_geste: arme = false; h.e.coup("coup") # un vrai coup d'epee
	# le laser montre la cible des Essences
	if not Etat.essences.is_empty() and jeu.arene.is_empty() or D.get_float("grip") > 0.15:
		var o := D.global_position; var di := -D.global_basis.z.normalized(); h.e.vise = [o, di]; var f := o + di * 9.0; if is_instance_valid(jeu.visee): f = jeu.visee.centre()
		_tendre(rayon, o, f)
	else: h.e.vise = [D.global_position, -D.global_basis.z.normalized()]
func _tendre(n: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var l := a.distance_to(b); if l < 0.05: return
	n.visible = true; var y := (b - a) / l; var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized(); var e := world_scale * 0.10; n.global_transform = Transform3D(Basis(x * e, y * l, x.cross(y) * e), (a + b) / 2)
func _ecran_brut() -> Variant:
	if reel and not D.get_has_tracking_data(): return null
	var x: Variant = Plane(ecran.global_basis.z.normalized(), ecran.global_position).intersects_ray(D.global_position, -D.global_basis.z.normalized()); if x == null: return null
	var l: Vector3 = ecran.global_transform.affine_inverse() * (x as Vector3); return Vector2((l.x / 1.6 + 0.5) * 1600, (0.5 - l.y / 0.9) * 900)
func _ecran_vise() -> Variant:
	if muet or (reel and not D.get_has_tracking_data()): return null
	var o := D.global_position; var di := -D.global_basis.z.normalized(); var x: Variant = Plane(ecran.global_basis.z.normalized(), ecran.global_position).intersects_ray(o, di)
	if x == null: return null
	_tendre(rayon, o, x); var l: Vector3 = ecran.global_transform.affine_inverse() * (x as Vector3); return Vector2((l.x / 1.6 + 0.5) * 1600, (0.5 - l.y / 0.9) * 900)
