class_name Blanc extends Node
# Chapitre 9 : les Pages Blanches. Le premier trait, Raturville et ses Brouillons, le Bois au crayon, la Marge noire, l'Encrier renverse.
const I := {"ligne": Vector4(920, 50, 10, 4), "marche": Vector4(920, 34.6, 6, 6.4), "trait": Vector4(920, 17.5, 5.5, 6.8), "village": Vector4(946, 10, 14, 6.8), "bois": Vector4(946, -15.5, 11, 10.8), "marge": Vector4(980, -20, 6, 10.8), "parvis": Vector4(1006, -32, 13, 12)} # x, z, rayon, hauteur
const PAGE := Vector3(730.4, 9, 27.4); const ARRIVEE := Vector3(915.4, 4, 54.4); const RETOUR := Vector3(912.6, 4, 55.6); const TRAIT := Vector3(920.6, 4, 49.0); const PLACE := Vector3(946, 6.8, 10); const PORTE := Vector3(1009.4, 12, -38.6); const PLUME := Vector3(950.6, 6.8, 14.8)
const GENS := {"gribouille": [Vector3(944.6, 6.8, 6.4), 0.3], "ebauche": [Vector3(953.4, 6.8, 13.2), -1.9], "pate": [Vector3(938.4, 6.8, 14.0), 2.2]}
const MODELES := {"caisse": Vector3(916.4, 4, 44.6), "planche": Vector3(922.4, 6.4, 32.4), "bolet": Vector3(951.6, 6.8, 1.8), "encrier": Vector3(942.4, 10.8, -20.6), "lanterne": Vector3(953.6, 10.8, -14.2)}
const TRAITS := [Vector3(913.6, 4, 47.0), Vector3(917.4, 6.8, 14.8), Vector3(941.0, 10.8, -11.0), Vector3(981.8, 10.8, -23.2)]
const CHAPEAUX := [["chapeau_b", Vector3(923.2, 6.4, 36.8)], ["chapeau_a", Vector3(955.8, 6.8, 6.0)], ["chapeau_c", Vector3(949.6, 10.8, -21.6)]]
const COULEUR := {"ligne": "p_marche", "marche": "p_trait", "trait": "p_port", "village": "p_gribouille", "bois": "p_bois_c", "marge": "p_marge", "parvis": "p_parvis_c"} # ce qui rend ses couleurs a chaque page
var plumes: Plumes; var jeu; var m: Monde; var R := {}; var C := {}; var dit := {}; var t := 0.0; var rayons := {}; var dalles: Array = []; var coiffes: Array = []; var tete := 0; var phrase := 0
static func ici(p: Vector3) -> bool: return p.x > 880.0
static func chez(p: Vector3) -> bool: return ici(p) or Plumes.ici(p)
static func de(n: String) -> Vector3: var q: Vector4 = I[n]; return Vector3(q.x, q.w, q.y)
static func rive(a: String, b: String, l := 0.0) -> Vector3: return de(a) + ((de(b) - de(a)) * Vector3(1, 0, 1)).normalized() * (I[a].z + l)
static func sur(p: Vector3, n: String, l := 0.0) -> bool: return Vector2(p.x - I[n].x, p.z - I[n].y).length() < I[n].z + l and p.y > I[n].w - 1.0
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func _bute(x: float, z: float, r: float, h: float) -> void: m._cyl(m.au_sol(Vector3(x, 0, z)), r, h)
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	R.page = m.poser("derniere_page", PAGE.x, PAGE.z, -0.5); R.mur = m.boite(m.au_sol(PAGE) + Vector3.UP * 1.5, Vector3(2.3, 3.0, 0.4), -0.5)
	inter.append({"p": m.au_sol(PAGE), "r": 2.4, "txt": "Tourner la dernière page", "si": func() -> bool: return Etat.fait("p_appel"), "f": func() -> void: jeu.sylve._aller(ARRIVEE, -0.75)})
	m.poser("derniere_page", RETOUR.x, RETOUR.z, 2.3); m.boite(m.au_sol(RETOUR) + Vector3.UP * 1.5, Vector3(2.3, 3.0, 0.4), 2.3)
	inter.append({"p": m.au_sol(RETOUR), "r": 2.4, "txt": "Revenir à Ourlebrume", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(PAGE + Vector3(-1.4, 0, 2.4), 2.6)})
	R.trait = m.poser("trait_or", TRAIT.x, TRAIT.z); _bute(TRAIT.x, TRAIT.z, 0.4, 1.7)
	inter.append({"p": m.au_sol(TRAIT), "r": 2.4, "txt": "Lire l'Essence du premier trait", "si": func() -> bool: return Etat.fait("p_vu") and not Etat.essences.has("encore"), "f": _lire})
	for k: String in MODELES: _modele(k, MODELES[k])
	# Raturville
	for q: Array in [["ebauche_a", 937.6, 4.4], ["ebauche_b", 955.6, 17.0], ["ebauche_c", 945.0, 20.4], ["ebauche_b", 934.8, 10.4], ["ebauche_a", 957.4, 9.4]]:
		var a := atan2(PLACE.x - q[1], PLACE.z - q[2]); m.poser(q[0], q[1], q[2], a); m.boite(m.au_sol(Vector3(q[1], 0, q[2])) + Vector3(-0.8, 1.6, 0).rotated(Vector3.UP, a), Vector3(1.7, 3.2, 2.7), a); m.boite(m.au_sol(Vector3(q[1], 0, q[2])) + Vector3(0.85, 1.2, 0).rotated(Vector3.UP, a), Vector3(1.7, 2.4, 2.7), a)
	m.poser("taille_crayon", PLACE.x, PLACE.z, 0.4); _bute(PLACE.x, PLACE.z, 1.6, 1.4)
	# les crayons
	for q: Array in [[926.4, 53.6, 0], [913.0, 43.4, 1], [924.6, 44.4, 1], [916.0, 33.2, 0], [923.8, 14.4, 1], [936.0, 16.8, 1], [951.8, 21.4, 0], [940.0, -17.6, 0], [943.6, -23.0, 1], [951.2, -21.8, 0], [938.0, -12.6, 1], [952.8, -9.0, 0], [947.6, -24.0, 0], [983.6, -16.8, 1], [997.0, -36.6, 0], [1001.6, -42.0, 1], [1016.4, -34.2, 0], [1011.0, -23.0, 1], [1002.6, -22.0, 0]]:
		m.poser("crayon_bleu" if q[2] else "crayon", q[0], q[1], q[0] * 1.7, 0.85 + 0.3 * fposmod(q[0] * 0.37, 1.0)); _bute(q[0], q[1], 0.45, 3.0)
	# la Marge noire : des pas que seule la lanterne montre
	_chemin(rive("bois", "marge", 0.2), rive("marge", "bois", 0.2), 1.7); _chemin(rive("marge", "parvis", 0.2), rive("parvis", "marge", 0.2), -1.0)
	R.encrier = m.poser("encrier_renverse", PORTE.x, PORTE.z, atan2(1005.0 - PORTE.x, -31.0 - PORTE.z)); m.boite(PORTE + Vector3(0, 3.0, 0) + Vector3(0, 0, -3.4).rotated(Vector3.UP, R.encrier.rotation.y), Vector3(6.0, 6.0, 6.4), R.encrier.rotation.y)
	R.cheval = m.poser("cheval_trait", 955.4, 13.8, -2.2); R.cheval_mur = m.boite(m.au_sol(Vector3(955.4, 0, 13.8)) + Vector3.UP, Vector3(0.8, 2.0, 1.9), -2.2)
	for e: String in GENS:
		var x := Acteur.new(e); x.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(x); jeu.pnj[e] = x; x.position = m.au_sol(GENS[e][0]); x.rotation.y = GENS[e][1]
		inter.append({"qui": e, "r": 2.4, "txt": "Parler à " + Hud.QUI[e][0], "si": func() -> bool: return x.visible, "f": _parler.bind(e)})
	for q: Array in CHAPEAUX: coiffes.append(jeu.pnj.gribouille.tenir(q[0], "tete", Vector3(0, 0.44, 0))); coiffes[-1].scale = Vector3.ONE * 1.22
	for i in TRAITS.size(): _ramasser("trait%d" % i, "trait_perdu", TRAITS[i], "Ramasser le trait envolé", "trp_%d" % i, 1.2)
	for i in CHAPEAUX.size(): _ramasser("chapeau%d" % i, CHAPEAUX[i][0], CHAPEAUX[i][1], "Ramasser le chapeau", "chp_%d" % i, 1.4)
	_fond()
	for id: String in I: rayons[id] = -30.0
	inter.append({"p": PORTE + (Vector3(1005, 12, -31) - PORTE).normalized() * 1.6, "r": 2.6, "txt": "Entrer dans l'encrier", "si": func() -> bool: return Etat.fait("p_porte0"), "f": func() -> void: jeu.sylve._aller(Plumes.ENTREE, PI)})
	R.plume = m.poser("la_rature_finie", PLUME.x, PLUME.z, -2.4, 0.42); R.plume_mur = m._cyl(m.au_sol(PLUME), 0.5, 2.0); inter.append({"p": m.au_sol(PLUME), "r": 2.4, "txt": "Parler à Plume", "si": func() -> bool: return R.plume.visible, "f": _plume})
	jeu._coffre("coffre44", 923.4, 19.6, -2.2, 30); jeu._coffre("coffre45", 983.4, -17.2, -2.0, 34); jeu._coffre("coffre46", 1015.0, -26.6, -2.0, 40)
	plumes = Plumes.new(); plumes.jeu = jeu; jeu.add_child(plumes); plumes.monter()
func _modele(k: String, p: Vector3) -> void: # une chose au trait dore : ENCORE la retient
	var c := ModeleOr.new(); c.jeu = jeu; c.quoi = k; c.modele = k; c.id = "mo_" + k; c.position = m.au_sol(p) + Vector3.UP * Echo.L[k].haut; c.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(c); jeu.choses.append(c); C[k] = c
func _ramasser(id: String, mod: String, p: Vector3, txt: String, fait: String, e: float) -> void:
	var n := m.poser(mod, p.x, p.z, p.x, e); R[id] = n; jeu.inter.append({"p": m.au_sol(p), "r": 2.0, "txt": txt, "si": func() -> bool: return n.visible, "f": func() -> void: _pris(fait, n)})
func _pris(fait: String, n: Node3D) -> void:
	Etat.faire(fait); n.visible = false; var tr := fait.begins_with("trp_"); var k: int = jeu.quetes._compte("trp_" if tr else "chp_"); var s := 4 if tr else 3
	Fx.gerbe(jeu, n.global_position + Vector3.UP * 0.5, Chose.COULEURS.encore, 18, 4.0, 0.08, 0.9); Sons.jouer("eclat", jeu.heros.global_position); jeu._xp(90); jeu.hud.toast("%s (%d sur %d)" % ["Un trait du cheval !" if tr else "Un chapeau !", k, s]); jeu.garder()
func _chemin(a: Vector3, b: Vector3, vague: float) -> void: # des dalles tous les deux metres, en zigzag
	var d := (b - a) * Vector3(1, 0, 1); var n := ceili(d.length() / 2.1); var c := Vector3(-d.z, 0, d.x).normalized()
	for i in n:
		var f := (i + 0.5) / n; var p := a.lerp(b, f) + c * vague * sin(f * TAU) + Vector3.DOWN * 0.02; var g := Modele.creer("trait_dalle"); m.noeuds.blanc.add_child(g); g.position = p; g.rotation.y = atan2(d.x, d.z); g.visible = false
		var s := m.boite(p + Vector3.DOWN * 0.1, Vector3(2.3, 0.2, 2.3), g.rotation.y); s.disabled = true; dalles.append({"n": g, "s": s, "p": p, "o": false, "k": 0.0})
func _fond() -> void: # une page de cahier, tres loin dessous ; des feuilles qui derivent
	var me := PlaneMesh.new(); me.size = Vector2(1100, 1100); var s := MeshInstance3D.new(); s.mesh = me; s.position = Vector3(960, -16, 0); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var ma := ShaderMaterial.new(); ma.shader = load("res://shaders/lignes.gdshader"); s.material_override = ma; m.noeuds.blanc.add_child(s)
# ------------------------------------------------------------------ l'etat du monde
func remettre() -> void: dit = {}; plumes.remettre(); placer(); for e: String in GENS: jeu.pnj[e].jouer("repos")
func placer() -> void:
	var o := Etat.fait("p_appel"); R.page.visible = o; R.mur.set_deferred("disabled", not o)
	var pl := Etat.fait("p_rature"); R.plume.visible = pl; R.plume_mur.set_deferred("disabled", not pl)
	var ch: bool = jeu.quetes.etat("cheval") == 2; R.cheval.visible = ch; R.cheval_mur.set_deferred("disabled", not ch)
	for id: String in I: rayons[id] = I[id].z + 3.0 if Etat.fait(COULEUR[id]) else -30.0
	_encrer()
func _encrer() -> void: # le shader recoit les ronds colories
	var L: Array = []; for id: String in I: L.append(Vector4(I[id].x, I[id].y, rayons[id], 0))
	L.append(Vector4(PAGE.x, PAGE.z, -30, 0)); RenderingServer.global_shader_parameter_set("encres_a", Projection(L[0], L[1], L[2], L[3])); RenderingServer.global_shader_parameter_set("encres_b", Projection(L[4], L[5], L[6], L[7]))
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func mecanismes(dt: float) -> void:
	t += dt; plumes.mecanismes(dt); var p: Vector3 = jeu.heros.global_position; if not ici(p): return
	# les couleurs coulent depuis le centre de la page
	var bouge := false
	for id: String in I:
		if not Etat.fait(COULEUR[id]): continue
		if rayons[id] < -20.0: rayons[id] = 0.0; Sons.jouer("apprendre", de(id), 0.8); Fx.onde(jeu, de(id) + Vector3.UP * 0.3, I[id].z, Color("#ffe08a"), 1.4); jeu.hud.toast("La page reprend des couleurs !")
		if rayons[id] < I[id].z + 3.0: rayons[id] = minf(I[id].z + 3.0, rayons[id] + dt * 7.0); bouge = true
	if bouge: _encrer()
	# les pas caches
	for q: Dictionary in dalles:
		var o: bool = jeu.croquis.eclaire(q.p); if o != q.o: q.o = o; q.s.set_deferred("disabled", not o); if o: Sons.jouer("nav", q.p, 0.4, 1.0 + 0.04 * (dalles.find(q) % 8))
		q.k = move_toward(q.k, 1.0 if o else 0.0, dt * 4.0); q.n.visible = q.k > 0.01; q.n.scale = Vector3.ONE * maxf(q.k, 0.01)
	if not R.cheval.visible and jeu.quetes.etat("cheval") == 2: placer(); Fx.gerbe(jeu, R.cheval.global_position + Vector3.UP, Chose.COULEURS.encore, 40, 5.0, 0.1, 1.2); Sons.jouer("apprendre", R.cheval.global_position)
	for k: String in C: C[k].visible = Etat.essences.has("encore")
	var tr: bool = jeu.quetes.etat("cheval") == 1; for i in TRAITS.size(): var n: Node3D = R["trait%d" % i]; n.visible = tr and not Etat.fait("trp_%d" % i); n.rotation.y += dt
	var chq: bool = jeu.quetes.etat("chapeaux") == 1; for i in CHAPEAUX.size(): R["chapeau%d" % i].visible = chq and not Etat.fait("chp_%d" % i)
	# Gribouille change de chapeau a chaque phrase
	var h: Hud = jeu.hud; if not h.lignes.is_empty() and h.lignes.size() != phrase: tete += 1
	phrase = h.lignes.size(); for i in coiffes.size(): coiffes[i].visible = i == tete % 3
	if not Etat.fait("p_marche") and sur(p, "marche", 0.5): Etat.faire("p_marche"); jeu._xp(200); jeu.garder()
	if not Etat.fait("p_trait") and sur(p, "trait", 0.5): Etat.faire("p_trait"); jeu._xp(250); jeu.garder()
	if not Etat.fait("p_marge") and sur(p, "marge", 0.5): Etat.faire("p_marge"); jeu._xp(350); jeu.garder()
	if Etat.croquis.has("lanterne") and sur(p, "bois") and p.x > 953.0: _indice("marge", "Rien devant. Mais une lanterne, au bord, montrerait peut-être quelque chose.")
func suivant(q: String) -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if not ici(p): return but()
	var b := PLACE; var d := 1e9; var L: Array = TRAITS if q == "cheval" else CHAPEAUX.map(func(x: Array) -> Vector3: return x[1])
	for i in L.size(): if not Etat.fait(("trp_%d" if q == "cheval" else "chp_%d") % i) and p.distance_to(L[i]) < d: d = p.distance_to(L[i]); b = L[i]
	return b
func air() -> String: return "plumes" if Plumes.ici(jeu.heros.global_position) else "blanc"
func refuge() -> Vector3:
	if Plumes.ici(jeu.heros.global_position): return plumes.refuge()
	var p: Vector3 = jeu.heros.sur; var b := "ligne"
	for id: String in I: if Vector2(I[id].x - p.x, I[id].y - p.z).length() < Vector2(I[b].x - p.x, I[b].y - p.z).length(): b = id
	return ARRIVEE if b == "ligne" else m.au_sol(de(b) + (Vector3(0, 0, 3.4) if b != "parvis" else Vector3(-5, 0, 3))) + Vector3.UP * 0.3
# ------------------------------------------------------------------ l'histoire
func _lire() -> void: jeu._apprendre("encore", [["haru", "Le trait n'est pas fini. Quelqu'un a levé la main au milieu. Et le mot dit... ENCORE."], ["nilwen", "Encore quoi ?"], ["haru", "Encore tout. Regarde bien une chose, retiens-la, et dessine-la encore. À ta façon."], ["nilwen", "Il y a une caisse, là-bas, au trait doré. Vise-la. Et s'il te plaît, commence par un truc simple."]])
func _appel() -> bool: return _dire("p_appel", [["bobine", "Ah, vous voilà. Il y a quelque chose, derrière la mercerie. Je me suis cognée dedans. C'est plat, et ça sent le papier neuf."], ["duvet", "C'est une page, Mamie. Toute blanche. Elle est arrivée cette nuit."], ["haru", "C'est la dernière. Celle que Papi a laissée."], ["nilwen", "« Pour celui qui viendra après. » Haru... c'est toi, après."], ["haru", "Il n'y a rien dessus."], ["bobine", "Mais si, regardez mieux. En bas. Quelqu'un a commencé."]],
	func() -> void: placer(); Etat.ajouter("encre_claire", 2); jeu.hud.banniere("CHAPITRE 9 : LES PAGES BLANCHES"))
func histoire(p: Vector3) -> bool: # vrai si quelque chose commence
	if jeu.avant.monde != 0: return false
	if Plumes.ici(p): return plumes.histoire(p)
	if not ici(p): return Etat.fait("v_fin") and not Etat.fait("p_appel") and Ciel.ici(p) and p.x > 0.0 and Vector2(p.x - Ciel.VILLAGE.x, p.z - Ciel.VILLAGE.z).length() < 11.0 and _appel()
	if not Etat.fait("p_vu"): return _dire("p_vu", [["nilwen", "Oh. ...Où est le reste ?"], ["haru", "Il n'y a pas de reste. Il n'a pas été dessiné."], ["nilwen", "Mes mains sont en couleur. Le sol, non. Ça me donne l'impression de dépasser."], ["haru", "Regarde, là : un trait d'or. Il s'arrête net."]], func() -> void: jeu.hud.banniere("LES PAGES BLANCHES"))
	if not Etat.fait("p_port") and sur(p, "village", -1.0): return _dire("p_port", [["pate", "Pardon ! Pardon, pardon. Je suis dans le chemin. Je suis toujours dans le chemin."], ["haru", "Mais non, tout va bien."], ["pate", "Je suis une tache. Je suis tombé d'une plume. Je m'excuse."], ["ebauche", "HALTE ! Qui va là ? Je descendrais bien de cheval, mais je n'en ai pas."],
		["gribouille", "Des gens finis ! Avec des contours ! Entrez, entrez, ne touchez pas aux murs, ils sont à moitié là."], ["nilwen", "Haru. Il vient de changer de chapeau."], ["gribouille", "Jamais, mademoiselle."]], func() -> void: jeu.hud.banniere("RATURVILLE"))
	if Etat.fait("p_gribouille") and not Etat.fait("p_bois_c") and sur(p, "bois", -3.0): jeu._lancer_combat({"id": "p_bois_c", "c": de("bois"), "r": 9.4, "niv": 29, "vagues": [["gomme", "gomme"], ["gomme", "rature", "copie"]]}); return true
	if not Etat.fait("p_parvis_c") and sur(p, "parvis", -4.0): jeu._lancer_combat({"id": "p_parvis_c", "c": de("parvis"), "r": 10.4, "niv": 31, "vagues": [["compas", "gomme"], ["copie", "compas", "copie"]]}); return true
	if Etat.fait("p_parvis_c") and not Etat.fait("p_porte0") and sur(p, "parvis", -3.0): return _porte()
	return false
func apres(id: String) -> void:
	if id == "p_bois_c": _dire("p_bois", [["nilwen", "Ils sortaient du papier. Comme si on les avait barrés, et qu'ils n'avaient pas aimé ça."], ["haru", "Il en reste un petit, là, près des crayons. Au trait doré. Il ne mord pas."], ["nilwen", "Tu ne vas quand même pas... Haru. Tu vas le dessiner."], ["haru", "Il a l'air de vouloir venir."]])
	elif id == "p_parvis_c": _porte()
func _porte() -> bool: return _dire("p_porte0", [["haru", "Un encrier. Couché. C'est de là que tout a coulé."], ["nilwen", "Le bouchon a sauté de l'intérieur."], ["haru", "Papi a renversé son encre, un soir. Il a barré ce qu'il y avait dessous. Et il n'est jamais revenu voir."], ["nilwen", "Quelque chose a écouté tout ce temps, là-dedans."]])
func _parler(e: String) -> void:
	if e == "gribouille" and not Etat.fait("p_gribouille"):
		_dire("p_gribouille", [["gribouille", "Je suis le maire. Hier, j'étais boulanger. Celui qui nous a dessinés hésitait beaucoup."], ["haru", "C'était mon grand-père."], ["gribouille", "Ah ! Alors vous savez ! Est-ce que j'ai une moustache ?"], ["haru", "...Je ne sais pas."], ["gribouille", "Lui non plus. Il a essayé quatre fois."],
			["nilwen", "Et qui vous fait peur, à ce point ? Vos volets sont dessinés fermés."], ["gribouille", "Elle. La Rature. Tout ce qu'il a barré, un trait sur l'autre, ça a fini par faire quelqu'un. Elle dit que nous sommes des erreurs, et elle repasse."], ["ebauche", "J'irais bien la combattre. Il me faudrait juste un cheval."], ["pate", "Et moi, pardon, je pense qu'elle est triste."],
			["gribouille", "Elle vit dans l'encrier, au bout de la Marge noire. Passez par le Bois au crayon, en haut. Il y a un bolet, derrière la place. Il rebondit très bien. Trop bien."]]); return
	if jeu.quetes.parler(e): return
	var L: Array = {"gribouille": [["gribouille", "Aujourd'hui, je suis plutôt maire. Demain, on verra. C'est l'avantage de ne pas être fini."]], "ebauche": [["ebauche", "Une chevalière sans cheval, c'est une dame très bien habillée."]] if jeu.quetes.etat("cheval") != 2 else [["ebauche", "Il s'appelle Encore. Il a une jambe plus courte. C'est la plus belle."]],
		"pate": [["pate", "Je ne tache pas. Enfin si. Mais je fais attention."]] if jeu.quetes.etat("gommes") != 2 else [["pate", "Pardon de... non. Rien. Bonjour. Voilà, je dis juste bonjour."]]}[e]
	jeu.hud.dire(L)
func _plume() -> void:
	if Etat.fait("p_fin"): jeu.hud.dire([["plume", "J'ai dessiné un oiseau, ce matin. Il est raté. Je l'ai gardé."]]); return
	_dire("p_retour", [["pate", "Pardon, madame, je... Oh. Vous êtes très jolie."], ["plume", "Toi, je t'ai repassé trois fois dessus. Je te demande pardon."], ["pate", "Ah non ! C'est MOI qui demande pardon. C'est mon mot."], ["gribouille", "Mesdames, messieurs, en ma qualité de maire, ou de boulanger : bienvenue à Plume !"], ["ebauche", "Elle peut dormir chez moi. Il y a une demi-chambre."],
		["plume", "Haru. Avant de me rayer, ton grand-père avait écrit autre chose. Sous l'encre, je l'ai gardé. C'est une adresse."], ["haru", "...C'est l'atelier. Chez nous."], ["plume", "Il l'a écrite à l'envers. Comme s'il l'avait lue d'ici."], ["nilwen", "D'ici ? Haru. Ton grand-père est revenu dans le livre."], ["haru", "Quand ?"], ["plume", "L'encre n'est pas sèche."]], func() -> void:
			Etat.faire("p_fin"); jeu._xp(1500); Etat.ajouter("page"); Etat.ajouter("encre_claire", 4); Etat.ajouter("coeur", 1); jeu.hud.banniere("CHAPITRE 9 TERMINÉ"); Sons.jouer("niveau", jeu.heros.global_position); Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP * 2.0, Chose.COULEURS.encore, 50, 7.0, 0.12, 1.4); jeu.garder())
func objectif() -> String:
	var p: Vector3 = jeu.heros.global_position; if Plumes.ici(p): return plumes.objectif()
	if not Etat.fait("p_appel"): return "Retourne voir Bobine, à Ourlebrume"
	if not ici(p): return "Tourne la dernière page, derrière chez Bobine"
	if not Etat.essences.has("encore"): return "Lis le premier trait"
	if not Etat.croquis.has("caisse"): return "ENCORE sur la caisse au trait doré : retiens-la"
	if not Etat.fait("p_marche"): return "Dessine une caisse, et grimpe sur la page du dessus"
	if not Etat.croquis.has("planche") and not Etat.fait("p_trait"): return "Retiens la planche au trait doré"
	if not Etat.fait("p_trait"): return "De planche en planche, passe au-dessus du vide"
	if not Etat.fait("p_port"): return "Rejoins le village, à l'est"
	if not Etat.fait("p_gribouille"): return "Parle à Gribouille, le maire de Raturville"
	if not Etat.fait("p_bois_c"): return "Monte au Bois au crayon : le bolet rebondit très bien" if p.y < 9.5 else "Traverse le Bois au crayon"
	if not Etat.croquis.has("lanterne") and not Etat.fait("p_marge"): return "Retiens la lanterne, au bord est du bois"
	if not Etat.fait("p_marge"): return "La lanterne montre des pas dans le vide. Suis-les"
	if not Etat.fait("p_porte0"): return "Rejoins l'Encrier renversé"
	if not Etat.fait("p_rature"): return "Entre dans l'Encrier renversé"
	return "Parle à Plume, à Raturville" if not Etat.fait("p_fin") else "Il reste des pages blanches. Elles sont à toi"
func but() -> Vector3:
	if Plumes.ici(jeu.heros.global_position): return plumes.but()
	if not Etat.fait("p_appel"): return Ciel.GENS.bobine[0] if Ciel.ici(jeu.heros.global_position) else Ciel.NID
	if not ici(jeu.heros.global_position): return PAGE if Ciel.ici(jeu.heros.global_position) else Ciel.NID
	if not Etat.essences.has("encore"): return TRAIT
	if not Etat.croquis.has("caisse"): return MODELES.caisse
	if not Etat.fait("p_marche"): return rive("marche", "ligne", -0.5)
	if not Etat.croquis.has("planche") and not Etat.fait("p_trait"): return MODELES.planche
	if not Etat.fait("p_trait"): return rive("trait", "marche", -0.5)
	if not Etat.fait("p_port"): return rive("village", "trait", -0.5)
	if not Etat.fait("p_gribouille"): return GENS.gribouille[0]
	if not Etat.fait("p_bois_c"): return MODELES.bolet if not Etat.croquis.has("bolet") else de("bois")
	if not Etat.croquis.has("lanterne") and not Etat.fait("p_marge"): return MODELES.lanterne
	if Etat.fait("p_rature"): return PLUME
	return de("marge") if not Etat.fait("p_marge") else PORTE
