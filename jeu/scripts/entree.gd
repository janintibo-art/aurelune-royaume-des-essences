class_name Entree extends RefCounted
# Ce que veut le joueur, que ca vienne du clavier, de la manette, du casque ou d'un essai automatique.
var dir := Vector2.ZERO; var tenir_saut := false; var vise: Variant = null   # vise : [origine, direction] du laser en VR
var coups := {}               # saut, coup, lourd, esquive, sceller, changer, croissant, lumignons, agir
func coup(n: String) -> void: coups[n] = 0.18
func prendre(n: String) -> bool:
	if coups.has(n): coups.erase(n); return true
	return false
func vieillir(dt: float) -> void:
	for k: String in coups.keys():
		coups[k] -= dt
		if coups[k] <= 0.0: coups.erase(k)
