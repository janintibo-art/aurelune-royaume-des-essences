class_name Modele extends RefCounted
# Charge un .glb de Blender et lui met nos matieres (toon, visage, feuille, lueur), avec un contour d'encre.
const PERSOS := ["oumra", "tarak", "bolo", "yulka", "gribouille", "ebauche", "pate", "bobine", "ravel", "duvet", "haru_g", "epee_ciel", "epee_corne", "haru", "haru_b", "haru_c", "haru_d", "haru_e", "haru_f", "epee_maree", "papi", "epee_lune", "epee_glu", "etiquette", "epee_aube", "epee_pierre", "nilwen", "dagna", "gobelin", "pik", "epee", "arc", "masque", "encrier", "lumignon", "graine", "orwen", "tilia", "elowen", "fenn", "torvald", "mirza", "pepin", "ambrine", "mamie", "givrelin", "grelon", "colosse", "bogue", "noctuelle", "ronce", "roi_givre", "babiole", "grumo", "poisse", "ourlet", "zita", "pomme", "virgule", "tic", "toc", "brume", "sorel", "bouee", "nacre", "clapot", "sel", "harpon", "algue", "voilette", "bernicle"]
static var cache := {}
static func mat(n: String, contour := true) -> Material:
	var k := n + str(contour)
	if cache.has(k): return cache[k]
	var m := ShaderMaterial.new()
	if n == "feuille": m.shader = load("res://shaders/feuille.gdshader"); m.set_shader_parameter("forme", load("res://images/feuille.svg"))
	elif n == "herbe": m.shader = load("res://shaders/herbe.gdshader"); m.set_shader_parameter("bruits", load("res://images/bruits.png"))
	elif n.begins_with("v_"): m.shader = load("res://shaders/visage.gdshader"); m.set_shader_parameter("trait", load("res://images/%s.svg" % n))
	else:
		m.shader = load("res://shaders/toon.gdshader")
		if n == "lueur": m.set_shader_parameter("lueur", 1.1)
		if n == "decor": m.set_shader_parameter("grain", 0.34); m.set_shader_parameter("bruits", load("res://images/bruits.png"))
	if contour and not n in ["feuille", "herbe", "lueur"]:
		var c := ShaderMaterial.new(); c.shader = load("res://shaders/contour.gdshader"); m.next_pass = c
	cache[k] = m; return m
static func maillages(n: Node) -> Array[MeshInstance3D]:
	var r: Array[MeshInstance3D] = []
	if n is MeshInstance3D: r.append(n)
	for e in n.get_children(): r.append_array(maillages(e))
	return r
static func habiller(m: Mesh, nom: String, contour := true) -> void:
	for i in m.get_surface_count():
		var o := m.surface_get_material(i); if o is ShaderMaterial: continue
		var n: String = o.resource_name if o else "toon"; m.surface_set_material(i, mat("v_" + nom.get_slice("_", 0) if n == "visage" else ("decor" if n == "toon" and not nom in PERSOS else n), contour))
static func creer(nom: String, contour := true) -> Node3D:
	var s: Node3D = (load("res://modeles/%s.glb" % nom) as PackedScene).instantiate()
	for m in maillages(s): habiller(m.mesh, nom, contour)
	return s
static func maillage(nom: String, contour := true) -> Mesh:
	var s := creer(nom, contour); var m := maillages(s)[0].mesh; s.free(); return m
static func param(n: Node, p: String, v: Variant) -> void:
	for m in maillages(n): m.set_instance_shader_parameter(p, v)
