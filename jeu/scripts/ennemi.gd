class_name Ennemi extends CharacterBody3D
# Les creatures de l'Encre. Elles previennent toujours avant de frapper. Celles des camps se promenent et rentrent chez elles.
const G := { # vie, vitesse, portee, temps d'elan, force, elan du coup, carrure, experience, ce qu'elle laisse
	"encrier": {"nom": "Encrier", "pv": 26.0, "vit": 2.7, "portee": 2.6, "elan": 0.7, "force": 7.0, "bond": 8.0, "large": 0.15, "xp": 9, "butin": "encre", "haut": 1.35},
	"givrelin": {"nom": "Givrelin", "pv": 52.0, "vit": 2.5, "portee": 2.6, "elan": 0.75, "force": 10.0, "bond": 8.0, "large": 0.2, "xp": 19, "butin": "minerai", "haut": 1.45, "comme": "encrier", "armure": true},
	"grelon": {"nom": "Grêlon", "pv": 60.0, "vit": 2.6, "portee": 5.4, "elan": 0.8, "force": 13.0, "bond": 10.0, "large": 0.2, "xp": 22, "butin": "minerai", "haut": 1.35, "comme": "bogue"},
	"colosse": {"nom": "Colosse givré", "pv": 175.0, "vit": 1.7, "portee": 2.6, "elan": 1.05, "force": 24.0, "bond": 1.5, "large": 0.45, "xp": 62, "butin": "minerai", "haut": 2.75, "comme": "souchard", "armure": true},
	"gobelin": {"nom": "Gobelin possédé", "pv": 62.0, "vit": 3.6, "portee": 1.75, "elan": 0.62, "force": 11.0, "bond": 5.5, "large": 0.0, "xp": 22, "butin": "masque", "haut": 1.75},
	"bogue": {"nom": "Bogue", "pv": 38.0, "vit": 2.4, "portee": 5.2, "elan": 0.85, "force": 10.0, "bond": 9.5, "large": 0.2, "xp": 13, "butin": "encre", "haut": 1.35},
	"noctuelle": {"nom": "Noctuelle", "pv": 30.0, "vit": 2.8, "portee": 7.5, "elan": 0.8, "force": 9.0, "bond": 0.0, "large": 0.2, "xp": 15, "butin": "encre", "haut": 2.55},
	"souchard": {"nom": "Souchard", "pv": 135.0, "vit": 1.7, "portee": 2.5, "elan": 1.05, "force": 19.0, "bond": 1.5, "large": 0.45, "xp": 42, "butin": "resine", "haut": 2.75},
	"garde": {"nom": "Gobelin au bouclier", "pv": 70.0, "vit": 3.0, "portee": 1.75, "elan": 0.70, "force": 12.0, "bond": 6.0, "large": 0.05, "xp": 27, "butin": "masque", "haut": 1.75, "comme": "gobelin"},
	"archer": {"nom": "Gobelin archer", "pv": 46.0, "vit": 3.0, "portee": 10.5, "elan": 0.95, "force": 10.0, "bond": 0.0, "large": 0.0, "xp": 25, "butin": "masque", "haut": 1.85, "comme": "gobelin"},
	"chaman": {"nom": "Gobelin chaman", "pv": 52.0, "vit": 2.8, "portee": 9.0, "elan": 0.95, "force": 10.0, "bond": 0.0, "large": 0.0, "xp": 32, "butin": "encre", "haut": 2.05, "comme": "gobelin"},
	"brute": {"nom": "Capitaine masqué", "pv": 290.0, "vit": 3.3, "portee": 2.3, "elan": 0.72, "force": 17.0, "bond": 6.0, "large": 0.2, "xp": 90, "butin": "coeur", "haut": 2.4, "comme": "gobelin", "taille": 1.38, "eclats": 8},
	"gros": {"nom": "Gros encrier", "pv": 60.0, "vit": 2.2, "portee": 2.9, "elan": 0.85, "force": 10.0, "bond": 9.0, "large": 0.35, "xp": 18, "butin": "encre", "haut": 1.95, "comme": "encrier", "modele": "encrier", "taille": 1.55, "scinde": "goutte", "eclats": 2},
	"goutte": {"nom": "Goutte d'encre", "pv": 13.0, "vit": 3.5, "portee": 2.4, "elan": 0.6, "force": 4.0, "bond": 8.5, "large": -0.1, "xp": 3, "butin": "encre", "haut": 0.95, "comme": "encrier", "modele": "encrier", "taille": 0.62, "eclats": 0},
	"pilier": {"nom": "Pilier d'encre", "pv": 95.0, "vit": 0.0, "portee": 0.0, "elan": 1.0, "force": 0.0, "bond": 0.0, "large": 0.35, "xp": 24, "butin": "encre", "haut": 2.9, "modele": "pilier_encre", "eclats": 2},
	"gluau": {"nom": "Gluau", "pv": 48.0, "vit": 2.3, "portee": 2.7, "elan": 0.75, "force": 11.0, "bond": 8.0, "large": 0.2, "xp": 24, "butin": "resine", "haut": 1.4, "comme": "encrier"},
	"faux_coffre": {"nom": "Faux-coffre", "pv": 105.0, "vit": 2.6, "portee": 3.4, "elan": 0.55, "force": 21.0, "bond": 11.0, "large": 0.3, "xp": 40, "butin": "minerai", "haut": 1.5, "comme": "coffre", "eclats": 6},
	"chapardeur": {"nom": "Chapardeur", "pv": 44.0, "vit": 4.4, "portee": 1.7, "elan": 0.5, "force": 5.0, "bond": 7.0, "large": -0.05, "xp": 30, "butin": "masque", "haut": 1.6, "comme": "gobelin", "taille": 0.88},
	"cornu": {"nom": "Cornu", "pv": 92.0, "vit": 2.9, "portee": 8.5, "elan": 0.95, "force": 19.0, "bond": 15.5, "large": 0.25, "xp": 40, "butin": "corne", "haut": 1.65},
	"epouvantail": {"nom": "Épouvantail", "pv": 84.0, "vit": 2.4, "portee": 9.5, "elan": 0.85, "force": 17.0, "bond": 0.0, "large": 0.0, "xp": 36, "butin": "resine", "haut": 2.55},
	"tambourin": {"nom": "Tambourin", "pv": 96.0, "vit": 2.6, "portee": 3.0, "elan": 1.0, "force": 16.0, "bond": 0.0, "large": 0.25, "xp": 40, "butin": "encre", "haut": 1.7},
	"fouisseur": {"nom": "Fouisseur", "pv": 78.0, "vit": 3.6, "portee": 5.5, "elan": 1.0, "force": 19.0, "bond": 0.0, "large": 0.1, "xp": 40, "butin": "minerai", "haut": 1.35},
	"mannequin": {"nom": "Mannequin", "pv": 100000.0, "vit": 2.8, "portee": 0.0, "elan": 1.0, "force": 0.0, "bond": 0.0, "large": 0.3, "xp": 0, "butin": "encre", "haut": 2.0, "eclats": 0},
	"mannequin_r": {"nom": "Mannequin boxeur", "pv": 100000.0, "vit": 2.8, "portee": 2.3, "elan": 1.15, "force": 0.0, "bond": 4.0, "large": 0.3, "xp": 0, "butin": "encre", "haut": 2.0, "eclats": 0, "comme": "mannequin", "modele": "mannequin_r"},
	"rature": {"nom": "Rature", "pv": 84.0, "vit": 2.9, "portee": 8.0, "elan": 0.85, "force": 18.0, "bond": 15.0, "large": 0.1, "xp": 38, "butin": "encre", "haut": 2.1},
	"astre": {"nom": "Astre", "pv": 92.0, "vit": 3.1, "portee": 7.0, "elan": 1.05, "force": 20.0, "bond": 0.0, "large": 0.3, "xp": 42, "butin": "minerai", "haut": 2.9},
	"reflet": {"nom": "Reflet", "pv": 150.0, "vit": 3.9, "portee": 1.9, "elan": 0.55, "force": 17.0, "bond": 6.5, "large": 0.0, "xp": 60, "butin": "encre", "haut": 1.85, "comme": "gobelin", "acteur": "haru", "eclats": 3},
	"bernicle": {"nom": "Bernicle", "pv": 96.0, "vit": 2.0, "portee": 3.0, "elan": 0.95, "force": 20.0, "bond": 10.0, "large": 0.35, "xp": 48, "butin": "perle", "haut": 1.7},
	"voilette": {"nom": "Voilette", "pv": 104.0, "vit": 2.8, "portee": 2.4, "elan": 1.15, "force": 21.0, "bond": 0.0, "large": 0.2, "xp": 50, "butin": "perle", "haut": 2.9},
	"harponneur": {"nom": "Harponneur", "pv": 120.0, "vit": 3.4, "portee": 8.5, "elan": 0.95, "force": 19.0, "bond": 6.0, "large": 0.05, "xp": 56, "butin": "masque", "haut": 1.85, "comme": "gobelin"},
	"ciseau": {"nom": "Ciseau", "pv": 128.0, "vit": 3.2, "portee": 4.2, "elan": 0.9, "force": 21.0, "bond": 13.0, "large": 0.15, "xp": 60, "butin": "bouton", "haut": 2.4},
	"bourrasque": {"nom": "Bourrasque", "pv": 112.0, "vit": 3.0, "portee": 7.0, "elan": 1.0, "force": 14.0, "bond": 0.0, "large": 0.35, "xp": 62, "butin": "encre", "haut": 2.9},
	"jumeau": {"nom": "Jumeau d'encre", "pv": 118.0, "vit": 3.3, "portee": 2.7, "elan": 0.8, "force": 19.0, "bond": 8.0, "large": 0.15, "xp": 50, "butin": "encre", "haut": 1.75},
	"gomme": {"nom": "Gomme", "pv": 122.0, "vit": 3.1, "portee": 4.4, "elan": 0.75, "force": 20.0, "bond": 11.0, "large": 0.2, "xp": 58, "butin": "encre_claire", "haut": 1.6},
	"compas": {"nom": "Compas", "pv": 158.0, "vit": 3.0, "portee": 2.5, "elan": 1.05, "force": 23.0, "bond": 0.0, "large": 0.1, "xp": 74, "butin": "minerai", "haut": 2.9},
	"copie": {"nom": "Copie", "pv": 146.0, "vit": 3.3, "portee": 2.5, "elan": 0.8, "force": 21.0, "bond": 9.0, "large": 0.15, "xp": 72, "butin": "encre_claire", "haut": 1.7}}
const EFFETS := {"leger+lourd": "retombe de haut et écrase tout autour", "brulant+leger": "éclate en l'air, enflamme les voisins", "leger+rebond": "tournoie et ricoche partout", "brulant+lourd": "sa défense fond pendant 7 secondes", "lourd+rebond": "part comme un boulet de canon", "brulant+rebond": "des étincelles sur cinq voisins", "collant+leger": "attire trois voisins contre lui", "collant+lourd": "cloué au sol 4 secondes", "collant+rebond": "deux ennemis claquent l'un sur l'autre", "brulant+collant": "laisse une flaque bouillante",
	"brulant+froid": "fend sa carapace, gros dégâts", "froid+lourd": "le brise : le coup le plus fort", "froid+leger": "des grêlons sur tous les voisins", "froid+rebond": "glisse très loin et renverse tout", "collant+froid": "gèle jusqu'à quatre voisins"}
const REACTIONS := {"leger+lourd": "Météore", "brulant+leger": "Feu d'artifice", "leger+rebond": "Toupie", "brulant+lourd": "Fusion", "lourd+rebond": "Boulet", "brulant+rebond": "Gerbe d'étincelles", "collant+leger": "Grappe", "collant+lourd": "Ancre", "collant+rebond": "Élastique", "brulant+collant": "Caramel",
	"brulant+froid": "Choc thermique", "froid+lourd": "Bris", "froid+leger": "Grêle", "froid+rebond": "Palet", "collant+froid": "Banquise"}
var vu: Array = []   # le Reflet se souvient des trois derniers gestes
var solide := 1.0; var poste := Vector3.ZERO   # la part de vie d'un renfort ; la place d'un mannequin
var elite := ""; var rythme := 0.0   # un champion de camp ; le temps que dure la cadence d'un tambourin
var vole := 0; var cache := false   # ce que le chapardeur a pris ; le faux-coffre fait semblant
var sonne_r := 1.6; var englue := 0.0   # combien de temps il reste sonne ; le caramel et la glu ralentissent
var prep := 0.7; var serie := 0; var geste := 0; var bouclier: Node3D; var voile := 0; var envol := 0.0; var fendu := 0.0; var apres_r := 0.0; var pouvoir := 3.0; var fort_r := 0.8; var long_r := 1.25; var sur_lanterne := false; 
var jeu; var genre := "encrier"; var sorte := "encrier"; var q0: Dictionary; var niv := 1; var pv := 26.0; var pv0 := 26.0; var mode := "naitre"; var t := 0.0; var corps: Node3D; var a: Acteur; var masque: Node3D; var essence := ""; var ess_t := 0.0; var elan := Vector3.ZERO; var large := 0.0; var pause := 1.0; var cote := 1.0; var touche := false; var vivant := true; var cercle: MeshInstance3D; var phase := randf() * 9.0; var leve := 0.0; var rang := 0; var M := {}
var camp: Dictionary = {}; var fache := false; var flane := Vector3.ZERO; var flane_t := 0.0; var plaque: Label3D; var jauge: MeshInstance3D; var heurte := []; var armure := false; var brule := 0.0; static var dit_givre := false
func _ready() -> void:
	q0 = G[genre]; _champion(); sorte = q0.get("comme", genre); collision_layer = 4; collision_mask = 1; large = q0.large; var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = maxf(0.24, 0.34 + large * 0.6); s.height = maxf(1.0, s.radius * 2.0 + 0.1); c.shape = s; c.position.y = s.height / 2 + 0.02; add_child(c); cote = 1.0 if randf() < 0.5 else -1.0; pause = randf_range(0.6, 1.8); floor_snap_length = 0.4
	if sorte == "gobelin": a = Acteur.new(q0.get("acteur", "gobelin")); corps = a; _equiper(); a.teinte = _teinte(); a.teindre(a.teinte)
	if sorte == "gobelin" and genre != "reflet": masque = a.tenir("masque", "tete", Vector3(0, 0.245, 0.012)); masque.scale = Vector3.ONE * 1.10; a.param("encre", 1.0)
	if sorte != "gobelin":
		corps = Node3D.new(); var m := Modele.creer(q0.get("modele", genre)); corps.add_child(m)
		for n in ["aileG", "aileD", "coeur", "corps", "brasG", "brasD", "piedG", "piedD", "armure", "couvercle", "yeux"]: var x := m.find_child(n, true, false); if x: M[n] = x
		if genre == "fouisseur": M.butte = Modele.creer("butte"); corps.add_child(M.butte)
	pv = q0.pv * {"": 1.0, "muraille": 2.3}.get(elite, 1.5) * (1.0 + 0.28 * rang) * (1.0 + 0.17 * (niv - 1)) * solide; pv0 = pv; add_child(corps); corps.scale = Vector3.ONE * 0.01; create_tween().tween_property(corps, "scale", Vector3.ONE * float(q0.get("taille", 1.0)), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if sorte == "noctuelle": leve = 1.35
	if genre == "copie": q0 = q0.duplicate(); M.yeux.position = Vector3(0, 0.72, 0.52); if not jeu.croquis.L.is_empty(): copier(jeu.croquis.L[-1].quoi)
	armure = q0.has("armure")
	if sorte == "mannequin": Fx.gerbe(jeu, global_position + Vector3.UP * 0.6, Color("#ecc05a"), 14, 3.0, 0.08)
	elif camp.is_empty(): fache = true; Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#5a3aa8"), 16, 3.5); Sons.jouer("encre", global_position, 0.6)
	else:
		aller("flane"); flane = global_position; _plaque(); if sorte == "epouvantail": cache = true
		if sorte == "coffre": cache = true; M.vrai = Modele.creer("coffre"); corps.add_child(M.vrai); corps.get_child(0).visible = false
func _equiper() -> void: # ce que porte chaque gobelin
	match genre:
		"archer": a.tenir("arc", "main_G", Vector3(0.012, -0.055, 0.0)); a.tenir("bandeau", "tete", Vector3(0, 0.245, 0.0))
		"chaman": a.tenir("baton", "main_D", Vector3(-0.01, -0.05, 0)); a.tenir("coiffe", "tete", Vector3(0, 0.245, 0.0))
		"garde": a.tenir("gourdin", "main_D", Vector3(-0.01, -0.05, 0)); bouclier = a.tenir("bouclier", "main_G", Vector3(0.02, -0.06, 0.02)); bouclier.scale = Vector3.ONE * 1.15
		"brute": a.tenir("gourdin", "main_D", Vector3(-0.01, -0.05, 0)).scale = Vector3.ONE * 1.35; a.tenir("bandeau", "tete", Vector3(0, 0.245, 0.0))
		"chapardeur": a.tenir("bandeau", "tete", Vector3(0, 0.245, 0.0)); a.tenir("baluchon", "main_G", Vector3(0.02, -0.06, 0.0))
		"harponneur": a.tenir("harpon", "main_D", Vector3(-0.01, -0.05, 0)); a.tenir("algue", "tete", Vector3(0, 0.245, 0.0))
		"reflet": a.tenir("epee", "main_D", Vector3(-0.012, -0.055, 0.0))
		_: a.tenir("gourdin", "main_D", Vector3(-0.01, -0.05, 0))
const TITRES := {"eclair": "l'Éclair", "muraille": "la Muraille", "petard": "le Pétard"}
func _champion() -> void: # plus grand, plus fort, et il porte un nom
	if elite == "": return
	q0 = q0.duplicate(); q0.nom = "%s %s" % [q0.nom, TITRES[elite]]; q0.xp = roundi(q0.xp * 2.4); q0.eclats = int(q0.get("eclats", 2)) + 5; q0.taille = float(q0.get("taille", 1.0)) * (1.30 if elite == "muraille" else 1.16); q0.haut *= 1.2; q0.force *= 1.15
func _sauter() -> void: # le Petard : il emporte ses voisins, et Haru s'il reste la
	var p := global_position; var j = jeu; var f := Etat.force(); Fx.cercle(j, p + Vector3.UP * 0.08, 3.0, Color("#ff7a2a")).create_tween().tween_interval(0.8); var c: MeshInstance3D = j.get_child(-1); Sons.jouer("flamme", p)
	j.plus_tard(0.85, func() -> void:
		if is_instance_valid(c): c.queue_free()
		if not j.joue: return
		Sons.jouer("boum", p); Fx.onde(j, p, 3.0, Color("#ff9a3a"), 0.4); Fx.gerbe(j, p + Vector3.UP * 0.5, Color("#ffb84a"), 36, 8.0, 0.15, 0.8, -3.0); j.choc(0.04, 0.3); if j.heros.global_position.distance_to(p) < 3.0: j.heros.recevoir(Etat.vie_max() * 0.16, p, true)
		for o in j.vivants(): if o is Ennemi and o.global_position.distance_to(p) < 3.0 + o.large: o.recevoir(f * 3.0, p, true))
func terre() -> bool: return genre == "fouisseur" and essence == "" and mode in ["flane", "rentre", "approche", "elan", "naitre"]   # sous sa butte
func _deterrer() -> void: _jeton(); aller("sonne"); sonne_r = 3.4; fache = true; Fx.gerbe(jeu, global_position, Color("#a8743a"), 26, 6.0, 0.14, 0.8, -12.0); Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, "Déterré !", Color("#ffe27a"), 1.1); Sons.jouer("boum", global_position, 0.7)
func jet(_g: String) -> void: # touche par un objet lance
	if not vivant: return
	if terre(): _deterrer()
	elif genre == "tambourin": _jeton(); aller("sonne"); sonne_r = 4.0; fendu = 4.0; param("teinte", _teinte()); Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Crevé !", Color("#ffe27a"), 1.2); Sons.jouer("boum", global_position)
	elif genre == "epouvantail" and cache: _demasquer(); aller("sonne"); sonne_r = 3.0
	elif genre == "cornu" and mode == "coup": bute(true)
func bute(fort: bool) -> void: # il a charge quelque chose de solide
	if not vivant or mode != "coup": return
	if genre != "cornu" and not fort: return
	_jeton(); aller("sonne"); sonne_r = 4.6 if fort else 3.4; Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Assommé !", Color("#ffe27a"), 1.2); Sons.jouer("golem_poing", global_position); jeu.secouer(0.2); Fx.onde(jeu, global_position, 1.8, Color("#ffe27a"), 0.3); _blesser(Etat.force() * (2.2 if fort else 1.2), Color("#ffe27a"))
func ferme() -> bool: return sorte == "bernicle" and not mode in ["coup", "sonne", "vole", "ricoche", "tombe"] and not (mode == "elan" and t > prep * 0.5) and essence != "froid"   # la coquille contre le sol
func parable() -> bool: return mode == "elan" and geste != 2 and geste != 3 and not sorte in ["voilette", "bourrasque", "epouvantail", "tambourin", "fouisseur"] and not genre in ["archer", "chaman"] and sorte != "noctuelle"
func _toucher(f: float, de: Vector3, gros := false) -> bool: # Haru, ou la lanterne qu'il protege
	if sur_lanterne: jeu.blesser_lanterne(f * 0.45); return true
	return jeu.heros.recevoir(f, de, gros)
func _armer(k := 1.0) -> void: # prepare un coup : plus ou moins long, pour qu'on ne frappe pas au metronome
	prep = q0.elan * k; geste = 0
	if genre == "harponneur" and serie == 0 and ((jeu.heros.global_position - global_position) * Vector3(1, 0, 1)).length() > 2.6: geste = 3; prep = q0.elan * k
	elif genre == "brute" and serie == 0: geste = randi() % 3; prep = q0.elan * [1.0, 1.15, 1.5][geste]
	elif a and niv > 3 and serie == 0 and not genre in ["archer", "chaman"] and randf() < 0.25: prep *= 1.5 # il retient son coup
	aller("elan"); if a: a.jouer("arc" if genre == "archer" else ("lancer" if genre == "chaman" else "elan"), (0.72 if genre == "archer" else 1.0) / maxf(0.5, prep / q0.elan), 0.1, true)
func attirer(p: Vector3) -> void: # la lame de seve ramene les creatures a elle
	if not vivant or genre in ["pilier", "brute"] or sorte == "souchard" or mode in ["naitre", "vole", "ricoche", "sonne"]: return
	fache = true; _jeton(); if mode == "elan": param("teinte", _teinte())
	aller("touche"); elan = (p - global_position).normalized() * Vector3(1, 0, 1) * 9.0
func etourdir(s: float) -> void: # un Lumignon lui brouille les idees ; les plus gros ralentissent seulement
	if not vivant or mode in ["naitre", "vole", "ricoche", "sonne", "couche", "tombe"]: return
	fache = true; if genre in ["pilier", "brute"] or sorte == "souchard" or armure: englue = maxf(englue, s * 1.6); return
	_jeton(); param("teinte", _teinte()); aller("sonne"); sonne_r = s
func _briser() -> void:
	if bouclier == null: return
	var p := bouclier.global_position; bouclier.queue_free(); bouclier = null; Fx.gerbe(jeu, p, Color("#a8683c"), 20, 5.0, 0.10); Fx.chiffre(jeu, centre() + Vector3.UP * 0.7, "Bouclier brisé !", Color("#ffd27f"), 1.0); Sons.jouer("clang", p); jeu.heros.gagner_unisson(8.0)
func _blesser(x: float, c: Color) -> void: # degats d'une reaction
	if Etat.rang("e10") > 0: x *= 1.5
	if not vivant: return
	jeu.fil.coup(self, x)
	pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 0.5, str(maxi(1, roundi(x))), c, 1.2); Fx.eclair(jeu, centre(), c, 1.0); fache = true
	if pv <= 0.0: _fin()
func _reaction(av: String, e: String) -> void: # deux Essences qui se rencontrent sur la meme creature
	var L := [av, e]; L.sort(); var k: String = "+".join(L); var c: Color = (Chose.COULEURS[av] as Color).lerp(Chose.COULEURS[e], 0.5); var f := Etat.force(); var p := centre(); var pose_ := genre == "pilier"; var autres: Array = jeu.vivants().filter(func(o: Node3D) -> bool: return o != self and o is Ennemi)
	essence = ""; ess_t = 0.0; voile = 0; apres_r = 2.2; param("teinte", _teinte()); Fx.chiffre(jeu, p + Vector3.UP * 1.0, REACTIONS[k] + " !", c.lightened(0.4), 1.3); jeu.heros.gagner_unisson(16.0); Etat.faire("re_" + k); jeu.choc(0.06, 0.22); jeu.astuce("reaction", "Deux Essences différentes sur un même ennemi se répondent. Essaie toutes les paires !")
	if k.contains("froid"): englue = 0.0
	if armure and k.contains("brulant"): armure = false; M.armure.visible = false
	match k:
		"leger+lourd": # il retombe comme une pierre du ciel
			if not pose_: _jeton(); aller("sonne"); leve = maxf(leve, 0.2)
			Fx.onde(jeu, global_position, 3.4, c, 0.4); Fx.gerbe(jeu, global_position, Color("#efe6cf"), 26, 6.0, 0.13); Sons.jouer("boum", global_position); jeu.secouer(0.25)
			for o in autres: if o.global_position.distance_to(global_position) < 3.4 + o.large: o.recevoir(f * 1.2, global_position, true)
			_blesser(f * 2.4, c)
		"brulant+leger": # il eclate en l'air et met le feu autour
			Fx.gerbe(jeu, p, Color("#ff9a3a"), 30, 8.0, 0.10, 0.9, -3.0); Fx.gerbe(jeu, p, Color("#bff6ff"), 22, 7.0, 0.09, 0.9, -3.0); Fx.onde(jeu, global_position, 4.5, c, 0.45); Sons.jouer("flamme", p)
			for o in autres: if o.global_position.distance_to(global_position) < 4.5 + o.large: o.recevoir(f * 0.6, global_position, false); if o.vivant and o.essence == "": o.sceller("brulant")
			_blesser(f * 1.4, c)
		"leger+rebond": _lancer(13.0, 1.2, 2.4)
		"lourd+rebond": _lancer(20.0, 2.0, 1.4)
		"brulant+lourd": fendu = 7.0; param("teinte", _teinte()); Fx.gerbe(jeu, p, Color("#ff7a2a"), 24, 3.0, 0.12, 0.9, -12.0); Sons.jouer("fonte", p); _briser(); _blesser(f * 0.8, c)
		"brulant+froid": # la carapace eclate
			Fx.gerbe(jeu, p, Color("#f2fbff"), 34, 6.0, 0.22, 0.9, 1.0); Fx.onde(jeu, global_position, 3.0, c, 0.35); Sons.jouer("fonte", p); _briser(); fendu = 7.0; param("teinte", _teinte()); _blesser(f * 2.0, c)
		"froid+lourd": # il part en morceaux
			_briser(); Fx.gerbe(jeu, p, Color("#e6fbff"), 34, 6.0, 0.13, 0.9, -12.0); Sons.jouer("masque", p); jeu.secouer(0.2); if not pose_ and genre != "brute": _jeton(); aller("sonne"); sonne_r = 2.2
			_blesser(f * 2.8, c)
		"froid+leger": # il pleut des grelons sur tout le monde
			Fx.gerbe(jeu, p + Vector3.UP * 3.0, Color("#e6fbff"), 40, 5.0, 0.12, 1.0, -16.0); Sons.jouer("gel", p)
			for o in autres: if o.global_position.distance_to(global_position) < 5.0 + o.large: o.recevoir(f * 0.9, global_position, false)
			_blesser(f * 1.5, c)
		"froid+rebond": _lancer(24.0, 1.7, 2.0)
		"collant+froid": # le gel gagne les voisins
			Fx.onde(jeu, global_position, 5.0, c, 0.45); Sons.jouer("gel", p); var n := 0
			for o in autres: if n < 4 and o.vivant and o.essence == "" and o.genre != "pilier" and o.global_position.distance_to(global_position) < 5.0 + o.large: n += 1; o.sceller("froid")
			_blesser(f * (1.2 if n > 0 else 1.8), c)
		"collant+leger": # tout ce qui est pres vient se coller a lui
			Fx.onde(jeu, global_position, 5.0, c, 0.4); Sons.jouer("colle", p); var n := 0; if not pose_ and genre != "brute": _jeton(); aller("sonne"); sonne_r = 2.6
			for o in autres: if n < 3 and o.global_position.distance_to(global_position) < 5.0 + o.large and o.genre != "pilier": n += 1; o._happer(global_position); o._blesser(f, c)
			_blesser(f * (1.0 if n > 0 else 1.6), c)
		"collant+lourd": # cloue au sol
			_briser(); Fx.onde(jeu, global_position, 2.2, c, 0.35); Fx.gerbe(jeu, global_position, Chose.COULEURS.collant, 22, 4.0, 0.12); Sons.jouer("boum", global_position); if not pose_ and genre != "brute": _jeton(); aller("sonne"); sonne_r = 4.0
			_blesser(f * 1.2, c)
		"collant+rebond": # deux ennemis au bout du meme elastique
			var o: Ennemi = null; for q in autres: if q.genre != "pilier" and q.global_position.distance_to(global_position) < 9.0 and (o == null or q.global_position.distance_to(global_position) < o.global_position.distance_to(global_position)): o = q
			Sons.jouer("rebond", p); if o == null: _blesser(f * 1.8, c)
			else: var mi: Vector3 = (global_position + o.global_position) / 2.0; Fx.onde(jeu, mi, 2.4, c, 0.4); o._happer(mi); if not pose_: _happer(mi)
			if o != null: o._blesser(f * 1.8, c); _blesser(f * 1.8, c)
		"brulant+collant": # une flaque de sucre bouillant
			var fl := Flaque.new(); fl.jeu = jeu; fl.amie = true; jeu.add_child(fl); fl.global_position = Vector3(global_position.x, jeu.monde.sol(global_position.x, global_position.z) + 0.06, global_position.z); Sons.jouer("fonte", p); _blesser(f * 0.9, c)
		"brulant+rebond":
			Fx.gerbe(jeu, p, Color("#ffd36b"), 26, 7.0, 0.08); Sons.jouer("croissant", p); var n := 0
			for o in autres: if n < 5 and o.global_position.distance_to(global_position) < 11.0: n += 1; jeu.fleche(p, o, f * 1.1, "etincelle")
			_blesser(f * (1.1 if n > 0 else 2.0), c)
func _figer() -> void: # FROID : une statue de glace. Le premier coup lourd la brise
	Fx.gerbe(jeu, centre(), Color("#e6fbff"), 22, 3.5, 0.10); Sons.jouer("gel", global_position)
	if genre == "brute" or sorte == "souchard" or mode in ["vole", "ricoche"]: Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, "Ralenti", Chose.COULEURS.froid, 0.9); englue = 3.6; return # trop gros pour geler d'un coup
	_jeton(); aller("sonne"); sonne_r = ess_t - 0.2; if a: a.jouer("garde", 0.01)
	if sorte == "voilette": Sons.jouer("masque", global_position); sonne_r += 1.2; jeu.astuce("voilette_f", "Une méduse gelée ne flotte plus. Frappe !")
	jeu.astuce("froid", "Gelé ! Un coup lourd le brisera net. Les plus gros sont seulement ralentis.")
func fonce() -> bool: return mode == "ricoche" or (mode == "coup" and (sorte in ["bogue", "gomme", "rature", "bernicle", "cornu"] or geste == 1)) and v_reel() > 3.0
func v_reel() -> float: return Vector2(velocity.x, velocity.z).length()
func saisissable() -> bool: return sorte != "mannequin" and vivant and mode in ["sonne", "vole", "tombe"] and large < 0.3 and not armure and not genre in ["pilier", "brute"] and sorte != "souchard" # la Poigne ne souleve pas les plus gros
func empoigne() -> void: _jeton(); aller("tenu"); fache = true; velocity = Vector3.ZERO; leve = 0.0; corps.position.y = 0.0; if a: a.jouer("chute", 1.6)
func lache() -> void: corps.get_child(0).rotation.z = 0.0; aller("sonne"); sonne_r = 0.7
func projete(u: Vector3, f: float) -> void: # lance comme un sac de noix : il renverse les autres
	corps.get_child(0).rotation.z = 0.0; global_position = jeu.heros.global_position + u * 0.9 + Vector3.UP * 0.25; aller("ricoche"); fort_r = 2.0; long_r = 0.85; heurte = [self]; elan = u * 19.0; Sons.jouer("rebond", global_position); _blesser(f * 1.3, Color("#ffe08a"))
func _happer(p: Vector3) -> void: # attire vers un point, et sonne
	if not vivant: return
	fache = true; if genre == "brute" or mode in ["naitre", "vole"]: return
	_jeton(); param("teinte", _teinte()); aller("sonne"); sonne_r = 2.4; elan = (p - global_position) * Vector3(1, 0, 1) * 5.0
func _lancer(v: float, f: float, d: float) -> void: # projete contre les murs et les autres
	if genre == "pilier": _blesser(Etat.force() * 1.5, Color("#ffe08a")); return
	_jeton(); aller("ricoche"); fort_r = f; long_r = d; heurte = [self]; var u: Vector3 = (global_position - jeu.heros.global_position) * Vector3(1, 0, 1); elan = (u.normalized() if u.length() > 0.1 else devant()) * v * (0.65 if sorte == "souchard" or genre == "brute" else 1.0); Sons.jouer("rebond", global_position); _blesser(Etat.force() * 0.5, Color("#ffe08a"))
func _plaque() -> void: # nom, niveau et vie : rouge si elle est bien plus forte que Haru
	plaque = Label3D.new(); plaque.text = "Niv. %d  %s" % [niv, q0.nom]; plaque.font_size = 40; plaque.pixel_size = 0.0055; plaque.outline_size = 14; plaque.outline_modulate = Color(0.12, 0.07, 0.24); plaque.billboard = BaseMaterial3D.BILLBOARD_ENABLED; plaque.position.y = q0.haut + 0.32; add_child(plaque)
	jauge = MeshInstance3D.new(); var b := QuadMesh.new(); b.size = Vector2(1.0, 0.09); jauge.mesh = b; var m := ShaderMaterial.new(); m.shader = load("res://shaders/jauge.gdshader"); jauge.material_override = m; jauge.position.y = q0.haut + 0.10; jauge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(jauge)
func centre() -> Vector3: return global_position + Vector3.UP * ({"souchard": 1.1, "epouvantail": 1.1, "mannequin": 0.95}.get(sorte, 0.55) + leve)
func param(p: String, v: Variant) -> void: Modele.param(corps, p, v)
func aller(m: String) -> void:
	if cache and m != "flane": _demasquer()
	if m == "sonne": elan = Vector3.ZERO
	mode = m; t = 0.0; if cercle: cercle.queue_free(); cercle = null
func restituer() -> void:
	if vole > 0: Etat.eclats += vole; vole = 0; Etat.change.emit()
func _teinte() -> Color: return Color(Chose.COULEURS[essence], 0.5) if essence != "" else (Color(0.62, 0.2, 1.0, 0.55) if voile > 0 else (Color(1.0, 0.45, 0.1, 0.4) if fendu > 0.0 else (Color(0.42, 0.40, 0.95, 0.72) if genre == "reflet" else (Color(0.95, 0.90, 1.0, 0.45) if genre == "copie" else (Color(0.10, 0.55, 0.62, 0.45) if genre == "harponneur" else {"eclair": Color(0.25, 0.75, 1.0, 0.42), "muraille": Color(1.0, 0.82, 0.30, 0.42), "petard": Color(1.0, 0.38, 0.12, 0.45)}.get(elite, Color(0, 0, 0, 0)))))))
func sceller(e: String) -> void:
	if not vivant or mode == "couche": return
	if e == "lie": jeu.fil.lier(self); return
	jeu.fil.mot(self, e)
	if genre == "gluau" and e == "collant": Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, "Même pas mal", Color("#e2f58a"), 0.8); jeu.astuce("gluau", "Un gluau EST de la glu : COLLANT ne lui fait rien. Essaie de le cuire."); return
	if vole > 0 and e == "collant": _rendre(2); aller("sonne"); sonne_r = 3.0
	if apres_r > 0.0 and e != "": Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, "Se remet : %d s" % ceili(apres_r), Color("#cfc6e8"), 0.8); return
	if essence != "" and e != "" and essence != e: _reaction(essence, e); return
	fache = true; if e == "brulant": voile = 0
	essence = e; ess_t = {"leger": 4.2, "lourd": 7.0, "rebond": 7.0, "brulant": 6.0, "collant": 8.0 if Etat.equip.charme == "caillou_zita" else 5.0, "froid": 5.4 if Etat.equip.charme == "sifflet" else 3.6}.get(e, 0.0) * (1.4 if Etat.rang("e2") > 0 else 1.0) * (1.5 if Etat.rang("e7") > 0 else 1.0); param("teinte", _teinte()); Sons.jouer("sceau", global_position)
	if e == "brulant":
		brule = 0.5; Fx.gerbe(jeu, centre(), Chose.COULEURS.brulant, 14, 3.5, 0.08); if armure: armure = false; M.armure.visible = false; Fx.gerbe(jeu, centre(), Color("#d8f7ff"), 26, 5.0, 0.11); Sons.jouer("fonte", global_position); _jeton(); aller("sonne")
	if genre == "gluau" and e == "brulant": _jeton(); aller("sonne"); sonne_r = 4.5; fendu = 4.5; Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, "Cuit !", Color("#ffb84a"), 1.1)
	if genre == "epouvantail" and e == "brulant": _jeton(); aller("sonne"); sonne_r = 3.4; fendu = 3.4; Fx.chiffre(jeu, centre() + Vector3.UP * 1.2, "De la paille !", Color("#ffb84a"), 1.1); Sons.jouer("flamme", global_position)
	if genre == "pilier": return
	if e == "froid": _figer()
	if e == "collant": Fx.gerbe(jeu, global_position + Vector3.UP * 0.2, Chose.COULEURS.collant, 16, 3.0, 0.10); Sons.jouer("colle", global_position); if genre in ["archer", "chaman"] or a: jeu.astuce("collant", "COLLANT cloue ses pieds : il frappe encore, mais ne bouge plus et ne se retourne plus. Passe derrière lui.")
	if e == "collant" and genre == "ciseau": _jeton(); aller("sonne"); sonne_r = 4.5; Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Lames collées !", Chose.COULEURS.collant, 1.0); jeu.astuce("ciseau_c", "Des ciseaux collés ne coupent plus rien. Profites-en !")
	if e == "leger" and sorte == "bernicle": _jeton(); aller("sonne"); sonne_r = 4.6; elan = Vector3.ZERO; Sons.jouer("clang", global_position); Fx.gerbe(jeu, global_position, Color("#efe6cf"), 14, 4.0); jeu.astuce("bernicle_l", "Retournée ! Elle bat des pieds : profites-en.")
	elif e == "leger":
		_briser(); _jeton(); aller("vole"); if a: a.jouer("chute", 1.4)
	elif genre == "compas" and e in ["lourd", "collant"] and mode in ["elan", "coup"]: _jeton(); aller("sonne"); sonne_r = 4.5; Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Pointe plantée !", Chose.COULEURS[e], 1.1); Sons.jouer("dalle", global_position); jeu.astuce("compas_l", "Sa pointe est coincée : il ne peut plus tourner. Profites-en !")
	elif sorte in ["noctuelle", "astre", "voilette", "bourrasque"] and e == "lourd": _jeton(); aller("sonne"); if sorte in ["astre", "bourrasque"]: sonne_r = 3.8; Sons.jouer("boum", global_position); Fx.onde(jeu, global_position, 2.0, Chose.COULEURS.lourd, 0.35)
func _jeton() -> void: if mode in ["elan", "coup"]: jeu.jetons = maxi(0, jeu.jetons - 1)
func tourner(p: Vector3, k: float) -> void:
	if essence == "collant": return
	var d := p - global_position; corps.rotation.y = lerp_angle(corps.rotation.y, atan2(d.x, d.z), k)
func devant() -> Vector3: return Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y))
func _physics_process(dt: float) -> void:
	if not vivant: return
	if mode == "couche": _couche(dt); return
	if mode == "tenu": return # dans les mains de Haru
	apres_r -= dt; if fendu > 0.0: fendu -= dt; if fendu <= 0.0: param("teinte", _teinte())
	englue -= dt; var lent := (0.42 if essence == "lourd" else (0.7 if fendu > 0.0 else 1.0)) * (0.5 if englue > 0.0 else 1.0) * (1.3 if elite == "eclair" else 1.0) * (1.35 if rythme > 0.0 else 1.0); rythme -= dt; t += dt * lent; phase += dt * lent; var h: Vector3 = jeu.heros.global_position; sur_lanterne = false
	if jeu.combat.has("lanterne") and not genre in ["archer", "noctuelle", "chaman"]: var la: Vector3 = jeu.combat.lanterne; sur_lanterne = la.distance_to(global_position) < h.distance_to(global_position) + 1.5; if sur_lanterne: h = la
	proie = null
	if genre == "gomme": # elle court d'abord aux croquis
		for c: Echo in jeu.croquis.L: if is_instance_valid(c) and c.quoi != "planche" and absf(c.global_position.y - global_position.y) < 2.4 and c.global_position.distance_to(global_position) < (11.0 if proie == null else proie.global_position.distance_to(global_position)): proie = c
		if proie != null: h = proie.global_position
	var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var v := Vector3.ZERO
	if ess_t > 0.0:
		ess_t -= dt
		if ess_t <= 0.0:
			essence = ""; param("teinte", _teinte())
			if mode == "vole": aller("tombe")
	if essence == "brulant": # il brule a petit feu
		brule -= dt
		if brule <= 0.0:
			brule = 0.6; var f := Etat.force() * (0.2 if Etat.equip.charme != "loupiote" else 0.34); pv -= f; Fx.chiffre(jeu, centre() + Vector3.UP * 0.5, str(maxi(1, roundi(f))), Color("#ff9a3a"), 0.8); Fx.gerbe(jeu, centre(), Color("#ffb84a"), 5, 2.5, 0.07, 0.5, 3.0)
			if pv <= 0.0: _fin(); return
	if mode == "vole" and essence != "leger": envol -= dt; if envol <= 0.0: aller("tombe")
	if genre == "pilier": _pilier(dt); return
	var gob := a != null; var vol := sorte == "noctuelle"; var haut := 1.15 + 0.1 * sin(phase * 2) if mode == "vole" else (1.35 + 0.12 * sin(phase * 2.6) if vol and mode != "sonne" else 0.0)
	if sorte == "astre" and mode != "vole": haut = {"elan": 4.4, "coup": 0.0, "sonne": 0.0}.get(mode, 1.5 + 0.12 * sin(phase * 2.2)) # il monte, il vise une ombre, il tombe
	if sorte == "voilette" and mode != "vole": haut = {"elan": 0.55, "coup": 0.45, "sonne": 0.0}.get(mode, 1.15 + 0.16 * sin(phase * 1.8)) # elle descend pour toucher l'eau, ou le sable
	if sorte == "bourrasque" and mode != "vole": haut = 0.0 if mode == "sonne" else 0.55 + 0.14 * sin(phase * 2.4)
	leve = lerpf(leve, haut, 1 - exp(-(5.0 if haut > 0.0 else (12.0 if sorte != "astre" else 20.0)) * dt)); corps.position.y = leve; var vit: float = q0.vit * lent * (1.0 if genre != "gomme" else 1.7 - 0.7 * pv / pv0); var portee: float = q0.portee
	if global_position.y < -14.0: global_position.y = jeu.monde.sol(global_position.x, global_position.z) + 0.3; velocity = Vector3.ZERO # passee sous le sol : on la remonte
	if not camp.is_empty(): _chez_soi(h, l)
	match mode:
		"naitre": if t > 0.5: aller("approche")
		"flane" when cache and genre == "epouvantail": # plante la depuis toujours, du moins on le croit
			if fache: _demasquer(); aller("approche"); pause = 0.5; Sons.jouer("alerte", global_position); Fx.chiffre(jeu, global_position + Vector3.UP * 2.6, "!", Color("#ff5a5a"), 1.5); jeu.astuce("epouvantail", "Cet épouvantail bouge ! Ses citrouilles s'attrapent au vol, et l'épée les renvoie. La paille, elle, craint le feu.")
		"flane" when cache: # un coffre, tout a fait ordinaire
			if fache: _demasquer(); leve = 0.4; aller("approche"); pause = 0.15; Sons.jouer("coffre", global_position); Fx.chiffre(jeu, global_position + Vector3.UP * 1.9, "!", Color("#ff5a5a"), 1.5); jeu.astuce("faux", "Un faux-coffre ! Il mord, puis il s'essouffle : c'est le moment de frapper. Un vrai coffre, lui, ne respire pas.")
		"flane": # elle vit sa vie autour de son camp
			flane_t -= dt; var f := (flane - global_position) * Vector3(1, 0, 1)
			if flane_t <= 0.0: flane_t = randf_range(2.5, 6.0); var an := randf() * TAU; var ra: float = camp.r * sqrt(randf()); flane = camp.c + Vector3(cos(an) * ra, 0, sin(an) * ra)
			if f.length() > 0.6: v = f.normalized() * vit * 0.42; tourner(flane, 1 - exp(-4 * dt))
			if gob: a.jouer("marche" if v != Vector3.ZERO else "repos", 0.8)
			if fache: aller("approche"); Sons.jouer("alerte", global_position, 0.5); if plaque: Fx.chiffre(jeu, global_position + Vector3.UP * (q0.haut + 0.5), "!", Color("#ff5a5a"), 1.5)
		"rentre":
			var f: Vector3 = (camp.c - global_position) * Vector3(1, 0, 1); v = f.normalized() * vit * 1.5; tourner(camp.c, 1 - exp(-6 * dt)); pv = minf(pv0, pv + pv0 * 0.25 * dt); if gob: a.jouer("course")
			if f.length() < camp.r * 0.6 or t > 9.0: aller("flane"); fache = false
		"approche":
			tourner(h, 1 - exp((-8.0 if bouclier == null else -2.6) * dt)); pause -= dt * lent; pouvoir -= dt * lent; var libre: bool = jeu.jetons < 2 and jeu.heros.mode != "ko" and not jeu.heros.bloque and absf(h.y - global_position.y) < (2.4 if not vol else 5.0)
			if genre in ["archer", "chaman"]: # ils reculent, et tournent autour
				v = (d.normalized() * vit if l > 9.0 else (-d.normalized() * vit if l < 5.0 else Vector3.ZERO)) + d.normalized().cross(Vector3.UP) * cote * vit * 0.4; if is_on_wall(): cote = -cote if fmod(t, 1.0) < dt else cote
				if genre == "chaman" and pouvoir <= 0.0 and jeu.vivants().any(func(o: Node3D) -> bool: return o is Ennemi and o != self and o.voile == 0): aller("chant"); a.jouer("joie", 1.3, 0.1, true); Sons.jouer("magie", global_position, 0.6)
			elif sorte == "mannequin": # il revient toujours a sa place
				var r := (poste - global_position) * Vector3(1, 0, 1); if r.length() > 0.35: v = r.normalized() * vit; pause = maxf(pause, 0.4)
				if genre == "mannequin": pause = 1.0
			elif genre == "epouvantail": v = d.normalized() * vit if l > 9.0 else (-d.normalized() * vit if l < 3.4 else Vector3.ZERO)
			elif genre == "tambourin": # il reste derriere, et donne la cadence
				var seul: bool = not jeu.vivants().any(func(o: Node3D) -> bool: return o is Ennemi and o != self and o.genre != "tambourin" and o.global_position.distance_to(global_position) < 13.0)
				v = (d.normalized() * vit if l > (7.0 if not seul else 2.6) else (-d.normalized() * vit if l < 4.0 and not seul and pause > 0.0 else Vector3.ZERO)) + d.normalized().cross(Vector3.UP) * cote * vit * 0.35
				if not seul and pouvoir <= 0.0: aller("rythme")
			elif vol or sorte == "bourrasque": # elle garde ses distances
				v = (d.normalized() * vit if l > 7.5 else (-d.normalized() * vit if l < 4.2 else Vector3.ZERO)) + d.normalized().cross(Vector3.UP) * cote * vit * 0.5
			elif l > portee + 0.2 and (libre or l > 4.6): v = d.normalized() * vit
			elif not libre or pause > 0.0: v = d.normalized().cross(Vector3.UP) * cote * vit * 0.45 - d.normalized() * (0.8 if l < 2.4 else 0.0)
			if l < portee + 0.3 and libre and pause <= 0.0 and mode == "approche": serie = 0; if gob and not genre in ["archer", "chaman", "harponneur"] and (genre == "brute" or niv > 2 and randf() < 0.4): serie = 2 if genre == "brute" else 1
			if l < portee + 0.3 and libre and pause <= 0.0 and mode == "approche": var se := serie; serie = 0; _armer(); serie = se if geste == 0 else 0; jeu.jetons += 1
			if gob and mode == "approche": a.jouer("course" if v.length() > 2.0 else ("marche" if v.length() > 0.4 else "garde"), 1.0 * lent)
		"elan": # on le voit venir : il rougit et un cercle se remplit
			if sorte == "astre" and t < prep * 0.72: v = (d * 5.0).limit_length(8.5)
			if sorte == "fouisseur" and t < prep * 0.66: v = (d * 5.0).limit_length(6.4)
			tourner(h, 1 - exp(-5 * dt) if not sorte in ["bogue", "rature", "cornu"] or t < prep * 0.8 else 0.0); var q: float = t / prep; var bon: bool = parable() and t > prep - 0.30; var tire: bool = genre in ["archer", "chaman", "epouvantail"]
			if cercle == null and not vol and not tire: cercle = Fx.cercle(jeu, global_position, 1.0, Color("#ff4a5a") if geste != 2 else Color("#b04aff"))
			if cercle: cercle.set_instance_shader_parameter("couleur", Color("#ffd23a") if bon else (Color("#ff4a5a") if geste != 2 else Color("#b04aff"))); var ra: float = {"souchard": 2.3, "astre": 1.75, "voilette": 3.1, "bernicle": 1.5, "ciseau": 1.35, "compas": 3.0, "tambourin": 3.3, "fouisseur": 1.5}.get(sorte, 1.15) if genre != "brute" else [1.5, 1.4, 3.0][geste]; cercle.global_position = global_position + devant() * ({"gobelin": 1.2, "souchard": 1.7, "bogue": 0.0, "astre": 0.0, "voilette": 0.0, "ciseau": 2.4, "compas": 0.0, "tambourin": 0.0, "fouisseur": 0.0}.get(sorte, 1.7) if geste == 0 else [0.0, 3.2, 0.0, 0.0][geste]) + Vector3.UP * 0.08; cercle.scale = Vector3(ra, 1, ra); cercle.set_instance_shader_parameter("plein", q); if sorte in ["rature", "cornu"] or geste == 3: cercle.global_position = global_position + devant() * 5.2 + Vector3.UP * 0.08; cercle.scale = Vector3(0.85, 1, 5.2); cercle.rotation.y = corps.rotation.y
			param("teinte", Color(1, 0.3, 0.3, 0.6 * q) if not bon else Color(1, 0.85, 0.3, 0.75))
			if q >= 1.0: aller("coup"); touche = false; elan = devant() * (q0.bond if geste != 1 else 13.0) * (1.0 if geste < 2 else 0.0); param("teinte", _teinte()); Sons.jouer("gobelin" if gob else ("golem_poing" if sorte == "souchard" else "encre"), global_position); if gob and not tire: a.jouer("coup3" if serie != 1 else "coup1", 1.15, 0.05, true)
		"coup": _coup(d, l, h); v = elan if t < ({"bogue": 0.85, "gomme": 0.75, "rature": 0.62, "cornu": 0.95, "noctuelle": 0.0}.get(sorte, 0.26) if geste != 1 else 0.5) else Vector3.ZERO
		"rythme": # trois coups de baguette, et tous les autres accelerent
			tourner(h, 1 - exp(-6 * dt)); if fmod(t, 0.36) < dt * lent: Sons.jouer("dalle", global_position, 0.8); Fx.onde(jeu, global_position + Vector3.UP * 0.9, 1.2, Color("#ff9a3a"), 0.25)
			if t > 1.15:
				pouvoir = 7.5; aller("approche"); pause = 1.0; Fx.onde(jeu, global_position, 9.0, Color("#ff9a3a"), 0.5); Sons.jouer("golem_pas", global_position); jeu.astuce("tambourin", "Un Tambourin accélère toute la bande, et l'épée rebondit sur sa peau. Crève-le en lui lançant quelque chose !")
				for o in jeu.vivants(): if o is Ennemi and o != self and o.genre != "tambourin" and o.global_position.distance_to(global_position) < 13.0: o.rythme = 5.5; Fx.chiffre(jeu, o.centre() + Vector3.UP * 0.8, "En cadence", Color("#ffb84a"), 0.8)
		"chant":
			tourner(h, 1 - exp(-6 * dt)); if fmod(t, 0.3) < dt * lent: Fx.gerbe(jeu, centre() + Vector3.UP * 0.6, Color("#c04fff"), 4, 2.0, 0.07, 0.6, 2.0)
			if t > 1.7: _chanter(); aller("approche"); pause = 1.6
		"sonne": # sur le dos : c'est le moment
			v = elan * exp(-7 * t) if sonne_r != 1.6 else Vector3.ZERO
			if t > (sonne_r if sorte != "noctuelle" else maxf(4.0, sonne_r)): sonne_r = 1.6; elan = Vector3.ZERO; aller("approche"); pause = 0.8
		"fuite": # le chapardeur file avec le magot
			v = -d.normalized().rotated(Vector3.UP, 0.5 * sin(phase * 1.7)) * 5.0; corps.rotation.y = lerp_angle(corps.rotation.y, atan2(v.x, v.z), 1 - exp(-9 * dt)); a.jouer("course", 1.3)
			if t > 6.5: _rendre(0); Fx.chiffre(jeu, centre() + Vector3.UP, "Oh non, mon sac !", Color("#d8ffb0"), 0.9); aller("approche"); pause = 2.5
		"touche":
			v = elan * exp(-7 * t)
			if t > 0.42: aller("approche"); pause = maxf(pause, 0.35)
		"ricoche": # REBOND : elle rebondit partout, et sur ses voisines
			v = elan * exp(-1.3 * t); corps.position.y = leve + absf(sin(t * 9.0)) * 0.5 * exp(-2 * t)
			for o in jeu.vivants(): if o != self and o is Ennemi and not heurte.has(o) and o.global_position.distance_to(global_position) < 1.0 + large + o.large: heurte.append(o); o.recevoir(Etat.force() * fort_r, global_position, true); var no: Vector3 = ((global_position - o.global_position) * Vector3(1, 0, 1)).normalized(); if no != Vector3.ZERO: Sons.jouer("rebond", global_position, 0.7); elan = elan.bounce(no) * 0.9
			if t > long_r: long_r = 1.25; fort_r = 0.8; aller("sonne" if sorte != "gobelin" else "approche")
		"tombe":
			if t > 0.45: aller("approche"); Fx.gerbe(jeu, global_position, Color("#efe6cf"), 10, 2.5); Sons.jouer("boum", global_position, 0.5)
	if not gob: _animer(v, dt)
	for o in jeu.ennemis: # ils ne se marchent pas dessus
		if o != self and o.vivant and mode != "ricoche": var r: Vector3 = (global_position - o.global_position) * Vector3(1, 0, 1); if r.length() < 1.0 + o.large + large and r.length() > 0.01: v += r.normalized() * 2.0
	if essence == "collant": v = Vector3.ZERO
	velocity = Vector3(v.x, velocity.y - 24 * dt, v.z); move_and_slide()
	if mode == "ricoche" and is_on_wall(): elan = elan.bounce(get_wall_normal()) * Vector3(1, 0, 1); Sons.jouer("rebond", global_position, 0.6)
	if not jeu.arene.is_empty() and camp.is_empty():
		var q := Vector2(global_position.x - jeu.arene[0].x, global_position.z - jeu.arene[0].z); if q.length() > jeu.arene[1] - 0.8: q = q.normalized() * (jeu.arene[1] - 0.8); global_position.x = jeu.arene[0].x + q.x; global_position.z = jeu.arene[0].z + q.y
		if sorte != "noctuelle" and jeu.monde.pres_eau(global_position.x, global_position.z, 1.0) and not jeu.monde.sur_pont(global_position.x, global_position.z): # pas de bain pendant un combat
			global_position += ((jeu.arene[0] - global_position) * Vector3(1, 0, 1)).normalized() * 0.3; global_position.y = maxf(global_position.y, jeu.monde.sol(global_position.x, global_position.z) + 0.05)
	else: var b: Vector2 = jeu.monde.bord(global_position.x, global_position.z); if b.x > -0.3 and mode in ["ricoche", "touche"] and elan.length() * exp(-(1.3 if mode == "ricoche" else 7.0) * t) > 5.0 and elan.dot(global_position - (camp.c if not camp.is_empty() else h)) > 0.0 and Ciel.ici(global_position): _bord(); return
	if jeu.arene.is_empty() or not camp.is_empty(): var b: Vector2 = jeu.monde.bord(global_position.x, global_position.z); if b.x > -0.3: var g: Vector3 = ((camp.c if not camp.is_empty() else h) - global_position) * Vector3(1, 0, 1); global_position += g.normalized() * minf(0.3, b.x + 0.3)
func _bord() -> void: # par-dessus bord ! Le vent le ramene, un peu sonne
	var p := global_position; Fx.chiffre(jeu, p + Vector3.UP * 1.6, "Par-dessus bord !", Color("#dff2ff"), 1.1); Sons.jouer("souffle", p); Fx.gerbe(jeu, p, Color("#ffffff"), 24, 5.0, 0.12); global_position = jeu.monde.au_sol(camp.c if not camp.is_empty() else p.lerp(jeu.heros.sur, 0.4)) + Vector3.UP * 0.4; velocity = Vector3.ZERO; aller("sonne"); sonne_r = 2.6; _blesser(pv0 * 0.35, Color("#dff2ff"))
var acheve := false
func _coucher() -> bool: # un guillemet ne tombe jamais seul : il attend l'autre dans sa flaque
	if genre != "jumeau" or acheve: return false
	acheve = true; var li: Ennemi = jeu.fil.jumeau(self); if li != null and li.vivant and li.genre == "jumeau" and not li.acheve: li.acheve = true; Fx.chiffre(jeu, li.centre() + Vector3.UP, "Le fil l'entraîne !", Chose.COULEURS.lie, 1.0); li._fin()
	var L: Array = jeu.vivants().filter(func(o: Node3D) -> bool: return o is Ennemi and o != self and o.genre == "jumeau" and not o.acheve and o.camp.get("id", "") == camp.get("id", ""))
	if L.any(func(o: Ennemi) -> bool: return o.mode != "couche"):
		acheve = false; pv = 1.0; _jeton(); essence = ""; ess_t = 0.0; elan = Vector3.ZERO; velocity = Vector3.ZERO; aller("couche"); leve = 0.0; corps.position.y = 0.0; param("teinte", Color(0, 0, 0, 0)); Fx.gerbe(jeu, centre(), Color("#6a48d0"), 20, 4.0, 0.10); Sons.jouer("encre", global_position); Fx.chiffre(jeu, centre() + Vector3.UP, "« ...", Color("#cfc6ff"), 1.0)
		jeu.astuce("jumeau", "Un guillemet ne tombe jamais seul : l'autre le relève. Fais-les tomber presque ensemble" + (", ou attache-les avec LIÉ." if Etat.essences.has("lie") else ".")); return true
	for o: Ennemi in L: o.acheve = true; o._fin()
	return false
func _couche(dt: float) -> void:
	t += dt; phase += dt; var c: Node3D = corps.get_child(0); var k := clampf(1.0 - t * 6.0, 0.0, 1.0) if t < 4.4 else clampf((t - 4.4) / 0.6, 0.0, 1.0); c.scale = Vector3(1.0 + 0.7 * (1.0 - k), 0.10 + 0.9 * k, 1.0 + 0.7 * (1.0 - k)); c.rotation.z = 0.12 * sin(phase * 30.0) if t > 3.6 else 0.0
	if t > 5.0: pv = pv0 * 0.5; c.scale = Vector3.ONE; c.rotation.z = 0.0; aller("approche"); pause = 0.8; Fx.chiffre(jeu, centre() + Vector3.UP, "... »", Color("#cfc6ff"), 1.0); Sons.jouer("encre", global_position); Fx.onde(jeu, global_position, 1.8, Color("#6a48d0"), 0.4)
func _couper_fil() -> void: # un ciseau coupe ce qui le tient, ou ce qui passe a portee
	var F: Fil = jeu.fil; if F.E.size() < 2: return
	var q := Geometry3D.get_closest_point_to_segment(centre() + devant() * 1.5, F.E[0].centre(), F.E[1].centre())
	if F.E.has(self) or q.distance_to(centre() + devant() * 1.5) < 1.8: Fx.chiffre(jeu, q + Vector3.UP * 0.6, "Coupé !", Chose.COULEURS.lie, 1.1); Fx.gerbe(jeu, q, Chose.COULEURS.lie, 16, 4.0); F.vider(); jeu.astuce("ciseau_f", "Un Ciseau coupe le fil dès qu'il frappe. Colle ses lames d'abord.")
func _pilier(dt: float) -> void: # il ne bouge pas : il appelle
	pouvoir -= dt; var k := clampf(1.0 - pouvoir / 1.2, 0.0, 1.0); if M.has("coeur"): M.coeur.scale = Vector3.ONE * (1.0 + 0.10 * sin(phase * 4.0) + 0.5 * k)
	if mode == "naitre" and t > 0.5: aller("approche")
	if pouvoir > 0.0: return
	pouvoir = 6.0; if jeu.vivants().size() > 6 or jeu.heros.mode == "ko": return
	Fx.onde(jeu, global_position, 2.2, Color("#ff4f9b"), 0.5); var u: Vector3 = ((jeu.heros.global_position - global_position) * Vector3(1, 0, 1)).normalized(); jeu.naitre(["goutte", "goutte", "encrier"].pick_random(), global_position + u.rotated(Vector3.UP, randf_range(-1.0, 1.0)) * 1.8)
func _chanter() -> void: # le chaman : protege le plus faible, ou crache de l'encre s'il est seul
	pouvoir = 5.5; var m: Ennemi = null
	for o in jeu.vivants(): if o is Ennemi and o != self and o.genre != "pilier" and o.voile == 0 and o.global_position.distance_to(global_position) < 13.0 and (m == null or o.pv / o.pv0 < m.pv / m.pv0): m = o
	if m == null: return
	m.voile = 3; m.pv = minf(m.pv0, m.pv + m.pv0 * 0.25); m.param("teinte", m._teinte()); Fx.onde(jeu, m.global_position, 1.8, Color("#c04fff"), 0.5); Fx.gerbe(jeu, m.centre(), Color("#c04fff"), 16, 3.0, 0.08, 0.8, 2.0); Fx.chiffre(jeu, m.centre() + Vector3.UP * 0.7, "Voile d'encre", Color("#dba8ff"), 0.9); Sons.jouer("encre", m.global_position); jeu.astuce("voile", "Un chaman voile ses alliés d'encre. Vise-le d'abord" + (", ou pose BRÛLANT pour brûler le voile." if Etat.essences.has("brulant") else " : un coup interrompt son chant."))
func _chez_soi(h: Vector3, l: float) -> void: # quand s'enerver, quand renoncer
	var loin: float = Vector2(global_position.x - camp.c.x, global_position.z - camp.c.z).length(); var ko: bool = jeu.heros.mode == "ko" or not jeu.joue
	if mode == "flane" and not ko and l < ((7.5 if sorte != "noctuelle" else 9.5) if not cache else (2.5 if genre != "epouvantail" else 5.2)) and absf(h.y - global_position.y) < 2.6 and not jeu.heros.bloque and not jeu.abri(h): fache = true
	elif fache and not mode in ["flane", "rentre", "vole", "ricoche", "fuite"] and (loin > camp.r + 13.0 or l > 17.0 or ko or jeu.abri(h)): _jeton(); aller("rentre"); fache = false; param("teinte", _teinte())
	if cache: plaque.visible = false; jauge.visible = false; return
	if plaque: plaque.visible = l < 15.0; jauge.visible = l < 15.0 and pv < pv0; plaque.modulate = Color("#fff3dc") if niv < Etat.niveau + 3 else (Color("#ffb347") if niv < Etat.niveau + 5 else Color("#ff5a5a")); if elite != "": plaque.modulate = Color("#ffd23a")
	if plaque: jauge.set_instance_shader_parameter("plein", pv / pv0)
func _coup(d: Vector3, l: float, h: Vector3) -> void:
	var f: float = q0.force * (1.0 if geste != 2 else 1.35) * (1.0 + 0.12 * rang) * (1.0 + 0.10 * (niv - 1)) * (1.4 if essence == "lourd" else 1.0)
	match sorte:
		"noctuelle":
			if not touche: touche = true; var p := centre() + devant() * 0.4; jeu.tirs.tirer(p, (h + Vector3.UP * 0.75 - p).normalized() * 9.5, f, self, true)
			if t > 0.5: _souffler(1.4, 3.0)
		"bogue":
			if not touche and l < 0.95 and absf(h.y - global_position.y) < 1.1: touche = _toucher(f, global_position)
			if t > 0.85 or (is_on_wall() and t > 0.15): _jeton(); jeu.jetons += 0; aller("sonne"); pause = randf_range(0.6, 1.6); Fx.gerbe(jeu, global_position, Color("#cbbba6"), 8, 2.5)
		"gomme": # elle roule ; un croquis touche est un croquis efface
			for c: Echo in jeu.croquis.L.duplicate():
				if is_instance_valid(c) and c.global_position.distance_to(centre()) < 1.75: jeu.croquis.retirer(c); _jeton(); aller("sonne"); sonne_r = 3.2; pause = 1.0; Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Effacé !", Color("#ffb3cf"), 1.1); Fx.gerbe(jeu, centre(), Color("#ffc2d2"), 20, 4.0); jeu.astuce("gomme", "Une Gomme efface tes croquis, puis reprend son souffle. Dessine un appât, et frappe pendant qu'elle est sonnée !"); return
			if not touche and proie == null and l < 1.05 and absf(h.y - global_position.y) < 1.2: touche = _toucher(f, global_position)
			if t > 0.75 or (is_on_wall() and t > 0.15): _jeton(); aller("sonne"); sonne_r = 1.5; pause = randf_range(0.6, 1.4); Fx.gerbe(jeu, global_position, Color("#ffc2d2"), 10, 3.0)
		"compas": # il plante sa pointe et tourne : tout pres de la pointe, ou loin, on ne risque rien
			var br: float = corps.rotation.y + corps.get_child(0).rotation.y; var u := Vector3(sin(br), 0, cos(br)); var bout := global_position + u * 2.5
			if fmod(t, 0.05) < get_physics_process_delta_time(): Fx.gerbe(jeu, bout + Vector3.UP * 0.1, Color("#6a5aa0"), 3, 1.2, 0.07, 0.7, 0.0)
			if not touche and t > 0.08 and l > 1.25 and l < 3.1 and h.y < global_position.y + 0.7 and d.normalized().dot(u) > 0.86: touche = _toucher(f, global_position)
			if t > 1.5: _jeton(); aller("sonne"); sonne_r = 1.9; pause = randf_range(0.6, 1.4); jeu.astuce("compas", "Un Compas trace un cercle. Colle-toi à sa pointe, saute, ou plante-le avec LOURD.")
		"copie":
			var po := {"planche": 3.4, "caisse": 1.9}.get(forme, 1.5) as float
			if forme == "lanterne":
				if not touche: touche = true; var p := centre() + devant() * 0.6; for k: float in [-0.22, 0.22]: jeu.tirs.tirer(p, (h + Vector3.UP * 0.75 - p).normalized().rotated(Vector3.UP, k) * 9.0, f, self, false, true)
			elif not touche and t > 0.05 and t < 0.38 and l < po and absf(h.y - global_position.y) < 1.5 and (d.normalized().dot(devant()) > 0.5 or l < 0.8): touche = true; _toucher(f, global_position, forme == "caisse")
			if t > 0.6: _souffler(1.0, 2.2)
		"cornu": # tout droit, longtemps : ce qu'il rencontre l'arrete net
			if not touche and l < 1.25 and absf(h.y - global_position.y) < 1.3: touche = _toucher(f, global_position, true)
			if t > 0.12 and (is_on_wall() or camp.is_empty() and not jeu.arene.is_empty() and Vector2(global_position.x - jeu.arene[0].x, global_position.z - jeu.arene[0].z).length() > jeu.arene[1] - 1.0 and elan.dot(global_position - jeu.arene[0]) > 0.0): bute(false); jeu.astuce("cornu", "Un Cornu ne regarde pas où il va. Fais-le foncer dans un rocher, ou dans un tonnelet !"); return
			if fmod(t, 0.09) < get_physics_process_delta_time(): Fx.gerbe(jeu, global_position + Vector3.UP * 0.1, Color("#e6c88a"), 4, 2.5, 0.12)
			if t > 0.95: _jeton(); aller("sonne"); sonne_r = 1.1; pause = randf_range(0.5, 1.4)
		"epouvantail": # une citrouille, puis une autre s'il est de bonne humeur
			if not touche and t > 0.14: touche = true; jeu.objets.jeter("citrouille", global_position + Vector3.UP * 1.7 + devant() * 0.6, h + jeu.heros.velocity * Vector3(0.35, 0, 0.35) + Vector3.UP * 0.6, self, f); Sons.jouer("arc", global_position, 0.6)
			if t > 0.55: _souffler(1.5, 2.8)
		"tambourin": # il se frappe le ventre : le sol tremble autour, on saute
			if not touche and t > 0.08: touche = true; Fx.onde(jeu, global_position, 3.3, Color("#ffb84a"), 0.35); Fx.gerbe(jeu, global_position, Color("#e6c88a"), 22, 5.0, 0.12); Sons.jouer("golem_poing", global_position); jeu.secouer(0.15); if l < 3.2 and h.y < global_position.y + 0.55: _toucher(f, global_position)
			if t > 0.7: _souffler(1.6, 2.8)
		"fouisseur": # il jaillit sous les pieds, puis cherche son souffle
			if not touche and t > 0.05 and t < 0.35 and l < 1.45 and h.y < global_position.y + 1.3: touche = _toucher(f, global_position, true)
			if t < dt_lance: Fx.gerbe(jeu, global_position, Color("#a8743a"), 24, 7.0, 0.14, 0.8, -12.0); Sons.jouer("boum", global_position, 0.6)
			if t > 0.55: _jeton(); aller("sonne"); sonne_r = 2.4; pause = randf_range(0.8, 1.8)
		"rature": # tout droit, puis elle reste plantee dans le sol
			if not touche and l < 1.05 and absf(h.y - global_position.y) < 1.5: touche = _toucher(f, global_position)
			if t > 0.62 or (is_on_wall() and t > 0.12): _jeton(); aller("sonne"); sonne_r = 2.3; pause = randf_range(0.5, 1.4); Sons.jouer("dalle", global_position, 0.6); Fx.gerbe(jeu, global_position, Color("#5a3aa8"), 12, 3.5, 0.1)
		"ciseau": # il plonge, claque, et reste plante
			if not touche and t > 0.02: _couper_fil()
			if not touche and t > 0.04 and t < 0.34 and l < 2.1 and absf(h.y - global_position.y) < 1.5 and (d.normalized().dot(devant()) > 0.6 or l < 0.8): touche = true; Sons.jouer("clang", global_position); _toucher(f, global_position)
			if t > 0.45: _jeton(); aller("sonne"); sonne_r = 1.9; pause = randf_range(0.6, 1.5); Sons.jouer("dalle", global_position, 0.6); Fx.gerbe(jeu, global_position + devant() * 1.9, Color("#efe6cf"), 12, 3.5)
		"bourrasque": # elle souffle tout droit : on s'ecarte, on se fait lourd, ou l'on recule
			var pdt := get_physics_process_delta_time(); var av: float = d.normalized().dot(devant()); if av > 0.72 and l < 9.5 and absf(h.y - global_position.y) < 2.5 and jeu.heros.mode != "esquive": jeu.heros.rafale = devant() * 7.4 * (1.0 - 0.45 * l / 9.5); jeu.astuce("bourrasque", "Elle te pousse vers le bord ! Sors de son souffle, ou cloue-la au sol avec LOURD.")
			if fmod(t, 0.09) < pdt: var o := devant().rotated(Vector3.UP, randf_range(-0.35, 0.35)) * randf_range(1.0, 7.5); Fx.gerbe(jeu, global_position + o + Vector3.UP * randf_range(0.4, 1.4), Color("#f4f8ff"), 4, 5.0, 0.10, 0.35, 0.0); if fmod(t, 0.36) < pdt: Sons.jouer("souffle", global_position, 0.6)
			if not touche and t > 0.5: touche = true; var p := centre() + devant() * 0.6; jeu.tirs.tirer(p, (h + Vector3.UP * 0.75 - p).normalized() * 11.0, f, self, false, false, true)
			if t > 1.5: _souffler(1.8, 3.2)
		"voilette": # une decharge tout autour : on s'ecarte, ou l'on saute
			if not touche and t > 0.05: touche = true; Fx.onde(jeu, global_position, 3.1, Color("#8ff0ff"), 0.35); Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#c8f6ff"), 26, 7.0, 0.07, 0.4); Fx.eclair(jeu, centre(), Color("#8ff0ff"), 1.4); Sons.jouer("croissant", global_position); if l < 3.0 and h.y < global_position.y + 0.55: _toucher(f, global_position)
			if t > 0.7: _souffler(1.6, 2.8)
		"bernicle": # elle s'arrache du sol, retombe, et reste ouverte
			if not touche and t > 0.05 and t < 0.45 and l < 1.45 and absf(h.y - global_position.y) < 1.4: touche = _toucher(f, global_position, true)
			if t > 0.45: _jeton(); aller("sonne"); sonne_r = 2.0; pause = randf_range(0.8, 1.8); Sons.jouer("dalle", global_position, 0.7); Fx.gerbe(jeu, global_position, Color("#efe6cf"), 16, 4.0)
		_ when geste == 3: # le harpon : il file droit, et ramene sa prise
			if not touche and t < 0.30:
				if t < dt_lance: _filin()
				var av := d.dot(devant()); var ec := (d - devant() * av).length()
				if av > 0.3 and av < minf(10.4, t * 60.0 + 1.0) and ec < 0.75 and absf(h.y - global_position.y) < 1.2:
					touche = true; if _toucher(f * 0.7, global_position): _ramener()
					elif jeu.heros.mode == "esquive": _jeton(); aller("sonne"); sonne_r = 3.2; a.jouer("touche", 0.6, 0.05, true); Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Harpon arraché !", Color("#8ff6ff"), 1.1); Sons.jouer("clang", global_position); return
			if t > 0.75: _souffler(0.8, 1.8)
		"astre":
			if not touche and t > 0.15: touche = true; Fx.onde(jeu, global_position, 2.4, Color("#cfd4ff"), 0.35); Fx.gerbe(jeu, global_position, Color("#cfc8f0"), 20, 5.0, 0.12); Sons.jouer("boum", global_position); jeu.secouer(0.15); if l < 1.75 and h.y < global_position.y + 0.9: _toucher(f, global_position, true)
			if t > 0.32: _jeton(); aller("sonne"); sonne_r = 2.1; pause = randf_range(0.8, 1.8)
		"souchard":
			if not touche and t > 0.10: touche = true; var p := global_position + devant() * 1.7; Fx.onde(jeu, p, 2.4, Color("#ffe0b0"), 0.35); Fx.gerbe(jeu, p, Color("#cbbba6"), 20, 5.0, 0.13); jeu.secouer(0.2); if Vector2(h.x - p.x, h.z - p.z).length() < 2.2 and h.y < global_position.y + 0.8: _toucher(f, p, true)
			if t > 1.0: _souffler(1.0, 2.2)
		"coffre":
			if not touche and t > 0.04 and t < 0.36 and l < 1.5 and absf(h.y - global_position.y) < 1.5 and d.normalized().dot(devant()) > 0.2: touche = true; Sons.jouer("dalle", global_position); _toucher(f, global_position, true)
			if t > 0.6: _jeton(); aller("sonne"); sonne_r = 2.2; pause = 1.0
		_ when genre in ["archer", "chaman"]:
			if not touche:
				touche = true; var p := centre() + devant() * 0.5 + Vector3.UP * 0.35; var vi: Vector3 = (jeu.heros.global_position + Vector3.UP * 0.75 - p).normalized()
				if genre == "archer": jeu.tirs.tirer(p, vi * 13.0, f, self, false, false, true); Sons.jouer("arc", p, 0.6)
				else: for k: float in [-0.28, 0.0, 0.28]: jeu.tirs.tirer(p, vi.rotated(Vector3.UP, k) * 7.5, f, self, true)
			if t > 0.55: _souffler(1.6, 3.2)
		_ when geste == 2: # le capitaine saute et ecrase tout autour : il faut s'ecarter
			corps.position.y = leve + 1.6 * sin(PI * minf(1.0, t / 0.30))
			if not touche and t > 0.30: touche = true; Fx.onde(jeu, global_position, 3.1, Color("#d8a0ff"), 0.4); Fx.gerbe(jeu, global_position, Color("#cbbba6"), 26, 6.0, 0.13); Sons.jouer("golem_poing", global_position); jeu.secouer(0.25); if l < 3.0 and h.y < global_position.y + 0.7: _toucher(f, global_position, true)
			if t > 1.1: _souffler(1.0, 1.8)
		_:
			var gob := a != null; var bras := (1.75 if genre != "brute" else 2.3) + (0.0 if geste == 0 else -0.4)
			if not touche and t > (0.12 if gob else 0.02) and t < (0.32 if geste != 1 else 0.55) and l < (bras if gob else 1.05 + maxf(0.0, large)) and absf(h.y - global_position.y) < 1.5 and (d.normalized().dot(devant()) > 0.35 or l < 0.6): touche = true; var mord := _toucher(f, global_position, genre == "brute" and geste == 1); if genre == "chapardeur" and mord and not sur_lanterne and vivant and vole == 0 and Etat.eclats > 0: _chaparder(); return
			if serie > 0 and t > 0.38: serie -= 1; _armer_suite(); return
			if t > (0.6 if geste != 1 else 1.0): _souffler(1.2, 2.6)
const FORMES := {"caisse": [2.4, 7.0, 2.2], "planche": [3.6, 3.0, 2.9], "bolet": [4.4, 15.0, 4.2], "lanterne": [7.5, 0.0, 3.0], "encrier": [2.6, 9.0, 4.4]} # portee, bond, vitesse
var forme := ""; var proie: Echo
func copier(id: String) -> void: # elle prend l'allure du dernier croquis ; changer la deroute
	if id == forme or not vivant: return
	var neuve := forme == ""; forme = id; q0.portee = FORMES[id][0]; q0.bond = FORMES[id][1]; q0.vit = FORMES[id][2]; if M.has("forme"): M.forme.queue_free()
	var n := Modele.creer(Echo.L[id].modele); M.corps.visible = false; M.corps.get_parent().add_child(n); M.forme = n; var de: Vector3 = Echo.L[id].demi
	if id == "planche": n.rotation.x = -PI / 2; n.position = Vector3(0, 1.3, 0); n.scale = Vector3(0.85, 1.0, 0.65)
	elif id == "caisse": n.position.y = 0.67
	M.yeux.position = {"caisse": Vector3(0, 0.80, 0.72), "planche": Vector3(0, 1.75, 0.14), "bolet": Vector3(0, 0.30, 0.34), "lanterne": Vector3(0, 0.75, 0.22), "encrier": Vector3(0, 0.62, 0.60)}[id]
	param("teinte", _teinte()); Fx.gerbe(jeu, centre(), Color("#fbf6ea"), 24, 4.0, 0.11); Sons.jouer("effacer", global_position)
	if not neuve or mode != "naitre": _jeton(); aller("sonne"); sonne_r = 2.6; Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Copié... de travers !", Color("#ffe27a"), 1.0); jeu.astuce("copie", "Une Copie imite ton dernier croquis. Dessine autre chose : elle s'emmêle, et tu peux frapper.")
func _demasquer() -> void:
	cache = false; if not M.has("vrai"): return
	M.vrai.queue_free(); corps.get_child(0).visible = true; Fx.gerbe(jeu, global_position + Vector3.UP * 0.6, Color("#efe6cf"), 14, 3.5)
const dt_lance := 0.05
func _filin() -> void: # le trait du harpon, le temps d'un eclair
	if M.has("filin") and is_instance_valid(M.filin): return
	var n := Modele.creer("harpon", false); jeu.add_child(n); M.filin = n; n.scale = Vector3.ONE * 1.3; n.rotation.y = corps.rotation.y; var p := global_position + Vector3.UP * 0.75; n.global_position = p + devant() * 0.8; Sons.jouer("arc", p)
	var c := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.03, 0.03, 1.0); c.mesh = b; var ma := StandardMaterial3D.new(); ma.albedo_color = Color("#f6efe0"); c.material_override = ma; jeu.add_child(c); c.rotation.y = corps.rotation.y; c.global_position = p; var u := devant(); var w := n.create_tween()
	w.tween_method(func(x: float) -> void: n.global_position = p + u * x; c.global_position = p + u * x * 0.5; c.scale.z = maxf(0.1, x), 0.8, 9.6, 0.16); w.tween_interval(0.08); w.tween_method(func(x: float) -> void: n.global_position = p + u * x; c.global_position = p + u * x * 0.5; c.scale.z = maxf(0.1, x), 9.6, 0.8, 0.30); w.tween_callback(func() -> void: n.queue_free(); c.queue_free())
func _ramener() -> void: # la prise arrive a ses pieds, et il frappe
	var he = jeu.heros; if he.mode == "ko": return
	he.elan = ((global_position - he.global_position) * Vector3(1, 0, 1)).limit_length(7.4) * 4.6; Sons.jouer("alerte", global_position, 0.5); jeu.astuce("harpon", "Le harponneur te ramène à lui ! Roule de côté juste quand il lance : il perd l'équilibre."); touche = true; pause = 0.2
func _chaparder() -> void:
	vole = mini(3, Etat.eclats); Etat.eclats -= vole; Etat.change.emit(); _jeton(); aller("fuite"); Fx.chiffre(jeu, centre() + Vector3.UP, "-%d éclats !" % vole, Color("#ffe27a"), 1.2); Sons.jouer("tinte", global_position); jeu.astuce("chapardeur", "Il file avec tes éclats ! Rattrape-le, ou pose COLLANT sur lui : il rendra tout, avec les intérêts.")
func _rendre(plus: int) -> void: if vole > 0: jeu.semer_eclats(centre(), vole + plus); vole = 0; Sons.jouer("tinte", global_position)
func _armer_suite() -> void: prep = 0.42; geste = 0; aller("elan"); a.jouer("elan", 1.7, 0.06, true) # le coup suivant part plus vite
func _souffler(m: float, n: float) -> void:
	if genre == "gluau" and Flaque.nombre(jeu) < 5: var fl := Flaque.new(); fl.jeu = jeu; fl.r = 1.5; fl.duree = 6.0; jeu.add_child(fl); fl.global_position = Vector3(global_position.x, jeu.monde.sol(global_position.x, global_position.z) + 0.05, global_position.z)
	_jeton(); aller("approche"); pause = randf_range(m, n); cote = -cote
func _animer(v: Vector3, dt: float) -> void:
	var c: Node3D = corps.get_child(0)
	match sorte:
		"encrier": # il s'ecrase et s'etire
			var y := 1.0 + 0.09 * sin(phase * 7.0)
			if mode == "elan": y = 1.0 - 0.35 * minf(1, t * 2)
			elif mode == "coup" and t < 0.3: y = 1.3
			c.scale = Vector3(1.0 / sqrt(y), y, 1.0 / sqrt(y)); c.position.y = 0.55 * sin(PI * minf(1, t / 0.32)) if mode == "coup" else 0.0
		"coffre": # le couvercle claque ; cache, il respire a peine
			var ouvre := {"elan": -1.0, "coup": -0.75 if t < 0.12 else 0.0, "sonne": -0.55 + 0.12 * sin(phase * 8)}.get(mode, -0.25 - 0.2 * absf(sin(phase * 6)) if v != Vector3.ZERO else -0.12) as float
			if cache: M.vrai.find_child("couvercle", true, false).rotation.x = -0.05 - 0.05 * sin(phase * 1.6); return
			M.couvercle.rotation.x = lerpf(M.couvercle.rotation.x, ouvre, 1 - exp(-16 * dt)); c.position.y = (absf(sin(phase * 7)) * 0.22 if v != Vector3.ZERO and mode != "coup" else 0.0) + (0.5 * sin(PI * minf(1, t / 0.32)) if mode == "coup" else 0.0); c.rotation.z = 0.10 * sin(phase * 7) if v != Vector3.ZERO else 0.0
		"bogue":
			var pivot := 0.42; if mode in ["coup", "ricoche"]: c.rotation.x += dt * 16.0
			elif mode == "sonne": c.rotation.x = lerp_angle(c.rotation.x, PI, 1 - exp(-12 * dt)); c.rotation.z = 0.15 * sin(phase * 14)
			else: c.rotation.x = lerp_angle(c.rotation.x, 0.0, 1 - exp(-10 * dt)); c.rotation.z = (0.12 * sin(phase * 45) if mode == "elan" else 0.10 * sin(phase * 9) * minf(1, v.length()))
			c.position = Vector3(0, pivot, 0) - c.basis * Vector3(0, pivot, 0) + Vector3.UP * absf(sin(phase * 9)) * 0.10 * minf(1, v.length()) * float(mode in ["approche", "flane"])
		"gomme":
			var u := 0.62 + 0.38 * pv / pv0; c.scale = c.scale.lerp(Vector3.ONE * u, 1 - exp(-10 * dt)); var pivot := 0.55 * u
			if mode in ["coup", "ricoche"]: c.rotation.x += dt * 17.0
			else: c.rotation.x = lerp_angle(c.rotation.x, 0.0 if mode != "sonne" else 0.35, 1 - exp(-10 * dt)); c.rotation.z = 0.10 * sin(phase * (42 if mode == "elan" else 9)) * (1.0 if mode == "elan" else minf(1.0, v.length()))
			c.position = Vector3(0, pivot, 0) - c.basis * Vector3(0, 0.55, 0) + Vector3.UP * absf(sin(phase * 9)) * 0.14 * minf(1, v.length()) * float(mode in ["approche", "flane"])
		"compas": # il marche sur ses deux pointes
			var ec := {"elan": 0.65 * minf(1.0, t / prep), "coup": 0.65, "sonne": 0.40}.get(mode, 0.22 * sin(phase * 7.0) * minf(1.0, v.length())) as float; var k := 1 - exp(-14 * dt)
			M.brasG.rotation.x = lerpf(M.brasG.rotation.x, ec, k); M.brasD.rotation.x = lerpf(M.brasD.rotation.x, -ec, k)
			if mode == "coup": c.rotation.y += dt * 9.4
			else: c.rotation.y = lerp_angle(c.rotation.y, 0.0, 1 - exp(-6 * dt))
			c.rotation.z = (0.18 * sin(phase * 15.0)) if mode == "sonne" else 0.05 * sin(phase * 7.0) * minf(1.0, v.length()); var ag: float = M.brasG.rotation.x; var pi_ := clampf(t * 3.0, 0.0, 1.0) if mode == "elan" else float(mode == "coup")
			c.position = Vector3.DOWN * 2.05 * (1.0 - cos(ag)) + c.basis * Vector3(0, 0, 2.05 * sin(ag)) * pi_ # la pointe reste plantee
		"copie":
			var y := 1.0 + 0.06 * sin(phase * 6.0); if mode == "elan": y = 1.0 - 0.25 * minf(1.0, t * 2.0)
			c.scale = Vector3(1.0 / sqrt(y), y, 1.0 / sqrt(y)); c.position.y = (0.75 if forme != "bolet" else 1.5) * sin(PI * minf(1.0, t / 0.38)) if mode == "coup" and forme != "lanterne" else 0.20 * absf(sin(phase * 6.0)) * minf(1.0, v.length()); c.rotation.z = 0.10 * sin(phase * (6.0 if mode != "sonne" else 24.0)) * (minf(1.0, v.length()) if mode != "sonne" else 1.0)
		"cornu": # il gratte la terre, puis galope
			var k := 1 - exp(-12 * dt); var al := minf(1.0, v.length() / 2.0); var vi := 9.0 if mode != "coup" else 24.0; var s := sin(phase * vi) * 0.6 * al
			for q: Array in [["brasG", s], ["piedD", s], ["brasD", -s], ["piedG", -s]]: M[q[0]].rotation.x = lerpf(M[q[0]].rotation.x, q[1], k)
			if mode == "elan": M.brasG.rotation.x = 0.7 * maxf(0.0, sin(t * 18.0))
			c.rotation.x = lerpf(c.rotation.x, {"elan": 0.20, "coup": 0.14, "sonne": -0.12}.get(mode, 0.0) as float, k); c.rotation.z = 0.16 * sin(phase * 13.0) if mode == "sonne" else 0.0; c.position.y = 0.12 * absf(sin(phase * vi * 0.5)) * al
		"epouvantail": # il sautille sur son piquet
			var k := 1 - exp((-22.0 if mode == "coup" else -9.0) * dt); var leve_: float = {"elan": 1.3, "coup": -0.3, "sonne": -0.9}.get(mode, 0.12 * sin(phase * 3.0)) as float if not cache else 0.0; var av: float = 1.3 if mode == "coup" else 0.0
			M.brasD.rotation.z = lerpf(M.brasD.rotation.z, -leve_, k); M.brasD.rotation.y = lerpf(M.brasD.rotation.y, av, k); M.brasG.rotation.z = lerpf(M.brasG.rotation.z, leve_ * 0.8, k); M.brasG.rotation.y = lerpf(M.brasG.rotation.y, -av, k)
			c.position.y = 0.45 * absf(sin(phase * 6.0)) * minf(1.0, v.length()); c.rotation.z = 0.03 * sin(phase * 1.3) if cache else (0.20 * sin(phase * 11.0) if mode == "sonne" else 0.10 * sin(phase * 6.0) * minf(1.0, v.length())); if M.has("corps"): M.corps.rotation.y = 0.0 if cache else 0.25 * sin(phase * 2.0)
		"mannequin": # il se balance sur son piquet, et se redresse
			var k := 1 - exp(-12 * dt); var am := {"sonne": 0.30, "touche": 0.42, "elan": 0.05, "tombe": 0.3}.get(mode, 0.025) as float; M.corps.rotation.z = lerpf(M.corps.rotation.z, am * sin(phase * (16.0 if am > 0.1 else 2.0)) * (exp(-2.0 * t) if mode == "touche" else 1.0), k); M.corps.rotation.x = lerpf(M.corps.rotation.x, -0.5 if mode == "touche" and t < 0.12 else 0.0, k)
			var tw := {"elan": -1.1 * minf(1.0, t / prep), "coup": 1.9 * clampf(1.0 - t * 1.6, 0.0, 1.0)}.get(mode, 0.0) as float; c.rotation.y = lerp_angle(c.rotation.y, tw if mode != "ricoche" else c.rotation.y + dt * 14.0, 1 - exp(-24 * dt) if mode != "ricoche" else 1.0); var av := {"elan": 0.7, "coup": -1.2}.get(mode, 0.0) as float; M.brasD.rotation.y = lerpf(M.brasD.rotation.y, av, k); M.brasG.rotation.y = lerpf(M.brasG.rotation.y, -av * 0.4, k); c.position.y = 0.16 * absf(sin(phase * 8.0)) * minf(1.0, v.length())
		"tambourin":
			var k := 1 - exp(-18 * dt); var bat := {"rythme": 1.0, "elan": 1.4, "coup": 0.4}.get(mode, 0.25 if mode != "sonne" else 0.0) as float; var s := sin(phase * (17.5 if mode in ["rythme", "elan"] else 7.0))
			M.brasG.rotation.x = lerpf(M.brasG.rotation.x, (-0.5 + 0.7 * s) * bat, k); M.brasD.rotation.x = lerpf(M.brasD.rotation.x, (-0.5 - 0.7 * s) * bat, k); var al := minf(1.0, v.length()); M.piedG.rotation.x = 0.6 * sin(phase * 10.0) * al; M.piedD.rotation.x = -0.6 * sin(phase * 10.0) * al
			var y := 1.0 + (0.10 * s if mode in ["rythme", "elan"] else 0.0); c.scale = Vector3(1.0 / sqrt(y), y, 1.0 / sqrt(y)); c.rotation.z = 0.22 * sin(phase * 12.0) if mode == "sonne" else 0.10 * sin(phase * 10.0) * al
		"fouisseur":
			var so := terre(); M.butte.visible = so; c.visible = not so; var s := sin(phase * 12.0)
			if so: var y := 1.0 + 0.12 * s * (1.0 if mode != "elan" else 2.0) + (0.7 * minf(1.0, t / prep) if mode == "elan" else 0.0); M.butte.scale = Vector3(1.0, y, 1.0); if v.length() > 0.5 and fmod(t, 0.16) < dt: Fx.gerbe(jeu, global_position + Vector3.UP * 0.1, Color("#a8743a"), 3, 2.0, 0.10)
			c.position.y = 1.3 * sin(PI * minf(1.0, t / 0.5)) if mode == "coup" else 0.0; M.brasG.rotation.x = -0.5 + 0.8 * s if mode != "sonne" else 0.2 * s; M.brasD.rotation.x = -0.5 - 0.8 * s if mode != "sonne" else -0.2 * s; c.rotation.z = 0.14 * s if mode == "sonne" else 0.0
		"rature": # un trait qui penche
			var k := 1 - exp((-20.0 if mode == "coup" else -8.0) * dt); c.rotation.x = lerpf(c.rotation.x, {"elan": -0.55, "coup": 1.25, "sonne": 0.8}.get(mode, 0.12) as float, k); c.rotation.z = 0.10 * sin(phase * 40.0) * float(mode in ["elan", "sonne"]) + 0.14 * sin(phase * 5.0) * float(mode == "approche"); c.position.y = 0.25 * absf(sin(phase * 6.0)) * minf(1.0, v.length()) if mode == "approche" else 0.0
		"ciseau": # il trottine sur ses anneaux, puis se couche et claque
			var k := 1 - exp((-26.0 if mode == "coup" else -9.0) * dt); var ou := {"elan": 0.62, "coup": 0.62 if t < 0.06 else 0.0, "sonne": 0.04 + 0.03 * sin(phase * 40)}.get(mode, 0.20 + 0.12 * sin(phase * 9.0)) as float; if essence == "collant": ou = 0.0
			M.brasG.rotation.z = lerpf(M.brasG.rotation.z, -ou, k); M.brasD.rotation.z = lerpf(M.brasD.rotation.z, ou, k); c.rotation.x = lerpf(c.rotation.x, {"elan": 0.45, "coup": 1.30, "sonne": 1.38}.get(mode, 0.08) as float, k); c.rotation.z = 0.14 * sin(phase * 9.0) * minf(1.0, v.length()) if mode == "approche" or mode == "flane" else 0.05 * sin(phase * 34.0) * float(mode == "sonne"); c.position.y = 0.12 * absf(sin(phase * 9.0)) * minf(1.0, v.length()) + (0.30 if mode in ["coup", "sonne"] else 0.0)
		"bourrasque": # elle gonfle, puis se vide
			var y := {"elan": 1.0 + 0.30 * minf(1.0, t / prep), "coup": 0.86 + 0.04 * sin(phase * 40.0), "sonne": 0.70}.get(mode, 1.0 + 0.05 * sin(phase * 3.0)) as float; c.scale = c.scale.lerp(Vector3(y, y if mode != "sonne" else 0.6, y), 1 - exp(-12 * dt)); c.rotation.x = lerpf(c.rotation.x, {"elan": -0.30, "coup": 0.18}.get(mode, 0.0) as float, 1 - exp(-9 * dt)); c.rotation.z = 0.10 * sin(phase * 2.0)
		"jumeau":
			var y := 1.0 + 0.08 * sin(phase * 7.0); if mode == "elan": y = 1.0 - 0.32 * minf(1.0, t * 2.0)
			elif mode == "coup" and t < 0.3: y = 1.28
			c.scale = Vector3(1.0 / sqrt(y), y, 1.0 / sqrt(y)); c.position.y = 0.6 * sin(PI * minf(1.0, t / 0.32)) if mode == "coup" else 0.22 * absf(sin(phase * 7.0)) * minf(1.0, v.length()); c.rotation.z = 0.10 * sin(phase * 7.0)
		"voilette": # le voile bat comme un coeur
			var y := 1.0 + 0.10 * sin(phase * 3.6) if mode != "elan" else 0.80 + 0.06 * sin(phase * 40.0); if mode == "sonne": y = 0.72
			c.scale = Vector3(1.0 / sqrt(y), y, 1.0 / sqrt(y)); c.rotation.x = lerpf(c.rotation.x, 0.22 * minf(1.0, v.length()) if mode != "sonne" else 0.6, 1 - exp(-6 * dt))
		"bernicle":
			var ou := {"elan": -0.55 if t > prep * 0.5 else 0.0, "coup": -0.95, "sonne": -0.60 - 0.06 * sin(phase * 9)}.get(mode, 0.0) as float; if essence == "froid": ou = -0.3
			M.couvercle.rotation.x = lerpf(M.couvercle.rotation.x, ou, 1 - exp(-14 * dt)); c.rotation.x = lerp_angle(c.rotation.x, PI * 0.96 if mode == "sonne" and essence == "leger" else 0.0, 1 - exp(-10 * dt)); c.rotation.z = (0.10 * sin(phase * 40) if mode == "elan" else (0.16 * sin(phase * 13) if mode == "sonne" and essence == "leger" else 0.05 * sin(phase * 6) * minf(1.0, v.length())))
			c.position.y = 0.75 * sin(PI * minf(1.0, t / 0.40)) if mode == "coup" else (1.05 if mode == "sonne" and essence == "leger" else 0.0)
		"astre":
			c.rotation.y += dt * (1.4 if mode != "elan" else 9.0) * float(mode != "sonne"); c.rotation.z = 0.12 * sin(phase * (2.0 if mode != "sonne" else 16.0))
		"noctuelle":
			var b := sin(phase * (17.0 if mode != "sonne" else 5.0)) * (0.75 if mode != "sonne" else 0.25); M.aileG.rotation.z = b + 0.1; M.aileD.rotation.z = -b - 0.1; c.rotation.x = -0.35 if mode == "elan" else (1.2 if mode == "sonne" else 0.12); c.position.y = 0.55 if mode != "sonne" else 0.25
		"souchard":
			var m := minf(1.0, v.length()); var s := sin(phase * 5.5) * m; M.piedG.rotation.x = 0.6 * s; M.piedD.rotation.x = -0.6 * s; var bx := {"elan": -2.6, "coup": -0.7}.get(mode, 0.0) as float; var k := 1 - exp((-18.0 if mode == "coup" else -7.0) * dt)
			M.brasG.rotation.x = lerpf(M.brasG.rotation.x, bx - 0.35 * s, k); M.brasD.rotation.x = lerpf(M.brasD.rotation.x, bx + 0.35 * s, k); c.rotation.x = lerpf(c.rotation.x, {"elan": -0.18, "coup": 0.35, "sonne": 0.25}.get(mode, 0.0) as float, k); c.rotation.z = 0.05 * s; c.position.y = absf(s) * 0.05
func recevoir(f: float, de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["naitre", "couche", "tenu"]: return
	if sorte == "astre" and leve > 2.6 and jeu.nature != "": return # trop haut pour la lame
	if terre():
		if jeu.nature == "plonge" or jeu.nature == "" and gros: _deterrer()
		else: Fx.gerbe(jeu, global_position + Vector3.UP * 0.2, Color("#a8743a"), 8, 3.0, 0.09); fache = true; jeu.astuce("fouisseur", "Il est sous terre : la lame passe au-dessus. Plonge sur sa butte, lance-lui quelque chose, ou attends qu'il sorte."); return
	if genre == "tambourin" and mode != "sonne" and not mode in ["vole", "ricoche"] and not jeu.nature in ["", "unisson", "plonge"]: # la peau est bien tendue
		fache = true; Sons.jouer("rebond", global_position); Fx.onde(jeu, centre(), 1.2, Color("#ffe0a0"), 0.25); Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, "Boing !", Color("#ffe0a0"), 0.9); jeu.heros.velocity += ((jeu.heros.global_position - global_position) * Vector3(1, 0, 1)).normalized() * 6.0; if mode == "approche": elan = ((global_position - de) * Vector3(1, 0, 1)).normalized() * 3.0; f *= 0.18; gros = false
	if genre == "reflet" and not jeu.nature in ["", "unisson"] and not mode in ["sonne", "vole", "ricoche"]:
		if vu.has(jeu.nature): Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, "Déjà vu !", Color("#b9b4ff"), 0.9); Fx.eclair(jeu, centre(), Color("#b9b4ff"), 0.6); Sons.jouer("clang", global_position, 0.7); jeu.astuce("reflet", "Un Reflet retient tes trois derniers gestes. Varie : envol, plongeon, estoc, coup lourd !"); if mode == "approche": _armer(0.6); jeu.jetons += 1
		if vu.has(jeu.nature): fache = true; return
		vu.append(jeu.nature); if vu.size() > 3: vu.pop_front()
	if ferme() and jeu.nature != "" and not jeu.nature in ["unisson", "plonge"]: Fx.eclair(jeu, centre() + Vector3.UP * 0.3, Color("#ffe9b0"), 0.5); Sons.jouer("clang", global_position, 0.7); fache = true; jeu.astuce("bernicle", "La coquille est fermée. Attends qu'elle s'ouvre pour mordre, ou retourne-la avec LÉGER."); return
	if essence == "froid" and gros and mode == "sonne": essence = ""; ess_t = 0.0; f *= 2.2; param("teinte", _teinte()); Fx.gerbe(jeu, centre(), Color("#e6fbff"), 30, 6.0, 0.12, 0.8, -10.0); Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Brisé !", Color("#dff2ff"), 1.1); Sons.jouer("masque", global_position)
	var na: String = jeu.nature; var face: bool = ((de - global_position) * Vector3(1, 0, 1)).normalized().dot(devant()) > 0.15; var reste := false; fache = true
	if na != "" and not na in ["unisson", "plonge"] and parable() and t > prep - 0.30: _contrer(); gros = true; reste = true
	elif bouclier and face and not mode in ["sonne", "touche", "vole", "ricoche", "tombe"]:
		if gros and na != "": _briser(); _jeton(); aller("sonne"); reste = true
		else: Fx.eclair(jeu, bouclier.global_position, Color("#ffe9b0"), 0.5); Sons.jouer("clang", global_position, 0.7); jeu.astuce("bouclier", "Son bouclier arrête la lame. Passe derrière, saute dessus, ou finis par un coup lourd."); return
	var dur := (sorte == "bogue" and mode in ["elan", "coup"] or sorte == "cornu" and mode in ["elan", "coup"] or forme == "caisse" and mode != "sonne") or armure; fache = true; if armure and not dit_givre: dit_givre = true; jeu.hud.toast("Sa carapace de glace arrête la lame. BRÛLANT la ferait fondre.")
	if cache: _demasquer()
	if mode in ["flane", "rentre"]: aller("approche")
	if vole > 0: _rendre(1)
	var x := f * randf_range(0.9, 1.1) * (1.5 + 0.15 * Etat.rang("l9") if mode in ["vole", "sonne"] else 1.0) * (0.25 if armure else (0.45 if dur else 1.0)) * (0.2 if voile > 0 else 1.0) * (1.6 if fendu > 0.0 else 1.0) * (1.25 if essence != "" and Etat.rang("e2") > 0 else 1.0) * (1.35 if Etat.equip.arme == "braise" and q0.get("butin") == "minerai" else 1.0); jeu.fil.coup(self, x); pv -= x; if genre == "gomme": Fx.gerbe(jeu, centre(), Color("#ffc2d2"), 9, 3.5, 0.07); Fx.chiffre(jeu, centre() + Vector3.UP * 0.5, str(maxi(1, roundi(x))), Color("#fff4c8") if not gros else Color("#ffc34a"), 1.0 if not gros else 1.35); Fx.eclair(jeu, centre(), Color("#fff6d8"), 0.7 if not gros else 1.1); Fx.gerbe(jeu, centre(), Color("#7a55d8"), 9, 4.0, 0.07); Sons.jouer("touche" if not dur else "clang", global_position)
	if voile > 0: voile -= 1; if voile == 0: Fx.gerbe(jeu, centre(), Color("#c04fff"), 18, 4.0, 0.08)
	param("teinte", Color(1, 1, 1, 1)); create_tween().tween_callback(func() -> void: param("teinte", _teinte() if vivant else Color(0, 0, 0, 0))).set_delay(0.12)
	if pv <= 0.0: _fin(); return
	if reste: return # sonne sur place
	if genre == "pilier": corps.rotation.z = 0.07; create_tween().tween_property(corps, "rotation:z", 0.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); return
	if mode == "chant": Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, "Interrompu !", Color("#dba8ff"), 0.9); pouvoir = 4.0; aller("touche"); elan = Vector3.ZERO; return
	if mode == "vole" and na == "plonge" and envol > 0.0: envol = 0.0; ess_t = minf(ess_t, 0.01); aller("tombe"); return
	var fort := (sorte == "souchard" or genre == "brute") and not gros or dur or genre == "brute" and mode in ["elan", "coup"] # le capitaine ne lache pas son coup : il faut le contrer
	if na == "envol" and not armure and sorte != "souchard" and genre != "brute" and not essence in ["lourd", "collant"] and mode != "ricoche": _jeton(); aller("vole"); envol = 1.2; if a: a.jouer("chute", 1.4)
	if na == "envol" and mode == "vole": return
	if essence == "rebond" and mode != "ricoche": _jeton(); aller("ricoche"); heurte = [self]; elan = ((global_position - de) * Vector3(1, 0, 1)).normalized() * (15.0 if sorte != "souchard" else 9.0); return
	if mode != "vole" and mode != "ricoche" and not fort and (gros or mode != "coup") and essence != "lourd" or (gros and sorte != "souchard" and genre != "brute"):
		_jeton(); if mode != "vole" and (mode != "sonne" or gros): aller("touche"); elan = ((global_position - de) * Vector3(1, 0, 1)).normalized() * (9.0 if gros else 3.5) * (0.4 if sorte == "souchard" else 1.0); if a: a.jouer("touche", 1.1, 0.03, true)
func _contrer() -> void: # frappe juste avant que son coup parte
	_jeton(); aller("sonne"); serie = 0; geste = 0; Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, "Contre !", Color("#ffe27a"), 1.2); Fx.onde(jeu, global_position, 1.8, Color("#ffd23a"), 0.35); Sons.jouer("parfait", global_position); Etat.magie = minf(Etat.magie_max(), Etat.magie + 5); jeu.heros.gagner_unisson(20.0); jeu.choc(0.10, 0.25); jeu.astuce("contre", "Contre ! Quand le cercle devient doré, frappe : l'ennemi reste sonné."); if a: a.jouer("touche", 0.6, 0.03, true)
func _exit_tree() -> void: if is_instance_valid(cercle): cercle.queue_free()
func partir() -> void: # le camp se vide sans bruit
	if not vivant: return
	restituer(); vivant = false; _jeton(); if cercle: cercle.queue_free(); cercle = null
	jeu.ennemis.erase(self); var w := create_tween(); w.tween_property(corps, "scale", Vector3.ONE * 0.01, 0.3); w.tween_callback(queue_free)
func _fin() -> void:
	if sorte == "mannequin": pv = 1.0; return # la paille ne craint rien
	if _coucher(): return
	vivant = false; _jeton(); _rendre(2); if cercle: cercle.queue_free(); cercle = null
	if plaque: plaque.queue_free(); jauge.queue_free()
	collision_layer = 0; param("teinte", Color(0, 0, 0, 0)); if q0.has("scinde"): jeu.scinder(self)
	jeu.vaincu(self); corps.position.y = 0.0
	if genre == "reflet": # une glace qui se brise
		for i in 3: Fx.gerbe(jeu, global_position + Vector3.UP * (0.4 + 0.5 * i), Color("#dfe4ff"), 14, 5.0, 0.11)
		Sons.jouer("masque", global_position); var w := create_tween(); w.tween_property(corps, "scale", Vector3.ONE * 0.01, 0.12); w.tween_callback(queue_free); return
	if elite == "petard": _sauter()
	if a: # le masque casse, le gobelin revient a lui et file
		Fx.gerbe(jeu, centre() + Vector3.UP * 0.5, Color("#2b1d45"), 22, 5.0, 0.10); masque.queue_free(); a.param("encre", 0.0); a.teinte = Color(0, 0, 0, 0); a.mine(1); a.jouer("ko", 1.0, 0.05, true); Sons.jouer("masque", global_position); var w := create_tween(); w.tween_interval(1.5); w.tween_callback(func() -> void: a.mine(2); a.jouer("joie", 1.0, 0.25); Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, ["Merci !", "Où suis-je ?", "Libre !"].pick_random(), Color("#d8ffb0"), 0.8)); w.tween_interval(1.1); w.tween_callback(func() -> void: Fx.gerbe(jeu, centre(), Color("#efe6cf"), 18, 3.0, 0.12, 0.5, -1.0); Sons.jouer("pouf", global_position)); w.tween_callback(queue_free)
	else: corps.position.y = leve; Fx.gerbe(jeu, centre(), Color("#5a3aa8"), 26, 5.0, 0.11); if not sorte in ["encrier"]: Fx.gerbe(jeu, centre(), Color("#a8e07a"), 14, 4.0, 0.08, 0.8, -2.0)
	if a == null: Sons.jouer("ko", global_position); var w := create_tween(); w.tween_property(corps, "scale", Vector3(1.5, 0.05, 1.5), 0.16); w.tween_property(corps, "scale", Vector3.ONE * 0.01, 0.14); w.tween_callback(queue_free)
