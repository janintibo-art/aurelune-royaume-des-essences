extends Node
# Joue avec un faux casque et de fausses manettes : -- faux_casque
var j: Jeu; var v; var tr := {}; var rates := 0; var tete := Vector3(0.2, 1.62, 0.3); var regard := 0.5; var incl := -0.50; var photos := false; var mainD := Vector3(0.25, -0.35, -0.35); var dirD := Vector3(0, -0.3, -1)
const T := ["nilwen", "epee", "c_prairie", "rocher_dit", "lumignons", "aubeclaire", "c_gobelins", "pik"]
func _ready() -> void:
	Etat.fichier = "user://essai_vr.json"; Etat.reglages.vr_peau = false; Etat.reglages.vr_tourne = false; Etat.reglages.vr_halo = false; photos = DisplayServer.get_name() != "headless"
	Etat.fichier_reglages = "user://essai_reglages.json"; Etat.reglages.vr_geste = true
	for q in ["", ".neuf", ".secours", ".abime"]: if FileAccess.file_exists(Etat.fichier + q): DirAccess.remove_absolute(Etat.fichier + q)
	for n in [["head", XRServer.TRACKER_HEAD], ["left_hand", XRServer.TRACKER_CONTROLLER], ["right_hand", XRServer.TRACKER_CONTROLLER]]:
		var t: XRPositionalTracker = XRPositionalTracker.new() if n[0] == "head" else XRControllerTracker.new(); t.name = n[0]; t.type = n[1]; XRServer.add_tracker(t); tr[n[0]] = t
	_poser(); j = load("res://jeu.tscn").instantiate(); add_child(j); v = j.vr; await im(30); verif("casque pris en compte, titre", v != null and j.hud.ecran == "titre"); await photo("vr_titre")
	if "foret" in OS.get_cmdline_user_args(): await foret(); return
	if "temples" in OS.get_cmdline_user_args(): await temples(); return
	if "steppe" in OS.get_cmdline_user_args(): await steppe(); return
	if "confort" in OS.get_cmdline_user_args(): await confort(); return
	if "bazar" in OS.get_cmdline_user_args(): await bazar(); return
	if "manette" in OS.get_cmdline_user_args(): await manette(); return
	if "lune" in OS.get_cmdline_user_args(): await lune(); return
	if "mines" in OS.get_cmdline_user_args(): await mines(); return
	if "royaume" in OS.get_cmdline_user_args(): await royaume(); return
	if "blanc" in OS.get_cmdline_user_args(): await blanc(); return
	if "ciel" in OS.get_cmdline_user_args(): await ciel(); return
	if "cote" in OS.get_cmdline_user_args(): await cote(); return
	await cliquer("Nouvelle partie"); await im(10); verif("Nouvelle partie au laser", j.joue and j.hud.ecran == ""); await lire(); await im(100); await lire(); var h := j.heros; verif("reveil lu avec A", Etat.fait("epee") and not h.bloque)
	await im(90); var d: Vector3 = v.cam.global_position - h.global_position; verif("tete au-dessus de la maquette (%.1f m derriere, %.1f plus haut)" % [Vector2(d.x, d.z).length(), d.y], absf(Vector2(d.x, d.z).length() - 5.6) < 0.8 and d.y > 3.6); verif("Haru en face", (-v.cam.global_basis.z * Vector3(1, 0, 1)).angle_to(-d * Vector3(1, 0, 1)) < 0.2); await photo("vr_maquette")
	await marcher(Vector3(4, 0, 39.5)); await im(20); await lire(); await im(60); verif("combat commence", not j.arene.is_empty() and j.ennemis.size() == 3); var pv := 0.0
	for e in j.ennemis: pv += e.pv
	for k in 14:
		var c: Node3D = j.plus_proche(h.global_position, 30, Vector3.ZERO)
		if c == null: break
		await marcher(c.global_position, 1.9, 2.0); await fendre(); if k == 3: await photo("vr_combat")
	var pv2 := 0.0
	for e in j.ennemis: if is_instance_valid(e): pv2 += e.pv
	verif("vrais coups d'epee : %d puis %d points de vie" % [pv, pv2], pv2 < pv - 30); await im(20); var m0: String = h.mode; verif("main immobile : pas de coup", m0 != "coup"); await im(130); await lire()
	await gestes(h); await panneau()
	await partie(["nilwen", "epee", "c_prairie"], ["leger"], Vector3(3, 0.1, 31)); await viser(j.choses[0]); await im(10); verif("laser sur le rocher", j.visee == j.choses[0]); await photo("vr_laser"); await gach("right_hand", "grip"); await im(70); verif("Essence posee a la poignee", j.choses[0].essence == "leger"); await viser(j.choses[0]); await gach("right_hand", "grip"); await im(30); verif("et reprise", j.choses[0].essence == "")
	var c0: float = v.cap
	for x: float in [1.0, 1.0, 1.0, -1.0]: entree("right_hand", "primary", Vector2(x, 0)); await im(8); entree("right_hand", "primary", Vector2.ZERO); await im(8)
	verif("trois crans a droite, un a gauche (%.2f)" % (c0 - v.cap), absf(c0 - v.cap - PI / 3) < 0.02); Etat.reglages.vr_tourne = true; c0 = v.cap; entree("right_hand", "primary", Vector2(0.9, 0.1)); await im(60); entree("right_hand", "primary", Vector2.ZERO); await im(5); verif("rotation continue (%.2f)" % (c0 - v.cap), c0 - v.cap > 0.6); Etat.reglages.vr_tourne = false
	var sans_mains: bool = not v.gants[0].visible and not v.gants[1].visible and not v.lame.visible and h.epee.visible; await bouton("left_hand", "menu_button"); await im(20); verif("pause", get_tree().paused and j.hud.ecran == "pause"); await photo("vr_pause"); await cliquer("Réglages"); await photo("vr_reglages"); await cliquer("Halo"); verif("le halo se met en route", Etat.reglages.vr_halo); await cliquer("Halo"); verif("et se coupe", not Etat.reglages.vr_halo); await cliquer("Combats"); verif("combats corses", Etat.dur() == 2); await cliquer("Combats"); await cliquer("Combats"); verif("trois choix, et on revient", Etat.dur() == 1); await cliquer("Retour"); await cliquer("Vue"); await bouton("right_hand", "by_button"); await im(20); verif("de haut, ni mains ni epee", sans_mains); verif("vue par les yeux de Haru", v.peau and not get_tree().paused); incl = -0.1; _poser(); await im(40); d = v.cam.global_position - h.global_position; print("  ", h.global_position, v.ancre, v.cam.global_position, v.haut); verif("yeux a %.2f m" % d.y, absf(d.y - 1.3) < 0.1 and Vector2(d.x, d.z).length() < 0.15 and not h.corps.visible)
	var p0 := h.global_position; var a: float = v.regard(); entree("left_hand", "primary", Vector2(0, 1)); await im(40); entree("left_hand", "primary", Vector2.ZERO); await im(20); var dp := h.global_position - p0; await _epee_vr(h); verif("on avance ou l'on regarde", dp.length() > 1.0 and dp.normalized().dot(Vector3(-sin(a), 0, -cos(a))) > 0.95); await photo("vr_yeux")
	p0 = h.global_position; await bouton("right_hand", "by_button"); await im(60); verif("esquive (%.1f m)" % p0.distance_to(h.global_position), p0.distance_to(h.global_position) > 1.5)
	await partie(T.slice(0, 6), ["leger", "lourd"], Vector3(12, 0.1, -20)); await im(60); await photo("vr_yeux2"); verif("combat vu de l'interieur", not j.arene.is_empty()); var tot := 0.0
	for e in j.ennemis: tot += e.pv
	for k in 16:
		var c: Node3D = j.plus_proche(h.global_position, 30, Vector3.ZERO)
		if c == null: break
		Etat.vie = 60; await marcher(c.global_position, 1.9, 1.5); await fendre()
		if k == 2: await photo("vr_yeux_combat")
	pv2 = 0.0
	for e in j.ennemis: if is_instance_valid(e): pv2 += e.pv
	verif("coups portes : %d puis %d" % [tot, pv2], pv2 < tot - 30); await partie(T + ["porte", "c_canal"], ["leger", "lourd"], Vector3(12, 0.1, -80)); await im(40); await photo("vr_yeux_balance")
	v.changer_vue(); incl = -0.5; _poser(); await partie(T + ["porte", "c_canal"], ["leger", "lourd"], Vector3(12, 4.1, -103)); await im(170); await photo("vr_gardien"); verif("gardien vu de haut", j.combat.get("id") == "gardien" and h.corps.visible); await partie(T + ["bati_auberge", "bati_forge", "bati_arbre"], ["leger"], Vector3(-3, 0.1, 11)); await im(60); await photo("vr_village")
	# le carnet et le voyage, avec les manettes
	for id: String in Butin.PIERRES: Etat.faits["pierre_" + id] = true
	for i in Butin.REGIONS.size(): Etat.faits["vu_%d" % i] = true
	Etat.faits["carnet_dit"] = true; await lire(); Etat.gagner(700); Etat.ajouter("rosee", 2, false); Etat.vie = 20; await bouton("left_hand", "primary_click"); await im(40); verif("stick gauche : le sac", j.hud.ecran == "carnet:sac" and get_tree().paused); await photo("vr_sac"); await cliquer("Rosée"); verif("boire au laser", Etat.vie > 20 and Etat.a("rosee") == 1)
	await gach("right_hand", "grip"); verif("poignee : page suivante", j.hud.ecran == "carnet:equip"); await bouton("left_hand", "ax_button"); verif("X : page precedente", j.hud.ecran == "carnet:sac"); await cliquer("Évolution"); verif("onglet au laser", j.hud.ecran == "carnet:arbre"); await cliquer("Tranchant"); verif("page ecrite au laser", Etat.rang("l1") == 1); await photo("vr_evolution")
	Etat.lums["tison"] = Etat.PAR_NIVEAU[9]; await cliquer("Lumignons"); verif("onglet des Lumignons", j.hud.ecran == "carnet:lumi" and j.hud.options().size() == Carnet.N + 30); await cliquer("Tison"); verif("Tison dans l'equipe, au laser : %s" % [Etat.equipe], Etat.equipe[0] == "tison"); await photo("vr_lumignons")
	await bouton("right_hand", "by_button"); await im(20); verif("B ferme le carnet", j.hud.ecran == "" and not get_tree().paused); await bouton("right_hand", "primary_click"); await im(40); verif("stick droit : la carte", j.hud.ecran == "carnet:carte"); await photo("vr_carte"); var pr: Rect2 = j.hud.carnet.plan_r(); var c1 := Vector2(pr.get_center().x, pr.position.y + 12); await pointer(v.ecran.global_transform * Vector3((c1.x / 1600 - 0.5) * 1.6, (0.5 - c1.y / 900) * 0.9, 0)); await im(50); await cliquer("Temple"); await im(200); d = v.cam.global_position - h.global_position; verif("voyage au temple, tete recentree (%.1f m)" % Vector2(d.x, d.z).length(), h.global_position.z < -40 and not h.bloque and absf(Vector2(d.x, d.z).length() - 5.6) < 1.2); await photo("vr_voyage")
	await partie(T + ["porte", "c_canal", "sceau", "carnet_dit", "faille_dit"], ["leger", "lourd"], Vector3(-3, 0.1, 11)); await im(30)
	for id: String in Butin.PIERRES: j.voyager(id); await im(170); await lire(); await photo("vrp_" + id); var q := PhysicsRayQueryParameters3D.create(v.cam.global_position, h.global_position + Vector3.UP, 1); verif("Haru visible a l'arrivee : %s (cap %.1f)" % [id, v.cap], j.get_world_3d().direct_space_state.intersect_ray(q).is_empty())
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func _saut(n: int, perdue: bool) -> int: # la main reapparait 60 cm plus loin ; rend le nombre d'images passees a frapper
	var m := mainD; var k := 0
	for i in n:
		_poser()
		if perdue: tr.right_hand.invalidate_pose("aim")
		await get_tree().process_frame
	mainD += Vector3(-0.5, 0.35, 0.1)
	for i in 25: await im(1); k += 1 if j.heros.mode == "coup" else 0
	mainD = m; await im(70); return k
func _vu() -> float: var q: Vector3 = v.ecran.global_position - v.cam.global_position; return absf(wrapf(atan2(-q.x, -q.z) - v.regard(), -PI, PI)) # ecart entre le regard et le milieu du panneau
func panneau() -> void: # le menu ouvert ne suit pas la tete
	var r := regard; await im(60); await bouton("left_hand", "menu_button"); await im(60); verif("menu ouvert en face (%.2f)" % _vu(), j.hud.ecran == "pause" and _vu() < 0.08); var p: Vector3 = v.ecran.global_position
	for s: float in [0.45, -0.45]: regard = r + s; await im(90); verif("tete tournee de %.2f : le menu ne bouge pas (%.2f)" % [s, _vu()], v.ecran.global_position.distance_to(p) < 0.05 and absf(_vu() - 0.45) < 0.06)
	await photo("vr_menu_fixe"); await cliquer("Réglages"); await cliquer("Musique"); verif("on clique encore dessus", j.hud.ecran == "reglages"); regard = r + 1.5; await im(120); verif("dos tourne : il revient en face (%.2f)" % _vu(), _vu() < 0.1); await bouton("right_hand", "by_button"); await im(30)
	regard = r; await im(120); var g := _vu(); regard = r + 0.2; await im(60); verif("en jeu, un petit coup d'oeil ne l'entraine pas (%.2f)" % _vu(), absf(_vu() - g) > 0.1); regard = r + 0.8; await im(120); verif("mais il suit (%.2f)" % _vu(), _vu() < 0.1); regard = r; await im(90)
func gestes(h: Heros) -> void: # manette perdue, recentrage, gachette et geste ensemble, reglage coupe
	await partie(["nilwen", "epee", "c_prairie"], ["leger"], Vector3(3, 0.1, 31)); await im(40)
	verif("temoin : un geste sec frappe", await _saut(1, false) > 0); v.reel = true; verif("manette perdue puis retrouvee plus loin : pas de coup", await _saut(12, true) == 0); v.reel = false
	v.recentrer(); verif("recentrage : pas de coup", await _saut(1, false) == 0)
	Etat.reglages.vr_geste = false; verif("coups reels coupes", await _saut(1, false) == 0); await gach("right_hand", "trigger"); await im(2); verif("la gachette frappe toujours", h.mode == "coup"); Etat.reglages.vr_geste = true; await im(90)
func verif(s: String, b: bool) -> void: print("ok  " if b else "ECHEC  ", s); rates += 0 if b else 1
func im(n: int) -> void:
	for i in n: _poser(); await get_tree().process_frame
func partie(L: Array, ess: Array, p: Vector3) -> void:
	j.nouvelle(); j.hud.lignes.clear(); j.intro = false; j.hud.parle = ""; j.hud.noir = 0
	for f in L: Etat.faits[f] = true
	Etat.essences = ess.duplicate(); j._remettre(); j.heros.relever(); j.heros.bloque = false; j.heros.global_position = p; j.heros.sur = p; j.nilwen.rejoindre(p + Vector3(1.4, 0, 0.3), false); v.recentrer(); await im(30)
func _poser() -> void:
	var b := Basis(Vector3.UP, regard) * Basis(Vector3.RIGHT, incl); tr.head.set_pose("default", Transform3D(b, tete), Vector3.ZERO, Vector3.ZERO, XRPose.XR_TRACKING_CONFIDENCE_HIGH); var y := Basis(Vector3.UP, regard)
	tr.right_hand.set_pose("aim", Transform3D(Basis.looking_at(dirD, Vector3.UP if absf(dirD.normalized().y) < 0.95 else Vector3.RIGHT), tete + y * mainD), Vector3.ZERO, Vector3.ZERO, XRPose.XR_TRACKING_CONFIDENCE_HIGH); tr.left_hand.set_pose("aim", Transform3D(y, tete + y * Vector3(-0.28, -0.42, -0.35)), Vector3.ZERO, Vector3.ZERO, XRPose.XR_TRACKING_CONFIDENCE_HIGH)
func entree(m: String, n: String, x: Variant) -> void: tr[m].set_input(n, x)
func bouton(m: String, n: String) -> void: entree(m, n, true); await im(3); entree(m, n, false); await im(3)
func gach(m: String, n: String) -> void: entree(m, n, 1.0); await im(4); entree(m, n, 0.0); await im(4)
func lire() -> void:
	for i in 60:
		if j.hud.lignes.is_empty(): break
		await bouton("right_hand", "ax_button")
func pointer(p: Vector3) -> void: # tourne la main droite vers un point du monde
	for i in 4: dirD = (v.global_basis.orthonormalized().inverse() * (p - v.D.global_position)).normalized(); _poser(); await im(1)
func viser(c: Node3D) -> void: await pointer(c.centre())
func cliquer(debut: String) -> void:
	await im(30); var o: Array = j.hud.options()
	for i in o.size(): if o[i][0].begins_with(debut): var z: Rect2 = j.hud.zones[i]; var c := z.get_center(); await pointer(v.ecran.global_transform * Vector3((c.x / 1600 - 0.5) * 1.6, (0.5 - c.y / 900) * 0.9, 0)); await im(4); print("   vise ", v._ecran_vise(), " veut ", c, " choix ", j.hud.choix, " zones ", j.hud.zones.size(), " taille ", j.hud.size, " cap ", v.cap); await gach("right_hand", "trigger"); return
	verif("bouton " + debut, false)
func fendre() -> void: # un vrai mouvement : 60 cm en un dixieme de seconde
	for i in 10: mainD = Vector3(0.45 - 0.07 * i, 0.0 - 0.03 * i, -0.45); _poser(); await im(1)
	for i in 26: mainD = mainD.lerp(Vector3(0.45, 0, -0.45), 0.05); _poser(); await im(1)
func marcher(p: Vector3, tol := 0.6, s := 12.0) -> void:
	for i in int(s * 90):
		var w := Vector2(p.x - j.heros.global_position.x, p.z - j.heros.global_position.z)
		if w.length() < tol or not j.hud.lignes.is_empty(): break
		var q := w.normalized().rotated(v.regard()); entree("left_hand", "primary", Vector2(q.x, -q.y)); await im(1)
	entree("left_hand", "primary", Vector2.ZERO); await im(2)
func photo(n: String) -> void:
	if not photos: return
	await im(4); RenderingServer.force_draw(); get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://") + "../captures/" + n + ".jpg", 0.92)

const S := ["porte", "c_canal", "sceau", "carnet_dit", "faille_dit", "pik_vu", "pont", "s_rive", "s_oree", "s_orwen", "s_elowen", "d_vu", "d_hall", "d_tambour", "d_hub", "d_graines", "d_levier", "d_cloche", "d_seveG", "d_seveD"]
func foret() -> void: # l'ouverture, la foret et l'arbre, dans le casque
	j.auto = false; j.hud.ecran = ""; j.ouverture(); j.auto = true; regard = 0.0; incl = -0.12; await im(150); var c: Cinema = j.cine; var s := c.siege(); verif("assis dans l'atelier (%.2f)" % v.cam.global_position.distance_to(Vector3(s.x, s.y, s.z)), v.cam.global_position.distance_to(Vector3(s.x, s.y, s.z)) < 0.3); verif("taille reelle", absf(v.world_scale - 1.0) < 0.6); verif("image claire (%.2f)" % v.noir, v.noir < 0.01); await photo("vr_film1"); var p0: Vector3 = v.cam.global_position
	await im(900); verif("rien ne bouge la tete", v.cam.global_position.distance_to(p0) < 0.05); await im(1000); await photo("vr_film2"); await im(700); verif("la chute", c.ciel); await photo("vr_film3"); await bouton("right_hand", "ax_button"); verif("un appui ne coupe pas", j.cine != null); await bouton("right_hand", "ax_button"); await im(10); verif("deux appuis passent", j.cine == null and j.joue); await lire(); await im(100); await lire(); await im(60); incl = -0.5; verif("le jeu reprend a sa taille", v.world_scale > 2.0 and v.cam.global_position.distance_to(j.heros.global_position) < 12.0); await photo("vr_apres")
	for q: Array in [["vr_sylverine", Vector3(-124, 3.1, -4), PI / 2], ["vr_pont", Vector3(-34, 0.1, 6), PI / 2], ["vr_hub", Vector3(-420, 0.1, 5), 0.0], ["vr_graines", Vector3(-441, 4.1, -1), PI / 2], ["vr_levier", Vector3(-396, 0.1, -20), 0.0]]:
		await partie(T + S, ["leger", "lourd", "rebond"], q[1]); j._aller_region(q[1].x); v.cap = q[2]; v.recentrer(); await im(90); await lire(); await photo(q[0]); var h := j.heros; var r := PhysicsRayQueryParameters3D.create(v.cam.global_position, h.global_position + Vector3.UP, 1); verif("Haru visible : %s" % q[0], j.get_world_3d().direct_space_state.intersect_ray(r).is_empty())
	await partie(T + S, ["leger", "lourd", "rebond"], Vector3(-420, 0.1, -33)); j._aller_region(-420); v.cap = 0.0; v.recentrer(); await im(240); verif("la Reine-Ronce dans le casque", j.combat.get("id") == "ronce"); await photo("vr_ronce"); v.changer_vue(); incl = -0.05; await im(60); verif("image claire par les yeux", v.noir < 0.01); await photo("vr_ronce_yeux"); v.changer_vue()
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
const N := ["sceau2", "s_fin", "bati_forge", "m_tunnel", "m_glace1", "m_glace2", "m_vu", "m_galerie_dit", "m_galerie", "m_wagon", "m_feu1", "m_braseval", "pierre_braseval", "m_torvald", "m_lac", "m_feu2", "pierre_seuil", "pierre_lac", "f_vu", "f_mamie", "f_forge", "f_dit1", "f_dit2", "f_dit3", "f_souf1", "f_souf2", "f_souf3", "f_trone", "sceau3", "mondes", "a_page", "a_vu", "a_val"]
func voir(n: String) -> void: var h := j.heros; var r := PhysicsRayQueryParameters3D.create(v.cam.global_position, h.global_position + Vector3.UP, 1); var t: Dictionary = j.get_world_3d().direct_space_state.intersect_ray(r); verif("Haru visible : %s" % n, t.is_empty()); verif("image claire : %s (%.2f)" % [n, v.noir], v.noir < 0.01)
func temples() -> void: # les petits temples : entrer avec A, voir la salle de haut et par les yeux, ressortir
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; await partie(T + S + N, ["leger", "lourd", "rebond", "brulant"], Vector3(16, 0.2, 30.2)); var h: Heros = j.heros; await im(60); await lire(); h.global_position = j.monde.au_sol(Vector3(20.0, 0, 28.7)) + Vector3.UP * 0.1; await im(30); await lire(); await bouton("right_hand", "ax_button"); await im(200); verif("A : dans le temple", Temples.salle(h.global_position) == 0); await lire(); await im(30)
	for i in 6:
		h.global_position = Temples.en(i, 0.5, 7.5, 0.3); h.velocity = Vector3.ZERO; h.sur = h.global_position; await im(5); v.cap = 0.0; v.recentrer(); await im(90); await lire(); await im(30); await photo("vrt_%d" % (i + 1)); voir("vrt_%d" % (i + 1))
	v.changer_vue(); await im(60); await photo("vrt_yeux"); verif("par les yeux", v.peau); v.changer_vue(); await im(30); h.global_position = Temples.en(5, 0, 15.0, 0.2); await im(30); await bouton("right_hand", "ax_button"); await im(200); verif("A : dehors", not Temples.ici(h.global_position))
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func mines() -> void: # chapitre 3 et changement de monde, dans le casque
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED
	for q: Array in [["vr_galerie", Vector3(-546, 0.1, 30), PI / 2], ["vr_braseval", Vector3(-566, 2.8, -10), PI / 2], ["vr_lac", Vector3(-606, 0.2, -14), PI / 2], ["vr_four", Vector3(-750, 0.1, 8), 0.0]]:
		await partie(T + S + N, ["leger", "lourd", "rebond", "brulant"], q[1]); j.camps.vider(); j._aller_region(q[1].x); q[1].y = j.monde.sol(q[1].x, q[1].z) + 0.1; j.heros.global_position = q[1]; v.cap = q[2]; v.recentrer(); await im(90); await lire(); await photo(q[0]); voir(q[0])
	await partie(T + S + N, ["leger", "lourd", "rebond", "brulant"], Vector3(1.5, 0.1, 58)); j._aller_region(1.5); v.cap = 0.0; v.recentrer(); await im(60); await lire(); entree("right_hand", "primary", Vector2(0, 1)); await im(20); var no: float = maxf(v.noir, j.hud.voile); await im(100); verif("le stick vers le haut change de monde", j.avant.monde == 1); verif("le passage se voit (%.2f)" % no, no > 0.05); await im(60); verif("stick tenu : un seul passage", j.avant.monde == 1); entree("right_hand", "primary", Vector2.ZERO); await im(10); await lire(); await photo("vr_avant"); voir("vr_avant")
	entree("right_hand", "primary", Vector2(0, 1)); await im(120); entree("right_hand", "primary", Vector2.ZERO); await im(10); verif("et le ramene", j.avant.monde == 0); var c0: float = v.cap; entree("right_hand", "primary", Vector2(1, 0.3)); await im(8); entree("right_hand", "primary", Vector2.ZERO); await im(20); verif("tourner ne change pas de monde", j.avant.monde == 0 and absf(c0 - v.cap) > 0.3)
	await partie(T + S + N.filter(func(x: String) -> bool: return not x in ["sceau3", "mondes", "a_page", "a_vu", "a_val"]), ["leger", "lourd", "rebond", "brulant"], Vector3(-750, 0.1, -35)); j._aller_region(-750); v.cap = 0.0; v.recentrer(); await im(240); await lire(); await im(60); print("   combat ", j.combat.get("id")); await photo("vr_roi"); voir("vr_roi")
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func steppe() -> void: # la Steppe des Cornes : ramasser, lancer a la gachette, le tambour, les yeux du heros, Vieux-Tonnerre
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; var E := ["leger", "lourd", "rebond", "brulant", "collant"]; var B := T + S + ["m_fin", "m_torvald", "mondes", "b_porte", "b_vu", "colle_dit", "faille_dit", "t_vu", "t_oumra"]; var h := j.heros
	for q: Array in [["vr_steppe", Vector3(218, 0, -38), -1.9], ["vr_yourtes", Vector3(252, 0, -13), -2.0]]: await _la(B, q[1], q[2], E); await photo(q[0]); voir(q[0])
	await _la(B, Vector3(222.6, 0, 12.4), 1.9, E); h.corps.rotation.y = -PI / 2; var o: Dictionary = j.objets.ajouter("jarre", h.global_position + Vector3(-0.8, 0, 0)); j.objets.tri = 0.0; await im(8); await bouton("right_hand", "ax_button"); await im(30); print("   ", j.proche.get("txt", ""), " ", j.objets.tenu.get("g", "rien")); verif("A ramasse la jarre", j.objets.tenu == o); await photo("vr_porte"); voir("vr_porte"); var n: Node3D = j.steppe.R.tam0; await pointer(n.global_position + Vector3.UP * 1.7); await im(6); await gach("right_hand", "trigger"); await im(90); verif("la gachette la lance sur le tambour", Etat.fait("t_tam1")); await photo("vr_tambour"); await im(200); await lire()
	await _la(B + ["t_tam1", "t_tam2", "t_tam3", "poigne", "t_pierres", "t_cercle", "t_chef"], Vector3(267.6, 0, -77.0), 0.0, E); await marcher(Vector3(268, 0, -80.0)); await im(260); verif("Vieux-Tonnerre se leve", j.combat.get("id", "") == "vieux"); await photo("vr_vieux"); voir("vr_vieux")
	var K := j.steppe.chef; K.phase = 3; K.aller("suit"); await im(5); K.assommer(null); h.global_position = K.global_position + K.devant() * 3.4; await im(12); verif("les cornes sont a portee", j.proche.get("txt", "").begins_with("Empoigner")); await bouton("right_hand", "ax_button"); await im(20); verif("A les empoigne", K.mode == "prise" and K.prises == 1); await photo("vr_cornes")
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func bazar() -> void: # chapitre 4 : le Bazar, la Reserve, l'Encre et le gardien, dans le casque
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; var E := ["leger", "lourd", "rebond", "brulant", "collant"]; var B := T + S + N + ["m_fin", "m_torvald", "mondes", "b_ardoise", "b_croute_vue", "b_croute", "b_porte", "b_vu", "b_babiole", "b_poisse", "b_enseigne", "b_aveu", "colle_dit", "faille_dit"]; var K := ["r_pont", "r_hall", "r_arche", "r_vu", "r_dit0", "r_dit1", "r_dit2", "r_dit3", "r_pik", "r_grille", "r_tag1", "r_tag2", "r_tag3"]
	for q: Array in [["vr_bazar", Vector3(114, 0, -10.6), -1.5, B], ["vr_comptoir", Vector3(-910, 0, 34), 0.0, B], ["vr_manege", Vector3(-931, 0, 8), 0.0, B + K.slice(0, 5)]]: await _la(q[3], q[1], q[2], E); await photo(q[0]); voir(q[0])
	await _la(B + K, Vector3(-909.6, 0, -8.0), 0.0, E); await marcher(Vector3(-910, 0, -15.6)); await im(30); await lire(); await im(260); await lire(); await marcher(Vector3(-910, 0, -18.4)); verif("l'Encre avale Haru, dans le casque", j.avant.monde == 2 and not j.heros.bloque); var c: Chose = j.encre.C.trou1; await viser(c); await im(12); verif("laser sur la dalle fantome", j.visee == c); await photo("vr_encre"); voir("vr_encre"); Etat.choisi = Etat.essences.find("collant"); await gach("right_hand", "grip"); await im(40); verif("elle prend corps", c.essence == "collant" and c.plein)
	entree("right_hand", "primary", Vector2(0, 1)); await im(150); entree("right_hand", "primary", Vector2.ZERO); await im(20); verif("retour en Aurelune", j.avant.monde == 0)
	await _la(B + K + ["encre", "n_vu", "r_trou", "r_chef"], Vector3(-910, 0, -55), 0.0, E); await marcher(Vector3(-910, 0, -60)); await im(260); verif("la vente commence", j.combat.get("id", "") == "commissaire"); await photo("vr_vente"); voir("vr_vente")
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func _la(L: Array, p: Vector3, cap: float, E: Array) -> void: await partie(L, E, p); j.camps.vider(); j._aller_region(p.x); j.monde.attendre(Regions.de(p.x)); p.y = j.monde.sol(p.x, p.z) + 0.1; j.heros.global_position = p; j.heros.sur = p; v.cap = cap; v.recentrer(); await im(90); await lire()
func lune() -> void: # chapitre 5 : la lune, un mot sur soi, la Bibliotheque et le Sans-Nom, dans le casque
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; var E := ["leger", "lourd", "rebond", "brulant", "collant"]; var B := T + S + N + ["m_fin", "m_torvald", "mondes", "b_ardoise", "b_croute_vue", "b_croute", "b_porte", "b_vu", "b_babiole", "b_poisse", "b_enseigne", "b_aveu", "colle_dit", "faille_dit", "r_vu", "r_fin", "b_fin", "l_appel", "l_toile", "l_braise", "l_filin", "l_lanterne", "l_vu", "l_village", "l_virgule", "miroir", "l_rive", "l_parvis_c", "l_parvis", "f_vu", "f_hall", "f_dit1", "f_dit2", "f_dit3", "f_porte", "f_sn"]; var K := ["f_mq1", "f_mq2", "f_mq3", "f_caisse"]; var h := j.heros
	for q: Array in [["vr_croissant", Vector3(356, 0, 14), 0.0], ["vr_livres", Vector3(-1070, 0, 32), 0.0], ["vr_dalles", Vector3(-1042, 0, 36), -1.57], ["vr_fosse", Vector3(-1030, 0, 38), 0.0], ["vr_vent", Vector3(-1041, 0, 2), 0.0], ["vr_colonne", Vector3(-1035, 0, -30), 0.0], ["vr_lunes", Vector3(-1103, 0, 2), 0.0], ["vr_corniche", Vector3(-1104, 0, -12.4), 1.2]]: await _la(B, q[1], q[2], E); await photo(q[0]); voir(q[0])
	await _la(B, Vector3(367.4, 0, -45.6), 0.0, E); Etat.choisi = Etat.essences.find("leger"); var c: Chose = j.lune.C.rive; await viser(c); await im(12); verif("laser sur le miroir", j.visee == c); await gach("right_hand", "grip"); await im(30); verif("LEGER est sur Haru", h.mot == "leger"); await photo("vr_miroir")
	await marcher(Vector3(372, 0, -49.8), 0.7, 5); entree("left_hand", "primary", Vector2(0, 1)); entree("right_hand", "ax_button", true); await im(200); await photo("vr_plane"); voir("vr_plane"); await im(560); entree("right_hand", "ax_button", false); entree("left_hand", "primary", Vector2.ZERO); await im(40); verif("il a plane jusqu'a l'autre rive (%.1f, %.1f)" % [h.global_position.y, h.global_position.z], h.global_position.z < -68.0 and h.global_position.y > 2.5)
	await _la(B + K, Vector3(-1070, 0, -55), 0.0, E); await marcher(Vector3(-1070, 0, -61)); await im(260); verif("le Sans-Nom se dresse", j.combat.get("id", "") == "sorel"); await photo("vr_sansnom"); voir("vr_sansnom"); j.lune.felure.chef._tourner(); await im(60); await photo("vr_sansnom2"); j.lune.felure.chef._tourner(); await im(90); await photo("vr_sansnom3"); voir("vr_sansnom3")
	await _la(B + K + ["f_fin", "f_page"], Vector3(30, 0, 5), 0.0, E); j.auto = false; j.lune._epilogue(); await im(300); verif("l'epilogue dans le casque", j.cine != null and j.cine.epilogue); await photo("vr_epilogue"); await im(90 * 33); verif("il finit seul", j.cine == null and Etat.fait("l_fin")); await photo("vr_fin5")
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func cote() -> void: # chapitre 6 : la mer gelee, le temple et la Vieille Maree, dans le casque
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; var E := ["leger", "lourd", "rebond", "brulant", "collant", "froid"]; var B := T + S + N + ["m_fin", "m_torvald", "mondes", "b_ardoise", "b_croute", "b_porte", "b_vu", "faille_dit", "r_vu", "r_fin", "b_fin", "l_appel", "l_vu", "l_fin", "w_appel", "w_vu", "w_port", "w_bouee", "w_greve_c", "froid_dit", "w_phare", "w_sel", "w_parvis0", "w_parvis_c", "w_parvis", "w_dedans", "w_hall", "w_d1", "w_d2", "w_d3"]; var K := ["w_cl1", "w_cl2", "w_cl3", "w_cloches", "w_fond", "w_chef"]; var h := j.heros
	for q: Array in [["vr_port", Vector3(520, 0, 26), -1.2], ["vr_phare", Vector3(586, 0, 18), -0.8], ["vr_seuil", Vector3(586, 0, -58), 0.0], ["vr_temple", Vector3(-1250, 0, 33), 0.0], ["vr_marees", Vector3(-1220.6, 0, 2), -1.57], ["vr_courant", Vector3(-1277, 0, 4), 1.57], ["vr_vapeurs", Vector3(-1278, 0, -30), 0.5]]: await _la(B, q[1], q[2], E); await photo(q[0]); voir(q[0])
	Etat.choisi = 5; var g: Chose = j.cote.abysse.C.gey0; await viser(g); await im(12); verif("laser sur le geyser", j.visee == g); await gach("right_hand", "grip"); await im(60); verif("FROID le fige", g.essence == "froid"); await photo("vr_geyser")
	await _la(B, Vector3(550.6, 0, 22), -1.57, E); Etat.choisi = 5; var c: Chose = j.cote.C.p1; h.global_position = Vector3(550.8, 0.8, 22.0); await im(20); await viser(c); await im(12); verif("laser sur le remous", j.visee == c); await gach("right_hand", "grip"); await im(80); verif("le glacon", c.gele()); entree("left_hand", "primary", Vector2(0, 1)); entree("right_hand", "ax_button", true); await im(75); entree("left_hand", "primary", Vector2.ZERO); entree("right_hand", "ax_button", false); await im(60); print("   haru ", h.global_position); verif("Haru a saute dessus", c.porte_heros()); await photo("vr_glacon"); voir("vr_glacon")
	await _la(B + K, Vector3(-1250, 0, -58), 0.0, E); await marcher(Vector3(-1250, 0, -63)); await im(260); verif("la Vieille Maree s'eveille", j.combat.get("id", "") == "maree"); await photo("vr_maree"); voir("vr_maree"); var m: Maree = j.cote.abysse.chef; m.phase = 2; m.pv = m.pv0 * 0.66; m.aller("suit"); m.sceller("froid"); await im(50); h.global_position = m.global_position + Vector3(0, 3.4, 0.4); await im(60); await photo("vr_dos"); voir("vr_dos"); m._chanter(); await im(60); await lire(); await im(120); await photo("vr_cloches"); voir("vr_cloches")
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func royaume() -> void: # chapitre 7 : les Terrasses, une bataille aux gachettes, le siege et le Point Final, dans le casque
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; var E := ["leger", "lourd", "rebond", "brulant", "collant", "froid"]; var h := j.heros; var K: Royaume = j.royaume; var g: Guerre = K.guerre
	var B := T + ["porte", "c_canal", "sceau", "sceau2", "sceau3", "pont", "s_fin", "s_orwen", "s_elowen", "m_fin", "m_torvald", "mondes", "b_vu", "b_porte", "b_fin", "l_appel", "l_vu", "l_fin", "l_lanterne", "f_fin", "f_page", "w_appel", "w_vu", "w_phare", "w_fin", "w_lettre", "r_appel", "r_terre", "r_moitie", "r_tilia", "r_pepin", "r_grumo", "r_brume", "r_clapot", "r_orwen", "bati_forge", "bati_auberge", "bati_arbre", "carnet_dit", "faille_dit", "mamie_libre", "pik_vu"]
	for q: Array in [["vr_terrasses", Vector3(37, 0, 15), PI], ["vr_mat", Vector3(38, 0, 21), 2.0]]:
		await _la(B, q[1], q[2], E); for b: String in Royaume.L: Etat.royaume[b] = {"n": 3, "s": 3.0}
		K.placer(); await im(20); await photo(q[0]); voir(q[0])
	h.global_position = Royaume.devant("caserne", 3.4) + Vector3.UP * 0.1; await im(20); await bouton("right_hand", "ax_button"); await im(10); await lire(); await im(10); verif("menu de la Caserne avec A", j.hud.ecran == "batir:caserne"); await photo("vr_caserne"); await cliquer("Partir en bataille"); await im(10); verif("menu des batailles au laser", j.hud.ecran == "batailles"); await photo("vr_batailles"); await cliquer("La clairière"); await im(150); await lire(); await im(30); verif("la bataille commence", g.actif)
	var o: int = g.ordre[0]; await gach("left_hand", "trigger"); await im(6); verif("la gachette gauche tourne les troupes", g.ordre[0] != o); g.elan = 90.0; await gach("right_hand", "trigger"); await im(6); verif("la gachette droite lance l'assaut", g.charge > 0.0); await im(60); await photo("vr_bataille"); voir("vr_bataille"); g.elan = 90.0; await gach("left_hand", "grip"); await im(6); verif("la poignee gauche rallie", g.elan < 60.0); await im(140); g.elan = 90.0; g.charge = 0.0; await fendre(); await im(4); verif("un vrai coup d'epee lance l'assaut", g.charge > 0.0); await im(80); await photo("vr_bataille2")
	await _la(B + ["g_clairiere", "g_echos", "g_mines", "y_point", "y_siege"], Vector3(-2, 0, 6), 0.0, E); K.siege._duel(); await im(200); verif("le duel", j.combat.get("id", "") == "point"); await photo("vr_point"); voir("vr_point"); var c: PointFinal = K.siege.chef; c._trois(); await im(10); await lire(); await im(60); await photo("vr_points"); voir("vr_points")
	for k in 3:
		var r: PointFinal.Rond = c.ronds[k]; h.global_position = r.global_position.lerp(Siege.C, 0.45) + Vector3.UP * 0.1; h.invincible = 5.0; Etat.vie = Etat.vie_max(); await im(20); Etat.choisi = Etat.essences.find(r.veut); await viser(r); await im(12); verif("laser sur le point %d" % (k + 1), j.visee == r); await gach("right_hand", "grip"); await im(70)
	verif("trois points", Etat.fait("y_final")); await im(300); await lire(); await _la(B + ["g_clairiere", "g_echos", "g_mines", "y_point", "y_siege", "y_final"], Vector3(38, 0, 20.4), PI, E); for b: String in Royaume.L: Etat.royaume[b] = {"n": 3, "s": 3.0}
	K.placer(); await im(60); await photo("vr_couronne"); await lire(); await im(400); verif("ecran de fin", j.hud.ecran == "fin7"); await photo("vr_fin7"); await cliquer("Continuer"); await im(10); verif("on continue", j.hud.ecran == "")
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func ciel() -> void: # chapitre 8 : les iles, un fil tendu au laser, la nacelle et le Grand Ciseau, dans le casque
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; var E := ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie"]; var h := j.heros
	var B := T + ["porte", "c_canal", "sceau", "sceau2", "sceau3", "pont", "s_fin", "s_orwen", "s_elowen", "m_fin", "m_torvald", "mondes", "b_vu", "b_porte", "b_fin", "l_appel", "l_vu", "l_fin", "l_lanterne", "f_fin", "f_page", "w_appel", "w_vu", "w_phare", "w_fin", "w_lettre", "r_appel", "r_terre", "r_moitie", "r_tilia", "r_pepin", "r_grumo", "r_brume", "r_clapot", "r_orwen", "g_clairiere", "g_echos", "g_mines", "y_point", "y_siege", "y_final", "y_fin", "v_appel", "v_vu", "v_port", "v_bobine", "v_p1", "v_p2", "v_p3", "v_ruban", "v_moulin0", "v_parvis_c", "v_porte0", "v_vent0", "v_vent_c", "v_moulin", "v_ouvert", "v_dedans", "v_r_hall", "v_l1", "v_l2", "v_l3"]
	for q: Array in [["vr_ourlebrume", Vector3(720, 0, 35), -0.75], ["vr_parvis", Vector3(770, 0, -45.6), -0.1], ["vr_livre", Vector3(-1410, 0, 8), 0.0], ["vr_jumeaux", Vector3(-1438.4, 0, 6.4), 1.45], ["vr_marges", Vector3(-1433, 0, -27.5), 0.75]]: await _la(B, q[1], q[2], E); await photo(q[0]); voir(q[0])
	await _la(B, Reliure.NACELLE, 1.2, E); var K: Reliure = j.ciel.reliure; var n: Chose = K.C.v_nac; var a: Chose = K.C.v_plo1; h.global_position = n.position + Vector3.UP * 0.3; await im(30); Etat.choisi = 6
	await viser(a); await im(12); verif("laser sur le plomb", j.visee == a); await gach("right_hand", "grip"); await im(20); await viser(n); await im(12); verif("laser sur la nacelle, sous ses pieds", j.visee == n); await gach("right_hand", "grip"); await im(330); verif("le fil tire, la nacelle monte (%.1f)" % n.position.y, n.position.y > 3.9 and h.global_position.y > 3.9); await photo("vr_nacelle"); voir("vr_nacelle")
	await _la(B + ["v_f1", "v_f2", "v_f3", "v_jumeaux", "v_marges", "v_fils", "v_r_fond", "v_chef"], Vector3(-1410, 0, -58), 0.0, E); await marcher(Vector3(-1410, 0, -64)); await im(260); verif("le Grand Ciseau", j.combat.get("id", "") == "grand_ciseau"); await photo("vr_ciseau"); voir("vr_ciseau"); var c := K.chef if is_instance_valid(K.chef) else j.ciel.reliure.chef
	Etat.vie = 9999.0; h.invincible = 99.0; c.ouvert = 5.0; c.recevoir(9000.0, h.global_position, true); h.global_position = Reliure.SALLE + Vector3(0, 0.1, 0.6); Etat.choisi = 6; await im(60); await photo("vr_lames")
	for l in c.lames.duplicate():
		for k in 12: await viser(l); if j.visee == l: break
		verif("laser sur une lame", j.visee == l); await gach("right_hand", "grip"); await im(10)
	await im(120); verif("un fil au laser les reunit", c.ouvert > 0.0); h.global_position = Reliure.SALLE + Vector3(0, 0.1, 7.5); c.ouvert = 5.0; c.recevoir(9000.0, h.global_position, true); await im(30); await lire(); await im(60); await photo("vr_dechiree"); voir("vr_dechiree")
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func blanc() -> void: # chapitre 9 : les pages, un croquis au laser, les trois salles de l'Encrier et la Rature, dans le casque
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; var E := ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie", "encore"]; var h := j.heros
	var B := T + ["porte", "c_canal", "sceau", "sceau2", "sceau3", "pont", "s_fin", "s_orwen", "s_elowen", "m_fin", "m_torvald", "mondes", "b_vu", "b_porte", "b_fin", "l_appel", "l_vu", "l_fin", "l_lanterne", "f_fin", "f_page", "w_appel", "w_vu", "w_phare", "w_fin", "w_lettre", "r_appel", "r_terre", "r_moitie", "r_tilia", "r_pepin", "r_grumo", "r_brume", "r_clapot", "r_orwen", "g_clairiere", "g_echos", "g_mines", "y_point", "y_siege", "y_final", "y_fin", "v_appel", "v_vu", "v_port", "v_bobine", "v_p1", "v_p2", "v_p3", "v_ruban", "v_moulin0", "v_parvis_c", "v_porte0", "v_vent0", "v_vent_c", "v_moulin", "v_ouvert", "v_dedans", "v_r_hall", "v_l1", "v_l2", "v_l3", "v_f1", "v_f2", "v_f3", "v_jumeaux", "v_marges", "v_fils", "v_r_fond", "v_chef", "v_fin", "v_bobine", "p_appel", "p_vu", "p_marche", "p_trait", "p_port", "p_gribouille", "p_bois_c", "p_bois", "p_marge", "p_parvis_c", "p_porte0", "p_dedans", "p_e_hall", "p_e1", "p_e2", "p_e3"]
	for q: Array in [["vr_ligne", Vector3(914.6, 0, 52), -0.7], ["vr_raturville", Vector3(944, 0, 14.6), -0.25], ["vr_encrier", Vector3(1001, 0, -27), -0.7], ["vr_caisses", Vector3(-1553, 0, 2), -PI / 2], ["vr_vide", Vector3(-1604.0, 0, -27.8), 0.75]]: await _la(B, q[1], q[2], E); await photo(q[0]); voir(q[0])
	await _la(B, Vector3(-1580, 0, 8), 0.0, E); Etat.croquis = Echo.ORDRE.duplicate(); Etat.choisi = 7; Etat.trait_ = 0; var but := Vector3(-1580.8, 0.02, 4.6); await pointer(but); await im(12); verif("le fantome suit le laser", j.croquis.fantome != null and Vector2(j.croquis.fantome.global_position.x - but.x, j.croquis.fantome.global_position.z - but.z).length() < 0.8); await photo("vr_fantome"); voir("vr_fantome")
	await gach("right_hand", "grip"); await im(50); verif("la poignee dessine la caisse", j.croquis.L.size() == 1 and Vector2(j.croquis.L[0].global_position.x - but.x, j.croquis.L[0].global_position.z - but.z).length() < 0.8)
	j.croquis.vider(); await _la(B, Vector3(-1605.0, 0, 2.8), PI / 2, E); Etat.croquis = Echo.ORDRE.duplicate(); Etat.choisi = 7; Etat.trait_ = 3; await pointer(Vector3(-1606.8, 0.02, 2.2)); await im(12); await gach("right_hand", "grip"); await im(60); verif("une lanterne au laser montre le chemin", j.croquis.L.size() == 1 and j.blanc.plumes.pas[0].o); await photo("vr_noire"); voir("vr_noire"); j.croquis.vider()
	await _la(B + ["p_pl1", "p_pl2", "p_pl3", "p_plumes", "p_e_fond", "p_chef"], Vector3(-1580, 0, -58), 0.0, E); Etat.croquis = Echo.ORDRE.duplicate(); j.blanc.remettre(); await marcher(Vector3(-1580, 0, -64)); await im(260); verif("la Rature", j.combat.get("id", "") == "la_rature"); var c: LaRature = j.blanc.plumes.chef; Etat.vie = 9999.0; h.invincible = 99.0; await photo("vr_rature"); voir("vr_rature")
	Etat.choisi = 7; Etat.trait_ = 0; h.global_position = Plumes.SALLE + Vector3(0, 0.1, 9.0); await im(20); await pointer(h.global_position + Vector3(-1.6, 0, -4.4)); await im(8); await gach("right_hand", "grip"); await im(20); verif("un croquis pose au laser", j.croquis.L.size() == 1)
	for i in 500:
		if c.ouvert > 0.0: break
		await im(1)
	verif("elle le raye et s'oublie", c.ouvert > 0.0); c.ouvert = 5.0; c.recevoir(9000.0, h.global_position, true); await im(120); verif("quatre silhouettes", c.doubles.size() == 4); await photo("vr_silhouettes"); voir("vr_silhouettes")
	c._brouillons(0.0, h.global_position, false); c.lumiere = 1.0; j.croquis.L.clear(); await im(6); c.ouvert = 5.0; c.recevoir(9000.0, h.global_position, true); await im(20); await lire(); await im(40); verif("troisieme temps", c.phase == 3); await photo("vr_redessine"); voir("vr_redessine")
	for i in 3: var q: Dictionary = c.places[i]; h.global_position = q.p + Vector3(0, 0.1, 3.0); h.invincible = 99.0; Etat.choisi = 7; Etat.trait_ = Etat.croquis.find(q.quoi); await im(90); await pointer(q.p + Vector3(0, 0.02, 0.2)); await im(8); await gach("right_hand", "grip"); await im(50); print("   .. ", h.global_position, q.p, " ", j.hud.toasts, " ", h.mode, " ", j.visee, " ", Etat.trait_, Etat.croquis, " ", j.croquis.place, " ", j.croquis.L.size()); verif("%s redessine au laser" % q.quoi, c.points == i + 1)
	verif("elle est finie", Etat.fait("p_rature")); await im(40); await photo("vr_finie"); voir("vr_finie")
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func _epee_vr(h: Heros) -> void: # la lame part devant la main, jamais vers la tete ; aucun halo en tournant ni en esquivant
	verif("mains et epee par les yeux", v.gants[0].visible and v.lame.visible and h.epee.visible)
	for n: String in Heros.LAMES.values():
		v.forger(n); await im(2); var l: Node3D = v.lame.get_child(v.lame.get_child_count() - 1); var garde: Vector3 = l.global_position; var pointe: Vector3 = l.global_transform * Vector3(0, 0, 0.8); var devant: Vector3 = -v.D.global_basis.z.normalized()
		verif("%s pointe devant (%.2f)" % [n, (pointe - garde).normalized().dot(devant)], (pointe - garde).normalized().dot(devant) > 0.7 and pointe.distance_to(v.cam.global_position) > garde.distance_to(v.cam.global_position))
	v.forger("epee"); await im(2); await photo("vr_epee"); Etat.reglages.vr_tourne = true; entree("right_hand", "primary", Vector2(0.9, 0.0)); var mx := 0.0
	for k in 30: await im(1); mx = maxf(mx, maxf(v.tunnel, v.noir))
	verif("pas de halo en tournant (%.2f)" % mx, mx < 0.01); Etat.reglages.vr_halo = true; await im(30); verif("halo si on le demande (%.2f)" % v.tunnel, v.tunnel > 0.9); Etat.reglages.vr_halo = false; entree("right_hand", "primary", Vector2.ZERO); Etat.reglages.vr_tourne = false; await im(20); verif("il s'en va (%.2f)" % v.tunnel, v.tunnel < 0.01)

# ---------------- la manette Xbox dans le casque, et le stick des manettes sur la carte
func axe(a: int, x: float) -> void: var ev := InputEventJoypadMotion.new(); ev.axis = a; ev.axis_value = x; Input.parse_input_event(ev)
func touche(b: int) -> void:
	for p in [true, false]: var ev := InputEventJoypadButton.new(); ev.button_index = b; ev.pressed = p; ev.pressure = float(p); Input.parse_input_event(ev); await im(3)
func choisir(debut: String) -> void: # a la croix, comme le ferait le joueur
	for k in 14:
		if str(j.hud.options()[j.hud.choix][0]).begins_with(debut): await touche(JOY_BUTTON_A); return
		await touche(JOY_BUTTON_DPAD_DOWN)
	verif("a la croix : " + debut, false)
func manette() -> void:
	Etat.reglages.vr_pad = false; var h: Heros = j.heros; await choisir("Manette"); await im(5); verif("titre : la manette Xbox se choisit a la manette", Etat.reglages.vr_pad and j.hud.nom_touche("coup") == "X"); await photo("vrx_titre")
	await choisir("Nouvelle partie"); await im(20); verif("nouvelle partie", j.joue)
	for k in 60:
		if j.cine or not j.hud.lignes.is_empty(): await touche(JOY_BUTTON_A)
		await im(4)
	verif("cinematique et dialogues passes avec A", Etat.fait("epee") and not h.bloque and j.hud.lignes.is_empty())
	await partie(T.slice(0, 6), ["leger", "lourd"], Vector3(12, 0.1, -20)); await im(40); verif("mains et laser ranges", not v.gants[0].visible and not v.rayon.visible)
	var tot := 0.0
	for e in j.ennemis: tot += e.pv
	for k in 700:
		var c: Node3D = j.plus_proche(h.global_position, 30, Vector3.ZERO); Etat.vie = 60
		if c == null: break
		var w := Vector2(c.global_position.x - h.global_position.x, c.global_position.z - h.global_position.z); var q := w.normalized().rotated(v.regard()) * float(w.length() > 1.7); axe(JOY_AXIS_LEFT_X, q.x); axe(JOY_AXIS_LEFT_Y, q.y); await im(2)
		if w.length() < 2.0: await touche(JOY_BUTTON_X)
	axe(JOY_AXIS_LEFT_X, 0); axe(JOY_AXIS_LEFT_Y, 0); var reste := 0.0
	for e in j.ennemis: if is_instance_valid(e): reste += e.pv
	verif("combat a la manette Xbox : %d puis %d" % [tot, reste], tot > 0 and reste < tot - 30)
	await partie(T, ["leger"], Vector3(3, 0.1, 31)); await im(60); await lire(); await im(20); print("   ecran ", j.hud.ecran, " lignes ", j.hud.lignes, " bloque ", h.bloque, " cine ", j.cine); var p0 := h.global_position; var a: float = v.regard(); axe(JOY_AXIS_LEFT_Y, -1); await im(40); axe(JOY_AXIS_LEFT_Y, 0); await im(10); var dp := h.global_position - p0; verif("on avance ou l'on regarde", dp.length() > 1.5 and Vector3(-sin(a), 0, -cos(a)).angle_to(dp * Vector3(1, 0, 1)) < 0.3)
	var c0: float = v.cap; axe(JOY_AXIS_RIGHT_X, 1); await im(10); axe(JOY_AXIS_RIGHT_X, 0); await im(10); verif("stick droit : un cran (%.2f)" % (c0 - v.cap), absf(c0 - v.cap - PI / 6) < 0.02)
	p0 = h.global_position; await touche(JOY_BUTTON_B); await im(60); verif("B : esquive", p0.distance_to(h.global_position) > 1.5)
	await partie(["nilwen", "epee", "c_prairie"], ["leger"], Vector3(3, 0.1, 31)); var ro: Chose = j.choses[0]; h.global_position = ro.global_position + Vector3(0, 0.1, 4); v.cap = 0.0; v.recentrer(); await im(40); verif("on vise en regardant", j.visee == ro and not v.rayon.visible); await photo("vrx_vise"); await touche(JOY_BUTTON_RIGHT_SHOULDER); await im(70); verif("RB : Essence posee", ro.essence == "leger")
	# par les yeux de Haru : l'epee devant soi
	v.changer_vue(); await im(60); var y0: Vector3 = v.lame.global_position; verif("epee visible devant soi, sans les mains", v.lame.visible and not v.gants[1].visible and y0.distance_to(v.cam.global_position) < 1.0); await photo("vrx_yeux"); await touche(JOY_BUTTON_X); await im(8); verif("elle suit le coup", v.lame.global_position.distance_to(y0) > 0.05); await photo("vrx_coup"); await im(60); v.changer_vue(); await im(30)
	# la carte : stick Xbox, puis stick du casque
	for id: String in Butin.PIERRES: Etat.faits["pierre_" + id] = true
	for i in Butin.REGIONS.size(): Etat.faits["vu_%d" % i] = true
	Etat.faits["carnet_dit"] = true; await partie(T + ["carnet_dit"], ["leger"], Vector3(-3, 0.1, 11)); for i in Butin.REGIONS.size(): Etat.faits["vu_%d" % i] = true
	await lire(); await touche(JOY_BUTTON_DPAD_RIGHT); await im(10); var K: Carnet = j.hud.carnet; verif("croix droite : la carte", j.hud.ecran == "carnet:carte"); axe(JOY_AXIS_LEFT_X, 1); await im(20); var u0 := K.curseur; await im(45); var vit := K.curseur.distance_to(u0) / 0.5; axe(JOY_AXIS_LEFT_X, 0); await im(20); verif("la carte glisse (%.0f m par seconde)" % vit, vit > 15 and vit < 63); await photo("vrx_carte")
	var u1 := K.curseur; await im(30); verif("elle s'arrete net", K.curseur.distance_to(u1) < 0.5); await touche(JOY_BUTTON_B); await im(10); verif("B : ferme", j.hud.ecran == "")
	await touche(JOY_BUTTON_START); await im(20); verif("Menu : pause", j.hud.ecran == "pause"); await photo("vrx_pause"); await choisir("Commandes"); await im(5); await photo("vrx_commandes"); await touche(JOY_BUTTON_DPAD_DOWN); await touche(JOY_BUTTON_A); await im(5); await choisir("Réglages"); await im(5); await choisir("Manette"); verif("retour aux manettes du casque", not Etat.reglages.vr_pad); await touche(JOY_BUTTON_B); await im(20)
	for cote in ["left_hand", "right_hand"]:
		await bouton("right_hand", "primary_click"); await im(20); entree(cote, "primary", Vector2(0, 1)); await im(20); u0 = K.curseur; await im(30); vit = (u0.y - K.curseur.y) / 0.333; entree(cote, "primary", Vector2.ZERO); await im(20); verif("stick du casque (%s) : la carte monte, %.0f m par seconde" % [cote, vit], K.main and vit > 10 and vit < 63); verif("le rayon se tait", v.muet and not v.rayon.visible); await photo("vrx_carte_casque"); mainD += Vector3(0.12, 0, 0); dirD = Vector3(0.1, 0, -1); _poser(); await im(20); dirD = Vector3(-0.15, 0.1, -1); _poser(); await im(10); verif("la main bouge : il revient", not v.muet); await bouton("right_hand", "by_button"); await im(20)
	await bouton("right_hand", "ax_button"); await im(30); verif("les manettes du casque commandent encore", h.global_position.y > 0.0)
	print("TOUT BON" if rates == 0 else "== %d ECHECS" % rates); get_tree().quit()
func confort() -> void: # 0.19 : la roue des Essences et le terrain d'entrainement, dans le casque
	var E := ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie"]; await partie(["nilwen", "epee", "c_prairie", "rocher_dit", "lumignons", "aubeclaire", "c_gobelins", "pik", "porte", "sceau", "carnet_dit", "faille_dit", "lumi_dit"], E, Vector3(3, 0.2, 38)); var h := j.heros; var R := j.roue; j.camps.vider(); Etat.choisi = 0; await im(20)
	await bouton("left_hand", "ax_button"); await im(6); verif("X, court : le mot suivant", Etat.courante() == "lourd" and not R.ouverte)
	entree("left_hand", "ax_button", true); await im(40); verif("X, long : la roue", R.ouverte and Engine.time_scale < 0.5)
	var la := j.lacet; entree("right_hand", "primary", Vector2(1, 0)); await im(12); await photo("vr_roue"); verif("le joystick droit vise : %s" % R.entrees()[R.sel][0], R.entrees()[R.sel][0] == "rebond" or R.entrees()[R.sel][0] == "brulant"); verif("la vue ne tourne pas", absf(j.lacet - la) < 0.01)
	entree("right_hand", "primary", Vector2(0, -1)); await im(8); var vise: String = R.entrees()[R.sel][0]; entree("right_hand", "primary", Vector2.ZERO); await im(6); entree("left_hand", "ax_button", false); await im(6); verif("relacher choisit : " + Etat.courante(), Etat.courante() == vise and Engine.time_scale == 1.0)
	entree("left_hand", "ax_button", true); await im(40); entree("left_hand", "primary", Vector2(0, 1)); await im(6); var p := h.global_position; await im(30); verif("Haru attend", h.global_position.distance_to(p) < 0.1); entree("left_hand", "primary", Vector2.ZERO); await bouton("right_hand", "by_button"); verif("B annule", not R.ouverte and Engine.time_scale == 1.0); entree("left_hand", "ax_button", false); await im(6); verif("sans changer de mot", Etat.courante() == vise)
	h.global_position = j.monde.au_sol(Atelier.ECRITEAU + Vector3(0.4, 0, -1.2)) + Vector3.UP * 0.1; h.velocity = Vector3.ZERO; await im(60); verif("l'ecriteau", j.proche.get("txt", "") == "S'entraîner"); await bouton("right_hand", "ax_button"); await im(50); verif("l'entrainement commence", j.atelier.actif); var m: Ennemi = j.atelier.paille[2]; h.global_position = m.poste + Vector3(0.2, 0.1, -1.6); await im(40); h.corps.rotation.y = 0.0
	for k in 8: await gach("right_hand", "trigger"); await im(14)
	await photo("vr_paille"); verif("les coups portent : %d" % j.atelier.mieux, j.atelier.mieux > 5.0); j.atelier.finir(); await im(20); print("TOUT BON" if rates == 0 else "RATES %d" % rates); get_tree().quit()
