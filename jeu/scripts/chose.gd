class_name Chose extends AnimatableBody3D
# Une chose qui accepte une Essence. Genres : rocher, caisse (se pousse), radeau (traverse le canal), poids (plateau de la balance), souche (ne bouge pas), masse (tombe sur un levier), contrepoids (pend au treuil)
const NOMS := {"leger": "LÉGER", "lourd": "LOURD", "rebond": "REBOND", "brulant": "BRÛLANT", "collant": "COLLANT", "froid": "FROID", "lie": "LIÉ", "encore": "ENCORE"}; const COULEURS := {"leger": Color("#7ff0ff"), "lourd": Color("#ff9c3a"), "rebond": Color("#ff7ac0"), "brulant": Color("#ff5a2a"), "collant": Color("#b9e34a"), "froid": Color("#8fb8ff"), "lie": Color("#c9a2ff"), "encore": Color("#ffd76a")}; const REBOND := 17.0
var plane := false # un vent la porte au-dessus des fosses
var modele := "" # ENCORE : ce que cette chose apprend au carnet de croquis
var jeu; var genre := "caisse"; var id := ""; var essence := ""; var depart := Vector3.ZERO; var but := Vector3.ZERO; var demi := Vector3(0.67, 0.67, 0.67); var rayon := 1.4; var t := 0.0; var corps: Node3D; var vy := 0.0; var pousse := Vector3.ZERO; var bornes := Rect2(); var va := 0.0; var attend := 0.0; var secoue := 0.0; var ecrase := 0.0; var libre_y: Callable; signal pose_fort
var grand := 4.8; var plonge := false; var lieu := "" # une ile : son cote, si elle passe sous l'encre, la borne qui la tient
var plomb := 0; var etage := Vector2.ZERO; var file_t := 0.0 # une balance : ce qu'elle porte, son plus bas et son plus haut
var cousu := false; var buts := {}; var tient := false; var amarre := false; var neuf := true # LIE : un coussin cousu ; une ile et ses places, selon la borne ou va le fil
var vent := Vector3.ZERO; var actif := true; var fonte := 0.0; var pret: Callable; var boite: CollisionShape3D; signal pris   # fonte : 1 = glace fondue ou caisse brulee
# COLLANT : la chose s'attache a une prise (ou a une tache d'ambre) et la suit. L'hote mene, l'autre garde son ecart
var hote: Chose = null; var ancre := false; var ecart := Vector3.ZERO; var glu: Chose = null; var prises: Array = []; var ambres: Array = []; var zones: Array = []; var perdu := 0.0; var hors := false; var cage := false; var forme := "caisse"; var plein := true; var porteur: Chose = null; var seul := ""; var chauffe: Callable; const MENE := ["wagonnet", "nacelle", "manege", "rocher"]
func tenu() -> bool: return hote != null or ancre
func touche_a(c: Chose) -> bool: var d := (c.position - position).abs() - demi - c.demi; return maxf(d.x, d.z) < 0.35 and d.y < 0.35
func prend(e: String) -> bool: # ce mot-la lui fait-il quelque chose ?
	if e == "encore": return modele != "" and not Etat.croquis.has(modele)
	if seul != "": return e == seul
	if genre == "geyser": return e == "froid" or e == "brulant" and essence == "froid"
	if genre == "remous": return e == "froid" or e == "brulant" and essence == "froid"
	if e == "froid": return false
	if e == "lie": return cousu or genre in ["ile", "borne", "plateau"]
	if cousu or genre in ["ile", "borne", "plateau"]: return false
	if genre in ["source", "chaudiere", "tuyere", "glace", "gel", "croute", "brasero", "lampe"]: return e == "brulant"
	if genre == "estrade": return e == "collant"
	return not (genre in ["pilon", "nacelle"] and e in ["rebond", "brulant", "collant"]) and not (e == "brulant" and chauffe.is_valid())
func stable() -> bool: return porteur == null or porteur.essence == "collant" # sur le manege, tant qu'il tourne, rien ne rebondit droit
func _heurte(q: Vector3, L: Array) -> bool: # une caisse n'entre pas dans une autre
	for c: Chose in jeu.choses: if c.genre == "caisse" and c.visible and not L.has(c) and c.porteur == null and absf(c.position.x - q.x) < demi.x + c.demi.x and absf(c.position.z - q.z) < demi.z + c.demi.z and absf(c.position.y - q.y) < 1.2 and (c.position - q).length() < (c.position - position).length(): return true
	return false
func poids() -> int: return {"leger": 0, "lourd": 3}.get(essence, 1)
func bloc() -> Array: # tout ce qui tient ensemble
	var m: Chose = hote if hote != null else self; var L := [m]
	for c: Chose in jeu.choses: if c.hote == m: L.append(c)
	return L
func _decoller() -> void:
	if not tenu(): return
	hote = null; ancre = false; glu = null; process_physics_priority = 0; sync_to_physics = genre in ["radeau", "wagonnet", "nacelle"]; vy = 0.0; attend = 0.0; Sons.jouer("decolle", global_position); Fx.gerbe(jeu, global_position, COULEURS.collant, 10, 3.0)
func _coller() -> void: # cherche ce qui la touche
	for a: Vector3 in ambres:
		var d := (a - position).abs() - demi
		if maxf(maxf(d.x, d.z), d.y) < 0.35: ancre = true; ecart = position; glu = self; _colle(self); return
	for c: Chose in jeu.choses:
		if c == self or not c.actif or c.essence == "brulant" or not (prises.has(c) or c.prises.has(self)) or not touche_a(c): continue
		var s: Chose = self; var m: Chose = c
		if genre in MENE and not c.genre in MENE: s = c; m = self
		if s.tenu() or m.hote == s: continue
		if m.hote != null: m = m.hote
		s.hote = m; s.ecart = s.position - m.position; s.glu = self; _colle(s); return
func _colle(s: Chose) -> void: s.vy = 0.0; s.process_physics_priority = 1; s.sync_to_physics = true; Sons.jouer("colle", global_position); Fx.gerbe(jeu, global_position, COULEURS.collant, 14, 2.5, 0.08); secoue = 0.2; if not Etat.fait("colle_dit"): Etat.faire("colle_dit"); jeu.hud.toast("COLLANT : la chose s'attache à ce qu'elle touche, et le suit.")
func _ready() -> void:
	sync_to_physics = genre in ["radeau", "wagonnet", "nacelle", "ile", "plateau"]; collision_layer = 1 | 8; collision_mask = 0; corps = Modele.creer("rocher" if genre in ["rocher", "poids", "masse", "contrepoids"] else {"souche": "souche", "glace": "glacon", "croute": "croute", "enseigne": "enseigne", "manege": "manege", "brasero": "brasero", "wagonnet": "wagonnet", "gel": "bloc_glace", "lampe": "lampe_naine", "source": "source_vapeur", "chaudiere": "chaudiere", "tuyere": "tuyere", "pilon": "pilon", "nacelle": "nacelle", "miroir": "miroir_lune", "remous": "remous", "geyser": "geyser", "ile": "ile_page" if forme == "caisse" else forme, "borne": "borne_fil"}.get(genre, forme)); add_child(corps); var c := CollisionShape3D.new(); _forme.call_deferred()
	if genre == "rocher": corps.scale = Vector3.ONE * 1.35; var s := BoxShape3D.new(); s.size = Vector3(5.2, 3.0, 2.4); c.shape = s; demi = Vector3.ONE * 1.5; rayon = 2.6
	elif genre == "souche": corps.position.y = -0.5; var s := CylinderShape3D.new(); s.radius = 0.86; s.height = 1.0; c.shape = s; demi = Vector3(0.86, 0.5, 0.86); rayon = 1.5
	elif genre in ["glace", "croute"]: corps.position.y = -1.7; var s := BoxShape3D.new(); s.size = Vector3(5.0, 5.0, 1.5); c.shape = s; demi = Vector3(1.6, 1.6, 1.6); rayon = 2.4
	elif genre == "brasero": corps.position.y = -0.55; var s := CylinderShape3D.new(); s.radius = 0.55; s.height = 1.1; c.shape = s; demi = Vector3(0.55, 0.55, 0.55); rayon = 1.2
	elif genre == "gel": corps.position.y = -0.05; corps.scale = Vector3(1.05, 0.62, 1.32); var s := BoxShape3D.new(); s.size = Vector3(1.7, 1.1, 2.1); c.shape = s; demi = Vector3(0.85, 0.5, 0.85); rayon = 1.7
	elif genre == "lampe": corps.position.y = -0.8; var s := CylinderShape3D.new(); s.radius = 0.22; s.height = 1.6; c.shape = s; demi = Vector3(0.4, 0.8, 0.4); rayon = 1.0
	elif genre == "source": var s := CylinderShape3D.new(); s.radius = 0.8; s.height = 0.1; c.shape = s; c.position.y = 0.02; demi = Vector3(0.8, 0.15, 0.8); rayon = 1.5; _jet()
	elif genre == "chaudiere": corps.position.y = -0.75; var s := CylinderShape3D.new(); s.radius = 0.8; s.height = 1.5; c.shape = s; demi = Vector3(0.8, 0.7, 0.8); rayon = 1.5
	elif genre == "tuyere": corps.position.y = -0.7; var s := BoxShape3D.new(); s.size = Vector3(1.5, 1.6, 2.4); c.shape = s; demi = Vector3(1.0, 0.7, 0.75); rayon = 1.7
	elif genre == "pilon": var s := BoxShape3D.new(); s.size = Vector3(1.7, 1.4, 1.5); c.shape = s; demi = Vector3(0.85, 0.7, 0.85); rayon = 1.7
	elif genre == "nacelle": var s := BoxShape3D.new(); s.size = Vector3(2.6, 0.24, 2.6); c.shape = s; demi = Vector3(1.3, 0.12, 1.3); rayon = 1.9
	elif genre == "wagonnet": var s := BoxShape3D.new(); s.size = Vector3(1.5, 1.2, 1.95); c.shape = s; c.position.y = -0.05; demi = Vector3(0.85, 0.55, 0.85); rayon = 1.7
	elif genre == "manege": corps.position.y = 0.02; var s := CylinderShape3D.new(); s.radius = 0.35; s.height = 4.0; c.shape = s; demi = Vector3(0.4, 1.6, 0.4); rayon = 1.8
	elif genre == "remous": var s := CylinderShape3D.new(); s.radius = 1.5; s.height = 0.6; c.shape = s; c.position.y = GLACE_H - 0.3; c.disabled = true; demi = Vector3(1.3, GLACE_H, 1.3); rayon = 1.7; glacon = Modele.creer("glacon_mer"); glacon.position.y = GLACE_H; glacon.visible = false; add_child(glacon)
	elif genre == "geyser": var s := CylinderShape3D.new(); s.radius = 0.92; s.height = 1.0; c.shape = s; c.disabled = true; demi = Vector3(0.9, 0.8, 0.9); rayon = 1.6; _colonne()
	elif genre == "ile": var s := BoxShape3D.new(); s.size = Vector3(grand, 1.0, grand); c.shape = s; c.position.y = -0.5; demi = Vector3(grand / 2, 0.05, grand / 2); rayon = grand * 0.58
	elif genre == "plateau":
		var s := CylinderShape3D.new(); s.radius = 1.42; s.height = 0.26; c.shape = s; c.position.y = -0.01; demi = Vector3(1.2, 0.12, 1.2); rayon = 1.9
		if plomb > 0: var c2 := CollisionShape3D.new(); var s2 := CylinderShape3D.new(); s2.radius = 0.75; s2.height = 1.1; c2.shape = s2; c2.position.y = 0.6; add_child(c2)
	elif genre == "borne": var s := CylinderShape3D.new(); s.radius = 0.5; s.height = 1.4; c.shape = s; c.position.y = 0.7; demi = Vector3(0.5, 0.7, 0.5); rayon = 1.3
	elif genre == "miroir": corps.position.y = -1.4; var s := BoxShape3D.new(); s.size = Vector3(2.2, 2.8, 0.5); c.shape = s; demi = Vector3(1.1, 1.4, 0.3); rayon = 1.6
	elif genre == "enseigne": var s := BoxShape3D.new(); s.size = Vector3(3.2, 0.9, 0.3); c.shape = s; demi = Vector3(1.6, 0.6, 0.4); rayon = 1.9
	elif genre in ["poids", "masse", "contrepoids"]: corps.scale = Vector3.ONE * 0.62; var s := SphereShape3D.new(); s.radius = 0.8; c.shape = s; demi = Vector3.ONE * 0.75; rayon = 1.3
	else: var s := BoxShape3D.new(); s.size = demi * 2.0; c.shape = s
	if genre == "radeau": corps.scale = Vector3(1.7, 0.75, 1.7); (c.shape as BoxShape3D).size = Vector3(2.3, 1.0, 2.3); demi = Vector3(1.15, 0.5, 1.15); rayon = 1.8
	add_child(c); boite = c; depart = position; if not libre_y.is_valid(): libre_y = func() -> float: return depart.y
var taille := Vector3.ONE; const HAUT_JET := 8.0; var jet: MeshInstance3D; var souffle := 0.0
func _jet() -> void: # la colonne de vapeur
	jet = MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.95; y.bottom_radius = 0.55; y.height = HAUT_JET; y.radial_segments = 16; y.rings = 1; y.cap_top = false; y.cap_bottom = false; jet.mesh = y; jet.position.y = HAUT_JET / 2; jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ma.albedo_color = Color(0.93, 0.97, 1.0, 0.30); ma.cull_mode = BaseMaterial3D.CULL_DISABLED; jet.material_override = ma; jet.visible = false; add_child(jet)
func _vapeur(dt: float) -> void: # BRULANT : elle souleve Haru jusqu'en haut
	jet.visible = essence == "brulant"; if not jet.visible: return
	jet.scale = Vector3(1.0 + 0.08 * sin(t * 13.0), minf(1.0, jet.scale.y + dt * 2.0) if t > 0.0 else 1.0, 1.0 + 0.08 * cos(t * 11.0)); if cage: jet.scale.y = minf(jet.scale.y, 0.36)
	jet.position.y = HAUT_JET / 2 * jet.scale.y; souffle -= dt
	if souffle <= 0.0: souffle = 0.22; Fx.gerbe(jeu, global_position + Vector3.UP * 0.4, Color("#f2fbff"), 6, 7.0, 0.22, 0.8, -1.0); Sons.jouer("souffle", global_position, 0.35)
	var h: Heros = jeu.heros; var d := h.global_position - global_position; var haut := HAUT_JET - 0.3
	if not cage and Vector2(d.x, d.z).length() < 1.25 and d.y > -0.6 and d.y < haut + 0.6 and not h.bloque: h.velocity.y = clampf((haut - d.y) * 4.0, -1.0, 8.5) + 27.0 * dt; h.air = 0.0
func _fumer(dt: float, o: Vector3) -> void:
	souffle -= dt; if souffle <= 0.0: souffle = 0.35; Fx.gerbe(jeu, global_position + o, Color("#f2fbff"), 6, 3.0, 0.2, 0.7, 1.0); Sons.jouer("souffle", global_position, 0.22)
func _forme() -> void: taille = corps.scale
func centre() -> Vector3: return global_position + Vector3.UP * (0.7 if genre == "borne" else 0.35 if genre == "ile" else 0.0)
func renaitre() -> void: # selon ce qui est deja fait
	if genre == "ile": amarre = tient and Etat.fait(id); lieu = ""; neuf = true
	fonte = 1.0 if genre in ["glace", "gel", "croute"] and Etat.fait(id) else 0.0; _presence(fonte < 1.0); if genre in ["brasero", "lampe", "chaudiere", "tuyere"]: corps.find_child("flamme", true, false).visible = Etat.fait(id)
func _presence(la: bool) -> void: actif = la and not (genre in ["brasero", "lampe"] and Etat.fait(id) or genre == "ile" and amarre); visible = la; boite.set_deferred("disabled", not la)
func _refus(s: String) -> void: Sons.jouer("non", global_position); jeu.hud.toast(s); secoue = 0.3
func _consumer() -> void: # la glace fond pour de bon ; la caisse brule, puis revient a sa place
	actif = false; Fx.gerbe(jeu, global_position + Vector3.UP * demi.y, COULEURS.brulant, 24, 4.5); var w := create_tween(); w.tween_property(self, "fonte", 1.0, 1.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); w.tween_callback(func() -> void: if not actif: _presence(false))
	if genre == "caisse": Sons.jouer("flamme", global_position); get_tree().create_timer(5.0, false).timeout.connect(func() -> void: if not actif: sceller_doux(); jeu.posees.erase(self); position = depart; vy = 0.0; fonte = 0.0; _presence(true); Fx.gerbe(jeu, depart, Color("#efe6cf"), 14, 3))
func revenir() -> void: # la cloche : retour au depart, meme pour ce qui roule
	jeu.posees.erase(self); sceller_doux(); vy = 0.0; attend = 0.0; if position.distance_to(depart) < 0.3: return
	Fx.gerbe(jeu, global_position, Color("#efe6cf"), 16, 3.0); sync_to_physics = false; position = depart; Fx.gerbe(jeu, global_position, Color("#efe6cf"), 16, 3.0); await get_tree().physics_frame; await get_tree().physics_frame; if not tenu(): sync_to_physics = genre in ["radeau", "wagonnet", "nacelle"]
func sceller(e: String) -> void:
	if e == "encore": _refus("Ce n'est pas un modèle : son trait ne brille pas."); return
	if genre == "remous": _geler(e); return
	if genre == "geyser": _figer(e); return
	if e == "froid": _refus("La glace du miroir se couvre de buée. Ce mot-là ne tient pas sur toi." if genre == "miroir" else "Un peu de givre, et rien de plus. FROID ne parle qu'à l'eau."); return
	if e == "lie" and not prend(e): _refus("Le fil glisse sur le miroir." if genre == "miroir" else "Le fil n'accroche pas ici. LIÉ parle aux choses du ciel, et aux ennemis."); return
	if e != "" and e != "lie" and (cousu or genre in ["ile", "borne", "plateau"]): _refus("Ce mot glisse entre les coutures. Il lui faudrait un fil."); return
	if genre == "miroir": # le mot revient sur celui qui se regarde ; le meme mot s'efface
		if e != "": ecrase = 0.4; jeu.heros.porter_mot("" if jeu.heros.mot == e else e)
		return
	if genre == "vieille" and e != "": # elle n'obeit qu'au vent de l'Avant
		var fait := "a_caisse" if id == "vieille" else "f_caisse"
		if jeu.avant.monde != 1: _refus("Cinquante ans d'encre sèche la collent au sol. Elle ne bougera plus." if fait == "f_caisse" and not Etat.fait(fait) else "Le bois est pris dans la glace depuis des années. Elle ne bougera plus." if not Etat.fait(fait) else "Elle est là depuis cinquante ans. Elle y est bien."); return
		if e != "leger" or Etat.fait(fait): _refus("Pas besoin de la secouer davantage." if e == "leger" else "Dans l'Avant, ce mot-là ne lui dit rien. Essaie LÉGER."); return
		var d: Vector3 = global_position - jeu.heros.global_position; vent = Vector3(signf(d.x), 0, 0) if absf(d.x) > absf(d.z) else Vector3(0, 0, signf(d.z)); if not Etat.fait("vent_dit"): Etat.faire("vent_dit"); jeu.hud.toast("Dans l'Avant, LÉGER appelle le vent : il souffle droit devant toi.")
	if seul != "" and not e in ["", seul]: _refus("Elle est engluée de vieille colle. Seul COLLANT lui parle encore."); return
	if genre == "estrade" and not e in ["", "collant"]: _refus("Ce lot est vissé au sol."); return
	if e == "collant" and genre in ["source", "chaudiere", "tuyere", "pilon", "brasero", "lampe"]: _refus("Trop chaud : la glu coule."); return
	if e == "collant" and genre in ["glace", "gel"]: _refus("Ça glisse. La glu ne prend pas sur la glace."); return
	if genre == "source" and not e in ["", "brulant"]: _refus("La source dort sous la glace. Il lui faudrait de la chaleur."); return
	if genre in ["chaudiere", "tuyere"] and not e in ["", "brulant"]: _refus("Elle ne demande qu'à chauffer."); return
	if genre == "pilon" and e in ["rebond", "brulant"]: _refus("L'acier rougit, et rien ne bouge." if e == "brulant" else "Trop massif pour rebondir."); return
	if genre == "nacelle" and e in ["rebond", "brulant"]: _refus("Le bois est trempé : il fume, sans prendre." if e == "brulant" else "Le plancher grince, sans plus."); return
	if genre in ["glace", "gel", "croute", "brasero", "lampe"] and e != "":
		if e != "brulant": _refus("L'encre sèche boit ce mot sans bouger." if genre == "croute" else "La glace ne retient pas ce mot." if genre in ["glace", "gel", "croute"] else "Il n'attend que du feu."); return
		if genre in ["glace", "gel", "croute"]: _consumer()
		else: corps.find_child("flamme", true, false).visible = true; actif = false
		pris.emit(); return
	if genre == "wagonnet" and pret.is_valid() and not pret.call(): _refus("Ses roues sont prises dans le givre."); return
	if essence == "lie" and e != "lie": jeu.fil.lacher(self)
	essence = e; attend = 0.0; Modele.param(corps, "teinte", Color(COULEURS[e], 0.55) if e != "" else Color(0, 0, 0, 0)); Sons.jouer("sceau" if e != "" else "effacer", global_position)
	if e != "": Fx.gerbe(jeu, global_position + Vector3.UP * demi.y, COULEURS[e], 16, 3.5)
	if e == "lie": jeu.fil.nouer(self)
	if genre in ["chaudiere", "tuyere"]: corps.find_child("flamme", true, false).visible = e == "brulant"; if e == "brulant": Sons.jouer("flamme", global_position)
	if e == "brulant" and genre == "caisse": _consumer()
# FROID : un remous porte une galette de glace, tant que le mot tient. S'il suit un courant, la galette avance avec lui
var glacon: Node3D; var route: Array = []; var allure := 1.6; var etape := 1; const GLACE_H := 0.34
func suivre(L: Array, v := 1.6) -> void: route = L; allure = v; etape = 1 % maxi(1, L.size()); position = L[0]; sync_to_physics = true
func gele() -> bool: return genre == "remous" and essence == "froid"
func _geler(e: String) -> void:
	if not e in ["", "froid"]:
		if e == "brulant" and gele(): jeu.posees.erase(self); _geler(""); Fx.gerbe(jeu, global_position + Vector3.UP * 0.4, Color("#f2fbff"), 20, 4.0, 0.2, 0.8, 1.0); return
		_refus("Le mot coule. Sur l'eau, seul le FROID tient debout."); return
	if e == essence: return
	essence = e; boite.set_deferred("disabled", e == ""); corps.visible = e == ""; var w := create_tween(); glacon.visible = true
	if e != "": glacon.scale = Vector3(0.1, 0.4, 0.1); w.tween_property(glacon, "scale", Vector3.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sons.jouer("gel", global_position); Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#e6fbff"), 24, 4.5, 0.10, 0.8); Fx.onde(jeu, global_position + Vector3.UP * 0.1, 2.4, COULEURS.froid, 0.4)
	else: w.tween_property(glacon, "scale", Vector3(0.6, 0.05, 0.6), 0.18); w.tween_callback(func() -> void: if not gele(): glacon.visible = false); Sons.jouer("fonte", global_position, 0.6); Fx.gerbe(jeu, global_position, Color("#d9f8ff"), 14, 3.0)
func _derive(dt: float) -> void: # la position ne s'ecrit qu'une fois par pas : le corps est synchronise a la physique
	t += dt; corps.rotation.y = t * 0.9; secoue = maxf(0, secoue - dt); var q := position; if niveau.is_valid(): q.y = float(niveau.call())
	if route.size() > 1 and not (arrete.is_valid() and arrete.call(self)):
		var c: Vector3 = route[etape]; c.y = q.y; q = q.move_toward(c, allure * dt)
		if q.distance_to(c) < 0.02: etape = (etape + 1) % route.size()
	if q != position: position = q
var niveau: Callable; var arrete: Callable   # l'eau qui monte et qui descend ; un obstacle sur la route
# un geyser monte et retombe. FROID le fige a la hauteur ou il se trouve : une marche de glace
var pic := 3.6; var rythme := 1.0; var haute := 0.3; var eau: MeshInstance3D; var glacee: Node3D; var brule := 0.0
func _colonne() -> void:
	eau = MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.92; y.bottom_radius = 0.66; y.height = 1.0; y.radial_segments = 18; y.rings = 1; eau.mesh = y; eau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ma.albedo_color = Color(0.72, 0.95, 1.0, 0.62); eau.material_override = ma; add_child(eau)
	glacee = Modele.creer("colonne_glace"); glacee.visible = false; add_child(glacee)
func _figer(e: String) -> void:
	if not e in ["", "froid"]:
		if e == "brulant" and essence == "froid": jeu.posees.erase(self); _figer(""); return
		_refus("Le mot part avec la vapeur. Il faudrait que l'eau s'arrête."); return
	if e == essence: return
	essence = e; var f := e == "froid"; boite.set_deferred("disabled", not f); glacee.visible = f; eau.visible = not f
	if f: haute = maxf(0.5, haute); (boite.shape as CylinderShape3D).height = haute; boite.position.y = haute * 0.5; glacee.scale = Vector3(1, haute, 1); Sons.jouer("gel", global_position); Fx.gerbe(jeu, global_position + Vector3.UP * haute, Color("#e6fbff"), 24, 4.5, 0.10, 0.8); Fx.onde(jeu, global_position + Vector3.UP * 0.1, 2.2, COULEURS.froid, 0.4)
	else: Sons.jouer("fonte", global_position, 0.7); Fx.gerbe(jeu, global_position + Vector3.UP * haute * 0.6, Color("#d9f8ff"), 20, 4.0); attend = haute
func _jaillir(dt: float) -> void:
	secoue = maxf(0, secoue - dt); if essence == "froid": return
	t += dt * rythme; brule = maxf(0.0, brule - dt); var h := lerpf(0.35, pic, 0.5 - 0.5 * cos(t)); attend = move_toward(attend, 0.0, dt * 5.0); haute = maxf(h, attend) if attend > 0.0 else h
	eau.scale = Vector3(1.0 + 0.05 * sin(t * 17.0), haute, 1.0 + 0.05 * cos(t * 15.0)); eau.position.y = haute * 0.5; souffle -= dt
	if souffle <= 0.0: souffle = 0.16; Fx.gerbe(jeu, global_position + Vector3.UP * haute, Color("#f2fbff"), 4, 2.4, 0.16, 0.6, -6.0)
	var he: Heros = jeu.heros; var d := he.global_position - global_position
	if brule <= 0.0 and Vector2(d.x, d.z).length() < 1.1 and d.y > -0.4 and d.y < haute - 0.15 and he.mode != "ko" and not he.bloque: brule = 1.2; he.recevoir(9.0, global_position, true)
func dessous() -> bool: # quelqu'un sous la chose : elle attend pour retomber
	var h: Vector3 = jeu.heros.global_position; return Vector2(h.x - global_position.x, h.z - global_position.z).length() < rayon + 0.3 and h.y < global_position.y - demi.y * 0.5
func porte_heros() -> bool:
	var h: Vector3 = jeu.heros.global_position; if genre == "geyser": return essence == "froid" and Vector2(h.x - global_position.x, h.z - global_position.z).length() < 1.2 and absf(h.y - global_position.y - haute) < 0.4
	return absf(h.x - global_position.x) < demi.x + 0.3 and absf(h.z - global_position.z) < demi.z + 0.3 and h.y > global_position.y + demi.y - 0.25 and h.y < global_position.y + demi.y + 0.5
func pese() -> int: return plomb * 5 + int(porte_heros())
func ressort() -> bool: return essence == "rebond" and genre in ["caisse", "souche", "rocher"]
func poussee(d: Vector3) -> void:
	if genre != "caisse" or ancre: return
	var L := bloc(); var m: Chose = L[0]; if m.genre != "caisse" or m.ancre or L.any(func(c: Chose) -> bool: return c.essence == "lourd"): return
	if m != self and not L.all(func(c: Chose) -> bool: return c._dans(c.position + d * 0.06)): return
	m.pousse = d; var o: Chose = jeu.fil.autre(self) if cousu else null; if o != null and o.genre == "caisse": o.pousse = d # le jumeau fait le meme pas, s'il a la place
func _dans(q: Vector3) -> bool: # la ou une caisse peut aller
	if bornes.has_point(Vector2(q.x, q.z)): return true
	for r: Rect2 in zones: if r.has_point(Vector2(q.x, q.z)): return true
	return false
func _physics_process(dt: float) -> void:
	if tenu() and (glu == null or glu.essence != "collant" or not glu.actif or not actif or essence == "brulant" or hote != null and (not hote.actif or hote.essence == "brulant")):
		var g := glu; _decoller(); if g != null and g.essence == "collant" and g.actif: jeu.posees.erase(g); g.sceller("")
	if essence == "collant" and actif and not tenu(): _coller()
	if genre == "remous": _derive(dt); return
	if genre == "geyser": _jaillir(dt); return
	if genre == "miroir": t += dt; ecrase = move_toward(ecrase, 0.0, dt * 1.6); corps.scale = Vector3.ONE * (1.0 + 0.05 * ecrase * sin(ecrase * 30.0)); return
	t += dt; var flotte := 0.10 * sin(t * 1.7) if essence == "leger" else 0.0; corps.rotation.z = lerpf(corps.rotation.z, 0.06 * sin(t * 1.1) if essence == "leger" else 0.0, dt * 4); var p := position
	if ressort() and porte_heros() and jeu.heros.is_on_floor() and jeu.heros.velocity.y <= 0.1: ecrase = 1.0; jeu.heros.rebondir(REBOND)
	ecrase = move_toward(ecrase, 0.0, dt * 2.2); var ec := 1.0 - 0.35 * ecrase * cos(ecrase * 9.0) + (0.03 * sin(t * 7.0) if essence == "rebond" else 0.0); corps.scale = taille * Vector3(1.0 / sqrt(ec), ec, 1.0 / sqrt(ec)) * maxf(0.02, 1.0 - fonte)
	if genre == "source": _vapeur(dt); return
	if porteur != null: var an := porteur.rotation.y; position = porteur.position + Vector3(cos(an) * 3.0, 0.67, -sin(an) * 3.0); rotation.y = an; pousse = Vector3.ZERO; return
	if genre == "manege": va = move_toward(va, 0.0 if essence == "collant" else (1.1 if essence == "leger" else (0.25 if essence == "lourd" else 0.55)), dt * (4.0 if essence == "collant" else 0.6)); rotation.y = wrapf(rotation.y + va * dt, -PI, PI); return
	if tenu(): position = ecart if ancre else hote.position + ecart; pousse = Vector3.ZERO; secoue = maxf(0, secoue - dt); corps.position.x = 0.05 * sin(t * 60) * minf(1, secoue * 4); return
	match genre:
		"fantome": if visible: matiere(jeu.encre.solide(self), false)
		"masse", "contrepoids": # sa hauteur de repos depend du mecanisme
			var y: float = libre_y.call()
			if essence == "leger" and genre == "masse": vy = 0.0; p.y = lerpf(p.y, depart.y + 4.2 + flotte, 1 - exp(-2.6 * dt))
			elif p.y > y + 0.05 and genre == "masse":
				p.y = _tombe(p.y, y, dt)
				if vy == 0.0: pose_fort.emit()
			else: # posee ; le levier a pu descendre avec elle au dernier instant
				p.y = y
				if vy != 0.0: vy = 0.0; Sons.jouer("boum", global_position); pose_fort.emit()
		"rocher":
			var y := depart.y + (4.0 + flotte if essence == "leger" else 0.0)
			if essence == "leger": vy = 0.0; p.y = lerpf(p.y, y, 1 - exp(-2.6 * dt))
			elif not dessous() and p.y > y: p.y = _tombe(p.y, y, dt)
		"caisse":
			var s: float = jeu.monde.sol(p.x, p.z) + demi.y + jeu.appui_dalle(self)
			if s < depart.y - 1.2 and p.y < s + 0.1 and jeu.monde.pres_eau(p.x, p.z, 0.0): perdu += dt; if perdu > 1.6: perdu = 0.0; Fx.gerbe(jeu, p, Color("#efe6cf"), 14, 3); p = depart; s = p.y; vy = 0.0; Sons.jouer("pouf", p)
			if chauffe.is_valid() and essence != "lourd" and not porte_heros(): s += float(chauffe.call())
			if plane and essence == "leger": s = maxf(s, depart.y)
			if essence == "leger": vy = 0.0; p.y = lerpf(p.y, s + 0.45 + flotte, 1 - exp(-4 * dt))
			elif chauffe.is_valid() and p.y < s - 0.01: vy = 0.0; p.y = move_toward(p.y, s, dt * 1.6)
			elif p.y > s + 0.01: p.y = _tombe(p.y, s, dt)
			else: p.y = s
			if pousse != Vector3.ZERO: # se pousse le long d'un seul axe
				var v := pousse * (2.6 if essence == "leger" else 1.7) * dt
				var L := bloc(); if L.all(func(c: Chose) -> bool: return c._dans(c.position + v) and not c._heurte(c.position + v, L)): p += v; va += dt
				if va > 0.35: va = 0.0; Sons.jouer("pousse", global_position, 0.5)
				pousse = Vector3.ZERO
		"vieille": # le vent la pousse jusqu'au bord de son terrain
			p.y = jeu.monde.sol(p.x, p.z) + demi.y + (0.12 + 0.05 * sin(t * 3.0) if essence == "leger" else 0.0)
			if essence == "leger":
				var v := vent * 2.6 * dt; var n := Vector2(clampf(p.x + v.x, bornes.position.x, bornes.end.x), clampf(p.z + v.z, bornes.position.y, bornes.end.y)); var bouge := absf(n.x - p.x) + absf(n.y - p.z) > 0.001; p.x = n.x; p.z = n.y; souffle -= dt
				if souffle <= 0.0: souffle = 0.18; Fx.gerbe(jeu, p - vent * 1.4 + Vector3.UP * randf_range(-0.3, 0.8), Color("#eafcff"), 4, 1.2, 0.09, 0.6, 0.0); if bouge: Sons.jouer("souffle", p, 0.3)
		"ile": # elle derive ; un fil jusqu'a une borne la range contre la rive
			var o: Chose = jeu.fil.autre(self); var ou: Vector3 = depart + Vector3(0.25 * sin(t * 0.5), 0.12 * sin(t * 0.8), 0.25 * cos(t * 0.4)); var tire := o != null and buts.has(o.id)
			if tire: ou = buts[o.id]
			elif amarre: ou = buts[lieu] if lieu != "" else buts.values()[0]
			if neuf: neuf = false; p = ou
			elif plonge: # elle passe sous l'encre, et ressort a sa place
				var f := Vector2(ou.x - p.x, ou.z - p.z); var g := f.limit_length(dt * 5.0) if p.y < -1.0 or f.length() < 0.4 else Vector2.ZERO; p.x += g.x; p.z += g.y; p.y = move_toward(p.y, ou.y if f.length() < 0.4 else -1.3, dt * 1.8)
			else: p = p.move_toward(ou, dt * (2.4 if tire else 1.2))
			if tire and tient and not amarre and p.distance_to(ou) < 0.02: amarre = true; lieu = o.id; Sons.jouer("dalle", p); Fx.gerbe(jeu, p, COULEURS.lie, 30, 5.0, 0.1, 0.9); jeu.posees.erase(self); jeu.posees.erase(o); sceller(""); o.sceller(""); actif = false; pris.emit()
		"plateau": # deux boutons au bout du meme fil : le plus lourd descend, l'autre monte d'autant
			var o: Chose = jeu.fil.autre(self); if o != null and o.genre != "plateau": o = null
			file_t = file_t + dt if o != null else 0.0
			if o == null:
				if not (p.y > depart.y and dessous()): p.y = move_toward(p.y, depart.y, dt * 1.3)
			elif file_t > 0.5:
				var w := pese(); var w2 := o.pese(); var pas := dt * 1.5
				if w > w2:
					pas = minf(pas, minf(p.y - etage.x, o.etage.y - o.position.y))
					if pas > 0.0 and not dessous(): p.y -= pas
				elif w < w2:
					pas = minf(pas, minf(etage.y - p.y, o.position.y - o.etage.x))
					if pas > 0.0 and not o.dessous(): p.y += pas
		"radeau": # leger, il glisse avec le vent vers l'autre rive ; sinon il flotte et revient
			var v := Vector3.ZERO; var haut: float = Monde.EAU + 0.42; attend += dt
			if essence == "leger": haut = 0.05 + flotte; v = (but - p) * Vector3(1, 0, 1)
			elif essence == "lourd": haut = Monde.EAU - 0.35
			elif not porte_heros() or attend > 1.5: v = (depart - p) * Vector3(1, 0, 1)
			if attend < 0.9: v = Vector3.ZERO
			p.y = lerpf(p.y, haut + 0.05 * sin(t * 1.3), 1 - exp(-3 * dt))
			if v.length() > 0.05: p += v.limit_length(2.3 * dt)
		"pilon": # la vapeur le leve doucement ; LOURD, il s'abat
			var chaud: bool = pret.call()
			if essence == "lourd":
				if p.y > depart.y + 0.02 and not dessous():
					va = maxf(va, p.y - depart.y); p.y = _tombe(p.y, depart.y, dt)
					if vy == 0.0 and va > 1.6: va = 0.0; pose_fort.emit()
			elif chaud: p.y = move_toward(p.y, depart.y + 3.3, dt * (1.7 if essence == "" else 2.6)); va = 0.0
			elif not dessous(): p.y = move_toward(p.y, depart.y, dt * 0.9); va = 0.0
			if chaud: _fumer(dt, Vector3.UP * -0.7)
		"nacelle": # LEGER et poussee par la vapeur, elle monte ; sinon elle redescend
			var chaud: bool = pret.call(); var y := depart.y; if essence == "leger": y += 5.55 if chaud else 0.4
			if p.y < y or not dessous(): p.y = move_toward(p.y, y, dt * 2.3)
			if chaud: _fumer(dt, Vector3(0, -0.4, 0)); if essence == "" and p.y < depart.y + 0.1: secoue = maxf(secoue, 0.06)
		"enseigne": # LEGER, elle monte jusqu'au mat ; COLLANT la-haut, elle y reste
			if essence == "leger": vy = 0.0; p.y = lerpf(p.y, but.y + flotte * 0.5, 1 - exp(-1.6 * dt))
			elif p.y > depart.y: p.y = _tombe(p.y, depart.y, dt)
			var k := clampf((p.y - depart.y) / (but.y - depart.y), 0.0, 1.0); corps.rotation.x = lerpf(-1.35, 0.0, k); p.x = lerpf(depart.x, but.x, k); p.z = lerpf(depart.z, but.z, k)
		"wagonnet": # LEGER, il file au bout de ses rails ; LOURD, il ne bouge plus ; sinon il redescend
			var v := Vector3.ZERO; attend += dt
			if essence == "leger": v = (but - p) * Vector3(1, 0, 1)
			elif essence == "" and not porte_heros() and attend > 1.2: v = (depart - p) * Vector3(1, 0, 1)
			if v.length() > 0.05 and attend > 0.5:
				p += v.limit_length((3.0 if essence == "leger" else 1.2) * dt); va += dt
				if va > 0.4: va = 0.0; Sons.jouer("rails", global_position, 0.5)
	if genre != "poids": position = p
	secoue = maxf(0, secoue - dt); corps.position.x = 0.05 * sin(t * 60) * minf(1, secoue * 4)
func _tombe(y: float, bas: float, dt: float) -> float:
	vy -= 26 * dt; y += vy * dt
	if y <= bas: y = bas; Sons.jouer("boum", global_position, clampf(-vy * 0.12, 0.2, 1)); Fx.gerbe(jeu, global_position - Vector3.UP * demi.y, Color("#e9dcc0"), 14, 3); vy = 0.0
	return y
func matiere(s: bool, net: bool) -> void: # dans l'Encre : un corps, ou rien que des traits
	if not net and s == plein: return
	if s and not net: # Haru est encore dedans : elle attend
		var q: Vector3 = jeu.heros.global_position - position; if absf(q.x) < demi.x + 0.3 and absf(q.z) < demi.z + 0.3 and q.y < demi.y - 0.25 and q.y > -demi.y - 1.5: return
	plein = s; boite.set_deferred("disabled", not s); if Encre.trait_ == null: Encre.trait_ = ShaderMaterial.new(); Encre.trait_.shader = load("res://shaders/fantome.gdshader")
	for x in Modele.maillages(corps): x.material_override = null if s else Encre.trait_
	if not net: Sons.jouer("bati" if s else "effacer", global_position, 0.6); Fx.gerbe(jeu, global_position, Color("#efeaff"), 14, 3.0)
func sceller_doux() -> void:
	if essence == "lie": jeu.fil.lacher(self)
	if genre == "geyser": essence = ""; boite.set_deferred("disabled", true); glacee.visible = false; eau.visible = true; return
	if genre == "remous": essence = ""; boite.set_deferred("disabled", true); glacon.visible = false; corps.visible = true; return
	hote = null; ancre = false; glu = null; process_physics_priority = 0; perdu = 0.0; essence = ""; Modele.param(corps, "teinte", Color(0, 0, 0, 0))
