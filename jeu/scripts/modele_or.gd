class_name ModeleOr extends Chose
# Une chose au trait dore, dans les Pages Blanches. On ne la bouge pas : ENCORE la retient dans le carnet de croquis.
var quoi := "caisse"; var base := 0.0
func _ready() -> void:
	genre = "modele"; sync_to_physics = false; collision_layer = 1; collision_mask = 0; demi = Echo.L[quoi].demi; rayon = 1.3; depart = position; corps = Modele.creer(Echo.L[quoi].modele); add_child(corps); taille = Vector3.ONE
	base = -demi.y if quoi in ["bolet", "lanterne"] else 0.0; corps.position.y = base; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = demi * 2.0; c.shape = s; c.position.y = demi.y if quoi == "encrier" else 0.0; boite = c; add_child(c); Modele.param(corps, "teinte", Color(COULEURS.encore, 0.8))
func prend(e: String) -> bool: return e == "encore" and not Etat.croquis.has(modele)
func centre() -> Vector3: return global_position + Vector3.UP * (0.4 if quoi == "encrier" else 0.0)
func sceller(_e: String) -> void: pass
func ressort() -> bool: return quoi == "bolet"
func _physics_process(dt: float) -> void:
	t += dt; boite.set_deferred("disabled", not visible); if not visible: return
	var su: bool = Etat.croquis.has(modele); Modele.param(corps, "teinte", Color(COULEURS.encore, 0.25 if su else 0.6 + 0.3 * sin(t * 3.0)))
	if quoi == "bolet" and _dessus() and jeu.heros.is_on_floor() and jeu.heros.velocity.y <= 0.1: ecrase = 1.0; jeu.heros.rebondir(14.0)
	if ecrase > 0.0: ecrase = move_toward(ecrase, 0.0, dt * 2.2); var ec := 1.0 - 0.35 * ecrase * cos(ecrase * 9.0); corps.scale = Vector3(1.0 / sqrt(ec), ec, 1.0 / sqrt(ec))
func _dessus() -> bool: var h: Vector3 = to_local(jeu.heros.global_position); return absf(h.x) < demi.x + 0.3 and absf(h.z) < demi.z + 0.3 and h.y > demi.y - 0.25 and h.y < demi.y + 0.45
