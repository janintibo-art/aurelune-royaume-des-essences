extends SceneTree
# -- sortie colonnes largeur image... : assemble des captures en une planche
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var n := int(a[1]); var l := int(a[2]); var L := a.slice(3); var im: Array[Image] = []; var h := 0
	for f in L: var i := Image.load_from_file(f); i.resize(l, int(float(l) * i.get_height() / i.get_width()), Image.INTERPOLATE_LANCZOS); i.convert(Image.FORMAT_RGB8); im.append(i); h = maxi(h, i.get_height())
	var o := Image.create(l * n, h * ceili(float(im.size()) / n), false, Image.FORMAT_RGB8)
	for k in im.size(): o.blit_rect(im[k], Rect2i(Vector2i.ZERO, im[k].get_size()), Vector2i(k % n * l, k / n * h))
	o.save_jpg(a[0], 0.92); quit()
