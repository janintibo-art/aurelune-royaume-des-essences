class_name Croquis extends Node3D
# ENCORE, la huitieme Essence : le carnet de croquis. Retenir une chose, puis la redessiner. L'encre manque ? Le plus ancien s'efface.
const ENCRE := 4; const LOIN := 45.0
var jeu; var L: Array[Echo] = []; var fantome: Node3D; var quoi := ""; var place := {}
func _ready() -> void: process_mode = PROCESS_MODE_PAUSABLE
func encre() -> int: return ENCRE + (1 if Etat.equip.charme == "buvard" else 0)
func depense() -> int: return L.reduce(func(n: int, c: Echo) -> int: return n + int(Echo.L[c.quoi].prix), 0)
func vider() -> void: for c: Echo in L.duplicate(): retirer(c)
func retirer(c: Echo) -> void: L.erase(c); jeu.choses.erase(c); if is_instance_valid(c): c.effacer()
func retenir(id: String) -> bool:
	if Etat.croquis.has(id): return false
	Etat.croquis.append(id); Etat.croquis.sort_custom(func(a: String, b: String) -> bool: return Echo.ORDRE.find(a) < Echo.ORDRE.find(b)); Etat.trait_ = Etat.croquis.find(id); Etat.change.emit(); Sons.jouer("apprendre", jeu.heros.global_position); jeu.hud.toast("Croquis retenu : %s. ENCORE le redessine devant toi." % Echo.L[id].nom); jeu.garder(); return true
# ------------------------------------------------------------------ ou poser
func _rayon(a: Vector3, b: Vector3, sauf: Array[RID] = []) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1, sauf); return get_world_3d().direct_space_state.intersect_ray(q)
func dessous(p: Vector3, sauf: Echo = null) -> Variant: # la hauteur du sol sous un point, ou rien
	var x: Array[RID] = []; if sauf != null: x.append(sauf.get_rid())
	var r := _rayon(p + Vector3.UP * 0.05, p + Vector3.DOWN * 14.0, x); return null if r.is_empty() else r.position.y
func _libre(p: Vector3, b: Basis, d: Vector3) -> bool: # rien dans la place, ni mur ni Haru
	var q := PhysicsShapeQueryParameters3D.new(); var s := BoxShape3D.new(); s.size = d * 2.0 - Vector3.ONE * 0.12; q.shape = s; q.transform = Transform3D(b, p); q.collision_mask = 3; return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func viser(id: String) -> Dictionary: # {ok, p, b, dit}
	var h: Heros = jeu.heros; var pied := h.global_position; var av := h.devant(); var d: Dictionary = Echo.L[id]; var loin := 1.75
	if h.e.vise != null: # au laser : la ou il touche, sans aller trop loin
		var r := _rayon(h.e.vise[0], h.e.vise[0] + h.e.vise[1] * 30.0); if not r.is_empty(): var v: Vector3 = (r.position - pied) * Vector3(1, 0, 1); if v.length() > 0.3: av = v.normalized(); loin = clampf(v.length(), 1.45, 6.0)
	var b := Basis(Vector3.UP, atan2(av.x, av.z))
	if id == "planche" and Plumes.noire(pied): return {"ok": false, "p": pied + av * 2.4 + Vector3.UP * 0.1, "b": b, "dit": "L'encre d'ici boit les planches. Il faut trouver le chemin."}
	if id == "planche": return _planche(pied, av, b)
	var p := pied + av * loin; var r := _rayon(Vector3(p.x, pied.y + 3.4, p.z), Vector3(p.x, pied.y - 6.0, p.z))
	if r.is_empty(): return {"ok": false, "p": p + Vector3.UP * d.haut, "b": b, "dit": "Il n'y a rien dessous pour la porter."}
	p.y = r.position.y + d.haut; if id == "encrier": p.y = r.position.y
	if r.normal.y < 0.7 or not _libre(p + Vector3.UP * (0.10 if id != "encrier" else 0.55), b, d.demi): return {"ok": false, "p": p, "b": b, "dit": "Pas la place, ici."}
	return {"ok": true, "p": p, "b": b, "dit": ""}
func _planche(pied: Vector3, av: Vector3, b: Basis) -> Dictionary: # elle part des pieds de Haru ; si l'autre bout trouve plus haut, elle fait rampe
	var k := 0.55; var ra := _rayon(pied + av * k + Vector3.UP * 0.3, pied + av * k + Vector3.DOWN * 0.12); if ra.is_empty() and pied.x < 650.0: k = 0.12 # au bord d'une berge qui plonge, elle part de sous ses pieds
	var a := pied + av * k; var f := pied + av * (k + 3.9); var y := pied.y - 0.06; var r := _rayon(Vector3(f.x, pied.y + 2.3, f.z), Vector3(f.x, pied.y - 0.5, f.z)); var y2 := y
	if not r.is_empty() and r.normal.y > 0.7: y2 = clampf(float(r.position.y) + 0.02, y - 0.4, y + 2.1)
	if f.x > 650.0 and jeu.monde.terre(f.x, f.z).x > 11.0: return {"ok": false, "p": (a + f) / 2.0, "b": b, "dit": "Trop loin de tout : la page s'arrête là."}
	var p := Vector3((a.x + f.x) / 2.0, (y + y2) / 2.0 - 0.03, (a.z + f.z) / 2.0); var pente := atan2(y2 - y, 3.9); var c := b * Basis(Vector3.RIGHT, -pente)
	var m := _rayon(a + Vector3.UP * 0.45, Vector3(f.x, y2 + 0.45, f.z)); return {"ok": m.is_empty() and jeu.heros.is_on_floor(), "p": p, "b": c, "dit": "Un mur barre le passage." if not m.is_empty() else "Il faut les deux pieds au sol."}
func condamne(id: String) -> Echo: # celui qui s'effacera si l'on redessine
	if depense() + int(Echo.L[id].prix) <= encre() or L.is_empty(): return null
	for c: Echo in L: if not c.porte_heros(): return c
	return L[0]
func dessiner() -> Echo:
	if Etat.croquis.is_empty(): Sons.jouer("non", jeu.heros.global_position); jeu.hud.toast("Le carnet de croquis est vide. Pose ENCORE sur une chose au trait doré."); return null
	var id: String = Etat.croquis[Etat.trait_ % Etat.croquis.size()]; var v := viser(id)
	if not v.ok: Sons.jouer("non", v.p); jeu.hud.toast(v.dit); return null
	var tenus := L.filter(func(c: Echo) -> bool: return c.porte_heros()) # celui qui porte Haru part en dernier
	while depense() + int(Echo.L[id].prix) > encre(): var w := L.filter(func(c: Echo) -> bool: return not tenus.has(c)); retirer(w[0] if not w.is_empty() else L[0])
	var c := Echo.new(); c.jeu = jeu; c.quoi = id; c.id = "echo"; c.position = v.p; c.basis = v.b; c.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(c); jeu.choses.append(c); L.append(c); for e in jeu.vivants(): if e is Ennemi and e.genre == "copie" and e.global_position.distance_to(v.p) < 16.0: e.copier(id)
	jeu.heros.geste_sceller(v.p); Sons.jouer("sceau", v.p); Fx.gerbe(jeu, v.p, Chose.COULEURS.encore, 20, 3.5, 0.09, 0.7); return c
func eclaire(p: Vector3) -> bool: return L.any(func(c: Echo) -> bool: return c.quoi == "lanterne" and c.global_position.distance_to(p) < Echo.LUEUR)
# ------------------------------------------------------------------ le fantome
func _physics_process(_dt: float) -> void:
	for c: Echo in L.duplicate(): if not is_instance_valid(c) or c.global_position.distance_to(jeu.heros.global_position) > LOIN: retirer(c)
	var id := "" if not jeu.joue or Etat.courante() != "encore" or Etat.croquis.is_empty() or jeu.visee != null or not jeu.hud.lignes.is_empty() or jeu.hud.ecran != "" else str(Etat.croquis[Etat.trait_ % Etat.croquis.size()])
	if id != quoi:
		quoi = id; if fantome != null: fantome.queue_free(); fantome = null
		if id != "": fantome = Node3D.new(); var m := Modele.creer(Echo.L[id].modele, false); m.position.y = -Echo.L[id].demi.y if id in ["bolet", "lanterne"] else 0.0; fantome.add_child(m); add_child(fantome); for w in Modele.maillages(m): w.transparency = 0.62; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if fantome == null: return
	place = viser(id); fantome.global_transform = Transform3D(place.b, place.p); Modele.param(fantome, "teinte", Color(Chose.COULEURS.encore if place.ok else Color("#ff5a4a"), 0.7))
