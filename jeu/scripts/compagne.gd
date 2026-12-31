class_name Compagne extends Node3D
# Nilwen : elle suit Haru et tire a l'arc
var jeu; var a: Acteur; var t := 0.0; var tir := 2.0; var arme: Node3D; var visee: Node3D; var lache := false; var mode := "suit"; var loin := 0.0; var double := false
func _ready() -> void: a = Acteur.new("nilwen"); add_child(a); arme = a.tenir("arc", "main_G", Vector3(0.012, -0.055, 0.0))
func rejoindre(p: Vector3, bruit := true) -> void:
	global_position = Vector3(p.x, jeu.monde.sol(p.x, p.z), p.z); loin = 0.0; if bruit: Fx.gerbe(jeu, global_position + Vector3.UP * 0.7, Color("#bff2c0"), 14, 2.5, 0.09, 0.5, -1)
func _physics_process(dt: float) -> void:
	t += dt; tir -= dt; var h: Heros = jeu.heros; var d := (h.global_position - global_position) * Vector3(1, 0, 1); var l := d.length(); var cible: Node3D = jeu.plus_proche(global_position, 14.0, Vector3.ZERO) if not jeu.atelier.actif else null
	if mode == "tir":
		if is_instance_valid(visee): a.rotation.y = lerp_angle(a.rotation.y, atan2(visee.centre().x - global_position.x, visee.centre().z - global_position.z), 1 - exp(-12 * dt))
		if not lache and t > 0.52: lache = true; if is_instance_valid(visee) and visee.vivant: jeu.fleche(global_position + Vector3.UP * 1.05 + Vector3(sin(a.rotation.y), 0, cos(a.rotation.y)) * 0.4, visee, (5.0 + Etat.niveau * 1.5) * (1.0 + 0.2 * Etat.rang("n1"))); Sons.jouer("arc", global_position, 0.6)
		if t > 0.86: mode = "suit"; double = not double and Etat.rang("n3") > 0; tir = 0.0 if double else randf_range(1.5, 2.6) / (1.0 + 0.15 * Etat.rang("n6"))
		return
	if cible and tir <= 0.0 and not h.bloque and not jeu.combat.has("duel"): mode = "tir"; t = 0.0; lache = false; visee = cible; a.jouer("arc", 1.0, 0.08, true); return
	var v := Vector3.ZERO; var but: float = 2.2 if cible == null else 3.6
	if l > but: v = d.normalized() * clampf((l - but) * 3.0, 0.0, 6.0)
	elif cible and l < 2.0: v = -d.normalized() * 2.0
	var p := global_position + v * dt; var q: Vector2 = jeu.monde.bord(p.x, p.z)
	if (jeu.monde.pres_eau(p.x, p.z, 1.0) and not jeu.monde.sur_pont(p.x, p.z)) or q.x > -0.3 or absf(jeu.monde.sol(p.x, p.z) - jeu.monde.sol(global_position.x, global_position.z)) > 0.5 or jeu.bouche(p): v = Vector3.ZERO; p = global_position
	loin = loin + dt if l > 5.0 and v == Vector3.ZERO or l > 9.0 else 0.0; global_position = Vector3(p.x, lerpf(global_position.y, jeu.monde.sol(p.x, p.z), 1 - exp(-14 * dt)), p.z)
	if loin > 1.0 and h.is_on_floor() and absf(h.global_position.y - jeu.monde.sol(h.global_position.x, h.global_position.z)) < 0.3: rejoindre(h.global_position - h.devant() * 1.3)
	if v.length() > 0.3: a.rotation.y = lerp_angle(a.rotation.y, atan2(v.x, v.z), 1 - exp(-10 * dt)); a.jouer("course" if v.length() > 2.2 else "marche", clampf(v.length() / 5.0, 0.7, 1.15))
	else: a.rotation.y = lerp_angle(a.rotation.y, atan2(d.x, d.z), 1 - exp(-4 * dt)); a.jouer("parle" if jeu.hud.parle == "nilwen" else ("garde" if cible else "repos"))
