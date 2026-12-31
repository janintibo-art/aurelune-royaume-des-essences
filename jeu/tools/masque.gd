extends SceneTree
# decoupe le bas des portraits en rond (a relancer apres portraits.tscn)
func _init() -> void:
	for n in ["haru", "nilwen", "dagna", "pik", "orwen", "tilia", "elowen", "fenn", "torvald", "mirza", "pepin", "ambrine", "mamie", "babiole", "grumo", "poisse", "ourlet", "zita", "oumra", "tarak", "bolo", "yulka", "pomme", "virgule", "tic", "toc", "brume", "sorel", "papi", "bouee", "nacre", "clapot", "sel", "bobine", "ravel", "duvet", "gribouille", "ebauche", "pate", "point"]:
		var f := ProjectSettings.globalize_path("res://images/p_%s.png" % n); var i := Image.load_from_file(f); i.convert(Image.FORMAT_RGBA8); var c := i.get_width() / 2.0; var r := c * 0.985
		for y in range(int(c), i.get_height()):
			for x in i.get_width(): var d := Vector2(x + 0.5 - c, y + 0.5 - c).length(); if d > r - 1.5: var q := i.get_pixel(x, y); q.a *= clampf((r - d) / 1.5, 0, 1); i.set_pixel(x, y, q)
		i.save_png(f)
	print("MASQUE"); quit()
