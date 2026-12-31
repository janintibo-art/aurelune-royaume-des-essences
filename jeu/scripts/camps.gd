class_name Camps extends Node
# Les creatures en liberte : [centre, rayon, [[genre, niveau]...], ce qu'il faut avoir fait]. Elles reviennent quand on est parti assez longtemps.
const L := {
	"ruines": {"c": Vector3(-3.5, 0, 60), "r": 4.0, "qui": [["encrier", 1], ["encrier", 2]], "si": "aubeclaire"},
	"prairie": {"c": Vector3(6, 0, 38), "r": 6.0, "qui": [["encrier", 2], ["encrier", 2], ["gros", 3]], "si": "aubeclaire"},
	"clairiere": {"c": Vector3(12, 0, -28), "r": 7.0, "qui": [["encrier", 3], ["gobelin", 3], ["archer", 3]], "si": "porte"},
	"rive": {"c": Vector3(13, 0, -78), "r": 6.0, "qui": [["garde", 4], ["gros", 4], ["gobelin", 4]], "si": "sceau"},
	"oree": {"c": Vector3(-71, 0, 6), "r": 6.5, "qui": [["bogue", 4], ["bogue", 4], ["encrier", 4]], "si": ""},
	"sousbois": {"c": Vector3(-99, 1.5, -14), "r": 7.0, "qui": [["bogue", 5], ["noctuelle", 5], ["bogue", 5]], "si": ""},
	"etang": {"c": Vector3(-83, 0, 40), "r": 6.5, "qui": [["noctuelle", 5], ["noctuelle", 6], ["bogue", 5]], "si": ""},
	"champ": {"c": Vector3(-126, 2, 39), "r": 7.0, "qui": [["souchard", 6], ["bogue", 6], ["bogue", 6]], "si": ""},
	"falaise": {"c": Vector3(-92, 1.5, -53), "r": 6.5, "qui": [["souchard", 8], ["noctuelle", 8], ["archer", 8], ["bogue", 8]], "si": ""},
	"allee": {"c": Vector3(-140, 4, -45), "r": 6.5, "qui": [["garde", 7], ["chaman", 7], ["archer", 7]], "si": ""},
	"galerie": {"c": Vector3(-546, 0, 29), "r": 5.5, "qui": [["givrelin", 8], ["grelon", 8]], "si": "m_braseval"},
	"lac": {"c": Vector3(-622, 0, -14), "r": 8.0, "qui": [["grelon", 9], ["givrelin", 9], ["noctuelle", 10], ["colosse", 10]], "si": "m_lac"},
	"halte": {"c": Vector3(90, 1, -9.5), "r": 5.5, "qui": [["gobelin", 11], ["garde", 11], ["archer", 11]], "si": "b_porte"},
	"mare": {"c": Vector3(93, 0, 15.5), "r": 4.5, "qui": [["gluau", 12], ["gluau", 12], ["chapardeur", 12]], "si": "b_porte"},
	"chariots": {"c": Vector3(161, 2, -41), "r": 7.0, "qui": [["faux_coffre", 13], ["chaman", 13], ["faux_coffre", 14], ["archer", 14]], "si": "b_aveu"},
	"prairie_or": {"c": Vector3(233, 2.4, -34), "r": 7.0, "qui": [["cornu", 13], ["cornu", 13], ["fouisseur", 13]], "si": "t_vu"},
	"citrouilles": {"c": Vector3(228, 1.4, 11), "r": 7.5, "qui": [["epouvantail", 14], ["epouvantail", 14], ["tambourin", 14], ["cornu", 14]], "si": "t_vu"},
	"terriers": {"c": Vector3(222, 3.4, -75), "r": 6.5, "qui": [["fouisseur", 14], ["fouisseur", 14], ["fouisseur", 15]], "si": "t_vu"},
	"abreuvoir": {"c": Vector3(258, 2, 35), "r": 4.0, "qui": [["tambourin", 15], ["cornu", 15]], "si": "t_vu"},
	"pierres": {"c": Vector3(262, 4.4, -56), "r": 6.5, "qui": [["cornu", 16], ["tambourin", 16], ["cornu", 16]], "si": "poigne"},
	"parvis": {"c": Vector3(166, 5, -72), "r": 6.0, "qui": [["brute", 15], ["garde", 14], ["chaman", 14]], "si": "b_aveu"},
	"jardin": {"c": Vector3(329, 1, -22), "r": 5.5, "qui": [["rature", 15], ["astre", 15], ["rature", 15]], "si": "miroir"},
	"miroirs": {"c": Vector3(398, 4, 1), "r": 5.5, "qui": [["astre", 17], ["reflet", 17], ["rature", 17]], "si": "l_rive"},
	"parvis_lune": {"c": Vector3(372, 3, -81), "r": 5.0, "qui": [["rature", 18], ["reflet", 18], ["astre", 18]], "si": "f_hall"},
	"greve": {"c": Vector3(505, 0.6, -3), "r": 5.5, "qui": [["bernicle", 19], ["harponneur", 19], ["bernicle", 19]], "si": "w_phare"},
	"ilot": {"c": Vector3(546, 0.8, -34), "r": 3.6, "qui": [["voilette", 20], ["bernicle", 20], ["voilette", 20]], "si": "w_bouee"},
	"lande": {"c": Vector3(606, 0.8, -30), "r": 2.2, "qui": [["voilette", 22], ["harponneur", 22]], "si": "w_phare"},
	"seuil_mer": {"c": Vector3(586, 1, -60), "r": 6.0, "qui": [["harponneur", 23], ["voilette", 23], ["bernicle", 23], ["harponneur", 23]], "si": "w_cloches"},
	"page_est": {"c": Vector3(750.4, 10, 18.8), "r": 3.4, "qui": [["ciseau", 25], ["ciseau", 25]], "si": "v_p1"},
	"page_nord": {"c": Vector3(765, 14, -25.4), "r": 3.8, "qui": [["ciseau", 26], ["bourrasque", 26], ["ciseau", 26]], "si": "v_ruban"},
	"page_perdue": {"c": Vector3(704.5, 11, 0), "r": 2.2, "qui": [["jumeau", 27], ["jumeau", 27]], "si": "v_p4"},
	"parvis_ciel": {"c": Vector3(774, 17, -50), "r": 6.0, "qui": [["bourrasque", 27], ["jumeau", 27], ["jumeau", 27], ["ciseau", 27]], "si": "v_moulin"},
	"bois_crayon": {"c": Vector3(945, 10.8, -15.5), "r": 5.5, "qui": [["gomme", 29], ["gomme", 29], ["gomme", 30]], "si": "p_bois"},
	"marge": {"c": Vector3(980, 10.8, -20), "r": 3.2, "qui": [["gomme", 30], ["gomme", 30]], "si": "p_porte0"},
	"parvis_blanc": {"c": Vector3(1003, 12, -29), "r": 5.5, "qui": [["compas", 31], ["copie", 31], ["compas", 31]], "si": "p_porte0"}}
var forcer := ""; var jeu; var etat := {}; var t := 0.0
func _ready() -> void: for id: String in L: etat[id] = {"la": [], "repos": 0.0, "morts": 0}
func vider(oublier := false) -> void:
	for id: String in etat:
		for e in etat[id].la: if is_instance_valid(e): e.partir()
		etat[id].la = []; if oublier: etat[id].repos = 0.0; etat[id].morts = 0
func mort(e: Ennemi) -> void: var q: Dictionary = etat[e.camp.id]; q.la.erase(e); q.morts += 1; q.repos = 200.0
func _process(dt: float) -> void:
	if get_tree().paused: return
	for id: String in etat: etat[id].repos = maxf(0.0, etat[id].repos - dt)
	t -= dt; if t > 0.0: return
	t = 0.35; var p: Vector3 = jeu.heros.global_position
	for id: String in L:
		var q: Dictionary = L[id]; var s: Dictionary = etat[id]; var d := Vector2(p.x - q.c.x, p.z - q.c.z).length(); var veut: bool = jeu.joue and not jeu.intro and jeu.arene.is_empty() and jeu.avant.monde == 0 and (q.si == "" or Etat.fait(q.si))
		if s.la.is_empty():
			if s.repos <= 0.0: s.morts = 0
			if veut and s.morts < q.qui.size() and s.morts == 0 and d < q.r + 27.0 and d > q.r + 4.0 and jeu.monde.pretes.has(Regions.de(q.c.x)): _peupler(id)
		elif not veut or d > q.r + 42.0:
			for e in s.la: if is_instance_valid(e): e.partir()
			s.la = []
func _deja() -> bool: # un seul champion a la fois
	return jeu.ennemis.any(func(e: Node3D) -> bool: return is_instance_valid(e) and e is Ennemi and e.elite != "")
func _elite(g: String, n: int) -> String: # un sur sept sort du lot. Le robot, lui, veut des combats toujours pareils
	if forcer != "": return forcer
	return "" if n < 4 or jeu.auto or randf() > 0.15 or _deja() or g in ["jumeau", "faux_coffre", "brute", "copie", "pilier"] else ["eclair", "muraille", "petard"].pick_random()
func _peupler(id: String) -> void:
	var q: Dictionary = L[id]
	for i in q.qui.size():
		var e := Ennemi.new(); e.jeu = jeu; e.genre = q.qui[i][0]; e.niv = q.qui[i][1]; e.elite = _elite(e.genre, e.niv); e.camp = {"id": id, "c": q.c, "r": q.r}; var a: float = i * 2.1 + 0.4; var r: float = q.r * 0.6; e.position = Vector3(q.c.x + cos(a) * r, 0, q.c.z + sin(a) * r); e.position.y = jeu.monde.sol(e.position.x, e.position.z) + 0.1; e.process_mode = Node.PROCESS_MODE_PAUSABLE; jeu.add_child(e); jeu.ennemis.append(e); etat[id].la.append(e)
