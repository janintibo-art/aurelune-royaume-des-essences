class_name Nid extends Node3D
# La cachette d'un Lumignon. Sept petites enigmes : un mot a poser, une chanson a refaire, une course, un jeu de chat,
# un cadeau, un bruit a suivre, et la patience. « m » : le monde parallele ou elle se trouve.
const L := {
	"petale": {"g": "don", "p": Vector2(-32, 7), "veut": "fleur", "n": 3, "txt": "Offrir trois fleurs de lune", "parle": "Snif... Trois fleurs de lune. C'est tout ce qu'il me faudrait pour retrouver mon parfum."},
	"caillou": {"g": "mot", "p": Vector2(1, 43), "mot": "lourd", "haut": 2.6, "parle": "Au secours ! Je m'envole ! Un caillou, ça ne vole pas, normalement ! Dis-moi que je pèse quelque chose !"},
	"plumeau": {"g": "suite", "p": Vector2(-14, -5), "n": 4, "parle": "Tu veux entendre ma chanson ? Écoute bien les lampes, puis touche-les dans le même ordre."},
	"escarbille": {"g": "mot", "p": Vector2(-132, 37), "mot": "brulant", "parle": "At... atchoum ! La pluie a noyé ma mèche. Je ne suis plus qu'un petit charbon froid. Brrr."},
	"mousse": {"g": "calme", "p": Vector2(-87, 31), "parle": "Chuuut... Ne bouge plus. Plus du tout. Alors, peut-être, je sortirai."},
	"murmure": {"g": "calme", "p": Vector2(-96, -29), "m": 1, "parle": "Un secret, ça ne se crie pas. Reste là, sans bouger, et écoute."},
	"tison": {"g": "mot", "p": Vector2(-550, 21), "mot": "rebond", "parle": "Avant, je sautais plus haut que les wagonnets. Boing, boing ! J'ai oublié comment on fait."},
	"gresil": {"g": "fuite", "p": Vector2(-628, -21), "par": [Vector2(-622, -27), Vector2(-616, -18), Vector2(-619, -9), Vector2(-613, -15)]},
	"quartz": {"g": "suite", "p": Vector2(-562, -15), "n": 4, "m": 2, "parle": "Quatre... notes. Prends... ton temps. Moi, j'ai pris... le mien."},
	"petard": {"g": "course", "p": Vector2(66, -18), "s": 16.0, "par": [Vector2(70, -19), Vector2(78, -15), Vector2(84, -11), Vector2(90, -4), Vector2(93, 9), Vector2(96, 17)], "parle": "Attrape mes étincelles, si tu peux ! Trois, deux... Non, je triche toujours au départ."},
	"sirop": {"g": "don", "p": Vector2(159, -42), "veut": "piment", "n": 2, "txt": "Offrir deux piments-braise", "parle": "J'ai le dez bouché. Deux piments-braise, et je resbirerais bieux. Il en bousse dans les mines."},
	"carillon": {"g": "son", "p": Vector2(138, -15)},
	"comete": {"g": "course", "p": Vector2(396, 3), "s": 24.0, "par": [Vector2(386, 3), Vector2(377, 6), Vector2(368, 9), Vector2(357, 14), Vector2(344, 15), Vector2(340, 18.4), Vector2(329, 24)], "parle": "Jusqu'à la lanterne, avant que ma traînée s'éteigne. Tu te sens de taille ?"},
	"roselune": {"g": "calme", "p": Vector2(371, -30), "parle": "Je... je suis là, mais ne me regarde pas trop fort. Attends-moi un peu, sans bouger ?"},
	"eclipse": {"g": "mot", "p": Vector2(323, 30), "mot": "collant", "parle": "Ma coquille s'est fendue en deux. Je tiens les morceaux depuis cent ans. J'ai mal aux bras."},
	"embrun": {"g": "mot", "p": Vector2(503, 39), "mot": "froid", "parle": "Pfiou... Ce sable est une poêle à frire. Encore une heure, et je m'évapore !"},
	"bernique": {"g": "calme", "p": Vector2(545, -32), "parle": "Tu bouges, je me ferme. C'est la règle. Voyons qui tient le plus longtemps."},
	"luciole": {"g": "fuite", "p": Vector2(584, -53), "par": [Vector2(581, -63), Vector2(590, -61), Vector2(587, -54), Vector2(581, -57), Vector2(590, -65)]},
	"nimbe": {"g": "mot", "p": Vector2(687, 44), "mot": "lie", "haut": 1.8, "parle": "Chaque nuit, le vent m'emporte un peu plus loin. Si seulement quelqu'un tenait l'autre bout de moi..."},
	"girouette": {"g": "course", "p": Vector2(723, 41), "s": 22.0, "par": [Vector2(732, 38), Vector2(737.6, 34.6), Vector2(735, 25.4), Vector2(726, 21), Vector2(715, 30), Vector2(717, 38)], "parle": "Un tour de village ! Dans ce sens. Non, dans l'autre. Non, dans ce sens. Suis mes étincelles !"},
	"foudrine": {"g": "suite", "p": Vector2(764, -25), "n": 5, "parle": "Cinq notes. À la première erreur, je gronde. Écoute."},
	"gommette": {"g": "don", "p": Vector2(919, 54), "veut": "bouton", "n": 3, "txt": "Offrir trois boutons", "parle": "Je fais une collection ! Il me manque juste trois boutons. Dans les îles du ciel, il en pousse partout."},
	"encrette": {"g": "son", "p": Vector2(949, -15)},
	"esquisse": {"g": "mot", "p": Vector2(946, 3), "mot": "leger", "parle": "On a gommé mes ailes avant de les finir. Depuis, tout me pèse. Même l'air."}}
const NOTES := [0.75, 0.94, 1.12, 1.5]; const TEINTES := ["#ff8a5a", "#ffd24a", "#7fe08a", "#7fc4ff"]
var jeu; var id := ""; var q: Dictionary; var large := 0.2; var sol := Vector3.ZERO; var perso: Node3D; var coque: Node3D; var lampes: Array = []; var lueurs: Array = []; var etape := 0; var t := 0.0; var etat := "attend"; var suite: Array = []; var calme := 0.0; var etin: Array = []; var senti := false; var note_t := 0.0; var secoue := 0.0; var ia: Dictionary; var saut := false; var prenant := false; var vol: Tween
func _ready() -> void:
	q = L[id]; sol = jeu.monde.au_sol(Vector3(q.p.x, 0, q.p.y)); position = sol; t = q.p.x
	if q.g != "fuite": coque = Modele.creer("nid_lumi"); add_child(coque); coque.rotation.y = q.p.x * 0.7
	perso = Lumi.modele(id, 0); add_child(perso); perso.scale = Vector3.ONE * 0.9
	if q.g == "suite":
		for k in 4: var a := k * TAU / 4 + 0.6; var m := Modele.creer("lampe_lumi"); add_child(m); var o: Vector3 = jeu.monde.au_sol(sol + Vector3(cos(a), 0, sin(a)) * 1.9); m.global_position = o; lampes.append(m); var l := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.17; s.height = 0.34; s.radial_segments = 12; s.rings = 6; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.albedo_color = Color(TEINTES[k]).darkened(0.35); s.material = ma; l.mesh = s; l.position.y = 0.62; m.add_child(l); lueurs.append(l); _inter(o, 1.05, "Toucher la lampe", func() -> bool: return etat == "joue", _toucher.bind(k))
	if q.g == "course": for k in 2: var e := Modele.creer("eclat", false); add_child(e); e.scale = Vector3.ONE * (2.2 if k == 0 else 1.2); e.visible = false; etin.append(e)
	if q.g == "don": _inter(sol, 2.0, q.txt, func() -> bool: return ici() and Etat.a(q.veut) >= int(q.n), _offrir); _inter(sol, 2.0, "Écouter", func() -> bool: return ici() and Etat.a(q.veut) < int(q.n), _ecouter)
	elif q.g in ["mot", "calme"]: _inter(sol, 2.0, "Écouter", func() -> bool: return ici() and calme < 0.8, _ecouter)
	elif q.g == "suite": _inter(sol, 1.3, "Écouter la chanson", func() -> bool: return ici() and etat in ["attend", "joue"], func() -> void: _ecouter(_chanter))
	elif q.g == "course": _inter(sol, 2.2, "Relever le défi", func() -> bool: return ici() and etat == "attend", func() -> void: _ecouter(_partir))
	for w in Modele.maillages(self): w.visibility_range_end = 60.0
	remettre()
func _inter(p: Vector3, r: float, txt: String, si: Callable, f: Callable) -> void: jeu.inter.append({"p": p, "r": r, "txt": txt, "si": si, "f": f, "m": int(q.get("m", 0))})
func ici() -> bool: return visible and not prenant
func remettre() -> void:
	if vol: vol.kill()
	saut = false
	etape = 0; etat = "attend"; calme = 0.0; senti = false; prenant = false; position = sol; visible = false; suite.clear(); for e: Node3D in etin: e.visible = false
	perso.position = Vector3(0, 0.45 + float(q.get("haut", 0.0)) if q.g != "fuite" else 0.1, 0); perso.visible = q.g != "son"; _eteindre()
func centre() -> Vector3: return global_position + Vector3.UP * (0.6 + float(q.get("haut", 0.0)))
func cible() -> bool: return q.g == "mot" and ici() # une Essence peut-elle se poser ici ?
func _dire(s: String, fin := Callable()) -> void: jeu.lumi.parle = id; jeu.hud.dire([["lumi", s]], fin)
func _ecouter(fin := Callable()) -> void: _dire(q.parle, fin)
func _gagne(p: Vector3) -> void:
	if prenant: return
	prenant = true; perso.visible = false; for e: Node3D in etin: e.visible = false
	jeu.lumi.trouver(id, p)
func _physics_process(dt: float) -> void:
	var la: bool = jeu.joue and Etat.fait("lumignons") and int(q.get("m", 0)) == jeu.avant.monde and (not Etat.lums.has(id) or q.g != "fuite")
	if visible != la: visible = la; if not la and etat != "attend": etat = "attend"; _eteindre(); for e: Node3D in etin: e.visible = false
	if not la: return
	if Etat.lums.has(id): prenant = true; perso.visible = false; return # le nid reste, vide
	var h: Vector3 = jeu.heros.global_position; var d := Vector2(h.x - global_position.x, h.z - global_position.z).length(); if d > 60.0 and etat == "attend": return
	t += dt; secoue = maxf(0.0, secoue - dt); if prenant: return
	var calme_ici: bool = jeu.arene.is_empty() and jeu.hud.lignes.is_empty() and not jeu.heros.bloque and absf(h.y - global_position.y) < 5.0
	if not senti and d < 17.0 and calme_ici and jeu.libre_t > 2.0: senti = true; Sons.jouer("tinte", h, 0.6); jeu.hud.toast("Tes Lumignons frétillent : l'un des leurs se cache tout près.")
	match str(q.g):
		"mot", "don", "suite", "course": perso.position.y = 0.45 + float(q.get("haut", 0.0)) + 0.08 * sin(t * 2.0); perso.rotation.y = lerp_angle(perso.rotation.y, atan2(h.x - global_position.x, h.z - global_position.z), 1 - exp(-3 * dt)); perso.position.x = 0.10 * sin(t * 50.0) if secoue > 0.0 else 0.0
	match str(q.g):
		"suite": _lampes(dt)
		"course": if etat == "court": _courir(dt, h)
		"son":
			note_t -= dt; if note_t <= 0.0 and d < 30.0 and calme_ici: note_t = lerpf(0.7, 2.0, clampf(d / 26.0, 0, 1)); Sons.jouer("tinte", centre(), clampf(1.15 - d / 30.0, 0.12, 1.0), lerpf(1.5, 0.8, clampf(d / 26.0, 0, 1))); if d < 6.0: Fx.gerbe(jeu, centre(), Color("#ffe08a"), 5, 1.4, 0.05, 0.8, 1.0)
			if d < 1.5 and calme_ici: _gagne(sol)
		"calme":
			var bouge: bool = jeu.heros.velocity.length() > 0.6 or jeu.heros.mode != "libre"; calme = maxf(0.0, calme - dt * 5.0) if d > 5.0 or bouge or not calme_ici else calme + dt; var k := clampf(calme / 4.0, 0, 1); perso.position.y = lerpf(0.02, 0.62, k) + 0.04 * sin(t * 3.0) * k; perso.scale = Vector3.ONE * lerpf(0.35, 0.95, k); perso.rotation.y = atan2(h.x - global_position.x, h.z - global_position.z)
			if calme >= 4.2: _gagne(sol)
		"fuite": _fuir(d, h, calme_ici)
# ---------------- un mot
func sceller(e: String) -> void:
	if prenant or e == "": return
	if e != q.mot: secoue = 0.35; Sons.jouer("non", global_position); jeu.hud.toast({"leger": "« Léger ? Hou là, surtout pas ! »", "lourd": "« Lourd ? Non, ce n'est pas ça... »", "rebond": "« Boing ? Euh, non. »", "brulant": "« Aïe, ça chauffe ! Ce n'est pas mon mot. »", "collant": "« Beurk, ça colle ! Autre chose ? »", "froid": "« Brrr ! Non, pas celui-là. »", "lie": "« Un fil ? Je n'en ai pas besoin. »"}.get(e, "« Ce n'est pas mon mot. »")); return
	prenant = true; Sons.jouer("sceau", centre()); Fx.gerbe(jeu, centre(), Chose.COULEURS[e], 26, 4.0, 0.09, 0.9); var w := create_tween(); w.tween_property(perso, "position:y", 0.45, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); w.tween_interval(0.25); var s0: int = jeu.seance; w.tween_callback(func() -> void: if s0 == jeu.seance: prenant = false; _gagne(sol))
# ---------------- un cadeau
func _offrir() -> void: Etat.ajouter(q.veut, -int(q.n), false); Sons.jouer("quete", global_position); _gagne(sol)
# ---------------- une chanson
func _eteindre() -> void: for k in lueurs.size(): _lueur(k, false)
func _lueur(k: int, oui: bool) -> void: (lueurs[k].mesh.material as StandardMaterial3D).albedo_color = Color(TEINTES[k]).lightened(0.35) if oui else Color(TEINTES[k]).darkened(0.35); lueurs[k].scale = Vector3.ONE * (1.5 if oui else 1.0)
func _note(k: int) -> void: _lueur(k, true); Sons.jouer("cloche", lampes[k].global_position, 0.8, NOTES[k]); Fx.gerbe(jeu, lampes[k].global_position + Vector3.UP * 0.8, Color(TEINTES[k]), 8, 2.0, 0.06, 0.6, 1.0)
func _chanter() -> void:
	if prenant: return
	if suite.is_empty():
		var av := -1
		for i in int(q.n):
			var k := randi() % 4; if k == av: k = (k + 1 + randi() % 3) % 4
			suite.append(k); av = k
	etat = "chante"; etape = 0; note_t = 0.7
func _lampes(dt: float) -> void:
	if etat == "attend": return
	note_t -= dt
	if etat == "chante" and note_t <= 0.0:
		_eteindre(); if etape < suite.size() * 2:
			if etape % 2 == 0: _note(suite[etape / 2])
			note_t = 0.5 if etape % 2 == 0 else 0.18; etape += 1
		else: etat = "joue"; etape = 0; jeu.hud.toast("À toi : touche les lampes dans le même ordre.")
	elif etat == "joue" and note_t <= 0.0: _eteindre()
func _toucher(k: int) -> void:
	_eteindre(); _note(k); note_t = 0.35
	if suite[etape] != k: Sons.jouer("non", global_position); secoue = 0.35; jeu.hud.toast("Fausse note ! Écoute encore."); etat = "chante"; etape = 0; note_t = 1.3; return
	etape += 1; if etape >= suite.size(): etat = "fini"; _gagne(sol)
# ---------------- une course
func _partir() -> void: if not prenant: etat = "court"; etape = 0; note_t = q.s; perso.visible = false; Sons.jouer("alerte", global_position); jeu.hud.toast("Suis les étincelles, vite !"); _montrer()
func _point(k: int) -> Vector3: return jeu.monde.au_sol(Vector3(q.par[k].x, 0, q.par[k].y))
func _montrer() -> void:
	for i in 2: etin[i].visible = etape + i < q.par.size(); if etin[i].visible: etin[i].global_position = _point(etape + i) + Vector3.UP * 1.0
func _courir(dt: float, h: Vector3) -> void:
	var av := note_t; if jeu.arene.is_empty() and jeu.hud.lignes.is_empty(): note_t -= dt
	for e: Node3D in etin: e.rotation.y = t * 4.0
	if note_t < 5.0 and floori(note_t) != floori(av): Sons.jouer("nav", h, 0.7, 1.3)
	if note_t <= 0.0: etat = "attend"; perso.visible = true; for e: Node3D in etin: e.visible = false
	if note_t <= 0.0: Sons.jouer("non", h); jeu.hud.toast("Trop tard ! Il t'attend au départ pour une revanche."); return
	var p := _point(etape); if Vector2(h.x - p.x, h.z - p.z).length() > 1.5 or absf(h.y - p.y) > 3.0: return
	etape += 1; Sons.jouer("eclat", h, 0.9, 0.9 + 0.08 * etape); Fx.gerbe(jeu, p + Vector3.UP, Color("#ffe27a"), 16, 4.0, 0.08); if etape >= q.par.size(): etat = "fini"; _gagne(p)
	else: _montrer()
# ---------------- un jeu de chat
func _fuir(d: float, h: Vector3, libre: bool) -> void:
	perso.position.y = 0.35 + 0.18 * absf(sin(t * 5.0)); perso.rotation.y = atan2(h.x - global_position.x, h.z - global_position.z)
	if saut or not libre: return
	if etape >= q.par.size():
		if d < 1.7: _gagne(global_position)
		return
	if d > 3.4: return
	saut = true; var a := global_position; var b := _point(etape); etape += 1; Sons.jouer("saut", a, 0.7, 1.5); Fx.gerbe(jeu, a + Vector3.UP * 0.4, Color("#ffe08a"), 10, 3.0, 0.06); if etape == 1: jeu.hud.toast("Il s'enfuit ! Il finira bien par se fatiguer.")
	var w := create_tween(); vol = w; w.tween_method(func(k: float) -> void: global_position = a.lerp(b, k) + Vector3.UP * sin(PI * k) * 2.2, 0.0, 1.0, 0.22 + a.distance_to(b) / 15.0); w.tween_callback(func() -> void: saut = false; if etape >= q.par.size(): jeu.hud.toast("Il est à bout de souffle : approche !"))
