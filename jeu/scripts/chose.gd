class_name Chose extends AnimatableBody3D
# Une chose qui accepte une Essence. Genres : rocher, caisse (se pousse), radeau (traverse le canal), poids (plateau de la balance), souche (ne bouge pas), masse (tombe sur un levier), contrepoids (pend au treuil)
const NOMS := {"leger": "LÉGER", "lourd": "LOURD", "rebond": "REBOND"}; const COULEURS := {"leger": Color("#7ff0ff"), "lourd": Color("#ff9c3a"), "rebond": Color("#ff7ac0")}; const REBOND := 17.0
var jeu; var genre := "caisse"; var id := ""; var essence := ""; var depart := Vector3.ZERO; var but := Vector3.ZERO; var demi := Vector3(0.67, 0.67, 0.67); var rayon := 1.4; var t := 0.0; var corps: Node3D; var vy := 0.0; var pousse := Vector3.ZERO; var bornes := Rect2(); var va := 0.0; var attend := 0.0; var secoue := 0.0; var ecrase := 0.0; var libre_y: Callable; signal pose_fort
func _ready() -> void:
	sync_to_physics = genre == "radeau"; collision_layer = 1 | 8; collision_mask = 0; corps = Modele.creer("rocher" if genre in ["rocher", "poids", "masse", "contrepoids"] else ("souche" if genre == "souche" else "caisse")); add_child(corps); var c := CollisionShape3D.new(); _forme.call_deferred()
	if genre == "rocher": corps.scale = Vector3.ONE * 1.35; var s := BoxShape3D.new(); s.size = Vector3(5.2, 3.0, 2.4); c.shape = s; demi = Vector3.ONE * 1.5; rayon = 2.6
	elif genre == "souche": corps.position.y = -0.5; var s := CylinderShape3D.new(); s.radius = 0.86; s.height = 1.0; c.shape = s; demi = Vector3(0.86, 0.5, 0.86); rayon = 1.5
	elif genre in ["poids", "masse", "contrepoids"]: corps.scale = Vector3.ONE * 0.62; var s := SphereShape3D.new(); s.radius = 0.8; c.shape = s; demi = Vector3.ONE * 0.75; rayon = 1.3
	else: var s := BoxShape3D.new(); s.size = demi * 2.0; c.shape = s
	if genre == "radeau": corps.scale = Vector3(1.7, 0.75, 1.7); (c.shape as BoxShape3D).size = Vector3(2.3, 1.0, 2.3); demi = Vector3(1.15, 0.5, 1.15); rayon = 1.8
	add_child(c); depart = position; if not libre_y.is_valid(): libre_y = func() -> float: return depart.y
var taille := Vector3.ONE
func _forme() -> void: taille = corps.scale
func centre() -> Vector3: return global_position
func sceller(e: String) -> void:
	essence = e; attend = 0.0; Modele.param(corps, "teinte", Color(COULEURS[e], 0.55) if e != "" else Color(0, 0, 0, 0)); Sons.jouer("sceau" if e != "" else "effacer", global_position)
	if e != "": Fx.gerbe(jeu, global_position + Vector3.UP * demi.y, COULEURS[e], 16, 3.5)
func dessous() -> bool: # quelqu'un sous la chose : elle attend pour retomber
	var h: Vector3 = jeu.heros.global_position; return Vector2(h.x - global_position.x, h.z - global_position.z).length() < rayon + 0.3 and h.y < global_position.y - demi.y * 0.5
func porte_heros() -> bool: var h: Vector3 = jeu.heros.global_position; return absf(h.x - global_position.x) < demi.x + 0.3 and absf(h.z - global_position.z) < demi.z + 0.3 and h.y > global_position.y + demi.y - 0.25 and h.y < global_position.y + demi.y + 0.5
func ressort() -> bool: return essence == "rebond" and genre in ["caisse", "souche", "rocher"]
func poussee(d: Vector3) -> void: if genre == "caisse" and essence != "lourd": pousse = d
func _physics_process(dt: float) -> void:
	t += dt; var flotte := 0.10 * sin(t * 1.7) if essence == "leger" else 0.0; corps.rotation.z = lerpf(corps.rotation.z, 0.06 * sin(t * 1.1) if essence == "leger" else 0.0, dt * 4); var p := position
	if ressort() and porte_heros() and jeu.heros.is_on_floor() and jeu.heros.velocity.y <= 0.1: ecrase = 1.0; jeu.heros.rebondir(REBOND)
	ecrase = move_toward(ecrase, 0.0, dt * 2.2); var ec := 1.0 - 0.35 * ecrase * cos(ecrase * 9.0) + (0.03 * sin(t * 7.0) if essence == "rebond" else 0.0); corps.scale = taille * Vector3(1.0 / sqrt(ec), ec, 1.0 / sqrt(ec))
	match genre:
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
			if essence == "leger": vy = 0.0; p.y = lerpf(p.y, s + 0.45 + flotte, 1 - exp(-4 * dt))
			elif p.y > s + 0.01: p.y = _tombe(p.y, s, dt)
			else: p.y = s
			if pousse != Vector3.ZERO: # se pousse le long d'un seul axe
				var v := pousse * (2.6 if essence == "leger" else 1.7) * dt
				if bornes.has_point(Vector2(p.x + v.x, p.z + v.z)): p += v; va += dt
				if va > 0.35: va = 0.0; Sons.jouer("pousse", global_position, 0.5)
				pousse = Vector3.ZERO
		"radeau": # leger, il glisse avec le vent vers l'autre rive ; sinon il flotte et revient
			var v := Vector3.ZERO; var haut: float = Monde.EAU + 0.42; attend += dt
			if essence == "leger": haut = 0.05 + flotte; v = (but - p) * Vector3(1, 0, 1)
			elif essence == "lourd": haut = Monde.EAU - 0.35
			elif not porte_heros() or attend > 1.5: v = (depart - p) * Vector3(1, 0, 1)
			if attend < 0.9: v = Vector3.ZERO
			p.y = lerpf(p.y, haut + 0.05 * sin(t * 1.3), 1 - exp(-3 * dt))
			if v.length() > 0.05: p += v.limit_length(2.3 * dt)
	if genre != "poids": position = p
	secoue = maxf(0, secoue - dt); corps.position.x = 0.05 * sin(t * 60) * minf(1, secoue * 4)
func _tombe(y: float, bas: float, dt: float) -> float:
	vy -= 26 * dt; y += vy * dt
	if y <= bas: y = bas; Sons.jouer("boum", global_position, clampf(-vy * 0.12, 0.2, 1)); Fx.gerbe(jeu, global_position - Vector3.UP * demi.y, Color("#e9dcc0"), 14, 3); vy = 0.0
	return y
func sceller_doux() -> void: essence = ""; Modele.param(corps, "teinte", Color(0, 0, 0, 0))
