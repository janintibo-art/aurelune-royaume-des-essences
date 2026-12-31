class_name Roue extends RefCounted
# La roue des Essences. Un appui court passe au mot suivant, comme avant ; garder appuye ouvre la roue, et relacher choisit.
const DELAI := 0.22; const LENT := 0.2
const EFFETS := {"leger": "Soulève et fait flotter", "lourd": "Alourdit et ralentit", "rebond": "Fait rebondir", "brulant": "Enflamme et fait fondre", "collant": "Colle et cloue sur place", "froid": "Gèle", "lie": "Relie deux choses", "encore": "Retient ou redessine"}
var jeu; var tenu := -1.0; var ouverte := false; var sel := 0; var axe := Vector2.ZERO; var souris := false
func entrees() -> Array: # [mot, rang du mot, croquis]
	var L := []
	for i in Etat.essences.size():
		if Etat.essences[i] == "encore" and not Etat.croquis.is_empty():
			for k in Etat.croquis.size(): L.append(["encore", i, k])
		else: L.append([Etat.essences[i], i, 0])
	return L
func suivre(appuie: bool, vient: bool, v: Vector2, dt: float) -> bool: # vrai tant que la roue est a l'ecran
	if vient: tenu = 0.0
	if not appuie:
		if ouverte: fermer(true)
		elif tenu >= 0.0: jeu.heros.e.coup("changer")
		tenu = -1.0; return false
	if tenu < 0.0: return ouverte
	tenu += dt / maxf(Engine.time_scale, 0.01)
	if not ouverte and tenu > DELAI and entrees().size() > 1: ouvrir()
	if ouverte and v.length() > 0.55: souris = false; viser(v)
	return ouverte
func ouvrir() -> void:
	ouverte = true; axe = Vector2.ZERO; sel = 0; var L := entrees(); for i in L.size(): if L[i][1] == Etat.choisi % Etat.essences.size() and (L[i][0] != "encore" or L[i][2] == Etat.trait_ % maxi(1, Etat.croquis.size())): sel = i
	jeu.heros.e.coups.clear(); Sons.jouer("mot", jeu.heros.global_position, 0.5)
func fermer(garde: bool) -> void:
	if ouverte: Engine.time_scale = 1.0
	if ouverte and garde: var q: Array = entrees()[sel]; Etat.choisi = q[1]; Etat.trait_ = q[2]; Etat.change.emit(); Sons.jouer("valide", jeu.heros.global_position, 0.6)
	ouverte = false; tenu = -1.0
func glisser(d: Vector2) -> void: # la souris pousse un petit viseur, qui reste dans la roue
	axe = (axe + d).limit_length(110.0); souris = true; if axe.length() > 34.0: viser(axe)
func viser(v: Vector2) -> void:
	var n := entrees().size(); var k := posmod(roundi((v.angle() + PI / 2) / (TAU / n)), n)
	if k != sel: sel = k; Sons.jouer("nav", jeu.heros.global_position, 0.5)
func dessiner(h: Hud, W: float, H: float) -> void:
	var L := entrees(); var c := Vector2(W / 2, H * 0.47); var n := L.size(); var R := 205.0; var g := 44.0 if n <= 9 else 36.0
	h.draw_rect(Rect2(0, 0, W, H), Color(Hud.NUIT, 0.35)); h.draw_circle(c, R + 78, Color(Hud.ENCRE, 0.93)); h.draw_arc(c, R + 78, 0, TAU, 80, Color(Hud.OR, 0.8), 3, true); h.draw_circle(c, 112, Color(Hud.ENCRE, 0.92)); h.draw_arc(c, 112, 0, TAU, 60, Color(Hud.OR, 0.5), 2, true)
	for i in n:
		var a := i * TAU / n; var u := Vector2(sin(a), -cos(a)); var p := c + u * R; var s := i == sel; var co: Color = Chose.COULEURS[L[i][0]]
		if s: h.draw_colored_polygon(PackedVector2Array([c + u * 142, c + u * 118 + u.orthogonal() * 17, c + u * 118 - u.orthogonal() * 17]), co); h.draw_circle(p, g + 15, Color(co, 0.35)); h.draw_arc(p, g + 12, 0, TAU, 44, Color.WHITE, 4, true)
		h.glyphe(p, L[i][0], g * (1.15 if s else 1.0), s); h.ecris(p + Vector2(-90, g + 27), _nom(L[i]), 19, Color.WHITE if s else Color(1, 1, 1, 0.75), HORIZONTAL_ALIGNMENT_CENTER, 180, 7, s)
	var q: Array = L[sel]; h.ecris(c + Vector2(-110, -8), _nom(q), 29, Chose.COULEURS[q[0]], HORIZONTAL_ALIGNMENT_CENTER, 220, 0, true); h.draw_multiline_string(h.f, c + Vector2(-95, 24), EFFETS[q[0]] if q[0] != "encore" or Etat.croquis.is_empty() else "Croquis à redessiner", HORIZONTAL_ALIGNMENT_CENTER, 190, 20, 2, Hud.PAPIER)
	if souris: h.draw_circle(c + axe, 7, Hud.ENCRE); h.draw_circle(c + axe, 5, Color.WHITE)
	h.ecris(Vector2(0, c.y + R + 118), "Relâche %s pour choisir      %s : annuler" % [h.nom_touche("changer"), h.nom_touche("esquive")], 23, Hud.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, W, 8)
func _nom(q: Array) -> String: return Chose.NOMS[q[0]] if q[0] != "encore" or Etat.croquis.is_empty() else str(Echo.L[Etat.croquis[q[2]]].nom)
