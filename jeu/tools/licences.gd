extends SceneTree
# Ecrit livraison/LICENCES.txt : les licences du moteur Godot et des bibliotheques qu'il contient
func _init() -> void:
	var t := "Aurelune, le Royaume des Essences\n\nLe jeu est fabrique avec Godot Engine (https://godotengine.org), sous licence MIT.\nVoici sa licence, puis celles des bibliotheques qu'il contient.\n\n" + Engine.get_license_text() + "\n\n"
	for c: Dictionary in Engine.get_copyright_info():
		t += "== " + str(c.name) + "\n"
		for p: Dictionary in c.parts: t += "   " + "\n   ".join(PackedStringArray(p.copyright)) + "\n   Licence : " + str(p.license) + "\n"
	var l := Engine.get_license_info()
	for n: String in l: t += "\n\n######## " + n + "\n\n" + str(l[n])
	var f := FileAccess.open("res://../livraison/LICENCES.txt", FileAccess.WRITE)
	if f == null: push_error("ecriture impossible"); quit(1); return
	f.store_string(t); f.close(); print("LICENCES ", t.length()); quit()
