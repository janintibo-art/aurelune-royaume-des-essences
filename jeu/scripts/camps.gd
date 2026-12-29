class_name Camps extends Node
# Les creatures en liberte : [centre, rayon, [[genre, niveau]...], ce qu'il faut avoir fait]. Elles reviennent quand on est parti assez longtemps.
const L := {
	"ruines": {"c": Vector3(-3.5, 0, 60), "r": 4.0, "qui": [["encrier", 1], ["encrier", 2]], "si": "aubeclaire"},
	"prairie": {"c": Vector3(6, 0, 38), "r": 6.0, "qui": [["encrier", 2], ["encrier", 2], ["encrier", 3]], "si": "aubeclaire"},
	"clairiere": {"c": Vector3(12, 0, -28), "r": 7.0, "qui": [["encrier", 3], ["gobelin", 3], ["encrier", 3]], "si": "porte"},
	"rive": {"c": Vector3(13, 0, -78), "r": 6.0, "qui": [["gobelin", 4], ["encrier", 4], ["encrier", 4]], "si": "sceau"},
	"oree": {"c": Vector3(-71, 0, 6), "r": 6.5, "qui": [["bogue", 4], ["bogue", 4], ["encrier", 4]], "si": ""},
	"sousbois": {"c": Vector3(-99, 1.5, -14), "r": 7.0, "qui": [["bogue", 5], ["noctuelle", 5], ["bogue", 5]], "si": ""},
	"etang": {"c": Vector3(-83, 0, 40), "r": 6.5, "qui": [["noctuelle", 5], ["noctuelle", 6], ["bogue", 5]], "si": ""},
	"champ": {"c": Vector3(-126, 2, 39), "r": 7.0, "qui": [["souchard", 6], ["bogue", 6], ["bogue", 6]], "si": ""},
	"falaise": {"c": Vector3(-92, 1.5, -53), "r": 6.5, "qui": [["souchard", 8], ["noctuelle", 8], ["noctuelle", 8], ["bogue", 8]], "si": ""},
	"allee": {"c": Vector3(-140, 4, -45), "r": 6.5, "qui": [["souchard", 7], ["bogue", 7], ["noctuelle", 7]], "si": ""},
	"galerie": {"c": Vector3(-546, 0, 29), "r": 5.5, "qui": [["givrelin", 8], ["grelon", 8]], "si": "m_braseval"},
	"lac": {"c": Vector3(-622, 0, -14), "r": 8.0, "qui": [["grelon", 9], ["givrelin", 9], ["noctuelle", 10], ["colosse", 10]], "si": "m_lac"}}
var jeu; var etat := {}; var t := 0.0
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
func _peupler(id: String) -> void:
	var q: Dictionary = L[id]
	for i in q.qui.size():
		var e := Ennemi.new(); e.jeu = jeu; e.genre = q.qui[i][0]; e.niv = q.qui[i][1]; e.camp = {"id": id, "c": q.c, "r": q.r}; var a: float = i * 2.1 + 0.4; var r: float = q.r * 0.6; e.position = Vector3(q.c.x + cos(a) * r, 0, q.c.z + sin(a) * r); e.position.y = jeu.monde.sol(e.position.x, e.position.z) + 0.1; e.process_mode = Node.PROCESS_MODE_PAUSABLE; jeu.add_child(e); jeu.ennemis.append(e); etat[id].la.append(e)
