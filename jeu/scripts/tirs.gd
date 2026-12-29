class_name Tirs extends Node3D
# Graines et boules d'encre. Une chose qui porte REBOND les renvoie : vers une clochette, sinon vers celui qui a tire. Un coup d'epee aussi.
var jeu; var L: Array[Dictionary] = []; var cloches: Array[Dictionary] = []
func tirer(p: Vector3, v: Vector3, force: float, de: Node3D = null, encre := false, braise := false, empenne := false) -> void:
	var n := Modele.creer("noyau" if not empenne else "fleche", false); add_child(n); n.global_position = p; if empenne: n.scale = Vector3.ONE * 1.3; Modele.param(n, "teinte", Color(0.5, 0.12, 0.7, 0.6))
	if encre: n.scale = Vector3.ONE * 1.15; Modele.param(n, "teinte", Color(0.36, 0.16, 0.75, 0.85))
	if braise: n.scale = Vector3.ONE * 1.2; Modele.param(n, "teinte", Color(1.0, 0.42, 0.10, 0.9))
	L.append({"n": n, "v": v, "f": force, "de": de.get_instance_id() if de else 0, "t": 0.0, "ami": false, "braise": braise, "empenne": empenne}); Sons.jouer("crache", p, 0.6)
func vider() -> void:
	for q in L: if is_instance_valid(q.n): q.n.queue_free()
	L.clear()
func cloche(id: String, n: Node3D, f: Callable) -> void: cloches.append({"id": id, "n": n, "f": f})
func _vue(a: Vector3, b: Vector3) -> bool: return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty()
func _renvoyer(q: Dictionary, p: Vector3, c: Chose) -> void: # la graine repart
	q.ami = true; q.t = 0.0; Sons.jouer("rebond", p); Fx.onde(jeu, p, 1.0, Chose.COULEURS.rebond, 0.3); var m := 1e9; var ou := Vector3.ZERO; var haut := p + Vector3.UP * 0.9 if c == null else c.global_position + Vector3.UP * (c.demi.y + 0.5)
	for k in cloches:
		var b: Vector3 = k.n.global_position + Vector3.UP * 1.7; var d := b.distance_to(p); if d < 17.0 and d < m and _vue(haut, b - (b - haut).normalized() * 0.8): m = d; ou = b
	var de: Node3D = instance_from_id(q.de) if q.de != 0 else null
	if m > 1e8 and is_instance_valid(de) and de.vivant: ou = de.centre()
	elif m > 1e8: ou = p - q.v
	q.n.global_position = haut if c else p; q.v = (ou - q.n.global_position).normalized() * maxf(13.0, q.v.length() * 1.3)
func parer(p: Vector3, vers: Vector3, r: float, a: float) -> int: # l'epee renvoie ce qui passe a sa portee
	var n := 0
	for q in L: var d: Vector3 = (q.n.global_position - p) * Vector3(1, 0, 1); if not q.ami and not q.has("lot") and not q.has("bouchon") and d.length() < r + 0.4 and (d.normalized().angle_to(vers) < a or d.length() < 0.7): _renvoyer(q, q.n.global_position, null); n += 1
	return n
func _physics_process(dt: float) -> void:
	for q in L.duplicate():
		q.t += dt; var p: Vector3 = q.n.global_position; var s: Vector3 = p + q.v * dt; q.n.rotation += Vector3(7, 4, 0) * dt * float(not q.empenne); var fin: bool = q.t > 3.2
		for c: Chose in jeu.choses:
			if not c.visible: continue
			var r := s - c.global_position; if absf(r.x) > c.demi.x + 0.28 or absf(r.z) > c.demi.z + 0.28 or absf(r.y) > c.demi.y + 0.35 or q.t < 0.05: continue
			if c.ressort() and not q.ami and not c.stable(): fin = true; jeu.bazar.reserve.devie(); continue
			if c.ressort() and not q.ami: _renvoyer(q, p, c); s = q.n.global_position; c.ecrase = 0.6; break
			elif not c.ressort(): fin = true; if q.braise and c.genre == "caisse" and c.actif: jeu.posees.erase(c); c._consumer()
		if q.ami:
			for k in cloches: if s.distance_to(k.n.global_position + Vector3.UP * 1.7) < 0.95: k.f.call(); fin = true
			for e: Node3D in jeu.vivants():
				if s.distance_to(e.centre()) > 0.9 + e.large: continue
				fin = true
				if e.has_method("graine"): e.graine()
				else: e.recevoir(q.f * 2.0, p, true)
		else:
			var h: Vector3 = jeu.heros.global_position; if Vector2(s.x - h.x, s.z - h.z).length() < 0.55 and s.y > h.y - 0.2 and s.y < h.y + 1.6: fin = jeu.heros.recevoir(q.f, p) or fin
		if not fin and s.distance_to(p) < 3.0: var m := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, s, 1)); if not m.is_empty() and not m.collider is Chose: fin = true
		if fin: Fx.gerbe(jeu, p, Color("#ffb84a") if not q.ami else Chose.COULEURS.rebond, 10, 3.0, 0.07); q.n.queue_free(); L.erase(q)
		else:
			q.n.global_position = s; if q.empenne and absf(q.v.normalized().y) < 0.98: q.n.look_at(s - q.v)
