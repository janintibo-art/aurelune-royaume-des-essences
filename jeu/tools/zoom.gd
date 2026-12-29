extends SceneTree
# agrandit un morceau d'image : -- source sortie x y l h facteur
func _init() -> void: var a := OS.get_cmdline_user_args(); var i := Image.load_from_file(a[0]); i = i.get_region(Rect2i(int(a[2]), int(a[3]), int(a[4]), int(a[5]))); i.convert(Image.FORMAT_RGB8); i.resize(int(int(a[4]) * float(a[6])), int(int(a[5]) * float(a[6])), Image.INTERPOLATE_LANCZOS); i.save_jpg(a[1], 0.95); quit()
