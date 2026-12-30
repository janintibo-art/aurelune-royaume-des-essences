class_name Fil extends Node3D
# LIE, la septieme Essence : un fil entre deux choses, ou entre deux ennemis. Un seul de chaque a la fois : le plus recent gagne.
const PORTEE := 14.0; const DUREE := 12.0
var jeu; var C: Array[Chose] = []; var E: Array[Ennemi] = []; var reste := 0.0; var t := 0.0; var brins: Array[MeshInstance3D] = []; var partage := false; var extra: Array = [] # le fil du Grand Ciseau : un ou deux points
func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE
	for i in 3: var b := MeshInstance3D.new(); b.mesh = ImmediateMesh.new(); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Chose.COULEURS.lie; m.cull_mode = BaseMaterial3D.CULL_DISABLED; b.material_override = m; b.visible = false; add_child(b); brins.append(b)
func vider_choses() -> void: for c: Chose in C.duplicate(): _rendre(c)
func vider() -> void: C.clear(); E.clear(); extra = []; reste = 0.0
# ------------------------------------------------------------------ les choses
func nouer(c: Chose) -> void: # la chose vient de recevoir le mot
	if C.has(c): return
	C.append(c)
	if C.size() > 2: # la nouvelle borne remplace l'ancienne, et l'ile garde son bout de fil
		var v := C.slice(0, 2).filter(func(o: Chose) -> bool: return o.genre == c.genre); _rendre(v[0] if v.size() == 1 else C[1] if C[0].genre == "plateau" and C[0].porte_heros() else C[0])
	if C.size() == 2 and C[0].centre().distance_to(C[1].centre()) > PORTEE: _rendre(C[0]); jeu.hud.toast("Trop loin : le fil ne fait que quatorze pas. Le premier bout est revenu.")
	if C.size() == 2: Sons.jouer("resolu", c.global_position, 0.5); _eclat(C[0].centre(), C[1].centre())
	else: jeu.astuce("lie", "Le fil attend son autre bout. Pose LIÉ sur une deuxième chose.")
func _rendre(c: Chose) -> void: jeu.posees.erase(c); c.sceller(""); C.erase(c)
func lacher(c: Chose) -> void: C.erase(c)
func autre(c: Chose) -> Chose: return C[1 - C.find(c)] if C.size() == 2 and C.has(c) else null
# ------------------------------------------------------------------ les ennemis : ce qui touche l'un touche l'autre
func lier(e: Ennemi) -> void:
	if E.has(e): return
	E.append(e); if E.size() > 2: E.pop_front()
	reste = DUREE + (8.0 if Etat.equip.charme == "noeud" else 0.0); Sons.jouer("sceau", e.global_position); Fx.gerbe(jeu, e.centre(), Chose.COULEURS.lie, 14, 3.0)
	if E.size() < 2: jeu.astuce("lie_e", "Un ennemi lié attend son jumeau. Pose LIÉ sur un deuxième : ils partageront tout."); return
	if E[0].centre().distance_to(E[1].centre()) > PORTEE: E.pop_front(); return
	_eclat(E[0].centre(), E[1].centre()); Fx.chiffre(jeu, e.centre() + Vector3.UP, "Liés !", Chose.COULEURS.lie, 1.1)
func voisin(e: Ennemi) -> void: # l'Aiguille du ciel : un point de couture entre lui et le plus proche
	if jumeau(e) != null: return
	var b: Ennemi = null; for o in jeu.vivants(): if o is Ennemi and o != e and o.vivant and (b == null or o.global_position.distance_to(e.global_position) < b.global_position.distance_to(e.global_position)): b = o
	if b != null and b.centre().distance_to(e.centre()) < PORTEE - 1.0: E.clear(); lier(e); lier(b)
func jumeau(e: Ennemi) -> Ennemi: return E[1 - E.find(e)] if E.size() == 2 and E.has(e) and is_instance_valid(E[0]) and is_instance_valid(E[1]) else null
func coup(e: Ennemi, x: float) -> void: # la moitie des degats passe par le fil
	if partage: return
	var o := jumeau(e); if o == null or not o.vivant: return
	partage = true; o._blesser(x * (1.0 if Etat.equip.charme == "noeud" else 0.5), Chose.COULEURS.lie); partage = false
func mot(e: Ennemi, s: String) -> void: # une Essence posee sur l'un prend aussi sur l'autre
	if partage or s == "": return
	var o := jumeau(e); if o == null or not o.vivant: return
	partage = true; o.sceller(s); partage = false
# ------------------------------------------------------------------ ce qu'on voit
func _eclat(a: Vector3, b: Vector3) -> void:
	for i in 6: Fx.gerbe(jeu, a.lerp(b, i / 5.0), Chose.COULEURS.lie, 4, 1.5, 0.07, 0.6)
func _process(dt: float) -> void:
	t += dt; reste -= dt; E = E.filter(func(e: Variant) -> bool: return is_instance_valid(e) and e.vivant)
	if reste <= 0.0 or (E.size() == 2 and E[0].centre().distance_to(E[1].centre()) > PORTEE + 4.0): E.clear()
	_brin(0, C[0].centre() if C.size() > 0 else Vector3.ZERO, C[1].centre() if C.size() > 1 else Vector3.ZERO, C.size()); _brin(1, E[0].centre() if E.size() > 0 else Vector3.ZERO, E[1].centre() if E.size() > 1 else Vector3.ZERO, E.size()); _brin(2, extra[0] if extra.size() > 0 else Vector3.ZERO, extra[1] if extra.size() > 1 else Vector3.ZERO, extra.size())
func _brin(i: int, a: Vector3, b: Vector3, n: int) -> void: # un ruban croise, qui pend un peu ; un seul bout : il flotte
	brins[i].visible = n > 0; if n == 0: return
	if n == 1: b = a + Vector3(0.5 * sin(t * 1.7), 1.7 + 0.15 * sin(t * 2.3), 0.5 * cos(t * 1.3))
	var m: ImmediateMesh = brins[i].mesh; m.clear_surfaces(); var d := b - a; var u := d.cross(Vector3.UP).normalized() if absf(d.normalized().y) < 0.98 else Vector3.RIGHT; var pend := 0.05 * d.length()
	for w: Vector3 in [u * 0.045, u.cross(d).normalized() * 0.045]:
		m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for k in 17: var x := k / 16.0; var p := a + d * x + Vector3.UP * (-pend * sin(PI * x) + 0.03 * sin(t * 6.0 + x * 14.0)); m.surface_add_vertex(p - w); m.surface_add_vertex(p + w)
		m.surface_end()
