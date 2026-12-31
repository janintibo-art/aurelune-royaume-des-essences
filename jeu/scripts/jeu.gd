class_name Jeu extends Node3D
# Chef d'orchestre : monde, camera ou casque, combats, enigmes, histoire, sauvegarde.
const BATIS := {"auberge": {"nom": "L'auberge", "prix": 6, "effet": "+30 points de vie", "pos": Vector3(-14, 0, 10), "a": 2.2}, "forge": {"nom": "La forge", "prix": 8, "effet": "+5 en force", "pos": Vector3(-17, 0, -1), "a": 1.45}, "arbre": {"nom": "L'arbre-lanterne", "prix": 10, "effet": "+12 en magie", "pos": Vector3(-6, 0, -7), "a": 0.0}}
var monde: Monde; var heros: Heros; var nilwen: Compagne; var hud: Hud; var vr = null; var couche: CanvasLayer; var cam: Camera3D; var ambiance: Ambiance
var joue := false; var auto := false; var manette := false; var lacet := 0.0; var tangage := -0.30; var recul := 6.0; var recul_vu := 6.0; var pivot := Vector3.ZERO; var secousse := 0.0; var decale := 0.35; var gel := 0.0
var ennemis: Array[Node3D] = []; var choses: Array[Chose] = []; var inter: Array[Dictionary] = []; var pnj := {}; var arene: Array = []; var jetons := 0; var combat: Dictionary = {}; var fil: Fil; var croquis: Croquis; var objets: Objets; var posees: Array = []; var proche: Dictionary = {}; var visee: Node3D = null; var marque: MeshInstance3D; var rideau: MeshInstance3D; var gardien: Sentinelle
var dalle: Node3D; var dalle_y := 0.0; var porte: Node3D; var porte_col: CollisionShape3D; var fleau: Node3D; var plateaux: Array[AnimatableBody3D] = []; var angle := 0.0; var poids: Chose; var eclats: Array[Node3D] = []; var esprits: Array[Node3D] = []; var batis := {}; var t := 0.0; var intro := false; var noye := false
var failles: Array[Dictionary] = []; var pierres := {}; var recoltes: Array[Dictionary] = []; var etinc := 0.0; var voyage := false
var lune: Lune; var cote: Cote; var ciel: Ciel; var blanc: Blanc; var temples: Temples; var lumi: Lumi; var royaume: Royaume; var bazar: Bazar; var steppe: Steppe; var atelier: Atelier; var roue: Roue; var sursis: Label3D; var encre: Encre; var tirs: Tirs; var camps: Camps; var sylve: Sylve; var mines: Mines; var fourneau: Fourneau; var avant: Avant; var quetes: Quetes; var cine: Cinema; var libre_t := 0.0
const CHEFS := ["gardien", "ronce", "roi", "commissaire", "vieux", "sorel", "maree", "guerre", "point", "grand_ciseau", "la_rature"]
const COMBATS := [
	{"id": "c_prairie", "niv": 1, "c": Vector3(4, 0, 36), "r": 10.0, "z": 43.0, "vagues": [["encrier", "encrier", "encrier"]]},
	{"id": "c_gobelins", "niv": 1, "c": Vector3(12, 0, -26), "r": 11.0, "z": -18.5, "vagues": [["gobelin", "encrier", "encrier"], ["gobelin", "garde", "gobelin"]]},
	{"id": "c_canal", "niv": 2, "c": Vector3(12, 0, -79), "r": 10.5, "z": -75.0, "vagues": [["garde", "encrier", "encrier"], ["archer", "gobelin", "archer"]]}]
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; auto = OS.get_cmdline_user_args().size() > 0 or get_parent() != get_tree().root; _touches(); hud = Hud.new(); hud.jeu = self
	var x := XRServer.find_interface("OpenXR"); var casque := x != null and x.is_initialized()
	if casque or OS.get_cmdline_user_args().has("faux_casque"):
		vr = load("res://scripts/vr.gd").new(); vr.jeu = self; vr.reel = casque; vr.hud = hud; add_child(vr); hud.vr = true
		if casque: get_viewport().use_xr = true; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	else:
		cam = Camera3D.new(); cam.fov = 55; cam.far = 420; cam.near = 0.08; add_child(cam); cam.make_current(); couche = CanvasLayer.new(); add_child(couche); couche.add_child(hud)
	ambiance = Ambiance.new(); add_child(ambiance); Etat.neuf(); _monter(); titre()
	if OS.get_cmdline_args().has("--xr-mode") and OS.get_cmdline_args().has("on") and vr == null: hud.toast("Aucun casque trouvé : le jeu s'ouvre à l'écran.")
	if OS.get_cmdline_user_args().has("controle"): _controle()
func _controle() -> void: # verifie un .exe tout juste fabrique : -- controle dossier
	var ou: String = OS.get_cmdline_user_args()[-1]; Etat.fichier = "user://controle.json"
	for i in 90: await get_tree().process_frame
	var voit := DisplayServer.get_name() != "headless"; if voit: get_viewport().get_texture().get_image().save_jpg(ou + "/exe_titre.jpg")
	nouvelle()
	while not hud.lignes.is_empty(): hud.suite()
	for i in 90: await get_tree().process_frame
	if voit: get_viewport().get_texture().get_image().save_jpg(ou + "/exe_jeu.jpg")
	print("CONTROLE BON ", choses.size(), " ", heros.corps.ap.get_animation_list().size()); get_tree().quit()
func _touches() -> void:
	var T := {"av": [KEY_W, KEY_UP], "ar": [KEY_S, KEY_DOWN], "ga": [KEY_A, KEY_LEFT], "dr": [KEY_D, KEY_RIGHT], "saut": [KEY_SPACE, -JOY_BUTTON_A - 1], "coup": [-1000 - MOUSE_BUTTON_LEFT, -JOY_BUTTON_X - 1, KEY_J], "lourd": [-1000 - MOUSE_BUTTON_RIGHT, -JOY_BUTTON_Y - 1, KEY_K], "esquive": [KEY_SHIFT, -JOY_BUTTON_B - 1], "sceller": [KEY_F, -JOY_BUTTON_RIGHT_SHOULDER - 1], "changer": [KEY_R, -JOY_BUTTON_LEFT_SHOULDER - 1], "croissant": [KEY_C, -2000 - JOY_AXIS_TRIGGER_RIGHT], "lumignons": [KEY_V, -2000 - JOY_AXIS_TRIGGER_LEFT], "agir": [KEY_E, -JOY_BUTTON_DPAD_UP - 1], "carnet": [KEY_I, KEY_TAB, -JOY_BUTTON_BACK - 1], "monde": [KEY_T, -JOY_BUTTON_DPAD_DOWN - 1], "carte": [KEY_M, -JOY_BUTTON_DPAD_RIGHT - 1], "potion": [KEY_X, -JOY_BUTTON_DPAD_LEFT - 1], "gauche": [KEY_LEFT, KEY_A, -JOY_BUTTON_DPAD_LEFT - 1], "droite": [KEY_RIGHT, KEY_D, -JOY_BUTTON_DPAD_RIGHT - 1], "pause": [KEY_ESCAPE, -JOY_BUTTON_START - 1], "retour": [KEY_BACKSPACE, -JOY_BUTTON_B - 1], "valide": [KEY_ENTER, KEY_SPACE, KEY_E, -JOY_BUTTON_A - 1], "haut": [KEY_UP, KEY_W, -JOY_BUTTON_DPAD_UP - 1], "bas": [KEY_DOWN, KEY_S, -JOY_BUTTON_DPAD_DOWN - 1]}
	for n: String in T:
		if InputMap.has_action(n): continue
		InputMap.add_action(n, 0.4)
		for k: int in T[n]:
			var ev: InputEvent
			if k >= 0: ev = InputEventKey.new(); ev.physical_keycode = k
			elif k > -1000: ev = InputEventJoypadButton.new(); ev.button_index = -k - 1
			elif k > -2000: ev = InputEventMouseButton.new(); ev.button_index = -k - 1000
			else: ev = InputEventJoypadMotion.new(); ev.axis = -k - 2000; ev.axis_value = 1.0
			ev.device = -1; InputMap.action_add_event(n, ev)
	for q: Array in [["jx", JOY_AXIS_LEFT_X], ["jy", JOY_AXIS_LEFT_Y], ["cx", JOY_AXIS_RIGHT_X], ["cy", JOY_AXIS_RIGHT_Y]]:
		for s in [-1, 1]:
			var n: String = q[0] + ("+" if s > 0 else "-")
			if not InputMap.has_action(n): InputMap.add_action(n, 0.18); var ev := InputEventJoypadMotion.new(); ev.axis = q[1]; ev.axis_value = s; ev.device = -1; InputMap.action_add_event(n, ev)
# ------------------------------------------------------------------ le monde et ses mecanismes
func _monter() -> void:
	monde = Monde.new(); add_child(monde); heros = Heros.new(); heros.jeu = self; heros.position = Vector3(0, 0.3, 58); heros.process_mode = PROCESS_MODE_PAUSABLE; add_child(heros); nilwen = Compagne.new(); nilwen.jeu = self; nilwen.process_mode = PROCESS_MODE_PAUSABLE; add_child(nilwen); nilwen.visible = false
	for n in ["dagna", "pik"]: var a := Acteur.new(n); a.process_mode = PROCESS_MODE_PAUSABLE; add_child(a); pnj[n] = a
	_chose("rocher", "rocher", Vector3(1, 1.55, 25)); var cc := _chose("caisse", "caisse", Vector3(7.5, 0.67, -51)); cc.bornes = Rect2(4.6, -57.0, 14.8, 11.5); var r := _chose("radeau", "radeau", Vector3(12, -0.3, -62.75)); r.but = Vector3(12, 0, -69.25); poids = _chose("poids", "poids", Vector3(7.5, 0, -88.2))
	marque = Fx.cercle(self, Vector3.ZERO, 1.0, Color.WHITE); marque.visible = false; marque.top_level = true
	# le pissenlit et l'enclume, porteurs d'Essence
	monde.poser("pissenlit", 5.6, 29.5); monde.poser("enclume", 17.6, -47.5, -0.6); monde.boite(Vector3(17.6, 0.8, -47.5), Vector3(1.8, 1.6, 1.4), -0.6)
	inter.append({"p": Vector3(5.6, 0, 29.5), "r": 2.2, "txt": "Lire l'Essence du pissenlit", "si": func() -> bool: return not Etat.essences.has("leger"), "f": _lire_leger}); inter.append({"p": Vector3(17.6, 0, -47.5), "r": 2.6, "txt": "Lire l'Essence de l'enclume", "si": func() -> bool: return not Etat.essences.has("lourd"), "f": _lire_lourd})
	# dalle et porte du canal
	dalle = monde.poser("dalle", 15.0, -53.5); porte = monde.poser("porte", 12, -60.4); porte_col = monde.boite(Vector3(12, 3, -60.4), Vector3(4, 7, 0.9))
	# balance
	monde.poser("pilier", 12, -88.6, 0, 1.5); monde._cyl(Vector3(12, 0, -88.6), 0.9, 6); fleau = Modele.creer("fleau"); fleau.position = Vector3(12, 5.75, -88.1); add_child(fleau)
	for k in 2:
		var b := AnimatableBody3D.new(); b.sync_to_physics = true; b.collision_layer = 1; var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.6; s.height = 0.24; c.shape = s; c.position.y = -0.12; b.add_child(c); b.add_child(Modele.creer("plateau")); b.position = Vector3(7.5 + 9.0 * k, 2.05, -88.1); add_child(b); plateaux.append(b)
	monde.poser("roche", 19.6, -86.2, 0.6, 1.1); monde.boite(Vector3(19.6, 0.45, -86.2), Vector3(2.0, 1.0, 1.6))
	# coffres
	for id: String in Butin.COFFRES: var q: Array = Butin.COFFRES[id]; _coffre(id, q[0], q[1], q[2], q[3])
	# chantiers d'Aubeclaire
	for n: String in BATIS: _bati(n, false); inter.append({"p": BATIS[n].pos + Vector3(sin(BATIS[n].a), 0, cos(BATIS[n].a)) * 2.4, "r": 2.6, "txt": "Bâtir " + BATIS[n].nom.to_lower(), "si": func() -> bool: return Etat.fait("aubeclaire") and not Etat.fait("bati_" + n), "f": func() -> void: hud.ouvrir("batir:" + n)})
	inter.append({"p": Vector3(-6, 0, 3), "r": 2.0, "txt": "Se reposer", "si": func() -> bool: return Etat.fait("aubeclaire") and Etat.vie < Etat.vie_max() - 1.0, "f": func() -> void: Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); Sons.jouer("ronde", heros.global_position); Fx.onde(self, Vector3(-6, 0, 3), 3, Color("#ffe08a"), 0.7); garder()}); _butins()
	inter.append({"p": BATIS.forge.pos + Vector3(sin(BATIS.forge.a), 0, cos(BATIS.forge.a)) * 2.9, "r": 2.2, "txt": "Travailler à la forge", "si": func() -> bool: return Etat.fait("bati_forge"), "f": func() -> void: hud.ouvrir("etabli:forge")}); inter.append({"p": BATIS.auberge.pos + Vector3(sin(BATIS.auberge.a), 0, cos(BATIS.auberge.a)) * 2.9, "r": 2.2, "txt": "Cuisiner à l'auberge", "si": func() -> bool: return Etat.fait("bati_auberge"), "f": func() -> void: hud.ouvrir("etabli:auberge")})
	inter.append({"qui": "dagna", "r": 2.2, "txt": "Parler à Dagna", "si": func() -> bool: return pnj.dagna.visible, "f": _parler_dagna}); inter.append({"qui": "pik", "r": 2.2, "txt": "Parler à Pik", "si": func() -> bool: return pnj.pik.visible, "f": _parler_pik})
	objets = Objets.new(); objets.jeu = self; objets.process_mode = PROCESS_MODE_PAUSABLE; add_child(objets); fil = Fil.new(); fil.jeu = self; add_child(fil); croquis = Croquis.new(); croquis.jeu = self; add_child(croquis)
	var m := CylinderMesh.new(); m.top_radius = 1; m.bottom_radius = 1; m.height = 1; m.cap_top = false; m.cap_bottom = false; m.radial_segments = 48; rideau = MeshInstance3D.new(); rideau.mesh = m; var ma := ShaderMaterial.new(); ma.shader = load("res://shaders/rideau.gdshader"); ma.set_shader_parameter("bruits", load("res://images/bruits.png")); rideau.material_override = ma; rideau.visible = false; rideau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(rideau); tirs = Tirs.new(); tirs.jeu = self; tirs.process_mode = PROCESS_MODE_PAUSABLE; add_child(tirs); quetes = Quetes.new(); quetes.jeu = self; add_child(quetes); sylve = Sylve.new(); sylve.jeu = self; add_child(sylve); sylve.monter(); mines = Mines.new(); mines.jeu = self; add_child(mines); mines.monter(); fourneau = Fourneau.new(); fourneau.jeu = self; add_child(fourneau); fourneau.monter(); avant = Avant.new(); avant.jeu = self; add_child(avant); avant.monter(); bazar = Bazar.new(); bazar.jeu = self; add_child(bazar); bazar.monter(); steppe = Steppe.new(); steppe.jeu = self; add_child(steppe); steppe.monter(); lune = Lune.new(); lune.jeu = self; add_child(lune); lune.monter(); cote = Cote.new(); cote.jeu = self; add_child(cote); cote.monter(); ciel = Ciel.new(); ciel.jeu = self; add_child(ciel); ciel.monter(); blanc = Blanc.new(); blanc.jeu = self; add_child(blanc); blanc.monter(); temples = Temples.new(); temples.jeu = self; add_child(temples); temples.monter(); royaume = Royaume.new(); royaume.jeu = self; add_child(royaume); royaume.monter(); camps = Camps.new(); camps.jeu = self; add_child(camps); atelier = Atelier.new(); atelier.jeu = self; add_child(atelier); atelier.monter(); roue = Roue.new(); roue.jeu = self
	sursis = Label3D.new(); sursis.text = "va s'effacer"; sursis.font_size = 44; sursis.pixel_size = 0.0062; sursis.outline_size = 16; sursis.outline_modulate = Color(0.12, 0.07, 0.24); sursis.modulate = Color("#ffb04a"); sursis.billboard = BaseMaterial3D.BILLBOARD_ENABLED; sursis.no_depth_test = true; sursis.visible = false; add_child(sursis)
	for i in 3: var l := Node3D.new(); l.visible = false; add_child(l); esprits.append(l)
	lumi = Lumi.new(); lumi.jeu = self; add_child(lumi)
	gardien = Sentinelle.new(); gardien.jeu = self; gardien.process_mode = PROCESS_MODE_PAUSABLE; gardien.position = Vector3(12, 4, -114); add_child(gardien); _remettre()
func _butins() -> void: # pierres de lune, plantes a cueillir, roches etoilees, failles d'encre
	for id: String in Butin.PIERRES:
		var q: Dictionary = Butin.PIERRES[id]; if Regions.de(q.p.x) == "racines": continue
		var m := monde.poser("pierre_lune", q.p.x, q.p.z, q.t); monde._cyl(m.position, 0.8, 2.2); pierres[id] = m
		inter.append({"p": m.position, "r": 2.3, "txt": "Voyager", "si": func() -> bool: return Etat.fait("pierre_" + id), "f": func() -> void: carnet("carte")})
	for k in 2:
		for q: Vector2 in ([Butin.FLEURS, Butin.MINERAIS] as Array)[k]:
			var m := monde.poser("fleur_lune" if k == 0 else "minerai", q.x, q.y, q.x * 3.0, 1.25 if k == 0 else 1.0); var r := {"n": m, "t": 0.0, "k": k, "id": "fleur" if k == 0 else "minerai"}; recoltes.append(r)
			for w in Modele.maillages(m): w.visibility_range_end = 55.0
			inter.append({"p": m.position, "r": 1.6 if k == 0 else 1.9, "txt": "Cueillir la fleur de lune" if k == 0 else "Casser la roche étoilée", "si": func() -> bool: return r.t <= 0.0 and (k == 0 or Etat.fait("epee")), "f": _recolter.bind(r)})
	phare = Node3D.new(); add_child(phare); var lan := Modele.creer("lanterne"); lan.scale = Vector3.ONE * 1.25; phare.add_child(lan); phare.visible = false
	for q: Array in [["prairie", Vector3(-1.5, 0, 33.0), COMBATS[0], "aubeclaire"], ["clairiere", Vector3(17, 0, -29), COMBATS[1], "porte"], ["rive", Vector3(17.2, 0, -82.0), COMBATS[2], "sceau"], ["sylve", Vector3(-88.5, 0, 45.5), {"c": Vector3(-83, 0, 40), "r": 8.5}, "s_elowen"], ["mines", Vector3(-551.5, 0, 34.5), {"c": Vector3(-546, 0, 28), "r": 10.5}, "m_braseval"], ["halte", Vector3(96.6, 0, -18.4), {"c": Vector3(88, 1, -12), "r": 10.0}, "b_vu"], ["steppe", Vector3(226.6, 2.4, -44.0), {"c": Vector3(233, 2.4, -34), "r": 11.0}, "t_oumra"], ["lune", Vector3(321.6, 1, -29.4), {"c": Vector3(328, 1, -22), "r": 10.4}, "miroir"], ["cote", Vector3(499.0, 0.6, -6.0), {"c": Vector3(505, 0.6, -3), "r": 9.6}, "w_fin"], ["ciel", Vector3(696.0, 8, 46.0), {"c": Vector3(690, 8, 46), "r": 9.0}, "v_moulin"], ["blanc", Vector3(951.4, 10.8, -8.6), {"c": Vector3(946, 10.8, -15.5), "r": 9.4}, "p_porte0"]]:
		var m := monde.poser("faille", q[1].x, q[1].z, 0.0); var f := {"id": q[0], "n": m, "c": q[2].c, "r": q[2].r, "si": q[3], "t": 0.0}; failles.append(f)
		inter.append({"p": m.position, "r": 2.4, "txt": "", "faille": f, "si": func() -> bool: return m.visible, "f": _ouvrir_faille.bind(f)})
func recolte(q: Vector2, modele: String, id: String, txt: String) -> void: # ce qu'une region offre a cueillir
	var m := monde.poser(modele, q.x, q.y, q.x * 3.0, 1.15); var r := {"n": m, "t": 0.0, "k": 0, "id": id}; recoltes.append(r); inter.append({"p": m.position, "r": 1.8, "txt": txt, "si": func() -> bool: return r.t <= 0.0, "f": _recolter.bind(r)})
	for w in Modele.maillages(m): w.visibility_range_end = 60.0
func _recolter(r: Dictionary) -> void:
	r.t = 240.0 if r.k == 0 else 360.0; r.n.visible = false; var p: Vector3 = r.n.global_position + Vector3.UP * 0.4; Fx.gerbe(self, p, Color("#cfe0ff") if r.k == 0 else Color("#ffe27a"), 16, 4.0); Sons.jouer("eclat" if r.k == 0 else "clang", p, 0.7); Etat.ajouter(r.id, 1 + (randi() % 2 if r.id == "fleur" else 0)); garder()
const FAILLES := { # par region : niveau, creatures ordinaires, renforts
	"prairie": [1, ["encrier", "gobelin", "encrier"], ["gobelin", "garde", "gobelin"]], "clairiere": [1, ["encrier", "gobelin", "encrier"], ["archer", "garde", "gobelin"]], "rive": [2, ["gobelin", "encrier", "gobelin"], ["archer", "garde", "chaman"]],
	"sylve": [6, ["bogue", "noctuelle", "bogue"], ["garde", "chaman", "archer"]], "mines": [9, ["givrelin", "grelon", "givrelin"], ["colosse", "chaman"]],
	"ciel": [26, ["ciseau", "bourrasque", "ciseau"], ["jumeau", "jumeau", "bourrasque", "chaman"]],
	"blanc": [30, ["gomme", "compas", "gomme"], ["copie", "compas", "copie", "chaman"]],
	"steppe": [15, ["cornu", "fouisseur", "cornu"], ["epouvantail", "tambourin", "cornu"]],
	"cote": [20, ["bernicle", "harponneur", "bernicle"], ["voilette", "harponneur", "chaman"]],
	"lune": [16, ["rature", "astre", "rature"], ["reflet", "astre", "chaman"]],
	"halte": [12, ["gluau", "chapardeur", "gluau"], ["faux_coffre", "chaman", "archer"]]}
func _ouvrir_faille(f: Dictionary) -> void: # chaque rang change la regle du combat
	var g := int(Etat.rangs.get(f.id, 0)); var q: Array = FAILLES[f.id]; var c := {"id": "faille_" + f.id, "c": f.c, "r": f.r, "rang": g, "niv": q[0], "faille": f}; var regle := ""
	match g % 5:
		0: c.vagues = [q[1], q[2]] if g == 0 else [q[1], q[2], q[2]]
		1: c.vagues = [["goutte", "goutte", "goutte", "goutte", "goutte"], ["goutte", "gros", "goutte", "gros", "goutte"], ["gros", "gros", "gros"]]; regle = "Une marée de gouttes : frappe large !"
		2: c.vagues = [["pilier", "pilier", "pilier"]]; c.piliers = true; regle = "Brise les piliers d'encre : ils appellent des renforts sans fin."
		3: c.vagues = [q[1], q[2], q[1]]; c.lanterne = true; regle = "Protège la lanterne !"
		4: c.vagues = [["brute"]]; c.duel = true; regle = "Un duel ! Cercle violet : écarte-toi. Cercle doré : frappe."
	f.n.visible = false; hud.banniere("FAILLE D'ENCRE, RANG %d" % (g + 1)); if regle != "": hud.toast(regle)
	_lancer_combat(c)
func _fermer_faille(c: Dictionary) -> void:
	var g: int = c.rang; Etat.rangs[c.faille.id] = g + 1; c.faille.t = 180.0; semer_eclats(heros.global_position + Vector3.UP, 3 + mini(g, 7)); Etat.ajouter("minerai", 1 + g / 2)
	if g == 0 or g == 4: Etat.ajouter("page"); hud.toast("Une page arrachée ! Écris-la dans ton carnet, à l'Évolution.")
	if g == 2 or (g > 4 and g % 3 == 2): Etat.ajouter("coeur")
	_xp(16 + 8 * g)
func _vivre(dt: float) -> void: # ce qui repousse, ce qui s'eveille, ce qui se rouvre
	var p := heros.global_position
	for r in recoltes: if r.t > 0.0: r.t -= dt; if r.t <= 0.0: r.n.visible = true
	if phare: phare.visible = combat.has("lanterne")
	for f in failles:
		if combat.get("faille") == f: continue
		f.t = maxf(0.0, f.t - dt); f.n.visible = joue and avant.monde == 0 and f.t <= 0.0 and Etat.fait(f.si); if f.n.visible: f.n.scale = Vector3(1.0 + 0.06 * sin(t * 2.1), 1.0 + 0.03 * sin(t * 3.0), 1.0); f.n.rotation.y = 0.5 * sin(t * 0.6)
	for id: String in pierres:
		var ev := Etat.fait("pierre_" + id); var lune: Node3D = pierres[id].find_child("lune", true, false); if ev: lune.rotation.y = t * 0.9
		lune.scale = lune.scale.lerp(Vector3.ONE * (1.0 if ev else 0.35), 1 - exp(-4 * dt))
		if ev or not joue or heros.bloque or not arene.is_empty() or p.distance_to(pierres[id].position) > 6.0: continue
		Etat.faire("pierre_" + id); Sons.jouer("apprendre", pierres[id].position); Fx.onde(self, pierres[id].position + Vector3.UP * 0.3, 4.0, Color("#8ff6ff"), 0.9); Fx.gerbe(self, pierres[id].position + Vector3.UP * 1.4, Color("#cffaff"), 30, 5.0, 0.08, 0.9); hud.toast("Pierre de lune éveillée : %s" % Butin.PIERRES[id].nom); garder(); if id == "village": hud.aide("carte")
	if joue and not intro: Etat.faire("vu_%d" % Butin.region(p))
	etinc -= dt
	if etinc <= 0.0 and Etat.rang("c4") > 0 and not arene.is_empty() and Etat.fait("lumignons"):
		etinc = 2.4; var c := plus_proche(p, 9.0, Vector3.ZERO); if c: fleche(esprits[randi() % 3].global_position if vr == null else p + Vector3.UP * 1.4, c, (4.0 + Etat.niveau) * Etat.rang("c4"), "etincelle")
func carnet(page: String) -> void:
	if joue and not intro and hud.ecran == "" and hud.lignes.is_empty() and not voyage and heros.mode != "ko" and not noye: get_tree().paused = true; hud.ouvrir("carnet:" + page)
func peut_consommer(id: String) -> bool: return Etat.a(id) > 0 and heros.mode != "ko" and ((id == "rosee" and Etat.vie < Etat.vie_max() - 0.5) or (id == "encre_claire" and Etat.magie < Etat.magie_max() - 0.5) or (id in ["sirop", "potee", "pain"] and (Etat.vie < Etat.vie_max() - 0.5 or Etat.magie < Etat.magie_max() - 0.5)) or (id == "tourte" and (Etat.vie < Etat.vie_max() - 0.5 or Etat.festin < 30.0)))
func consommer(id: String) -> bool:
	if not peut_consommer(id): return false
	Etat.ajouter(id, -1, false); if id in ["encre_claire", "sirop", "potee"]: Etat.magie = Etat.magie_max()
	elif id == "pain": Etat.magie = minf(Etat.magie_max(), Etat.magie + Etat.magie_max() * 0.5)
	if id != "encre_claire": Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * {"rosee": 0.4, "pain": 0.6, "sirop": 0.7, "potee": 1.0}.get(id, 1.0))
	if id == "tourte": Etat.festin = 90.0
	Sons.jouer("ronde", heros.global_position, 0.7); Fx.onde(self, heros.global_position, 1.8, Color("#8fe6a0") if id != "encre_claire" else Color("#7fc4ff"), 0.5); return true
func en_combat() -> bool: return not arene.is_empty() or vivants().any(func(e: Node3D) -> bool: return e is Ennemi and e.fache and e.sorte != "mannequin" and e.global_position.distance_to(heros.global_position) < 14.0)
func abri(p: Vector3) -> bool: # les betes n'approchent pas une pierre de lune eveillee
	for id: String in Butin.PIERRES: if Etat.fait("pierre_" + id) and Vector2(p.x - Butin.PIERRES[id].p.x, p.z - Butin.PIERRES[id].p.z).length() < 4.2: return true
	return false
func pas_voyage() -> String: return "Reviens d'abord en Aurelune." if avant.monde != 0 else "Impossible de voyager pendant un combat." if en_combat() else ("Impossible pour l'instant." if voyage or noye or heros.mode == "ko" else "")
func vue_libre(p: Vector3) -> float: # la direction la plus proche du nord ou aucun mur ne cache Haru
	var esp := get_world_3d().direct_space_state
	for a: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.57, -1.57, 2.1, -2.1, 2.6, -2.6, PI]:
		var ar := Vector3(sin(a), 0, cos(a)); var co := Vector3(ar.z, 0, -ar.x); var libre := true
		for k: float in [-1.0, 0.0, 1.0]:
			if not esp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP, p + ar * 6.6 + co * k * 1.2 + Vector3.UP * 4.2, 1)).is_empty() or not esp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP, p + ar * 6.2 + co * k + Vector3.UP * 2.6, 1)).is_empty(): libre = false
		if libre: return a
	return 0.0
func voyager(id: String) -> void:
	voyage = true; fermer(); heros.bloque = true; heros.velocity = Vector3.ZERO; Sons.jouer("magie", heros.global_position); Fx.onde(self, heros.global_position, 3.0, Color("#8ff6ff"), 0.6); hud.fondu(1.0); await get_tree().create_timer(0.55).timeout
	var q: Dictionary = Butin.PIERRES[id]; _aller_region(q.a.x); var p := Vector3(q.a.x, monde.sol(q.a.x, q.a.z) + 0.15, q.a.z); heros.global_position = p; heros.velocity = Vector3.ZERO; heros.sur = p; pivot = p; heros.tourner_vers(p * 2.0 - q.p); if nilwen.visible: nilwen.rejoindre(p + Vector3(0.9, 0, 0.9), false)
	lacet = vue_libre(p); tangage = -0.30; heros.corps.rotation.y = lacet + PI
	if vr: vr.cap = lacet; vr.recentrer()
	await get_tree().create_timer(0.2).timeout; hud.fondu(0.0); heros.bloque = false; voyage = false; Sons.musique(_air()); hud.banniere(q.nom.to_upper()); Fx.onde(self, p, 3.0, Color("#8ff6ff"), 0.6); garder()
func _chose(g: String, id: String, p: Vector3) -> Chose: var c := Chose.new(); c.jeu = self; c.genre = g; c.id = id; c.position = p; c.process_mode = PROCESS_MODE_PAUSABLE; add_child(c); choses.append(c); return c
func _coffre(id: String, x: float, z: float, a: float, n: int) -> void:
	var m := monde.poser("coffre", x, z, a); m.set_meta("id", id); m.set_meta("mur", monde.boite(Vector3(x, monde.sol(x, z) + 0.4, z), Vector3(0.95, 0.8, 0.65), a)); batis[id] = m
	inter.append({"p": Vector3(x, monde.sol(x, z), z), "r": 1.9, "txt": "Ouvrir le coffre", "si": func() -> bool: return not Etat.fait(id), "f": _ouvrir_coffre.bind(id, m, n)})
func _ouvrir_coffre(id: String, m: Node3D, n: int) -> void:
	Etat.faire(id); m.create_tween().tween_property(m.find_child("couvercle", true, false), "rotation:x", -1.9, 0.4).set_trans(Tween.TRANS_BACK); Sons.jouer("coffre", m.global_position); semer_eclats(m.global_position + Vector3.UP * 0.6, n)
	for b: Array in Butin.COFFRES[id][4]: Etat.ajouter(b[0], b[1])
	if id in ["coffre1", "coffre2", "coffre3"]: hud.aide("potion" if id == "coffre1" else "carnet")
	garder()
func _bati(n: String, neuf: bool) -> void: # chantier ou batiment termine
	if batis.has(n): batis[n].queue_free()
	var B: Dictionary = BATIS[n]; var ok := Etat.fait("bati_" + n); var m := monde.poser({"auberge": "auberge", "forge": "forge", "arbre": "arbre_lanterne"}[n] if ok else "chantier", B.pos.x, B.pos.z, B.a); batis[n] = m
	if ok and not m.has_meta("mur"): var c := monde.boite(B.pos + Vector3.UP * 1.5, Vector3(4.8, 3, 3.6) if n != "arbre" else Vector3(1.4, 3, 1.4), B.a); m.tree_exiting.connect(c.queue_free)
	if neuf: m.scale = Vector3(1, 0.02, 1); m.create_tween().tween_property(m, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); Fx.gerbe(self, B.pos + Vector3.UP, Color("#efe6cf"), 50, 7, 0.2, 0.9); Fx.gerbe(self, B.pos + Vector3.UP * 2, Color("#ffe08a"), 30, 8, 0.1, 1.2); Sons.jouer("bati", B.pos); secouer(0.2)
func batir(n: String) -> void:
	if Etat.eclats < BATIS[n].prix: Sons.jouer("non", heros.global_position); hud.toast("Il te manque %d éclats de lune." % (BATIS[n].prix - Etat.eclats)); return
	Etat.eclats -= BATIS[n].prix; Etat.faire("bati_" + n); hud.fermer(); get_tree().paused = false; _bati(n, true); Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); hud.toast("%s renaît : %s !%s" % [BATIS[n].nom, BATIS[n].effet, {"auberge": " On peut y cuisiner.", "forge": " On peut y forger.", "arbre": ""}[n]]); hud.banniere("AUBECLAIRE GRANDIT"); garder()
var seance := 0 # change a chaque partie (re)commencee : ce qui attendait dans l'ancienne se tait
func _remettre() -> void: # place tout selon ce qui est deja fait (nouvelle partie ou partie chargee)
	for e in ennemis: if is_instance_valid(e) and e != gardien: e.queue_free()
	seance += 1; atelier.finir(true); roue.fermer(false); hud.fondu(0.0); ennemis.clear(); jetons = 0; arene = []; combat = {}; rideau.visible = false; posees.clear(); fil.vider(); croquis.vider(); noye = false; hud.lignes.clear(); hud.parle = ""; hud.apres = Callable() # une replique ouverte ne suit pas dans la partie suivante
	for e in eclats: if is_instance_valid(e): e.queue_free()
	eclats.clear()
	camps.vider(true); tirs.vider(); objets.remettre()
	for c in choses: c.sceller_doux(); c.renaitre(); if c.genre != "poids": c.position = c.depart; c.vy = 0.0
	for id: String in Butin.COFFRES: batis[id].find_child("couvercle", true, false).rotation.x = -1.9 if Etat.fait(id) else 0.0
	for n: String in BATIS: _bati(n, false)
	nilwen.visible = Etat.fait("nilwen"); nilwen.process_mode = PROCESS_MODE_PAUSABLE if nilwen.visible else PROCESS_MODE_DISABLED; pnj.dagna.position = Vector3(-11.5, 0, -1.5); pnj.dagna.rotation.y = 1.2; pnj.dagna.jouer("repos"); var lib := Etat.fait("pik"); pnj.pik.position = Vector3(1.8, 0, 7.6) if lib else Vector3(12, 0, -31.5); pnj.pik.rotation.y = -1.4 if lib else 0.0
	if lib and not batis.has("etal"): batis["etal"] = monde.poser("etal", 3.0, 8.0, -1.35); monde.boite(Vector3(3.0, 0.6, 8.0), Vector3(2.7, 1.2, 1.2), -1.35)
	if not Etat.fait("porte"): porte.position.y = -0.0; porte_col.disabled = false
	else: porte.position.y = -4.6; porte_col.disabled = true
	heros.epee.visible = Etat.fait("epee"); gardien.queue_free(); gardien = Sentinelle.new(); gardien.jeu = self; gardien.process_mode = PROCESS_MODE_PAUSABLE; gardien.position = Vector3(12, 4, -114); add_child(gardien); gardien.vivant = not Etat.fait("sceau"); if Etat.fait("sceau"): gardien.mode = "mort"
	lumi.remettre(); for l in esprits: l.visible = Etat.fait("lumignons")
	for r in recoltes: r.t = 0.0; r.n.visible = true
	for f in failles: f.t = 0.0; f.n.visible = false
	voyage = false; heros.habiller(); heros.epee.visible = Etat.fait("epee"); heros.lueur = 0.0; heros.aide = 0.0; heros.unisson = 0.0; heros.derniers = ["", ""]; heros.riposte = 0.0; _lune(); sylve.remettre(); mines.remettre(); fourneau.remettre(); avant.remettre(); bazar.remettre(); steppe.remettre(); lune.remettre(); cote.remettre(); ciel.remettre(); blanc.remettre(); temples.remettre(); royaume.remettre(); quetes.remettre()
func _lune() -> void:
	for n in ambiance.get_children():
		var m: Material = n.environment.sky.sky_material if n is WorldEnvironment and n.environment.sky else (n.material_override if n is MeshInstance3D else null)
		if m is ShaderMaterial: m.set_shader_parameter("fente", 0.0 if avant != null and avant.monde == 1 else 1.0 if avant != null and avant.monde == 2 else 0.0 if Etat.fait("f_fin") else 0.35 if Etat.fait("b_fin") else 0.1 if Etat.fait("m_fin") else 0.25 if Etat.fait("sceau2") else (0.55 if Etat.fait("sceau") else 1.0))
# ------------------------------------------------------------------ menus et partie
func titre() -> void: joue = false; heros.bloque = true; heros.position = Vector3(-1.5, 0.1, 12.0); heros.corps.rotation.y = 0.4; heros.epee.visible = true; hud.ouvrir("titre"); ambiance.profil("val", true); Sons.musique("titre")
func ouverture() -> void: # la cinematique, puis la partie
	if auto: nouvelle(); return
	hud.fermer(); joue = false; cine = Cinema.new(); cine.jeu = self; cine.fin = func(coupe: bool) -> void: nouvelle(not coupe)
	add_child(cine); if vr: vr.recentrer()
func nouvelle(vue := false) -> void:
	Etat.neuf(); _remettre(); hud.fermer(); joue = true; heros.relever(); heros.global_position = Vector3(0.4, 0.3, 52); heros.corps.rotation.y = PI; lacet = 0.0; if vr: vr.cap = 0.0; vr.recentrer()
	pivot = heros.global_position; Sons.musique("prairie"); intro = true; heros.bloque = true; heros.corps.jouer("ko", 1.0, 0.0, true); heros.corps.ap.seek(1.2, true); heros.corps.mine(1); hud.noir = 1.0
	if vue: hud.voile = 0.0; hud.dire([["???", "...iens. Réveille-toi ! Tu es tombé de la lune, ou quoi ?"]], _reveil); return
	hud.dire([["", "Dans l'atelier de son grand-père, Haru recolle une page arrachée d'un très vieux livre."], ["", "L'encre se met à couler... vers le haut. Et le livre l'avale."], ["???", "...iens. Réveille-toi ! Tu es tombé de la lune, ou quoi ?"]], _reveil)
func _reveil() -> void:
	intro = false; heros.relever(); heros.bloque = true; heros.corps.jouer("repos", 1.0, 0.6); Etat.faire("nilwen"); nilwen.visible = true; nilwen.process_mode = PROCESS_MODE_PAUSABLE; nilwen.rejoindre(Vector3(1.6, 0, 49.4), false); lacet = 0.25; tangage = -0.16; await get_tree().create_timer(0.8).timeout
	hud.dire([["haru", "Des oreilles pointues... Je rêve. Dis-moi que je rêve."], ["nilwen", "Tu ne rêves pas. Je suis Nilwen, gardienne d'Aubeclaire. Et toi, tu viens de l'autre côté du livre."], ["nilwen", "Regarde la lune : elle est fêlée. L'Encre en coule et vole l'Essence des choses. Sans Essence, une pierre oublie d'être lourde, un ami oublie ton nom."], ["haru", "Pourtant moi, je les vois. Il y a des mots qui brillent... sur tout."], ["nilwen", "Tu LIS les Essences ? Alors la légende dit vrai. Prends cette épée, Relieur. On a un royaume à recoudre."]], func() -> void: heros.bloque = false; Etat.faire("epee"); heros.epee.visible = true; Sons.jouer("apprendre", heros.global_position); hud.banniere("CHAPITRE 1 : LA PAGE ARRACHÉE"); hud.aide("bouger"); garder())
func continuer() -> void:
	if not Etat.charger(): hud.avertir("Cette partie vient d'une version plus récente du jeu.\n\nElle n'a pas été touchée. Installe la dernière version pour la reprendre." if Etat.souci == "futur" else "Cette partie est illisible, et sa copie de secours aussi.\n\nRien n'a été effacé. « Nouvelle partie » en commence une autre et met l'ancienne de côté."); return
	if vr: vr.recentrer()
	_remettre(); hud.fermer(); joue = true; heros.relever(); heros.bloque = false; _aller_region(Etat.pos.x); heros.global_position = Etat.pos + Vector3.UP * 0.2; pivot = heros.global_position; if Etat.fait("nilwen"): nilwen.rejoindre(heros.global_position + Vector3(1.2, 0, 0.8), false)
	Sons.musique(_air()); if Etat.souci == "secours": hud.toast("La sauvegarde était abîmée : te voilà un tout petit peu plus tôt.")
func garder() -> bool: # faux si l'ecriture a rate
	if not joue or intro: return true
	Etat.pos = heros.sur if avant.monde == 0 else avant.retour
	if Etat.sauver(): return true
	hud.toast("Impossible d'enregistrer : le disque est peut-être plein."); return false
func pause() -> void: if joue and hud.ecran == "" and not voyage: get_tree().paused = true; hud.ouvrir("pause")
func fermer() -> void: perdre = false; hud.fermer(); get_tree().paused = false
func _aller_region(x: float) -> void: monde.attendre(Regions.de(x)); ambiance.profil(Regions.de(x), true)
func rendre_vole(e: Variant) -> void:
	if e is Ennemi and e.vivant: e.restituer()
var perdre := false # deuxieme demande : on quitte meme sans sauver
func quitter_titre() -> void:
	vivants().map(rendre_vole); garder(); if not Etat.finir() and not perdre: perdre = true; hud.toast("La partie n'a pas pu être enregistrée. Choisis encore pour quitter quand même."); return
	perdre = false; fermer(); _remettre(); titre()
func _notification(q: int) -> void: if q == NOTIFICATION_WM_CLOSE_REQUEST or q == NOTIFICATION_APPLICATION_PAUSED: vivants().map(rendre_vole); garder(); Etat.finir()
func jouer_vr() -> void:
	if OS.create_instance(["--xr-mode", "on"]) > 0: get_tree().quit()
	else: hud.avertir("Le mode VR n'a pas pu démarrer.\n\nVérifie que le casque est relié au PC, puis réessaie.")
func _air() -> String:
	if avant.monde != 0: return "avant" if avant.monde == 1 else "encre"
	if Temples.ici(heros.global_position): return temples.air()
	if Blanc.chez(heros.global_position): return blanc.air()
	if Ciel.ici(heros.global_position): return ciel.air()
	if Cote.ici(heros.global_position): return cote.air()
	if Lune.ici(heros.global_position): return lune.air()
	if Steppe.ici(heros.global_position): return steppe.air()
	if Bazar.ici(heros.global_position): return bazar.air()
	if heros.global_position.x < -46.0: return sylve.air()
	if Etat.fait("r_appel") and Vector2(heros.global_position.x - Royaume.C0.x, heros.global_position.z - Royaume.C0.z).length() < (17.0 if Sons.morceau == "royaume" else 13.0): return "royaume"
	var z := heros.global_position.z; return "temple" if z < -41 else ("aubeclaire" if z < 17 and z > -12 else "prairie")
func _lutte() -> String: # chaque region se bat a sa facon
	var p := heros.global_position; if avant.monde != 0 or Lune.ici(p): return "combat_lune"
	return "combat_blanc" if Blanc.chez(p) else "combat_ciel" if Ciel.ici(p) else "combat_cote" if Cote.ici(p) else "combat_steppe" if Steppe.ici(p) else "combat_bazar" if Bazar.ici(p) else "combat_mines" if Mines.ici(p) else "combat_foret" if p.x < -46.0 else "combat"
# ------------------------------------------------------------------ combats
var nature := ""; var touches: Array = []; var phare: Node3D   # le geste de Haru en cours, ce qu'il vient de toucher, la lanterne a proteger
func astuce(id: String, s: String) -> void: if hud.toast_t <= 0.0 and not Etat.fait("astuce_" + id): Etat.faire("astuce_" + id); hud.toast(s)
func blesser_lanterne(f: float) -> void:
	if not combat.has("lanterne"): return
	combat.lum -= f; Fx.eclair(self, phare.global_position + Vector3.UP * 1.2, Color("#ffb84a"), 0.8); Sons.jouer("clang", phare.global_position, 0.6); secouer(0.1); if combat.lum <= 0.0: _rater()
func _rater() -> void: # la lanterne s'eteint : la faille se referme, on pourra recommencer
	var f: Dictionary = combat.get("faille", {}); combat.erase("lanterne"); Fx.gerbe(self, phare.global_position + Vector3.UP, Color("#5a3aa8"), 30, 5.0, 0.12); Sons.jouer("ko", phare.global_position); for e in ennemis.duplicate(): if is_instance_valid(e) and e is Ennemi and e.camp.is_empty(): e.partir()
	tirs.vider(); jetons = 0; if not f.is_empty(): f.t = 6.0
	arene = []; combat = {}; rideau.visible = false; Sons.musique(_air()); hud.toast("La lanterne s'est éteinte. La faille va se rouvrir : retente ta chance.")
func scinder(e: Ennemi) -> void: # un gros encrier devient deux gouttes
	for k: float in [-0.7, 0.7]:
		var n := Ennemi.new(); n.jeu = self; n.genre = e.q0.scinde; n.rang = e.rang; n.niv = e.niv; n.camp = e.camp; n.position = e.global_position + Vector3(k, 0.1, 0); n.process_mode = PROCESS_MODE_PAUSABLE; add_child(n); ennemis.append(n); n.fache = true; if not e.camp.is_empty(): camps.etat[e.camp.id].la.append(n)
func vivants() -> Array: return ennemis.filter(func(e: Node3D) -> bool: return is_instance_valid(e) and e.vivant and e.mode != "dort")
func plus_proche(p: Vector3, r: float, vers: Vector3) -> Node3D:
	var m: Node3D = null; var b := 1e9
	for e: Node3D in vivants():
		if e is Ennemi and (e.cache or e.mode == "couche"): continue
		var d: Vector3 = (e.centre() - p) * Vector3(1, 0, 1); var l: float = d.length() - e.large; var s := l + (d.normalized().angle_to(vers) * 1.6 if vers != Vector3.ZERO else 0.0)
		if l < r and s < b: b = s; m = e
	return m
func frapper(p: Vector3, vers: Vector3, r: float, a: float, f: float, gros: bool) -> int:
	var n := tirs.parer(p, vers, r, a); touches = []; if nature != "" or p.distance_to(heros.global_position) < 0.5: objets.frapper(p, vers, r, a)
	for e: Node3D in vivants():
		var d: Vector3 = (e.global_position - p) * Vector3(1, 0, 1); var l: float = d.length() - e.large - (0.6 if not e is Ennemi else 0.0)
		if l < r and (d.normalized().angle_to(vers) < a or l < 0.5) and absf(e.global_position.y - p.y) < 2.2: touches.append(e); e.recevoir(f, p, gros); n += 1
	return n
func croissant(p: Vector3, v: Vector3, f: float, seconde := false) -> void:
	if Etat.rang("e3") > 0 and not seconde: plus_tard(0.2, func() -> void: croissant(p, v, f * 0.6, true))
	var n := Node3D.new(); add_child(n); n.global_position = p; n.rotation.y = atan2(v.x, v.z); Fx.arc_lame(n, Color("#7fe6ff"), -1.2, 1.2, 0, 0, 1.3, 1.1); var deja := []; var w := n.create_tween()
	w.tween_method(func(k: float) -> void:
		n.global_position = p + v * k * 13.0; objets.frapper(n.global_position + v * 0.6, v, 1.5, 3.2)
		for e: Node3D in vivants():
			if not deja.has(e) and Vector2(e.global_position.x - n.global_position.x - v.x, e.global_position.z - n.global_position.z - v.z).length() < 1.5 + e.large: deja.append(e); e.recevoir(f, p, true), 0.0, 1.0, 0.7)
	w.tween_callback(n.queue_free)
func fleche(p: Vector3, c: Node3D, f: float, genre := "fleche") -> void:
	var m := Modele.creer("fleche" if genre == "fleche" else "eclat", false); if genre != "fleche": m.scale = Vector3.ONE * 0.7
	add_child(m); m.global_position = p; var id := c.get_instance_id(); var w := m.create_tween() # par numero : la cible peut disparaitre en route
	w.tween_method(func(k: float) -> void:
		var c2: Node3D = instance_from_id(id); if c2 == null: return
		var q := p.lerp(c2.centre(), k); if q.distance_to(m.global_position) > 0.01: m.look_at(m.global_position - (q - m.global_position)); m.global_position = q, 0.0, 1.0, maxf(0.08, p.distance_to(c.centre()) / 24.0))
	w.tween_callback(func() -> void:
		var c2: Node3D = instance_from_id(id); m.queue_free()
		if c2 and c2.vivant:
			c2.recevoir(f, p, false); if genre == "fleche" and Etat.rang("n2") > 0: Etat.magie = minf(Etat.magie_max(), Etat.magie + 1.0)
			if genre == "fleche" and Etat.rang("n7") > 0 and c2 is Ennemi and c2.vivant and randf() < 0.25: c2.englue = maxf(c2.englue, 2.5); Fx.gerbe(self, c2.centre(), Chose.COULEURS.collant, 10, 2.0, 0.08))
func patiente(s: float) -> bool: # vrai si l'on joue encore a la meme partie apres ce temps
	var s0 := seance; await get_tree().create_timer(s, false).timeout; return joue and s0 == seance
func plus_tard(s: float, f: Callable) -> void: # une suite, a moins que la partie n'ait change entre-temps
	var s0 := seance; get_tree().create_timer(s, false).timeout.connect(func() -> void: if s0 == seance: f.call())
func naitre(g: String, p: Vector3, niv := 0, vie := 1.0) -> void: var e := Ennemi.new(); e.jeu = self; e.genre = g; e.rang = int(combat.rang) + 2 if combat.has("rang") else 0; e.niv = niv if niv > 0 else int(combat.get("niv", 1)); e.solide = vie; e.position = Vector3(p.x, monde.sol(p.x, p.z) + 0.1, p.z); e.process_mode = PROCESS_MODE_PAUSABLE; add_child(e); ennemis.append(e)
func appeler_encriers(p: Vector3) -> void: if vivants().size() < 4: naitre("encrier", p + Vector3(4, 0, 2)); naitre("encrier", p + Vector3(-4, 0, 2))
func vaincu(e: Node3D) -> void:
	if e is Sentinelle: _sceau(); return
	if e is Ronce: sylve.sceau(); return
	if e is SansNom: lune.felure.sceau(); return
	if e is GrandCiseau: ciel.reliure.sceau(); return
	if e is LaRature: blanc.plumes.sceau(); return
	if e is Maree: cote.abysse.sceau(); return
	if e is Commissaire: bazar.reserve.sceau(); return
	if e is Tonnerre: steppe.sceau(); return
	if e is RoiGivre: fourneau.sceau(); return
	ennemis.erase(e); semer_eclats(e.centre(), int(e.q0.get("eclats", {"encrier": 1, "souchard": 4}.get(e.sorte, 2))) + (1 if Etat.equip.charme == "grelot" else 0) + Etat.rang("n8")); heros.victoire(); _xp(prime(e)); quetes.tue(e.genre); if Etat.rang("l5") > 0: Etat.vie = minf(Etat.vie_max(), Etat.vie + 6)
	if Etat.a(e.q0.butin) == 0 or randf() < 0.6 + (0.3 if Etat.rang("n4") > 0 else 0.0): Etat.ajouter(e.q0.butin)
	if not e.camp.is_empty(): camps.mort(e); return
	if e.genre == "pilier" and combat.has("piliers") and not vivants().any(func(o: Node3D) -> bool: return o is Ennemi and o.genre == "pilier"): # le dernier pilier tombe, tout s'efface
		for o in ennemis.duplicate(): if is_instance_valid(o) and o is Ennemi and o.camp.is_empty(): o.partir()
	if combat.is_empty() or combat.id in CHEFS or vivants().any(func(o: Node3D) -> bool: return o is Ennemi and o.camp.is_empty()): return
	combat.i += 1
	if combat.i < combat.vagues.size():
		if combat.has("lanterne"): Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * 0.35); Fx.onde(self, combat.lanterne + Vector3.UP * 0.2, 6.0, Color("#ffd27a"), 0.9); Sons.jouer("ronde", combat.lanterne, 0.7); hud.toast("La lanterne te réchauffe.") # entre deux vagues, elle soigne celui qui la garde
		var s0 := seance; get_tree().create_timer(0.9, false).timeout.connect(func() -> void: if s0 == seance: _vague()); return
	var id: String = combat.id; if combat.has("faille"): _fermer_faille(combat)
	else: Etat.faire(id)
	var s1 := seance; choc(0.0, 0.1); create_tween().tween_method(func(f: float) -> void: rideau.set_instance_shader_parameter("force", f), 1.0, 0.0, 0.6); get_tree().create_timer(0.7, false).timeout.connect(func() -> void:
		if s1 != seance: return
		arene = []; rideau.visible = false; combat = {}; Sons.musique(_air()); Sons.jouer("resolu", heros.global_position); garder(); _apres(id))
func prime(e: Ennemi) -> int: # une creature bien plus faible que Haru n'apprend plus grand-chose
	var k := 1.0 + 0.22 * (e.niv - 1); var d := Etat.niveau - e.niv; if not e.camp.is_empty(): k *= [1.0, 1.0, 1.0, 0.65, 0.4, 0.2][clampi(d, 0, 5)] * (1.0 + 0.12 * clampi(-d, 0, 5))
	return maxi(1, roundi(float(e.q0.xp) * k))
func _xp(n: int) -> void:
	if Etat.equip.charme == "politesse": n = roundi(n * 1.15)
	lumi.apprendre(n)
	Fx.chiffre(self, heros.global_position + Vector3.UP * 2.0, "+%d exp." % n, Color("#8ff6ff"), 0.75)
	if Etat.gagner(n): hud.banniere("NIVEAU %d" % Etat.niveau); hud.toast("Vie, force et magie augmentent. Une page blanche de plus !"); Sons.jouer("niveau", heros.global_position); Fx.onde(self, heros.global_position, 3.0, Color("#ffe08a"), 0.8); Fx.gerbe(self, heros.global_position + Vector3.UP, Color("#ffe08a"), 30, 6, 0.08, 0.9)
func _lancer_combat(c: Dictionary) -> void:
	camps.vider(); combat = {"id": c.id, "vagues": c.vagues, "i": 0, "c": c.c, "niv": c.get("niv", 1)}; if c.has("faille"): combat.rang = c.rang; combat.faille = c.faille
	for k: String in ["piliers", "duel"]: if c.has(k): combat[k] = true
	if c.has("lanterne"): combat.lum0 = 190.0 * (1.24 + 0.12 * c.get("rang", 0)) * (0.9 + 0.1 * combat.niv); combat.lum = combat.lum0; combat.lanterne = Vector3(c.c.x, monde.sol(c.c.x, c.c.z), c.c.z); phare.position = combat.lanterne
	_clore(c.c, c.r); Sons.musique(_lutte()); _vague(); if not c.id in CHEFS: objets.arene(c.c, c.r)
	if Etat.fait("c_prairie") and not combat.id in CHEFS and not combat.has("piliers") and not combat.has("lanterne"): # une lecon par combat, tant qu'il en reste
		for l: String in (["contre"] if combat.has("duel") else ["envol", "contre", "plonge", "tour"]): if not Etat.fait("lecon_" + l): Etat.faire("lecon_" + l); hud.aide(l); break
func _clore(c: Vector3, r: float) -> void:
	arene = [c, r]
	if Etat.equip.charme == "aiguille": heros.gagner_unisson(50.0)
	rideau.visible = true; rideau.position = c + Vector3.UP * 1.2; rideau.scale = Vector3(r, 3.4, r); rideau.set_instance_shader_parameter("force", 0.0); create_tween().tween_method(func(f: float) -> void: rideau.set_instance_shader_parameter("force", f), 0.0, 1.0, 0.6)
func _vague() -> void:
	if combat.is_empty() or combat.id in CHEFS: return
	var v: Array = combat.vagues[combat.i]; var c: Vector3 = combat.c
	var tour_: bool = combat.has("piliers") or combat.has("lanterne") or v.size() > 5
	for i in v.size(): var a := PI + (i - (v.size() - 1) / 2.0) * (0.8 if not tour_ else TAU / v.size()); naitre(v[i], c + Vector3(sin(a), 0, cos(a)) * (5.0 if not tour_ else minf(7.0, arene[1] - 1.6)))
func _apres(id: String) -> void:
	match id:
		"c_prairie": hud.dire([["haru", "J'ai... vraiment fait ça ?"], ["nilwen", "Pas mal, pour quelqu'un tombé d'un livre. Ramasse les éclats de lune : ils serviront à rebâtir Aubeclaire."], ["nilwen", "Le chemin est bouché par ce gros rocher. Il pèse trop pour nous... mais regarde ce pissenlit géant. Que lis-tu dessus ?"]])
		"c_gobelins": hud.dire([["pik", "Par mes oreilles ! Les masques d'encre sont cassés ! Mes cousins sont libres !"], ["nilwen", "Un gobelin. Bien sûr. Qu'as-tu volé, cette fois ?"], ["pik", "Rien du tout ! On accuse toujours les gobelins. C'est l'Encre qui nous met ces masques, madame l'elfe."], ["haru", "Il dit vrai. Son Essence brille : HONNÊTE. Viens à Aubeclaire, Pik. Il y a de la place."], ["pik", "...Personne ne m'avait jamais invité nulle part. J'y monte ma boutique ! Et méfiez-vous du Temple des Poids, au nord : son gardien ne dort que d'un œil."]], func() -> void: Etat.faire("pik"); pnj.pik.jouer("joie"); await get_tree().create_timer(1.2, false).timeout; Fx.gerbe(self, pnj.pik.global_position + Vector3.UP * 0.6, Color("#efe6cf"), 18, 3, 0.12); batis["etal"] = monde.poser("etal", 3.0, 8.0, -1.35); monde.boite(Vector3(3.0, 0.6, 8.0), Vector3(2.7, 1.2, 1.2), -1.35); pnj.pik.position = Vector3(1.8, 0, 7.6); pnj.pik.rotation.y = -1.4; pnj.pik.jouer("repos"); garder())
		"c_canal": hud.toast("Une balance géante... Le plateau de droite mène à la terrasse.")
		"l_toile_c", "l_parvis_c", "f_hall": lune.apres(id)
		"p_bois_c", "p_parvis_c": blanc.apres(id)
		"v_parvis_c", "v_vent_c", "v_r_hall", "v_r_fond": ciel.apres(id)
		"w_greve_c", "w_parvis_c", "w_hall", "w_fond": cote.apres(id)
		_: sylve.apres(id)
func defaite() -> void:
	var s0 := seance; var bois: bool = heros.global_position.x < -46.0 and not Bazar.ici(heros.global_position) and not Lune.ici(heros.global_position) and not Cote.ici(heros.global_position) and not Ciel.ici(heros.global_position) and not Blanc.chez(heros.global_position); Sons.jouer("ko", heros.global_position); await get_tree().create_timer(1.6).timeout
	if s0 != seance: return # la partie a ete quittee entre-temps
	hud.fondu(1.0); await get_tree().create_timer(0.7).timeout
	if s0 != seance: return
	var g: bool = combat.get("id", "") == "gardien"; camps.vider(); tirs.vider(); for e in ennemis: if is_instance_valid(e) and e != gardien and not e is Ronce and not e is RoiGivre: rendre_vole(e); e.queue_free()
	if combat.get("id", "") == "ronce": sylve.naitre()
	if combat.get("id", "") == "roi": fourneau.naitre()
	if combat.get("id", "") == "commissaire": bazar.reserve.naitre()
	if combat.get("id", "") == "vieux": steppe.naitre()
	if combat.get("id", "") == "sorel": lune.felure.naitre()
	if combat.get("id", "") == "grand_ciseau": ciel.reliure.naitre()
	if combat.get("id", "") == "la_rature": blanc.plumes.naitre()
	if combat.get("id", "") == "maree": cote.abysse.naitre()
	if combat.get("id", "") == "point": royaume.siege.rate()
	ennemis.clear(); croquis.vider(); jetons = 0; combat = {}; arene = []; rideau.visible = false; Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max()
	if g: gardien.queue_free(); gardien = Sentinelle.new(); gardien.jeu = self; gardien.process_mode = PROCESS_MODE_PAUSABLE; gardien.position = Vector3(12, 4, -114); add_child(gardien); heros.global_position = Vector3(12, 4.2, -92.6)
	elif Temples.ici(heros.global_position): heros.global_position = temples.refuge()
	elif bois: heros.global_position = sylve.refuge()
	elif Blanc.chez(heros.global_position): heros.global_position = blanc.refuge()
	elif Ciel.ici(heros.global_position): heros.global_position = ciel.refuge()
	elif Cote.ici(heros.global_position): heros.global_position = cote.refuge()
	elif Lune.ici(heros.global_position): heros.global_position = lune.refuge()
	elif Steppe.ici(heros.global_position): heros.global_position = steppe.refuge()
	elif Bazar.ici(heros.global_position): heros.global_position = bazar.refuge()
	else: var z := heros.global_position.z; heros.global_position = Vector3(1, 0.3, 50) if z > 30 else (Vector3(5, 0.3, -11) if z > -45 else Vector3(12, 0.3, -72))
	pivot = heros.global_position; heros.relever(); nilwen.rejoindre(heros.global_position + Vector3(1.2, 0, 0.6), false); Sons.musique(_air()); hud.fondu(0.0); hud.toast("Nilwen t'a tiré de là. On recommence, sans rien perdre."); garder()
func noyade() -> void:
	if noye: return
	var s0 := seance; noye = true; var v := heros.global_position.x > 650.0; if v: fil.vider_choses()
	Sons.jouer("souffle" if v else "plouf", heros.global_position); Fx.gerbe(self, Vector3(heros.global_position.x, heros.global_position.y if v else monde.eau(heros.global_position), heros.global_position.z), Color("#d9f8ff"), 24, 6, 0.12); heros.bloque = true; heros.velocity = Vector3.ZERO; hud.fondu(1.0); await get_tree().create_timer(0.45).timeout
	if s0 != seance: return
	heros.global_position = heros.sur + Vector3.UP * 0.2; heros.velocity = Vector3.ZERO; pivot = heros.global_position; Etat.vie = maxf(1, Etat.vie - (5 if Etat.equip.charme != "bouee_rouge" else 0)); Etat.magie = minf(Etat.magie_max(), Etat.magie + (15 if Etat.equip.charme == "bouee_rouge" else 0)); heros.bloque = false; noye = false; hud.fondu(0.0)
func choc(d: float, s: float) -> void:
	if vr: vr.vibrer(s)
	gel = maxf(gel, d); secousse = maxf(secousse, s)
func secouer(s: float) -> void: secousse = maxf(secousse, s)
func ralenti() -> void:
	if vr or auto: return
	Engine.time_scale = 0.35; await get_tree().create_timer(0.45, true, false, true).timeout; Engine.time_scale = 1.0
# ------------------------------------------------------------------ essences
func cibles() -> Array:
	var L: Array = []
	if Etat.courante() == "encore": # ce mot ne regarde que les modeles : sans modele, il dessine
		for c in choses: if c.actif and not c.hors and c.visible and c.prend("encore") and c.global_position.distance_to(heros.global_position) < (5.5 if heros.e.vise == null else 9.0): L.append(c)
		return L
	for c in choses: if c.actif and not c.hors and not c is Echo: L.append(c)
	for c in vivants(): L.append(c)
	for id: String in lumi.nids: if lumi.nids[id].cible(): L.append(lumi.nids[id])
	return L
func chercher_cible() -> Node3D: # ce que l'Essence toucherait
	var m: Node3D = null; var b := 1e9; var o := heros.global_position + Vector3.UP * 0.8; var la: float = lacet if vr == null else vr.regard(); var vers := Vector3(-sin(la), 0, -cos(la)); var regarde := heros.devant()
	for c: Node3D in cibles():
		var p: Vector3 = c.centre(); var d := p - o; var l := d.length(); if l > 15.0: continue
		var s := 0.0; var refus: float = 2.5 if c is Chose and not c.prend(Etat.courante()) else 0.0
		if heros.e.vise != null: # au laser : ecart au rayon
			var q: Vector3 = p - heros.e.vise[0]; var k: float = q.dot(heros.e.vise[1]); if k < 0: continue
			s = (q - heros.e.vise[1] * k).length() - (c.rayon if c is Chose else 0.8 + c.large) + refus * 0.2; if s > 1.2: continue
		else:
			var pl := d * Vector3(1, 0, 1); var porte: bool = c is Chose and c.porte_heros(); var glace: bool = porte and c.essence == "froid"; var sous := porte and not glace; var a := pl.angle_to(vers); var a2 := pl.angle_to(regarde); if minf(a, a2) > 1.1 and l > 2.6 and not sous: continue
			s = l * 0.35 + minf(a, a2 + 0.25) * 4.0 - (6.0 if sous else 0.0) + refus + (6.0 if glace else 0.0) # la glace qui nous porte passe apres le reste
		if s < b: b = s; m = c
	return m
func sceller() -> void:
	if Etat.courante() == "encore":
		if visee == null: croquis.dessiner(); return
		var m: Chose = visee; heros.geste_sceller(m.global_position); Fx.gerbe(self, m.centre(), Chose.COULEURS.encore, 24, 4.0, 0.09, 0.9); croquis.retenir(m.modele); return
	if visee == null: Sons.jouer("non", heros.global_position); hud.toast("Rien à portée pour poser une Essence."); return
	var c := visee; var e := Etat.courante(); heros.geste_sceller(c.global_position)
	if c is Chose and c.essence == e: c.sceller(""); posees.erase(c); return
	var o := heros.global_position + Vector3.UP * 1.0; var g := Node3D.new(); add_child(g); g.global_position = o; var l := Label3D.new(); l.text = Chose.NOMS[e]; l.font_size = 64; l.pixel_size = 0.005; l.modulate = Chose.COULEURS[e]; l.outline_size = 18; l.outline_modulate = Color(0.1, 0.05, 0.2); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; g.add_child(l); Sons.jouer("magie", o); var w := g.create_tween(); var id := c.get_instance_id()
	w.tween_method(func(k: float) -> void: var c2: Node3D = instance_from_id(id); if c2: g.global_position = o.lerp(c2.centre(), k) + Vector3.UP * sin(PI * k) * 0.8, 0.0, 1.0, clampf(o.distance_to(c.centre()) / 22.0, 0.10, 0.5))
	w.tween_callback(func() -> void:
		g.queue_free(); var c2: Node3D = instance_from_id(id); if c2 == null: return
		c2.sceller(e); if not Etat.fait("a_scelle"): Etat.faire("a_scelle")
		if c2 is Chose and c2.essence == e:
			posees.erase(c2); posees.append(c2)
			while posees.size() > Etat.sceaux(): posees.pop_front().sceller(""))
func appui_dalle(c: Chose) -> float: return 0.17 + dalle_y if c.genre == "caisse" and Vector2(c.position.x - dalle.position.x, c.position.z - dalle.position.z).length() < 1.45 else 0.0
func _mecanismes(dt: float) -> void:
	var cc: Chose = choses[1]; var sur := Vector2(cc.position.x - dalle.position.x, cc.position.z - dalle.position.z).length() < 1.1; var h := heros.global_position; var dessus := Vector2(h.x - dalle.position.x, h.z - dalle.position.z).length() < 1.2 and h.y < 0.6; var but := -0.13 if sur and cc.essence == "lourd" else (-0.04 if (sur and cc.essence == "") or dessus else 0.0); dalle_y = move_toward(dalle_y, but, dt * 0.35); dalle.position.y = dalle_y
	if sur and cc.essence == "" and not Etat.fait("dalle_dit"): Etat.faire("dalle_dit"); hud.toast("La dalle bouge à peine. Cette caisse est bien trop légère...")
	if dalle_y < -0.12 and not Etat.fait("porte"): Etat.faire("porte"); Sons.jouer("dalle", dalle.position); Sons.jouer("porte", porte.position); porte_col.set_deferred("disabled", true); porte.create_tween().tween_property(porte, "position:y", -4.6, 1.6).set_trans(Tween.TRANS_QUAD); secouer(0.12); plus_tard(1.0, func() -> void: Sons.jouer("resolu", heros.global_position); garder())
	# la balance : lourd > moi > leger
	var pd := plateaux[1].global_position; var moi := Vector2(h.x - pd.x, h.z - pd.z).length() < 1.75 and absf(h.y - pd.y) < 0.5 and heros.is_on_floor(); var g: float = {"leger": 0.0, "lourd": 3.0}.get(poids.essence, 1.0); var ba := asin(1.95 / 4.5) * clampf(g - (1.0 if moi else 0.0), -1, 1); angle = move_toward(angle, ba, dt * 0.24); fleau.rotation.z = angle
	if poids.essence == "leger" and h.z < -80 and h.y < 1 and not Etat.fait("balance_dit"): Etat.faire("balance_dit"); hud.toast("Nilwen : « À niveau ! La pierre, à droite, ferait une bonne marche. »")
	for k in 2: var s := -1.0 if k == 0 else 1.0; plateaux[k].position = Vector3(12 + s * 4.5 * cos(angle), 2.05 + s * 4.5 * sin(angle) * (1.1 if s * angle > 0 else 1.0), -88.1)
	poids.position = Vector3(12 - 4.5 * cos(angle), 2.05 - 4.5 * sin(angle) + 0.72 + (0.5 + 0.08 * sin(t * 2) if poids.essence == "leger" else 0.0), -88.1)
func bouche(p: Vector3) -> bool: # Nilwen ne traverse ni la porte ni le rocher
	return lune.bouche(p) or steppe.bouche(p) or bazar.reserve.bouche(p) or sylve.bouche(p) or mines.bouche(p) or (not Etat.fait("porte") and absf(p.z + 60.4) < 1.0) or (choses[0].essence != "leger" and Vector2(p.x - 1, p.z - 25).length() < 2.4)
# ------------------------------------------------------------------ histoire
func _apprendre(e: String, L: Array) -> void: hud.dire(L, func() -> void: Etat.essences.append(e); Etat.choisi = Etat.essences.size() - 1; Etat.change.emit(); Sons.jouer("apprendre", heros.global_position); hud.banniere("ESSENCE APPRISE : " + Chose.NOMS[e]); Fx.gerbe(self, heros.global_position + Vector3.UP, Chose.COULEURS[e], 40, 6, 0.09, 1.0); hud.aide("sceller"); garder())
func _lire_leger() -> void: _apprendre("leger", [["haru", "Le mot est là, juste sous les graines... LÉGER."], ["nilwen", "Tu peux le poser sur autre chose ! Vise le rocher. Et essaie donc sur un ennemi, à l'occasion."]])
func _lire_lourd() -> void: _apprendre("lourd", [["haru", "Forgée par les anciens nains... LOURD."], ["nilwen", "Tu ne peux tenir que deux Essences posées à la fois. La troisième efface la plus ancienne."]])
func _parler_dagna() -> void:
	if not Etat.fait("lumignons"): _arrivee(); return
	if lune.dagna() or mines.forge() or quetes.parler("dagna"): return
	var L := [["dagna", "Une forge sans toit, c'est juste un feu de camp prétentieux. Il me faut 8 éclats de lune."]] if not Etat.fait("bati_forge") else [["dagna", "Ha ! Elle ronfle, ma forge. J'ai affûté ta lame : tu m'en diras des nouvelles."]]
	if Etat.fait("sceau"): L = [["dagna", "Un nain, une elfe, un gobelin et un gamin d'un autre monde... Drôle de royaume. Il me plaît."]]
	hud.dire(L, func() -> void: if Etat.fait("bati_forge"): hud.ouvrir("etabli:forge"))
func _parler_pik() -> void:
	if bazar.pik(): return
	if Etat.fait("pik") and quetes.parler("pik"): return
	hud.dire([["pik", "Bienvenue chez Pik ! J'achète, je vends, je ne vole plus."]] if Etat.fait("pik_vu") else [["pik", "Bienvenue chez Pik ! Des potions, un manteau, et un grelot porte-bonheur. Je rachète aussi tes trouvailles."], ["pik", "Un conseil gratuit : un gobelin qui flotte ne peut pas frapper. LÉGER, puis un coup lourd. Boum."]] if Etat.fait("pik") else [["pik", "Pas un bruit... Mes cousins portent des masques d'encre. Ils ne savent plus qui ils sont !"]], func() -> void: if Etat.fait("pik"): Etat.faire("pik_vu"); hud.ouvrir("etabli:pik"))
func _arrivee() -> void: hud.dire([["nilwen", "Voilà Aubeclaire. Enfin... ce qu'il en reste."], ["dagna", "Une elfe qui ramène un gamin sans barbe. On est sauvés, tiens."], ["nilwen", "Dagna. Toujours aussi aimable. Il sait lire les Essences."], ["dagna", "...Répète ? Alors écoute, petit. Rapporte des éclats de lune et je te rebâtis ce village, clou par clou."], ["dagna", "Et prends ces trois-là : des Lumignons. Ils traînaient dans ma soupe. Ils soignent, il paraît."]], func() -> void: Etat.faire("lumignons"); Etat.faire("aubeclaire"); for i in 3: esprits[i].visible = true; esprits[i].global_position = pnj.dagna.global_position + Vector3.UP; Sons.jouer("ronde", heros.global_position); hud.banniere("AUBECLAIRE"); hud.aide("lumignons"); garder())
func _sceau() -> void:
	Etat.faire("sceau"); Etat.ajouter("coeur"); Etat.ajouter("page"); for e in vivants(): if e is Ennemi: e.recevoir(999, e.global_position, true)
	_xp(120); semer_eclats(gardien.centre(), 12); arene = []; rideau.visible = false; combat = {}; Sons.musique("aubeclaire"); if not await patiente(2.6): return
	hud.dire([["nilwen", "Il s'éteint... Haru, la lune ! La fêlure se referme !"], ["haru", "Un peu seulement. Il y a encore des pages arrachées, là-haut. Et une voix."], ["???", "Relieur... Rends-moi... mon nom."], ["nilwen", "Tu as entendu quoi ? Tu es tout pâle."], ["haru", "Rien. Rentrons à Aubeclaire. Les autres vont vouloir fêter ça."]], func() -> void: _lune(); garder(); hud.fondu(1.0); await get_tree().create_timer(0.8).timeout; heros.global_position = Vector3(-4, 0.2, 8); pivot = heros.global_position; lacet = 0.0; nilwen.rejoindre(Vector3(-2.6, 0, 7), false); pnj.dagna.jouer("joie"); if pnj.pik.visible: pnj.pik.jouer("joie"); hud.fondu(0.0); Sons.jouer("niveau", heros.global_position); hud.ouvrir("fin"); garder())
func objectif() -> String:
	if not Etat.fait("epee"): return ""
	if atelier.actif: return atelier.objectif()
	if avant.monde == 2 or avant.monde == 1 and quetes.suivie != "lettre": return avant.objectif()
	if Temples.ici(heros.global_position): return temples.objectif()
	if quetes.suivie != "": return quetes.ou()
	return histoire_principale()
func histoire_principale() -> String:
	if avant.monde == 1: return avant.objectif()
	if Steppe.ici(heros.global_position) and not Etat.fait("t_fete"): return steppe.objectif()
	if royaume.guerre.actif: return "Vague %d sur %d" % [royaume.guerre.vague + 1, royaume.guerre.q().vagues.size()]
	if Blanc.chez(heros.global_position) or Etat.fait("v_fin") and not Etat.fait("p_fin"): return blanc.objectif()
	if Ciel.ici(heros.global_position) or Etat.fait("y_fete") and not Etat.fait("v_fin"): return ciel.objectif()
	if Etat.fait("w_lettre") and not Cote.ici(heros.global_position): return royaume.objectif()
	if Cote.ici(heros.global_position) or Etat.fait("l_fin"): return cote.objectif()
	if Lune.ici(heros.global_position) or Etat.fait("b_fin"): return lune.objectif()
	if Bazar.ici(heros.global_position) and Etat.fait("m_fin"): return bazar.objectif()
	if Etat.fait("aubeclaire") and (heros.global_position.x < -46.0 or Etat.fait("sceau")): return sylve.objectif()
	if not Etat.fait("c_prairie"): return "Suis le chemin avec Nilwen"
	if not Etat.essences.has("leger"): return "Lis l'Essence du pissenlit géant"
	if not Etat.fait("aubeclaire"): return "Passe le rocher et rejoins Aubeclaire" if heros.global_position.z > 21 else "Parle à Dagna, la forgeronne"
	if not Etat.fait("c_gobelins"): return "Va au nord, vers la clairière des gobelins"
	if not Etat.fait("porte"): return "Temple des Poids : ouvre la porte de pierre"
	if heros.global_position.z > -71: return "Traverse le canal"
	if heros.global_position.z > -91: return "Monte sur la terrasse avec la balance"
	return "Réveille la Sentinelle, et bats-la"
func but() -> Vector3: # ou va la fleche de la boussole
	if atelier.actif: return Atelier.CENTRE
	if avant.monde == 2 or avant.monde == 1 and quetes.suivie != "lettre": return avant.but()
	if Temples.ici(heros.global_position): return temples.but()
	if quetes.suivie != "": return quetes.but()
	if avant.monde == 1: return avant.but()
	if Steppe.ici(heros.global_position) and not Etat.fait("t_fete"): return steppe.but()
	if royaume.guerre.actif: return royaume.guerre.but()
	if Blanc.chez(heros.global_position) or Etat.fait("v_fin") and not Etat.fait("p_fin"): return blanc.but()
	if Ciel.ici(heros.global_position) or Etat.fait("y_fete") and not Etat.fait("v_fin"): return ciel.but()
	if Etat.fait("w_lettre") and not Cote.ici(heros.global_position): return royaume.but()
	if Cote.ici(heros.global_position) or Etat.fait("l_fin"): return cote.but()
	if Lune.ici(heros.global_position) or Etat.fait("b_fin"): return lune.but()
	if Bazar.ici(heros.global_position) and Etat.fait("m_fin"): return bazar.but()
	if Etat.fait("aubeclaire") and (heros.global_position.x < -46.0 or Etat.fait("sceau")): return sylve.but()
	var o := objectif()
	if not Etat.fait("c_prairie"): return Vector3(4, 0, 36)
	if not Etat.essences.has("leger"): return Vector3(5.6, 0, 29.5)
	if not Etat.fait("aubeclaire"): return pnj.dagna.global_position
	if not Etat.fait("c_gobelins"): return Vector3(12, 0, -26)
	if not Etat.fait("porte"): return Vector3(15, 0, -53)
	return Vector3(12, 0, -72) if o.begins_with("Trav") else (Vector3(16.5, 0, -88) if o.begins_with("Monte") else Vector3(12, 4, -112))
func _histoire() -> void:
	var p := heros.global_position
	if arene.is_empty() and heros.mode != "ko" and not heros.bloque and hud.lignes.is_empty():
		if Temples.ici(p): temples.histoire(p); return
		if avant.histoire(p) or blanc.histoire(p) or ciel.histoire(p) or royaume.histoire(p) or cote.histoire(p) or lune.histoire(p) or bazar.histoire(p) or steppe.histoire(p): return
		if Steppe.ici(p) or Bazar.ici(p) or Lune.ici(p) or Cote.ici(p) or Ciel.ici(p) or Blanc.chez(p): Sons.musique(_air()); return
		if p.x < -20.0:
			if sylve.histoire(p): return
			Sons.musique(_air()); return
		for c: Dictionary in COMBATS:
			if not Etat.fait(c.id) and p.distance_to(c.c) < c.r - 0.6 and p.z < c.z:
				if c.id == "c_prairie": hud.dire([["nilwen", "Des encriers ! Des gouttes d'Encre qui ont pris vie. Reste en mouvement, et frappe !"]], func() -> void: _lancer_combat(c); hud.aide("combat"))
				else: _lancer_combat(c)
				return
		if not Etat.fait("lumignons") and p.distance_to(pnj.dagna.global_position) < 6.0: _arrivee(); return
		if not Etat.fait("sceau") and p.z < -100.0 and p.y > 3.0: combat = {"id": "gardien"}; _clore(Vector3(12, 4, -110), 14.0); ennemis.append(gardien); gardien.reveil(); Sons.musique("gardien"); hud.banniere("LA SENTINELLE"); secouer(0.3); garder(); return
		if not Etat.fait("rocher_dit") and Etat.essences.has("leger") and p.z < 22: Etat.faire("rocher_dit"); Sons.jouer("resolu", p); garder()
		if Etat.fait("carnet_dit") and not Etat.fait("maitrises_dit") and Etat.rang("l5") + Etat.rang("e5") + Etat.rang("c5") + Etat.rang("n5") > 0: Etat.faire("maitrises_dit"); hud.toast("Un second feuillet s'ouvre dans ton carnet, à l'Évolution : les maîtrises.")
		if not Etat.fait("carnet_dit") and Etat.fait("lumignons") and Etat.points() > 0: Etat.faire("carnet_dit"); hud.dire([["haru", "Mon carnet... Il a une page blanche de plus. Et elle brille !"], ["nilwen", "Un Relieur grandit en écrivant. Chaque niveau te donne une page : la Lame, l'Essence, le Cœur ou les Liens. À toi de choisir ce que tu deviens."]], func() -> void: hud.aide("carnet"); garder()); return
		if not Etat.fait("faille_dit") and failles.any(func(f: Dictionary) -> bool: return f.n.visible and p.distance_to(f.n.position) < 9.0): Etat.faire("faille_dit"); hud.dire([["nilwen", "Une faille d'encre ! Si on la referme, elle se rouvrira plus tard, plus forte. Mais ce qu'elle a volé, elle le rend."]]); return
		Sons.musique(_air())
func semer_eclats(p: Vector3, n: int) -> void:
	for i in n: var m := Modele.creer("eclat", false); add_child(m); m.global_position = p; var a := randf() * TAU; m.set_meta("v", Vector3(cos(a) * randf_range(1.5, 3.5), randf_range(4, 6.5), sin(a) * randf_range(1.5, 3.5))); m.set_meta("t", 0.0); eclats.append(m)
func _eclats(dt: float) -> void:
	for m: Node3D in eclats.duplicate():
		var v: Vector3 = m.get_meta("v"); var a: float = m.get_meta("t") + dt; m.set_meta("t", a); var d := heros.global_position + Vector3.UP * 0.7 - m.global_position
		if a > 0.9 and (d.length() < 6.0 or a > 4.0): v = d.normalized() * minf(16.0, 5.0 + (a - 0.9) * 12.0)
		else:
			v.y -= 14 * dt; var s := monde.sol(m.global_position.x, m.global_position.z) + 0.3
			if m.global_position.y < s and v.y < 0: v = Vector3(v.x * 0.5, -v.y * 0.4, v.z * 0.5); m.global_position.y = s
		m.set_meta("v", v); m.global_position += v * dt; m.rotation.y += dt * 4
		if a > 0.5 and d.length() < 0.7: eclats.erase(m); m.queue_free(); Etat.eclats += 1; Etat.change.emit(); Sons.jouer("eclat", heros.global_position, 0.6); Fx.gerbe(self, heros.global_position + Vector3.UP * 0.9, Color("#fff3a8"), 6, 2.5, 0.05)
# ------------------------------------------------------------------ chaque image
func _process(dt: float) -> void:
	t += dt
	if Engine.time_scale < 0.1 or gel > 0.0:
		gel -= dt / maxf(Engine.time_scale, 0.01); if not auto and vr == null: Engine.time_scale = 0.05 if gel > 0.0 else 1.0
	if roue.tenu >= 0.0 and (not joue or cine or hud.ecran != "" or not hud.lignes.is_empty() or heros.mode == "ko" or heros.bloque or voyage or get_tree().paused or royaume.guerre.actif): roue.fermer(false)
	if roue.ouverte: Engine.time_scale = Roue.LENT
	secousse = move_toward(secousse, 0.0, dt * 0.9)
	if vr == null: _commandes(dt)
	if get_tree().paused: _camera(dt); return
	_interactions(); lumi.bouger(dt)
	if joue: visee = chercher_cible() if not Etat.essences.is_empty() and hud.lignes.is_empty() else null
	marque.visible = visee != null and joue
	if marque.visible: var c := visee; var r: float = c.rayon if c is Chose else 0.75 + c.large; marque.global_position = c.global_position - Vector3.UP * ((c.demi.y if c is Chose else 0.0) - 0.07); marque.scale = Vector3(r, 1, r) * (1 + 0.05 * sin(t * 5)); marque.set_instance_shader_parameter("couleur", Color(Chose.COULEURS[Etat.courante()], 0.95))
	_sursis(); if joue: _camera(dt)
	elif cine == null: _camera_titre()
func _physics_process(dt: float) -> void:
	if get_tree().paused: return
	libre_t += dt; if cine == null: monde.voir(heros.global_position); if joue and not voyage: ambiance.profil(avant.profil(heros.global_position.x))
	_mecanismes(dt); sylve.mecanismes(dt); mines.mecanismes(dt); avant.mecanismes(dt); bazar.mecanismes(dt); steppe.mecanismes(dt); lune.mecanismes(dt); cote.mecanismes(dt); ciel.mecanismes(dt); blanc.mecanismes(dt); temples.mecanismes(dt); royaume.mecanismes(dt); _eclats(dt); _vivre(dt); if joue: _histoire()
func _interactions() -> void:
	proche = {}; var b := 1e9
	if not joue or not hud.lignes.is_empty(): return
	if not arene.is_empty(): proche = steppe.cornes if steppe.cornes.si.call() and heros.global_position.distance_to(steppe.cornes.p) < steppe.cornes.r else objets.a_portee(); if not proche.is_empty() and heros.e.prendre("agir"): proche.f.call()
	if not arene.is_empty(): return
	quetes.marquer()
	for i in inter:
		if int(i.get("m", 0)) != avant.monde: continue
		var p: Vector3 = pnj[i.qui].global_position if i.has("qui") else i.p; var d := heros.global_position.distance_to(p); if d < i.r and d < b and i.si.call(): b = d; proche = i
	if proche.is_empty(): proche = objets.a_portee()
	if proche.has("faille"): proche.txt = "Refermer la faille d'encre (rang %d)" % (int(Etat.rangs.get(proche.faille.id, 0)) + 1)
	if not proche.is_empty() and heros.e.prendre("agir"):
		if proche.has("qui"): pnj[proche.qui].rotation.y = atan2(heros.global_position.x - pnj[proche.qui].position.x, heros.global_position.z - pnj[proche.qui].position.z)
		proche.f.call()
func _commandes(dt: float) -> void:
	var c := Vector2(Input.get_axis("cx-", "cx+"), Input.get_axis("cy-", "cy+")); var menu: bool = hud.ecran != ""
	if c.length() > 0.1 or Input.get_vector("jx-", "jx+", "jy-", "jy+").length() > 0.2: manette = true
	var veut := Input.MOUSE_MODE_CAPTURED if (joue or cine) and not menu and not auto else Input.MOUSE_MODE_VISIBLE; if Input.mouse_mode != veut and not auto: Input.mouse_mode = veut
	if auto: return
	if cine: heros.e.dir = Vector2.ZERO; if Input.is_action_just_pressed("valide") or Input.is_action_just_pressed("pause") or Input.is_action_just_pressed("coup"): cine.passer(); return
	if menu: hud.stick(Input.get_vector("jx-", "jx+", "jy-", "jy+"), dt); menus(); return
	if not hud.lignes.is_empty():
		if Input.is_action_just_pressed("valide") or Input.is_action_just_pressed("coup"): hud.suite()
		heros.e.dir = Vector2.ZERO; return
	if not joue: return
	if choisir_mot(dt) or raccourcis(): return
	lacet -= c.x * 2.8 * dt; tangage = clampf(tangage - c.y * 1.8 * dt, -1.15, 0.25)
	var d := Input.get_vector("ga", "dr", "av", "ar") + Input.get_vector("jx-", "jx+", "jy-", "jy+"); commun(d.limit_length(1).rotated(-lacet))
func menus() -> void: # croix, clavier et boutons ; le stick passe par hud.stick
	heros.e.dir = Vector2.ZERO
	if Input.is_action_just_pressed("haut"): hud.nav2(Vector2.UP)
	if Input.is_action_just_pressed("bas"): hud.nav2(Vector2.DOWN)
	if Carnet.est(hud.ecran):
		if Input.is_action_just_pressed("gauche"): hud.nav2(Vector2.LEFT)
		if Input.is_action_just_pressed("droite"): hud.nav2(Vector2.RIGHT)
		if Input.is_action_just_pressed("changer"): hud.carnet.tourner(-1)
		if Input.is_action_just_pressed("sceller"): hud.carnet.tourner(1)
		if Input.is_action_just_pressed("carnet") or (Input.is_action_just_pressed("carte") and not manette): fermer(); return
	if Input.is_action_just_pressed("valide"): hud.valider()
	elif (Input.is_action_just_pressed("pause") or Input.is_action_just_pressed("retour")) and joue: fermer()
func choisir_mot(dt: float) -> bool: # la roue des Essences prend toutes les commandes tant qu'elle est ouverte
	var g := Input.get_vector("jx-", "jx+", "jy-", "jy+"); var d := Input.get_vector("cx-", "cx+", "cy-", "cy+")
	return tourne_roue(roue.suivre(Input.is_action_pressed("changer"), Input.is_action_just_pressed("changer"), d if d.length() > g.length() else g, dt), Input.is_action_just_pressed("esquive") or Input.is_action_just_pressed("pause"))
func tourne_roue(la: bool, annule: bool) -> bool:
	if not la: return false
	heros.e.dir = Vector2.ZERO; heros.e.tenir_saut = false; if annule: roue.fermer(false)
	return true
func _sursis() -> void: # quand un sceau de plus effacerait le plus ancien, on montre lequel
	var c: Node3D = null
	if joue and not hud.ecran != "" and hud.lignes.is_empty():
		if Etat.courante() == "encore":
			if visee == null and not Etat.croquis.is_empty(): c = croquis.condamne(Etat.croquis[Etat.trait_ % Etat.croquis.size()])
		elif visee is Chose and visee.essence == "" and posees.size() >= Etat.sceaux(): c = posees[0]
	sursis.visible = is_instance_valid(c) and c != visee
	if sursis.visible: sursis.global_position = c.centre() + Vector3.UP * ((c.demi.y if c is Chose else 0.5) + 0.55 + 0.06 * sin(t * 6.0))
func raccourcis() -> bool:
	if Input.is_action_just_pressed("pause"): pause(); return true
	if Input.is_action_just_pressed("carnet"): carnet("sac" if not Etat.a_ecrire() else "arbre"); return true
	if Input.is_action_just_pressed("carte"): carnet("carte"); return true
	if Input.is_action_just_pressed("monde"): avant.changer(); return true
	if Input.is_action_just_pressed("potion") and not consommer("rosee") and not consommer("pain"): Sons.jouer("non", heros.global_position); hud.toast("Plus de Rosée de lune : cuisine-en à l'auberge, ou vois Pik." if Etat.a("rosee") == 0 else "Ta vie est déjà pleine.")
	return false
func commun(d: Vector2) -> void:
	heros.e.dir = d; heros.e.tenir_saut = Input.is_action_pressed("saut")
	for n in ["saut", "coup", "lourd", "esquive", "sceller", "croissant", "lumignons", "agir"]:
		if Input.is_action_just_pressed(n): heros.e.coup("agir" if n == "saut" and manette and not proche.is_empty() else n)
func _input(ev: InputEvent) -> void:
	if ev is InputEventKey or ev is InputEventMouseButton: manette = false
	elif ev is InputEventJoypadButton: manette = true
	if vr or auto: return
	if ev is InputEventMouseMotion and roue.ouverte: roue.glisser(ev.relative); return
	if ev is InputEventMouseMotion:
		if joue and hud.ecran == "" and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: lacet -= ev.relative.x * 0.0026 * Etat.reglages.souris; tangage = clampf(tangage - ev.relative.y * 0.0022 * Etat.reglages.souris, -1.15, 0.25)
		elif hud.ecran != "" and hud.survol(hud.get_local_mouse_position()): hud.carnet.main = false
	if ev is InputEventMouseButton and ev.pressed:
		if hud.ecran != "" and ev.button_index == MOUSE_BUTTON_LEFT:
			if hud.survol(hud.get_local_mouse_position()): hud.valider()
		elif joue and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: Etat.tourner(1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
func _camera(dt: float) -> void:
	if cam == null or not joue: return
	var h := heros.global_position; pivot = Vector3(lerpf(pivot.x, h.x, 1 - exp(-14 * dt)), lerpf(pivot.y, h.y, 1 - exp(-7 * dt)), lerpf(pivot.z, h.z, 1 - exp(-14 * dt))); var but_r := 6.0
	if not arene.is_empty(): but_r = 7.4 if not combat.get("id", "") in CHEFS else 9.4
	if not hud.lignes.is_empty(): but_r = 4.4
	decale = lerpf(decale, 0.35 if hud.lignes.is_empty() else 1.25, 1 - exp(-4 * dt)); recul = lerpf(recul, but_r, 1 - exp(-2.5 * dt)); var p := pivot + Vector3.UP * 1.35; var b := Basis(Vector3.UP, lacet) * Basis(Vector3.RIGHT, tangage); var ar := b.z; var q := PhysicsRayQueryParameters3D.create(p, p + ar * (recul + 0.3), 1); var r := get_world_3d().direct_space_state.intersect_ray(q); var l := recul if r.is_empty() else maxf(0.9, p.distance_to(r.position) - 0.3)
	if h.x < -300.0: # dans l'arbre, on ne recule pas dans l'ecorce
		var k := 0.0
		while k < l and monde.zone(p.x + ar.x * k + b.x.x * decale, p.z + ar.z * k + b.x.z * decale).x < -0.55: k += 0.1
		l = minf(l, k)
	recul_vu = l if l < recul_vu else lerpf(recul_vu, l, 1 - exp(-3 * dt)); var s := secousse * secousse * 0.6; cam.global_transform = Transform3D(b, p + ar * recul_vu + b.x * decale + Vector3(randf_range(-s, s), randf_range(-s, s), 0)); heros.corps.visible = recul_vu > 0.95
func _camera_titre() -> void:
	if cam == null: return
	var a := 0.25 + 0.08 * sin(t * 0.13); cam.look_at_from_position(Vector3(-1.5, 1.5, 12) + Vector3(sin(a) * 4.6 - 1.4, 0.1, cos(a) * 4.6), Vector3(-3.1, 1.9, 8.6))
