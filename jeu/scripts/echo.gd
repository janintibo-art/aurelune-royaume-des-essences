class_name Echo extends Chose
# Un croquis redessine par ENCORE : caisse, planche, bolet, lanterne, ou un encrier apprivoise. Rien d'autre ne s'y pose.
const L := {"caisse": {"nom": "Caisse", "modele": "caisse", "prix": 1, "demi": Vector3(0.67, 0.67, 0.67), "haut": 0.67}, "planche": {"nom": "Planche", "modele": "planche", "prix": 1, "demi": Vector3(0.6, 0.09, 2.0), "haut": 0.09},
	"bolet": {"nom": "Bolet", "modele": "bolet_rond", "prix": 1, "demi": Vector3(0.62, 0.42, 0.62), "haut": 0.42}, "lanterne": {"nom": "Lanterne", "modele": "lampe_naine", "prix": 1, "demi": Vector3(0.24, 0.8, 0.24), "haut": 0.8},
	"encrier": {"nom": "Encrier", "modele": "encrier", "prix": 2, "demi": Vector3(0.4, 0.45, 0.4), "haut": 0.0}}
const ORDRE := ["caisse", "planche", "bolet", "lanterne", "encrier"]; const LUEUR := 5.0
var quoi := "caisse"; var vit := 0.0; var frappe := 0.0; var part := false; var lampe: OmniLight3D
func _ready() -> void:
	genre = "echo"; sync_to_physics = false; collision_layer = 1 if quoi != "encrier" else 0; collision_mask = 0; demi = L[quoi].demi; rayon = 1.1; corps = Modele.creer(L[quoi].modele); add_child(corps); taille = Vector3.ONE; depart = position
	var c := CollisionShape3D.new(); boite = c
	if quoi in ["bolet", "lanterne"]: var s := CylinderShape3D.new(); s.radius = demi.x; s.height = demi.y * 2.0; c.shape = s
	else: var s := BoxShape3D.new(); s.size = demi * 2.0; c.shape = s
	if quoi in ["bolet", "lanterne"]: corps.position.y = -demi.y
	if quoi == "encrier": c.disabled = true; Modele.param(corps, "teinte", Color(COULEURS.encore, 0.5))
	if quoi == "lanterne":
		var f := corps.find_child("flamme", true, false); if f: f.visible = true
		if Etat.finesse > 0: lampe = OmniLight3D.new(); lampe.omni_range = LUEUR + 2.0; lampe.light_energy = 1.4; lampe.light_color = Color("#ffe0a0"); lampe.shadow_enabled = false; lampe.position.y = 0.6; add_child(lampe)
	add_child(c); corps.scale = Vector3.ONE * 0.05; create_tween().tween_property(corps, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func prend(_e: String) -> bool: return false
func centre() -> Vector3: return global_position
func sceller(_e: String) -> void: pass
func ressort() -> bool: return quoi == "bolet"
func porte_heros() -> bool:
	var h: Vector3 = to_local(jeu.heros.global_position); return absf(h.x) < demi.x + 0.3 and absf(h.z) < demi.z + 0.3 and h.y > demi.y - 0.25 and h.y < demi.y + 0.45
func effacer() -> void: # la chose redevient encre
	if part: return
	part = true; actif = false; boite.set_deferred("disabled", true); Sons.jouer("effacer", global_position, 0.7); Fx.gerbe(jeu, global_position, COULEURS.encore, 14, 3.0, 0.09, 0.6)
	var w := create_tween(); w.tween_property(corps, "scale", Vector3.ONE * 0.02, 0.18); w.tween_callback(queue_free)
func _physics_process(dt: float) -> void:
	if part: return
	t += dt
	if quoi == "encrier": _allie(dt); return
	if quoi == "bolet":
		if porte_heros() and jeu.heros.is_on_floor() and jeu.heros.velocity.y <= 0.1: ecrase = 1.0; jeu.heros.rebondir(14.0)
		if ecrase > 0.0: ecrase = move_toward(ecrase, 0.0, dt * 2.2); var ec := 1.0 - 0.35 * ecrase * cos(ecrase * 9.0); corps.scale = Vector3(1.0 / sqrt(ec), ec, 1.0 / sqrt(ec))
	if quoi != "planche": _tomber(dt)
func _tomber(dt: float) -> void: # si ce qui la portait s'efface, elle retombe
	var y: Variant = jeu.croquis.dessous(global_position, self); var bas := position.y - demi.y
	if y == null:
		vit += 20.0 * dt; position.y -= vit * dt; if position.y < depart.y - 12.0: jeu.croquis.retirer(self)
		return
	if bas > float(y) + 0.02: vit += 20.0 * dt; position.y = maxf(float(y) + demi.y, position.y - vit * dt)
	else: vit = 0.0
func _allie(dt: float) -> void: # il suit Haru, et mord ce qui approche
	frappe -= dt; var h: Vector3 = jeu.heros.global_position; var e: Node3D = jeu.plus_proche(global_position, 9.0, Vector3.ZERO); var but: Vector3 = e.global_position if e != null else h - jeu.heros.devant() * 1.6
	var d := (but - global_position) * Vector3(1, 0, 1); var pres: float = 0.9 + float(e.large) if e != null else 0.5
	if d.length() > pres: var q := position + d.normalized() * minf(d.length(), 4.6 * dt); var y: Variant = jeu.croquis.dessous(q + Vector3.UP * 0.6, self); if y != null and absf(float(y) - position.y) < 1.2: position = Vector3(q.x, lerpf(position.y, float(y), 1 - exp(-14 * dt)), q.z)
	if d.length() > 0.1: rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1 - exp(-9 * dt))
	corps.position.y = absf(sin(t * 9.0)) * (0.22 if d.length() > pres else 0.05)
	if e != null and d.length() <= pres + 0.4 and frappe <= 0.0: frappe = 1.1; Sons.jouer("pouf", global_position, 0.6); jeu.frapper(global_position, d.normalized(), 1.5, 1.2, Etat.force() * (1.1 if Etat.equip.charme == "eperon" else 0.55), false); Fx.gerbe(jeu, global_position + d.normalized() * 0.7 + Vector3.UP * 0.4, COULEURS.encore, 8, 3.0)
	if global_position.distance_to(h) > 16.0: position = h + Vector3(0.8, 0, 0.8); depart = position
