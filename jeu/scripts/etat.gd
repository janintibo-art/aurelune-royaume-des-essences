extends Node
# Tout ce que la partie retient, avec la sauvegarde.
signal change
signal message(texte: String)
const FICHIER := "user://partie.json"
signal gagne(id: String, n: int)
const PAR_NIVEAU := [0, 40, 100, 190, 310, 470, 680, 950, 1270, 1640, 2060, 2530, 3050, 3620, 4240, 4910, 5630, 6400, 7220, 8100, 9040, 10040, 11100, 12220, 13400, 14640, 15940, 17300, 18720, 20200]
var croquis: Array = []; var trait_ := 0 # ENCORE : les croquis retenus, et celui qu'on a en main
var essences: Array = []; var choisi := 0; var niveau := 1; var xp := 0; var eclats := 0; var vie := 60.0; var magie := 20.0; var faits := {}; var sac := {}; var equip := {}; var affut := {}; var arbre := {}; var rangs := {}; var quetes := {}; var royaume := {}; var lums := {}; var equipe: Array = []; var festin := 0.0; var pos := Vector3.ZERO; var fichier := FICHIER
var finesse := 2              # 2 : PC ; 1 : Quest 3 seul ; 0 : Quest 2 seul
var reglages := {"son": 0.8, "musique": 0.6, "souris": 1.0, "vr_tourne": false, "vr_peau": false, "vr_halo": false, "vr_geste": true, "vr_pad": false, "combats": 0.5, "grand": false}
func _ready() -> void:
	if OS.has_feature("quest"): finesse = 0 if OS.get_model_name().to_lower().contains("quest 2") else 1
	if OS.has_environment("FINESSE"): finesse = clampi(int(OS.get_environment("FINESSE")), 0, 2)
	if finesse < 2: Engine.max_physics_steps_per_frame = 3; get_viewport().mesh_lod_threshold = [4.0, 2.5][finesse]; RenderingServer.directional_shadow_atlas_set_size([1024, 2048][finesse], true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD if finesse == 0 else RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW)
	if FileAccess.file_exists("user://reglages.json"):
		var r: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://reglages.json"))
		if r is Dictionary: _lire_reglages(r)
func _lire_reglages(r: Dictionary) -> void: # un reglage abime garde sa valeur d'origine
	for k: String in reglages:
		if not r.has(k): continue
		if reglages[k] is bool:
			if r[k] is bool: reglages[k] = r[k]
		elif r[k] is float or r[k] is int: reglages[k] = clampf(float(r[k]), 0.4 if k == "souris" else 0.0, 2.0 if k == "souris" else 1.0)
func neuf() -> void: croquis = []; trait_ = 0; essences = []; choisi = 0; niveau = 1; xp = 0; eclats = 0; faits = {}; sac = {"relieur": 1, "veste": 1}; equip = {"arme": "relieur", "tenue": "veste", "charme": ""}; affut = {}; arbre = {}; rangs = {}; quetes = {}; royaume = {}; lums = {}; equipe = []; festin = 0.0; pos = Vector3.ZERO; vie = vie_max(); magie = magie_max(); change.emit()
func fait(id: String) -> bool: return faits.has(id)
func faire(id: String) -> void:
	if not faits.has(id): faits[id] = true; change.emit()
func vie_max() -> float: return 60.0 + (niveau - 1) * 12.0 + (30.0 if fait("bati_auberge") else 0.0) + 12.0 * niv("potager") + (4.0 * total() if equip.charme == "couronne" else 0.0) + 10.0 * rang("c1") + 20.0 * rang("c6") + _tenue("vie")
func niv(b: String) -> int: return int(royaume.get(b, {}).get("n", 0))   # niveau d'un batiment des Terrasses, 0 : pas bati
func total() -> int: # tous les niveaux du royaume, de 0 a 18
	var n := 0; for b: String in royaume: n += int(royaume[b].n)
	return n
func magie_max() -> float: return 20.0 + (niveau - 1) * 3.0 + (12.0 if fait("bati_arbre") else 0.0) + 5.0 * niv("vivier") + (1.0 * total() if equip.charme == "couronne" else 0.0) + 5.0 * rang("e1") + (10.0 if equip.charme == "anneau" else 0.0)
func dur() -> int: return clampi(roundi(reglages.combats * 2.0), 0, 2) # 0 : tranquilles, 1 : normaux, 2 : corses
func force() -> float: return force_vue() * [1.3, 1.0, 0.8][dur()]
func force_vue() -> float: return (10.0 + (niveau - 1) * 2.0 + (5.0 if fait("bati_forge") else 0.0) + force_arme(equip.arme)) * (1.0 + 0.06 * rang("l1")) * (1.2 if festin > 0.0 else 1.0) * (1.0 + 0.01 * total() if equip.charme == "couronne" else 1.0)
func force_arme(id: String) -> float: return float(Butin.OBJETS[id].force) + 2.0 * int(affut.get(id, 0))
func _tenue(q: String) -> float: return float(Butin.OBJETS[equip.tenue][q])
func garde() -> float: return _tenue("garde") + (0.10 if equip.charme == "broche" else 0.0) + 0.10 * rang("c8")
func souffle() -> float: return 1.2 * (1.0 + 0.6 * rang("e4")) * (1.5 if equip.charme == "anneau" else 1.0)   # magie rendue par seconde
func cout_croissant() -> float: return (5.0 if equip.arme == "aube" else 7.0) - 2.0 * rang("e8")
func sceaux() -> int: return 2 + rang("e5")
func delai_ronde() -> float: return (15.0 if rang("c3") > 0 else 22.0) * (0.65 if equip.charme == "montre" else 1.0)
# ---------------- le sac
func a(id: String) -> int: return eclats if id == "eclats" else int(sac.get(id, 0))
func ajouter(id: String, n := 1, dire := true) -> void:
	if id == "eclats": eclats += n
	else: sac[id] = a(id) + n; if n > 0 and dire: faits["objet_" + id] = true
	if id != "eclats" and int(sac[id]) <= 0: sac.erase(id)
	if dire and n > 0: gagne.emit(id, n)
	change.emit()
func peut(prix: Dictionary) -> bool:
	for k: String in prix: if a(k) < int(prix[k]): return false
	return true
func payer(prix: Dictionary) -> void: for k: String in prix: ajouter(k, -int(prix[k]), false)
func equiper(id: String) -> void: # reprendre un charme deja porte le retire
	var g: String = Butin.OBJETS[id].genre
	equip[g] = "" if g == "charme" and equip.charme == id else id; vie = minf(vie, vie_max()); magie = minf(magie, magie_max()); change.emit()
func prix_affut(id: String) -> Dictionary: var n := int(affut.get(id, 0)); return {} if n >= 3 + niv("fabrique") else {"minerai": n + 1, "encre": 2 * (n + 1)}
# ---------------- l'evolution
func rang(id: String) -> int: return int(arbre.get(id, 0))
func premier_feuillet() -> bool: return Butin.ARBRE.keys().all(func(k: String) -> bool: return int(Butin.ARBRE[k].l) > 4 or rang(k) >= int(Butin.ARBRE[k].max)) # tout y est ecrit
func prix_page(id: String) -> int: return int(Butin.ARBRE[id].get("prix", 1))
func a_ecrire() -> bool: return Butin.ARBRE.keys().any(func(k: String) -> bool: return peut_ecrire(k)) # une page au moins est a sa portee
func peut_ecrire(id: String) -> bool: return points() >= prix_page(id) and ouvert(id) and rang(id) < int(Butin.ARBRE[id].max)
func depense() -> int:
	var n := 0
	for k: String in arbre: n += int(arbre[k]) * prix_page(k)
	return n
func points() -> int: return niveau - 1 + a("page") - depense()
func ouvert(id: String) -> bool: # la page du dessus est ecrite
	var q: Dictionary = Butin.ARBRE[id]; return q.l == 0 or rang(id.left(1) + str(int(q.l))) > 0
func apprendre(id: String) -> bool:
	if not peut_ecrire(id): return false
	var v := vie_max(); var m := magie_max(); arbre[id] = rang(id) + 1; vie += vie_max() - v; magie += magie_max() - m; change.emit(); return true
func oublier() -> void: arbre = {}; vie = minf(vie, vie_max()); magie = minf(magie, magie_max()); change.emit()
func _rattraper() -> void: # une partie d'avant le sac : on rend ce que les coffres et le gardien auraient donne
	for q: Array in [["coffre1", "rosee", 2], ["coffre2", "plume", 1], ["coffre3", "anneau", 1], ["coffre3", "page", 1], ["sceau", "coeur", 1], ["sceau", "page", 1]]: if fait(q[0]): ajouter(q[1], q[2], false)
	for id: String in Butin.PIERRES: if fait(Butin.PIERRES[id].vieux): faits["pierre_" + id] = true
	for i in 6: if pos.z < Butin.REGIONS[i][4] or fait("sceau"): faits["vu_%d" % i] = true
	var forge := {"encre": 3, "masque": 2, "minerai": 1}; if fait("c_gobelins"): for k: String in forge: ajouter(k, forge[k], false)
func gagner(x: int) -> bool: # vrai si un niveau est passe
	xp += x; var n := niveau
	while niveau < PAR_NIVEAU.size() and xp >= PAR_NIVEAU[niveau]: niveau += 1
	if niveau > n: vie = vie_max(); magie = magie_max()
	change.emit(); return niveau > n
func courante() -> String: return "" if essences.is_empty() else str(essences[choisi % essences.size()])
func tourner(n: int) -> void:
	if courante() == "encore" and trait_ + n >= 0 and trait_ + n < croquis.size(): trait_ += n; change.emit(); return # d'un croquis a l'autre, puis au mot suivant
	trait_ = 0
	if essences.size() > 1: choisi = posmod(choisi + n, essences.size()); change.emit()
const VERSION := 3
var fichier_reglages := "user://reglages.json" # les essais ecrivent ailleurs, pour ne pas changer ceux du joueur
var souci := ""               # apres charger() : "", "secours" (copie reprise), "abime" ou "futur"
func _ecrire(chemin: String, s: String, copie: bool) -> bool: # a cote d'abord, relu, puis mis a la place : une coupure ne detruit rien
	var f := FileAccess.open(chemin + ".neuf", FileAccess.WRITE)
	if f == null: return false
	var bon := f.store_string(s); f.close()
	if not bon or FileAccess.get_file_as_string(chemin + ".neuf") != s: return false
	if copie and FileAccess.file_exists(chemin): # l'ancienne devient la copie de secours ; illisible, on la met de cote
		if DirAccess.rename_absolute(chemin, chemin + (".secours" if not _lire(chemin).is_empty() else ".abime")) != OK: return false
	return DirAccess.rename_absolute(chemin + ".neuf", chemin) == OK
var tache := -1; var ecrit := true # l'ecriture se fait a cote du jeu, sans figer l'image
func finir() -> bool: # attend la fin de l'ecriture ; faux si elle a rate
	if tache >= 0: WorkerThreadPool.wait_for_task_completion(tache); tache = -1
	return ecrit
func _exit_tree() -> void: finir()
func sauver() -> bool: # rend le resultat de l'ecriture d'avant ; finir() donne celui de celle-ci
	var avant := finir(); var ou := fichier; var s := JSON.stringify({"v": VERSION, "royaume": royaume, "lums": lums, "equipe": equipe, "quetes": quetes, "sac": sac, "equip": equip, "affut": affut, "arbre": arbre, "rangs": rangs, "croquis": croquis, "essences": essences, "choisi": choisi, "niveau": niveau, "xp": xp, "eclats": eclats, "faits": faits, "pos": [pos.x, pos.y, pos.z]})
	tache = WorkerThreadPool.add_task(func() -> void: ecrit = _ecrire(ou, s, true)); return avant
func existe() -> bool: finir(); return [fichier, fichier + ".neuf", fichier + ".secours"].any(func(c: String) -> bool: return FileAccess.file_exists(c))
func _lire(chemin: String) -> Dictionary: # vide si la partie n'est pas lisible
	if not FileAccess.file_exists(chemin): return {}
	var l := JSON.new(); if l.parse(FileAccess.get_file_as_string(chemin)) != OK or not l.data is Dictionary: return {}
	var d: Dictionary = l.data
	for k: String in ["choisi", "niveau", "xp", "eclats"]: if not _nombre(d.get(k)): return {}
	if not d.get("essences") is Array or not d.get("faits") is Dictionary or not d.get("pos") is Array or d.pos.size() != 3 or not d.pos.all(_nombre) or not _nombre(d.get("v", 1)): return {}
	return d
func _nombre(x: Variant) -> bool: return (x is float or x is int) and is_finite(float(x))
func charger() -> bool:
	finir(); souci = "abime"; var d := _lire(fichier)
	if d.is_empty():
		for s: String in [".neuf", ".secours"]: if d.is_empty(): d = _lire(fichier + s)
		if d.is_empty(): return false
		souci = "secours"
	else: souci = ""
	if int(d.get("v", 1)) > VERSION: souci = "futur"; return false
	for k: String in ["sac", "equip", "affut", "arbre", "rangs", "quetes", "royaume", "lums"]: # une page abimee est laissee blanche, le reste se lit
		if not d.get(k, {}) is Dictionary: d.erase(k)
	for k: String in ["sac", "affut", "arbre", "rangs", "lums"]:
		if d.has(k): for c: String in d[k].keys(): if not _nombre(d[k][c]): d[k].erase(c)
	croquis = (d.get("croquis", []) if d.get("croquis", []) is Array else []).filter(func(c: Variant) -> bool: return c is String and c in Echo.ORDRE); trait_ = 0
	essences = d.essences.filter(func(c: Variant) -> bool: return c is String and Chose.NOMS.has(c)); choisi = maxi(0, int(d.choisi)); niveau = clampi(int(d.niveau), 1, PAR_NIVEAU.size()); xp = int(d.xp); eclats = int(d.eclats); faits = {}; for k: String in d.faits: if d.faits[k]: faits[k] = d.faits[k]
	pos = Vector3(d.pos[0], d.pos[1], d.pos[2]); _lire_sac(d); vie = vie_max(); magie = magie_max(); change.emit(); return true
func _lire_sac(d: Dictionary) -> void: # on ne garde que ce qui existe vraiment
	sac = {"relieur": 1, "veste": 1}; equip = {"arme": "relieur", "tenue": "veste", "charme": ""}; affut = {}; arbre = {}; rangs = {}; quetes = {}; royaume = {}; lums = {}; equipe = []; festin = 0.0
	for k: String in d.get("lums", {}): if Lumi.L.has(k): lums[k] = clampi(int(d.lums[k]), 0, 9999999)
	if d.get("equipe") is Array: for k: Variant in d.equipe: if k is String and lums.has(k) and not k in equipe and equipe.size() < 3: equipe.append(k)
	if int(d.get("v", 1)) < 2: _rattraper(); return
	for k: String in d.get("sac", {}): if Butin.OBJETS.has(k) and int(d.sac[k]) > 0: sac[k] = int(d.sac[k])
	for g: String in Butin.PRISES: var id := str(d.get("equip", {}).get(g, "")); if a(id) > 0 and Butin.OBJETS[id].genre == g: equip[g] = id
	for k: String in d.get("affut", {}): if Butin.OBJETS.has(k): affut[k] = clampi(int(d.affut[k]), 0, 6)
	for k: String in d.get("quetes", {}): if Quetes.L.has(k) and d.quetes[k] is Dictionary: quetes[k] = {"e": clampi(int(d.quetes[k].get("e", 0)), 0, 2), "n": int(d.quetes[k].get("n", 0))}
	if str(d.get("quetes", {}).get("suivie", "")) in Quetes.L: quetes["suivie"] = str(d.quetes.suivie)
	for k: String in d.get("royaume", {}): if Royaume.L.has(k) and d.royaume[k] is Dictionary: royaume[k] = {"n": clampi(int(d.royaume[k].get("n", 0)), 0, 3), "s": maxf(0.0, float(d.royaume[k].get("s", 0.0)))}
	for k: String in d.get("rangs", {}): rangs[k] = int(d.rangs[k])
	for k: String in d.get("arbre", {}): if Butin.ARBRE.has(k): arbre[k] = clampi(int(d.arbre[k]), 0, int(Butin.ARBRE[k].max))
	if points() < 0: arbre = {}
func garder_reglages() -> void:
	_ecrire(fichier_reglages, JSON.stringify(reglages), false)
