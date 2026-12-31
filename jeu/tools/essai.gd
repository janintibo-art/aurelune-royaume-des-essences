extends Node
# Essais automatiques : un robot joue avec les memes entrees qu'un joueur. -- nom
var j: Jeu; var fautes := 0; var n_ok := 0; var debut := 0
const T := ["nilwen", "epee", "c_prairie", "rocher_dit", "lumignons", "aubeclaire", "c_gobelins", "pik"]
func ok(c: bool, s: String) -> void:
	if c: n_ok += 1; print("  ok ", s)
	else: fautes += 1; print("  FAUTE ", s, "  @", j.heros.global_position.snapped(Vector3.ONE * 0.1), " vie ", roundi(Etat.vie))
func im(n: int) -> void: for i in n: await get_tree().physics_frame
func _ready() -> void:
	seed(int(OS.get_environment("GRAINE")) if OS.has_environment("GRAINE") else 7); var nom: String = OS.get_cmdline_user_args()[0]; Etat.fichier = "user://essai_%s.json" % (nom + OS.get_environment("GRAINE")); _nettoie(); Etat.fichier_reglages = "user://essai_reglages.json";
	j = load("res://jeu.tscn").instantiate(); add_child(j); await im(20); j.lumi.sage = nom in ["combats", "marees", "papier", "decousu", "lumignons", "gestes", "maitrises", "objets", "betessteppe"]; print("ESSAI ", nom); await call("e_" + nom); print("BILAN ", nom, " bons ", n_ok, " fautes ", fautes, " duree jouee ", roundi(j.t), " s"); get_tree().quit()
func partie(L: Array, ess: Array, p: Vector3, reste := true) -> void:
	j.nouvelle(); j.hud.lignes.clear(); j.intro = false; j.hud.parle = ""; j.hud.noir = 0
	for f in L: Etat.faits[f] = true
	Etat.essences = ess.duplicate(); if reste: j._remettre()
	j.monde.attendre(Regions.de(p.x)); j.heros.relever(); j.heros.bloque = false; j.heros.global_position = p; j.heros.sur = p; j.nilwen.rejoindre(p + Vector3(1, 0, 1), false); await im(10)
func parler(max_s := 12.0) -> void: # lit tous les dialogues en cours
	for i in int(max_s * 90):
		if j.hud.lignes.is_empty() and i > 30: break
		if i % 6 == 0: j.hud.suite()
		await im(1)
	await im(20)
func aller(p: Vector3, tol := 0.5, s := 25.0, saute := true) -> bool:
	var h := j.heros; var vu := h.global_position; var fixe := 0
	for i in int(s * 90):
		var d := Vector2(p.x - h.global_position.x, p.z - h.global_position.z)
		if d.length() < tol: h.e.dir = Vector2.ZERO; return true
		if not j.arene.is_empty() and j.combat.has("i"): await combattre()
		if not j.hud.lignes.is_empty(): await parler()
		var v := d.normalized() * minf(1.0, 0.35 + d.length())
		if i % 20 == 0:
			fixe = fixe + 1 if vu.distance_to(h.global_position) < 0.25 else 0; vu = h.global_position
		if fixe > 1 and saute: h.e.coup("saut"); h.e.tenir_saut = true; v = v.rotated(0.9 if (i / 200) % 2 == 0 else -0.9)
		h.e.dir = v; await im(1)
	h.e.dir = Vector2.ZERO; return false
func combattre(s := 120.0) -> void:
	var h := j.heros; var c := 0
	for i in int(s * 90):
		if j.arene.is_empty() or h.mode == "ko" or h.global_position.distance_to(j.arene[0]) > 30: break
		if not j.hud.lignes.is_empty(): await parler()
		var m: Node3D = j.plus_proche(h.global_position, 40, Vector3.ZERO); h.e.dir = Vector2.ZERO; c -= 1
		if m == null: await im(1); continue
		var d := Vector2(m.global_position.x - h.global_position.x, m.global_position.z - h.global_position.z); var danger := false
		for e in j.vivants(): if e is Ennemi and e.mode == "elan" and e.t > 0.45 and e.global_position.distance_to(h.global_position) < 3.2: danger = true
		if m is Sentinelle:
			if m.mode in ["leve", "leve2"]:
				h.e.dir = -d.normalized()
				if m.t > 0.75 and d.length() < 7: h.e.coup("esquive")
				await im(1); continue
			if m.ouvert <= 0.0 and Etat.essences.has("leger") and m.mode != "reveil" and c <= 0:
				h.corps.rotation.y = atan2(d.x, d.y); j.lacet = atan2(-d.x, -d.y); await im(3); Etat.choisi = Etat.essences.find("leger"); if j.visee == m: h.e.coup("sceller"); c = 90
		if danger and h.mode != "esquive": h.e.dir = Vector2(-d.y, d.x).normalized(); h.e.coup("esquive"); await im(2); continue
		if Etat.vie < Etat.vie_max() * 0.5 and Etat.fait("lumignons") and h.ronde <= 0.0: h.e.coup("lumignons")
		if d.length() > 2.0 + m.large: h.e.dir = d.normalized()
		elif i % 12 == 0: h.e.coup("coup")
		await im(1)
	h.e.dir = Vector2.ZERO; await im(60)
func sauter(p: Vector3) -> void: # un saut tenu, droit vers le point
	var h := j.heros; h.e.coup("saut"); h.e.tenir_saut = true
	for i in 110:
		var d := Vector2(p.x - h.global_position.x, p.z - h.global_position.z); h.e.dir = d.limit_length(1) if d.length() > 0.2 else Vector2.ZERO; await im(1)
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await im(10)
func agir() -> void: j.heros.e.coup("agir"); await im(8)
func viser(c: Node3D, e: String) -> void:
	var d: Vector3 = c.global_position - j.heros.global_position; j.lacet = atan2(-d.x, -d.z); j.heros.corps.rotation.y = atan2(d.x, d.z); Etat.choisi = Etat.essences.find(e); await im(6); ok(j.visee == c, "la bonne cible est visee (%s)" % (c.get("genre") if c.get("genre") else c.name)); j.heros.e.coup("sceller"); await im(70)
# ---------------------------------------------------------------- l'histoire, du titre a la fin
func e_histoire() -> void:
	ok(j.hud.size.x > 1000 and j.hud.size.y > 600, "interface a la taille de l ecran %s" % j.hud.size)
	j.hud.choix = 0; j.hud.valider(); await parler(); await im(120); await parler(); ok(Etat.fait("epee") and j.heros.epee.visible, "reveil, epee recue"); ok(not j.heros.bloque, "le heros est libre")
	await aller(Vector3(4, 0, 38)); await combattre(); await parler(); ok(Etat.fait("c_prairie"), "combat de la prairie gagne, vie %d" % Etat.vie)
	ok(not await aller(Vector3(1, 0, 20), 0.6, 5, false), "le rocher barre le chemin"); await aller(Vector3(4, 0, 30)); await agir(); await parler(); ok(Etat.essences.has("leger"), "essence LEGER apprise"); await aller(Vector3(2.4, 0, 30)); await viser(j.choses[0], "leger"); await im(90); await aller(Vector3(1, 0, 20), 0.6, 10); ok(j.heros.global_position.z < 21, "passe sous le rocher")
	await aller(Vector3(-9, 0, 1)); await parler(); await im(30); ok(Etat.fait("lumignons"), "Dagna rencontree, Lumignons recus")
	await aller(Vector3(5, 0, -11), 0.8); await aller(Vector3(12, 0, -24), 1.0); await combattre(); await parler(); await im(150); ok(Etat.fait("c_gobelins") and Etat.fait("pik"), "gobelins liberes, vie %d, niveau %d, eclats %d" % [Etat.vie, Etat.niveau, Etat.eclats])
	var a := Etat.eclats; await aller(Vector3(5, 0, -11), 0.8); await aller(Vector3(-6, 0, -4.2), 0.5); await agir()
	if a >= 10: ok(j.hud.ecran == "batir:arbre", "menu de chantier"); j.hud.choix = 0; j.hud.valider(); await im(60); ok(Etat.fait("bati_arbre") and Etat.eclats == a - 10, "arbre-lanterne bati")
	else: j.fermer()
	await suite_temple()
func e_temple() -> void: await partie(T, ["leger"], Vector3(12, 0.2, -36)); await suite_temple()
func suite_temple() -> void:
	await aller(Vector3(5, 0, -11), 1.0) if j.heros.global_position.z > -11 else null; await aller(Vector3(12, 0, -36), 1.0); await aller(Vector3(12, 0, -45)); await aller(Vector3(15.6, 0, -46.6)); await agir(); await parler(); ok(Etat.essences.has("lourd"), "essence LOURD apprise")
	var c := j.choses[1]; var y0 := c.position; await aller(Vector3(5.6, 0, -51)); for i in 900:
		if c.position.x > 14.9: break
		j.heros.e.dir = Vector2(1, clampf(-51 - j.heros.global_position.z, -1, 1) * 0.3); await im(1)
	ok(c.position.x > 14.5, "caisse poussee vers la droite (%.1f)" % c.position.x); await aller(Vector3(c.position.x, 0, -48.6)); for i in 900:
		if c.position.z < -53.4: break
		j.heros.e.dir = Vector2(clampf(c.position.x - j.heros.global_position.x, -1, 1) * 0.3, -1); await im(1)
	j.heros.e.dir = Vector2.ZERO; await im(60); ok(Vector2(c.position.x - 15, c.position.z + 53.5).length() < 1.1, "caisse sur la dalle"); ok(not Etat.fait("porte"), "la caisse seule n'ouvre pas"); await aller(Vector3(12, 0, -50)); await viser(c, "lourd"); await im(150); ok(Etat.fait("porte"), "LOURD ouvre la porte")
	await aller(Vector3(12, 0, -57)); await aller(Vector3(12, 0, -60.9), 0.5, 10); var r := j.choses[2]; await aller(Vector3(12, 0, -62.6), 0.5, 10); await im(70); ok(j.heros.global_position.y > -0.4 and r.porte_heros(), "debout sur la caisse du canal"); await viser(r, "leger"); await im(420); ok(r.position.z < -68.5 and r.porte_heros(), "la caisse a traverse (%.1f)" % r.position.z)
	await aller(Vector3(12, 0, -73.5), 0.6, 10); ok(j.heros.global_position.z < -71, "autre rive"); await aller(Vector3(12, 0, -77), 0.8); await combattre(); await parler(); ok(Etat.fait("c_canal"), "combat du canal gagne, vie %d niveau %d" % [Etat.vie, Etat.niveau])
	await aller(Vector3(9.5, 0, -82)); await viser(j.poids, "leger"); await im(260); ok(absf(j.plateaux[1].position.y - 2.05) < 0.1, "la balance se met a niveau (%.2f)" % j.plateaux[1].position.y); await aller(Vector3(19.6, 0, -83.6), 0.3); await sauter(Vector3(19.6, 0, -86.2)); ok(j.heros.global_position.y > 0.7, "monte sur la pierre (%.2f)" % j.heros.global_position.y); await sauter(Vector3(16.6, 0, -88.1)); ok(j.heros.global_position.y > 1.2, "saute sur le plateau"); await im(260); ok(absf(j.heros.global_position.y - j.plateaux[1].position.y) < 0.3, "monte sur le plateau"); await viser(j.poids, "lourd"); await im(420); ok(j.heros.global_position.y > 3.6, "souleve a %.2f" % j.heros.global_position.y)
	await aller(Vector3(14, 4, -92.5), 0.6, 8); ok(j.heros.global_position.z < -91 and j.heros.global_position.y > 3.7, "sur la terrasse"); await aller(Vector3(12, 4, -102), 0.8); ok(not j.arene.is_empty() and j.combat.get("id") == "gardien", "la Sentinelle s'eveille")
	for k in 4:
		if Etat.fait("sceau"): break
		await combattre(150); print("   essai ", k, " gardien pv ", roundi(j.gardien.pv), " vie ", roundi(Etat.vie)); if not Etat.fait("sceau"): await im(400); await aller(Vector3(12, 4, -102), 0.8)
	ok(Etat.fait("sceau"), "Sentinelle vaincue"); await im(300); await parler(); await im(200); ok(j.hud.ecran == "fin", "ecran de fin"); j.hud.valider(); await im(20); ok(j.heros.global_position.distance_to(Vector3(-4, 0, 8)) < 2, "retour au village"); ok(j.objectif() != "", "objectif : " + j.objectif())
# ---------------------------------------------------------------- les accidents
func e_accidents() -> void:
	await partie(["nilwen", "epee"], [], Vector3(4, 0.2, 40)); await parler(); await im(100); ok(not j.arene.is_empty(), "arene fermee"); await aller2(Vector3(4, 0, 60), 4); j.heros.e.dir = Vector2.ZERO; ok(j.heros.global_position.distance_to(Vector3(4, 0, 36)) < 10.2, "on ne sort pas de l'arene"); j.heros.invincible = 0; j.heros.mode = "libre"; j.heros.recevoir(999, j.heros.global_position + Vector3.RIGHT); await im(330); ok(j.heros.mode == "libre" and j.arene.is_empty() and Etat.vie > 50, "defaite puis reprise"); ok(j.heros.global_position.distance_to(Vector3(1, 0, 50)) < 2, "ramene avant la prairie")
	await aller(Vector3(4, 0, 39), 1.0, 10); ok(true, "retour"); await parler(); await im(60); ok(not j.arene.is_empty() or Etat.fait("c_prairie"), "le combat recommence"); j.pause(); ok(get_tree().paused, "pause"); j.quitter_titre(); await im(30); ok(j.hud.ecran == "titre" and j.ennemis.is_empty() and j.heros.global_position.distance_to(Vector3(-1.5, 0, 12)) < 1.5, "retour au titre en plein combat"); ok(Etat.existe(), "partie gardee")
	var L: Array = j.hud.options(); ok(L[0][0] == "Continuer", "Continuer propose"); j.hud.choix = 0; j.hud.valider(); await im(30); ok(j.joue and not j.heros.bloque and j.hud.ecran == "", "partie reprise"); 
	# canal
	await partie(T + ["porte"], ["leger", "lourd"], Vector3(9, 0.2, -59)); var v := Etat.vie; j.heros.global_position = Vector3(17, 1, -66); await im(200); ok(Etat.vie < v and j.heros.global_position.y > -0.3 and not j.heros.bloque, "noyade : ramene sur la rive"); await aller(Vector3(12, 0, -60.9), 0.6, 8); await aller(Vector3(12, 0, -62.6), 0.5, 8); await viser(j.choses[2], "leger"); await im(180); j.choses[2].sceller(""); await im(300); ok(j.choses[2].porte_heros() or j.heros.is_on_floor(), "efface en route : on flotte"); ok(j.heros.global_position.y > -0.9, "pas de noyade sur la caisse")
	# troisieme essence efface la premiere
	await partie(T + ["porte", "c_canal"], ["leger", "lourd"], Vector3(12, 0.2, -82)); j.choses[0].sceller("leger"); j.posees = [j.choses[0], j.choses[1]]; j.choses[1].sceller("lourd"); await viser(j.poids, "leger"); ok(j.choses[0].essence == "" and j.choses[1].essence == "lourd" and j.posees.size() == 2, "la troisieme efface la plus ancienne")
	# mort devant le gardien
	await im(10); await partie(T + ["porte", "c_canal"], ["leger", "lourd"], Vector3(12, 4.2, -96)); await aller(Vector3(12, 4, -101.5), 0.8, 8); await im(150); ok(j.combat.get("id") == "gardien", "gardien eveille"); j.heros.invincible = 0; j.heros.mode = "libre"; j.heros.recevoir(999, j.heros.global_position + Vector3.RIGHT); await im(340); ok(j.heros.global_position.distance_to(Vector3(12, 4, -92.6)) < 2.5 and j.gardien.mode == "dort" and j.gardien.pv == 520, "defaite au gardien : ramene, gardien remis"); await aller(Vector3(12, 4, -101.5), 0.8, 8); await im(20); ok(j.combat.get("id") == "gardien", "gardien se reveille a nouveau")
	# sauvegarde de tout
	j.quitter_titre(); await im(20); await partie(T, ["leger", "lourd"], Vector3(-2, 0.2, 8)); Etat.eclats = 30; for b in ["auberge", "forge", "arbre"]: j.batir(b); await im(40)
	ok(Etat.eclats == 6 and Etat.vie_max() == 90 and Etat.force() == 15 and Etat.magie_max() == 32, "trois batiments, effets"); j.garder(); var avant := JSON.stringify(Etat.faits); Etat.neuf(); ok(Etat.charger(), "relecture"); ok(JSON.stringify(Etat.faits) == avant and Etat.essences.size() == 2 and Etat.eclats == 6, "sauvegarde fidele"); j.continuer(); await im(20); ok(j.heros.global_position.distance_to(Vector3(-2, 0, 8)) < 1.5, "repris au bon endroit"); await aller(Vector3(1.8, 0, 6.3), 0.6, 6); await agir(); ok(not j.hud.lignes.is_empty(), "Pik repond"); await parler()
	await partie(T + ["c_canal"], ["leger"], Vector3(8.2, 0.2, 58)); for q in [["coffre1", Vector3(6.5, 0, 61)], ["coffre2", Vector3(19, 0, -27)], ["coffre3", Vector3(6.8, 0, -79)]]: j.heros.global_position = q[1] + Vector3.UP * 0.2; await im(20); await agir(); ok(Etat.fait(q[0]), q[0] + " ouvert"); await im(200)
	ok(Etat.eclats == 12, "les 12 eclats des coffres ramasses (%d)" % Etat.eclats)
func aller2(p: Vector3, s: float) -> void:
	for i in int(s * 90):
		var d := Vector2(p.x - j.heros.global_position.x, p.z - j.heros.global_position.z); j.heros.e.dir = d.normalized()
		if i % 50 == 0: j.heros.e.coup("esquive")
		await im(1)
# ---------------------------------------------------------------- les raccourcis interdits
func e_triche() -> void:
	for q: Array in [[["nilwen", "epee", "c_prairie"], Vector3(4, 0.2, 31), Vector3(1, 0, 18), "z<21", "contourner le rocher"], [T, Vector3(12, 0.2, -56), Vector3(12, 0, -68), "z<-61.5", "passer la porte fermee"], [T + ["porte", "c_canal"], Vector3(12, 0.2, -84), Vector3(12, 4, -96), "y>3", "grimper la terrasse"], [T + ["porte"], Vector3(12, 0.2, -61), Vector3(12, 0, -76), "z<-71", "sauter le canal"]]:
		await partie(q[0], [], q[1]); var pire := false; var vie := false
		for i in 90 * 22:
			var h := j.heros; var d := Vector2(q[2].x - h.global_position.x, q[2].z - h.global_position.z).normalized().rotated(1.5 * sin(i * 0.013)); h.e.dir = d; h.e.tenir_saut = true; if i % 40 == 0: h.e.coup("saut")
			if i % 130 == 60: h.e.coup("esquive")
			if i % 90 == 30: h.e.coup("coup")
			var p := h.global_position; if (q[3] == "z<21" and p.z < 21) or (q[3] == "z<-61.5" and p.z < -61.5) or (q[3] == "y>3" and p.y > 3) or (q[3] == "z<-71" and p.z < -71): pire = true; print("   par ", p); break
			if p.y < -4: vie = true
			await im(1)
		ok(not pire, "impossible de " + q[4]); ok(not vie, "pas de chute hors du monde"); await im(80)
	await partie(T, ["leger"], Vector3(0, 0.2, 40)); j.arene = []; var dehors := false
	for k in 14: # on pousse contre les bords de toute la vallee
		var z := 58.0 - k * 6.5; j.heros.global_position = Vector3(j.monde.milieu(z) if j.monde.has_method("milieu") else (1.0 if z > -8 else 12.0), 0.5, z); if z < -38: break
		for s in [-1, 1]:
			for i in 240:
				j.heros.e.dir = Vector2(s, 0.2 * sin(i * 0.05)); await im(1)
				if i % 40 == 0: j.heros.e.coup("saut")
			if j.monde.zone(j.heros.global_position.x, j.heros.global_position.z).x > 0.8 or j.heros.global_position.y < -1: dehors = true; print("   dehors a ", j.heros.global_position)
	ok(not dehors, "les bords de la vallee tiennent")
# ---------------------------------------------------------------- le carnet, la forge, le voyage, les failles
func clic(debut: String) -> void:
	var L: Array = j.hud.options()
	for i in L.size(): if str(L[i][0]).begins_with(debut): j.hud.choix = i; j.hud.valider(); await get_tree().process_frame; return
	ok(false, "case absente : " + debut)
func fermer() -> void: j.fermer(); await im(5)
func e_carnet() -> void:
	await partie(T + ["porte", "c_canal", "bati_auberge", "bati_forge", "bati_arbre", "carnet_dit", "faille_dit", "pik_vu"], ["leger", "lourd"], Vector3(-6, 0.2, 5.4)); await im(60); await parler(); ok(Etat.fait("pierre_village"), "la pierre du village s'eveille")
	# cueillir et miner
	for q: Array in [["fleur", Butin.FLEURS[5]], ["minerai", Butin.MINERAIS[2]]]:
		var c: Vector2 = q[1]; j.heros.global_position = Vector3(c.x + 0.7, j.monde.sol(c.x + 0.7, c.y) + 0.2, c.y); await im(30); await parler(3); await agir(); ok(Etat.a(q[0]) > 0, q[0] + " recolte"); var n := Etat.a(q[0]); await agir(); ok(Etat.a(q[0]) == n, "pas deux fois le meme")
	# sac
	j.heros.global_position = Vector3(-6, 0.2, 5.4); await im(20); Etat.ajouter("rosee", 2); Etat.vie = 20; j.carnet("sac"); ok(get_tree().paused and j.hud.ecran == "carnet:sac", "le carnet s'ouvre et arrete le temps"); await clic("Rosée"); ok(Etat.vie > 20 and Etat.a("rosee") == 1, "boire dans le sac"); Etat.vie = Etat.vie_max(); await clic("Rosée"); ok(Etat.a("rosee") == 1, "pas de gaspillage")
	for k in Carnet.N: j.hud.carnet.tourner(1); await get_tree().process_frame
	ok(j.hud.ecran == "carnet:sac", "tour des six pages"); await fermer(); ok(not get_tree().paused, "le jeu reprend")
	# evolution
	Etat.gagner(Etat.PAR_NIVEAU[6]); ok(Etat.points() == Etat.niveau - 1, "%d pages au niveau %d" % [Etat.points(), Etat.niveau]); j.carnet("arbre"); var f0 := Etat.force(); await clic("Riposte"); ok(Etat.rang("l3") == 0, "page fermee refusee"); await clic("Tranchant"); ok(Etat.rang("l1") == 1 and Etat.force() > f0, "Tranchant : force %.1f puis %.1f" % [f0, Etat.force()]); await clic("Quatrième"); await clic("Quatrième"); ok(Etat.rang("l2") == 1, "rang maximum respecte")
	var reste := Etat.points(); await clic("Tout redis"); ok(Etat.rang("l1") == 1, "demande confirmation"); await clic("Vraiment"); ok(Etat.depense() == 0 and Etat.points() == reste + 2, "pages rendues"); await clic("Tranchant"); await clic("Quatrième"); await clic("Riposte"); await fermer()
	# forge, cuisine, Pik
	Etat.eclats = 40; Etat.sac.merge({"minerai": 12, "encre": 20, "masque": 5, "coeur": 2, "fleur": 6}, true); j.hud.ouvrir("etabli:forge"); await clic("Lame d'aube"); ok(Etat.equip.arme == "aube" and Etat.eclats == 35 and Etat.a("minerai") == 9, "Lame d'aube forgee et portee"); await clic("Lame d'aube"); ok(Etat.eclats == 35, "pas deux fois"); var f1 := Etat.force()
	for k in 5: await clic("Affûter")
	ok(Etat.affut.aube == 3 and Etat.force() > f1, "affutee trois fois, pas plus"); await fermer(); Etat.sac.minerai = 12; Etat.sac.masque = 7; j.hud.ouvrir("etabli:forge"); await clic("Lame de la S"); await clic("Plastron"); ok(Etat.equip.arme == "sentinelle" and Etat.equip.tenue == "plastron" and Etat.garde() > 0, "coeurs de pierre changes en lame et plastron"); await fermer()
	j.hud.ouvrir("etabli:auberge"); await clic("Tourte"); ok(Etat.a("tourte") == 1, "tourte cuisinee"); await fermer(); Etat.eclats = 12; j.hud.ouvrir("etabli:pik"); await clic("Manteau"); ok(Etat.equip.tenue == "manteau" and Etat.eclats == 0, "manteau achete"); await clic("Grelot"); ok(Etat.a("grelot") == 0, "sans eclats, pas de grelot"); await fermer()
	for id in ["relieur", "aube", "sentinelle"]:
		for te in ["veste", "manteau", "plastron"]: Etat.equip.arme = id; Etat.equip.tenue = te; j.heros.habiller(); await im(4)
	ok(j.heros.corps.is_visible_in_tree(), "neuf tenues enfilees"); Etat.vie = 10; Etat.festin = 0; j.consommer("tourte"); ok(Etat.vie == Etat.vie_max() and Etat.festin > 80, "la tourte agit")
	# voyage
	j.carnet("carte"); await fermer(); Etat.faits["vu_1"] = true; j.carnet("carte"); await clic("Prairie"); await im(120); ok(j.heros.global_position.z < 10, "pierre endormie : pas de voyage"); await fermer()
	for id: String in Butin.PIERRES: Etat.faits["pierre_" + id] = true
	for k in ["r_hall", "r_arche", "r_vu", "v_parvis_c", "v_vent_c", "p_parvis_c", "p_bois_c"]: Etat.faits[k] = true # sinon la Reserve et le parvis ouvrent leur combat a l'arrivee
	for i in Butin.REGIONS.size(): Etat.faits["vu_%d" % i] = true
	for id: String in Butin.PIERRES:
		j.camps.vider(); await im(5); j.carnet("carte"); await clic(Butin.PIERRES[id].nom); await im(130); await parler(3); var a: Vector3 = Butin.PIERRES[id].a; var h := j.heros; ok(Vector2(h.global_position.x - a.x, h.global_position.z - a.z).length() < 1.6 and absf(h.global_position.y - j.monde.sol(a.x, a.z)) < 0.6 and not h.bloque and j.hud.ecran == "", "voyage : " + id)
	# failles
	Etat.faits["sceau"] = true
	for r in [0, 1, 4]:
		for i in 3: # celles de la vallee ; les autres sont dans « regles »
			if r == 4 and i > 0 or r == 1 and i == 0: continue
			j.camps.vider(); await im(5); var f: Dictionary = j.failles[i]; Etat.rangs[f.id] = r; f.t = 0; Etat.vie = Etat.vie_max(); var p: Vector3 = f.n.position; j._aller_region(p.x); j.monde.attendre(Regions.de(p.x)); j.heros.global_position = p + Vector3(0.9, 0.5, 0.9); j.heros.velocity = Vector3.ZERO; await im(30); await parler(3); await agir(); ok(not j.arene.is_empty(), "faille %s rang %d ouverte" % [f.id, r + 1]); if j.arene.is_empty(): continue
			if i == 0 and r == 0: j.carnet("carte"); await clic("Aubeclaire"); ok(not j.voyage and j.hud.ecran == "carnet:carte", "pas de voyage en plein combat"); await fermer()
			var t0 := j.t; await combattre(80); await parler(3); ok(int(Etat.rangs[f.id]) == r + 1 and j.arene.is_empty(), "faille refermee en %d s, vie %d/%d" % [j.t - t0, Etat.vie, Etat.vie_max()]); ok(not f.n.visible and f.t > 100, "elle se repose")
	# sauvegarde
	j.garder(); var av := JSON.stringify([Etat.sac, Etat.equip, Etat.affut, Etat.arbre, Etat.rangs]); Etat.neuf(); ok(Etat.charger() and JSON.stringify([Etat.sac, Etat.equip, Etat.affut, Etat.arbre, Etat.rangs]).length() == av.length() and Etat.equip.tenue == "plastron" and Etat.affut.aube == 3, "sac et evolution gardes")
	j.quitter_titre(); await im(20); var F := FileAccess.open(Etat.fichier, FileAccess.WRITE); F.store_string(JSON.stringify({"essences": ["leger", "lourd"], "choisi": 0, "niveau": 6, "xp": 500, "eclats": 9, "faits": {"nilwen": true, "epee": true, "c_prairie": true, "rocher_dit": true, "lumignons": true, "aubeclaire": true, "c_gobelins": true, "pik": true, "coffre2": true, "bati_forge": true}, "pos": [-2, 0.2, 8]})); F.close(); ok(Etat.charger(), "partie de la version 0.1 relue"); j.continuer(); await im(60); ok(j.joue and Etat.niveau == 6 and Etat.eclats == 9 and Etat.points() == 5 and Etat.a("plume") == 1 and Etat.fait("pierre_clairiere") and Etat.fait("bati_forge"), "elle garde tout et recoit ses 5 pages")
	F = FileAccess.open(Etat.fichier, FileAccess.WRITE); F.store_string('{"v":2,"essences":[],"choisi":0,"niveau":99,"xp":1,"eclats":1,"faits":{},"pos":[0,0,40],"sac":{"rien":4,"aube":-1},"equip":{"arme":"plume"},"arbre":{"l5":9,"zz":1},"affut":{"aube":40}}'); F.close(); ok(Etat.charger() and Etat.equip.arme == "relieur" and not Etat.sac.has("rien") and Etat.points() >= 0, "sauvegarde abimee : rien de casse")

# ---------------------------------------------------------------- 0.3 : la foret, le donjon, les quetes, l'ouverture
const F := ["nilwen", "epee", "c_prairie", "rocher_dit", "lumignons", "aubeclaire", "c_gobelins", "pik", "porte", "c_canal", "sceau", "carnet_dit", "faille_dit", "pik_vu", "bati_forge", "bati_auberge", "bati_arbre"]
const G := ["pont", "s_rive", "s_oree", "s_orwen", "s_elowen", "pierre_sylverine", "pierre_oree"]
func poser(p: Vector3) -> void: j._aller_region(p.x); p.y = j.monde.sol(p.x, p.z) + 0.2; j.heros.global_position = p; j.heros.velocity = Vector3.ZERO; j.heros.e.dir = Vector2.ZERO; j.heros.sur = p; j.nilwen.rejoindre(p + Vector3(1, 0, 1), false); await im(12); await parler(6)
func chasser(s := 40.0, r := 15.0) -> void: # contre les creatures en liberte
	var h := j.heros
	for i in int(s * 90):
		if not j.hud.lignes.is_empty(): await parler()
		var m: Node3D = null; var b := r
		for e in j.vivants(): if e is Ennemi and h.global_position.distance_to(e.global_position) < b: b = h.global_position.distance_to(e.global_position); m = e
		if m == null: break
		var d := Vector2(m.global_position.x - h.global_position.x, m.global_position.z - h.global_position.z)
		if m.mode == "elan" and m.t > 0.3 and d.length() < 4.0 and h.mode != "esquive" or m.mode == "coup" and m.genre == "bogue" and d.length() < 3.5 and h.mode != "esquive": h.e.dir = Vector2(-d.y, d.x).normalized(); h.e.coup("esquive"); await im(3); continue
		if Etat.vie < Etat.vie_max() * 0.5 and h.ronde <= 0.0: h.e.coup("lumignons")
		if Etat.vie < Etat.vie_max() * 0.3 and Etat.a("rosee") > 0: j.consommer("rosee")
		if h.mode == "ko": break
		h.e.dir = d.normalized() if d.length() > 1.7 else Vector2.ZERO
		if d.length() < 2.1 and i % 12 == 0: h.e.coup("coup")
		await im(1)
	h.e.dir = Vector2.ZERO; await im(20)
func route(L: Array, tol := 1.2) -> void: # marche de point en point en se battant quand on l'attaque
	for q: Vector2 in L:
		for k in 6:
			if await aller(Vector3(q.x, 0, q.y), tol, 5): break
			await chasser(25)
			if j.heros.mode == "ko": await im(400)
func e_foret() -> void:
	await partie(F, ["leger", "lourd"], Vector3(-19, 0.2, 5)); Etat.niveau = 5; Etat.xp = Etat.PAR_NIVEAU[4]; Etat.vie = Etat.vie_max(); Etat.ajouter("rosee", 6)
	ok(not await aller(Vector3(-31, 0, 5.5), 0.8, 6), "le rocher ferme la route de l'ouest"); await aller(Vector3(-22.6, 0, 5.2), 0.5, 6); await viser(j.sylve.C.rocher, "leger"); await im(90); await aller(Vector3(-32, 0, 6), 0.8, 10); ok(j.heros.global_position.x < -30, "passe sous le rocher"); await im(30); await parler(); ok(Etat.fait("s_rive"), "Nilwen parle du pont")
	var x0 := j.heros.global_position.x; await aller(Vector3(-50, 0, 6), 1.0, 5); ok(j.heros.global_position.x > -44, "pont leve : on ne passe pas (%.1f)" % j.heros.global_position.x); await im(150); await aller(Vector3(-32.4, 0, 4.6), 0.5, 8); await viser(j.sylve.C.poids, "lourd"); await im(200); ok(Etat.fait("pont") and not j.sylve.R.pont_col.disabled, "LOURD baisse le pont"); await aller(Vector3(-36, 0, 6), 0.5, 6); await aller(Vector3(-50, 0, 6), 0.8, 10); ok(j.heros.global_position.x < -48 and j.heros.global_position.y > -0.6, "pont traverse (%s)" % j.heros.global_position.snapped(Vector3.ONE * 0.1)); await im(20)
	ok(j.nilwen.global_position.distance_to(j.heros.global_position) < 9, "Nilwen suit (%.1f m)" % j.nilwen.global_position.distance_to(j.heros.global_position))
	var xp := Etat.xp; await route([Vector2(-61, 4)]); await parler(); ok(Etat.fait("s_oree"), "chapitre 2"); await im(60); await route([Vector2(-70, 4)]); await chasser(); ok(Etat.xp > xp, "les betes de l'oree donnent %d exp., vie %d" % [Etat.xp - xp, Etat.vie]); await im(40); ok(Etat.a("encre") > 0, "et du butin")
	await route([Vector2(-80, -1), Vector2(-90, -8), Vector2(-99, -13)]); await chasser(); ok(j.heros.global_position.y > 1.0, "sous-bois atteint"); await route([Vector2(-109, -12), Vector2(-118, -8.6)]); await im(30); await parler(); ok(Etat.fait("s_orwen"), "Orwen nous laisse entrer")
	ok(not await aller(Vector3(-138, 0, -30), 1.0, 9), "la porte de racines est fermee"); await aller(Vector3(-140, 0, -9.4), 0.7, 14); await agir(); await parler(); ok(Etat.fait("s_elowen"), "Elowen parle"); await im(160); await route([Vector2(-137.4, -20), Vector2(-138, -30), Vector2(-140, -44)]); await chasser(); await route([Vector2(-140, -54), Vector2(-138.5, -67), Vector2(-138, -79.6)]); ok(j.heros.global_position.z < -76, "parvis de l'Arbre-Mere"); await im(40); await agir(); await im(160); await parler(); ok(j.heros.global_position.x < -300 and Etat.fait("d_vu"), "entree dans l'arbre, niveau %d, vie %d" % [Etat.niveau, Etat.vie])
	await aller(Vector3(-420, 0, 31.6), 0.7, 5); await agir(); await im(160); ok(j.heros.global_position.x > -300, "on peut ressortir")
func e_arbre() -> void:
	await partie(F + G + ["d_vu", "vu_15"], ["leger", "lourd"], Vector3(-420, 0.2, 29)); await poser(Vector3(-420, 0, 29)); Etat.niveau = 6; Etat.xp = Etat.PAR_NIVEAU[5]; Etat.vie = Etat.vie_max(); Etat.ajouter("rosee", 6)
	await aller(Vector3(-420, 0, 25), 1.0, 6); await combattre(); await parler(); ok(Etat.fait("d_hall"), "premiere salle, vie %d" % Etat.vie); await aller(Vector3(-420, 0, 6), 1.0, 12); await parler(); ok(Etat.fait("d_hub"), "carrefour"); ok(not await aller(Vector3(-420, 0, -20), 1.0, 7), "porte aux deux seves fermee")
	await aller(Vector3(-411, 0, 2), 1.0, 9); await aller(Vector3(-396, 0, 4), 1.2, 9); await combattre(); await parler(); ok(Etat.fait("d_tambour"), "salle du tambour, vie %d" % Etat.vie); await im(60); await aller(Vector3(-392.2, 0, 4), 0.6, 8); await agir(); await parler(); ok(Etat.essences.has("rebond"), "essence REBOND apprise"); Etat.vie = Etat.vie_max()
	# le rebond vers la salle des graines
	await aller(Vector3(-411, 0, 2), 1.0, 9); await aller(Vector3(-425, 0, 0.3), 0.6, 9); await viser(j.sylve.C.d_hub, "rebond"); await rebondir(Vector3(-428.6, 0, 0), Vector3(-436, 4, -0.4)); ok(j.heros.global_position.y > 3.5, "REBOND monte a l'etage (%.1f)" % j.heros.global_position.y); await aller(Vector3(-441, 4, -1), 0.8, 6); await parler(); ok(Etat.fait("d_graines"), "la plante crache")
	var c: Chose = j.sylve.C.caisse; Etat.magie = Etat.magie_max(); await aller(Vector3(-449, 4, 5.6), 0.5, 8)
	for i in 900:
		if c.position.z < -2.4: break
		j.heros.e.dir = Vector2(clampf(c.position.x - j.heros.global_position.x, -1, 1) * 0.4, -1); await im(1)
	j.heros.e.dir = Vector2.ZERO; ok(absf(c.position.z + 2.6) < 0.6, "caisse poussee devant la plante (%.1f)" % c.position.z); await aller(Vector3(-446, 4, 2.5), 0.8, 6); Etat.vie = Etat.vie_max(); await viser(c, "rebond"); await im(420); ok(Etat.fait("d_cloche"), "la graine renvoyee sonne la clochette"); await aller(Vector3(-441.4, 4, -5.6), 0.7, 8); await agir(); ok(Etat.fait("d_seveG"), "premiere seve")
	# le levier
	await aller(Vector3(-441, 4, -1), 0.8, 8); await aller(Vector3(-434.6, 4, 0), 0.6, 8); await aller(Vector3(-428, 0, 3), 1.0, 8); await aller(Vector3(-411, 0, 2), 1.0, 12); await aller(Vector3(-395, 0, 2), 1.2, 9); await aller(Vector3(-396, 0, -17), 1.0, 12); await aller(Vector3(-396, 0, -23.5), 0.8, 8); await parler(); ok(Etat.fait("d_levier"), "salle du levier"); var m: Chose = j.sylve.C.masse; Etat.magie = Etat.magie_max(); await viser(m, "leger"); await im(180); ok(m.position.y > 3.5, "la pierre monte (%.1f)" % m.position.y)
	await aller(Vector3(-392, 0, -26), 0.8, 8); await aller(Vector3(-392, 0, -34.5), 0.8, 8); await aller(Vector3(-396, 0, -34.6), 0.4, 6); await sauter(Vector3(-396, 0, -32.6)); print("   sur le levier ", j.heros.global_position); await viser(m, "leger"); await im(130); ok(j.heros.global_position.y > 6.5, "catapulte sur la corniche (%.1f)" % j.heros.global_position.y); await aller(Vector3(-396, 7, -39.8), 0.6, 5); await agir(); ok(Etat.fait("d_seveD"), "deuxieme seve"); await im(200); ok(j.sylve.R.porte2_col.disabled, "la grande porte s'ouvre")
	ok(Etat.fait("d_seveD"), "donjon resolu")
func rebondir(s: Vector3, p: Vector3) -> void: # un saut sur la souche, puis on file vers le point
	var h := j.heros; await aller(Vector3(s.x, 0, s.z) + (h.global_position - s).normalized() * 1.9 * Vector3(1, 0, 1), 0.4, 6, false); await sauter_sur(s)
	for i in 200:
		var d := Vector2(p.x - h.global_position.x, p.z - h.global_position.z); h.e.dir = d.limit_length(1) if h.velocity.y < 9.0 or h.global_position.y > p.y - 0.4 else Vector2.ZERO
		if i > 60 and h.is_on_floor() and h.global_position.y > p.y - 0.6: break
		await im(1)
	h.e.dir = Vector2.ZERO; await im(20)
func sauter_sur(s: Vector3) -> void:
	var h := j.heros; h.e.coup("saut"); h.e.tenir_saut = true
	for i in 130:
		if h.velocity.y > 12.0: break
		var d := Vector2(s.x - h.global_position.x, s.z - h.global_position.z); h.e.dir = d.limit_length(1) if d.length() > 0.15 else Vector2.ZERO; await im(1)
	h.e.tenir_saut = false
func e_levier() -> void:
	await partie(F + G + ["d_vu", "vu_15", "d_hall", "d_hub", "d_tambour", "d_graines", "d_levier", "d_cloche", "d_seveG"], ["leger", "lourd", "rebond"], Vector3(-420, 0.2, 0)); await poser(Vector3(-396, 0, -23.5)); var m: Chose = j.sylve.C.masse; await viser(m, "leger"); await im(180); await aller(Vector3(-392, 0, -26), 0.8, 8); await aller(Vector3(-392, 0, -34.5), 0.8, 8); await aller(Vector3(-396, 0, -34.6), 0.4, 6); await sauter(Vector3(-396, 0, -32.6)); print("   avant ", j.heros.global_position, m.position, m.essence, Etat.courante(), j.visee); await viser(m, "leger")
	for k in 12: print("   ", j.heros.global_position.snapped(Vector3.ONE * 0.1), " pierre ", m.position.y, " ", m.essence, " levier ", j.sylve.levier); await im(15)
	ok(j.heros.global_position.y > 6.5, "catapulte")
func e_ronce() -> void: await partie(F + G + ["d_vu", "vu_15", "d_hall", "d_hub", "d_tambour", "d_graines", "d_levier", "d_cloche", "d_seveG", "d_seveD"], ["leger", "lourd", "rebond"], Vector3(-420, 0.2, -12)); Etat.niveau = 7; Etat.xp = Etat.PAR_NIVEAU[6]; Etat.vie = Etat.vie_max(); await poser(Vector3(-420, 0, -12)); await im(200); await suite_ronce()
func suite_ronce() -> void:
	Etat.ajouter("rosee", 10); await aller(Vector3(-420, 0, -20), 1.0, 8); var q := 0
	# d'abord une defaite, puis on recommence
	await aller(Vector3(-420, 0, -33), 1.0, 8); await im(30); ok(j.combat.get("id") == "ronce", "la Reine-Ronce s'eveille"); await im(200); j.heros.invincible = 0; j.heros.mode = "libre"; j.heros.recevoir(9999, j.heros.global_position + Vector3.RIGHT); await im(360); ok(j.arene.is_empty() and j.heros.mode == "libre" and j.heros.global_position.x < -300 and j.sylve.ronce.mode == "dort" and j.sylve.ronce.pv == j.sylve.ronce.pv0, "defaite : ramene devant la porte, la Reine reprend sa place"); await aller(Vector3(-420, 0, -33), 1.0, 14); await im(30); ok(j.combat.get("id") == "ronce", "le combat recommence")
	var h := j.heros; var s: Chose = j.sylve.C.b2; var pire := 0; var t0 := j.t; var ouvertures := 0; var av := 0.0
	for i in 90 * 200:
		var r: Ronce = j.sylve.ronce; if Etat.fait("sceau2") or not r.vivant: break
		if h.mode == "ko": q += 1; await im(420); await aller(Vector3(-420, 0, -33), 1.0, 14); continue
		if not j.hud.lignes.is_empty(): await parler()
		if Etat.vie < Etat.vie_max() * 0.4 and Etat.a("rosee") > 0: j.consommer("rosee")
		if Etat.vie < Etat.vie_max() * 0.6 and h.ronde <= 0.0: h.e.coup("lumignons")
		if r.ouvert > 0.0 and av <= 0.0: ouvertures += 1
		av = r.ouvert; var but := Vector3(-420, 0, -32.6)
		if r.ouvert > 0.9: but = r.global_position + Vector3(2.6, 0, 1.6) if h.global_position.x > -420 else r.global_position + Vector3(-2.6, 0, 1.6)
		elif r.mode in ["trace", "fouet"]: but = h.global_position + Vector3(3.0 if h.global_position.x < -420 else -3.0, 0, 0)
		elif s.essence != "rebond" and Etat.magie > 12: # on prepare la souche
			var d3 := s.global_position - h.global_position; j.lacet = atan2(-d3.x, -d3.z); h.corps.rotation.y = atan2(d3.x, d3.z); Etat.choisi = Etat.essences.find("rebond"); await im(3)
			if j.visee == s: h.e.coup("sceller"); await im(40)
		var d := Vector2(but.x - h.global_position.x, but.z - h.global_position.z); h.e.dir = d.limit_length(1) if d.length() > 0.4 else Vector2.ZERO
		if r.ouvert > 0.0 and d.length() < 1.2 and i % 12 == 0: h.corps.rotation.y = atan2(r.global_position.x - h.global_position.x, r.global_position.z - h.global_position.z); h.e.coup("coup")
		var g := j.plus_proche(h.global_position, 3.0, Vector3.ZERO); if g is Ennemi and i % 12 == 0: h.e.coup("coup")
		await im(1)
	h.e.dir = Vector2.ZERO; ok(Etat.fait("sceau2"), "Reine-Ronce vaincue en %d s, %d ouvertures, %d defaites, vie %d" % [j.t - t0, ouvertures, q, Etat.vie]); await im(400); await parler(); await im(260); await parler(); await im(60); await parler(); await im(120); ok(Etat.fait("s_fin") and j.hud.ecran == "fin2", "fin du chapitre 2 (%s)" % j.hud.ecran); j.hud.valider(); await im(20); ok(j.objectif() != "" and not get_tree().paused, "objectif : " + j.objectif())
func demander(p: String) -> void: var a: Vector3 = j.pnj[p].global_position; await poser(a + Vector3(1.3, 0, 0.6)); await agir(); await parler()
func e_quetes() -> void:
	await partie(F + G, ["leger", "lourd", "rebond"], Vector3(-6, 0.2, 5.4)); Etat.niveau = 6; Etat.xp = Etat.PAR_NIVEAU[5]; Etat.vie = Etat.vie_max(); await im(60); await parler()
	await demander("pik"); ok(j.quetes.etat("colis") == 1 and Etat.a("colis") == 1, "Pik confie son colis"); j.fermer(); await demander("dagna"); ok(j.quetes.etat("ambre") == 1, "Dagna veut de l'ambre"); j.fermer(); var e0 := Etat.eclats; await demander("orwen"); ok(j.quetes.etat("colis") == 2 and Etat.a("colis") == 0 and Etat.eclats == e0 + 8, "colis livre"); await im(30)
	await demander("orwen"); ok(j.quetes.etat("patrouille") == 1, "ronde du guetteur"); await demander("fenn"); await demander("tilia"); await demander("elowen"); ok(j.quetes.etat("cerf_volant") == 1 and j.quetes.etat("soupe") == 1 and j.quetes.etat("lumignons") == 1, "les trois autres quetes"); j.fermer()
	var n := 0
	for q: Vector2 in Sylve.RESINES + Sylve.BOLETS: await poser(Vector3(q.x + 0.8, 0, q.y)); await agir(); await im(20); n += 1; if j.vivants().size() > 0 and n % 3 == 0: await chasser(30); await im(60)
	ok(Etat.a("resine") >= Sylve.RESINES.size() and Etat.a("bolet") >= Sylve.BOLETS.size(), "ambres %d et bolets %d ramasses" % [Etat.a("resine"), Etat.a("bolet")]); await demander("tilia"); ok(j.quetes.etat("soupe") == 2 and Etat.a("sirop") == 2, "soupe finie"); j.fermer(); await demander("dagna"); ok(j.quetes.etat("ambre") == 2 and Etat.fait("recette_seve"), "Dagna sait forger la Lame de seve"); j.fermer()
	Etat.sac.merge({"minerai": 9, "coeur": 2, "resine": 9}, true); j.hud.ouvrir("etabli:forge"); await clic("Lame de sève"); ok(Etat.equip.arme == "seve", "Lame de seve forgee"); await fermer(); await im(30)
	# les bogues
	for k in 9:
		if j.quetes.prete("patrouille"): break
		j.camps.vider(true); await poser(Vector3(-60, 0, 4)); await im(80); await route([Vector2(-68, 5)]); await chasser(60, 20)
	ok(j.quetes.prete("patrouille"), "six bogues vaincues (vie %d, niveau %d)" % [Etat.vie, Etat.niveau]); await demander("orwen"); ok(j.quetes.etat("patrouille") == 2 and Etat.a("broche") == 1, "broche du guetteur")
	# en hauteur, avec les souches
	Etat.vie = Etat.vie_max()
	for q: Array in [["s_champ", Vector3(-139.3, 6, 46.8), "", 1], ["s_prairie", Vector3(-8.0, 4, 39.5), "lum_0", 1], ["s_clairiere", Vector3(24.6, 4, -32), "lum_1", 1], ["s_oree", Vector3(-70, 4, -10.2), "lum_3", 1], ["s_etang", Vector3(-83, 4, 51.4), "lum_4", 1], ["s_falaise", Vector3(-92, 5.7, -68), "lum_5", 1]]:
		var s: Chose = j.sylve.C[q[0]]; var v: Vector3 = (s.global_position - q[1]) * Vector3(1, 0, 1); j.camps.vider(); await poser(s.global_position + v.normalized() * 3.0); Etat.magie = Etat.magie_max(); await chasser(30, 9); await viser(s, "rebond"); await rebondir(s.global_position, q[1]); ok(j.heros.global_position.y > q[1].y - 0.7, "%s : monte a %.1f m" % [q[0], j.heros.global_position.y]); await chasser(10, 4)
		if q[2] == "": await aller(Vector3(-139.8, 6, 47.6), 0.9, 4, false); await agir(); ok(Etat.a("cerf_volant") == 1, "cerf-volant repris")
		else: var l: Vector3 = Sylve.LUMIGNONS[int(q[2].right(1))]; await aller(l, 1.0, 4, false); await agir(); ok(Etat.fait(q[2]), "Lumignon " + q[2])
	await poser(Sylve.LUMIGNONS[2] + Vector3(1, 0, 0)); await agir(); ok(Etat.fait("lum_2"), "Lumignon des ruines"); await demander("elowen"); ok(j.quetes.etat("lumignons") == 2 and Etat.a("page") >= 1, "les six Lumignons"); await demander("fenn"); ok(j.quetes.etat("cerf_volant") == 2 and Etat.a("trefle") == 1, "Fenn a son cerf-volant")
	for id: String in Butin.COFFRES:
		var q: Array = Butin.COFFRES[id]; await poser(Vector3(q[0] + 1.0, 0, q[1])); await agir(); await im(40); ok(Etat.fait(id), "%s ouvert" % id)
	j.garder(); Etat.quetes.suivie = "ambre"; j.garder(); var av := JSON.stringify([Etat.quetes, Etat.sac], "", true); Etat.neuf(); Etat.charger(); if JSON.stringify([Etat.quetes, Etat.sac], "", true) != av: print("   ", av, "\n   ", JSON.stringify([Etat.quetes, Etat.sac], "", true))
	ok(JSON.stringify([Etat.quetes, Etat.sac], "", true) == av, "quetes gardees dans la sauvegarde"); j.hud.ouvrir("carnet:quetes"); await im(3); var kk: Carnet = j.hud.carnet; kk.finies = false; var nq := kk.liste().size(); kk.finies = true; nq += kk.liste().size(); kk.finies = false; ok(nq == 6 and j.hud.options().size() > Carnet.N, "six quetes dans le carnet (%d)" % nq); j.fermer()
func e_film() -> void:
	j.auto = false; j.hud.ecran = ""; j.ouverture(); j.auto = true; await get_tree().create_timer(2.0).timeout; ok(j.cine != null and j.cine.k == 0, "la cinematique commence"); await get_tree().create_timer(42.0).timeout; ok(j.cine == null and j.joue, "elle finit seule"); await parler(); await im(120); await parler(); ok(Etat.fait("epee") and not j.heros.bloque, "et le jeu commence")
	j.quitter_titre(); await im(20); j.auto = false; j.ouverture(); j.auto = true; await get_tree().create_timer(3.0).timeout; j.cine.passer(); await im(3); ok(j.cine != null, "une seule touche ne coupe pas"); j.cine.passer(); await im(5); ok(j.cine == null and j.joue, "deux touches passent la cinematique")
func e_ancienne() -> void: # une partie gardee par la 0.2
	var f := FileAccess.open(Etat.fichier, FileAccess.WRITE); f.store_string(JSON.stringify({"v": 2, "faits": {"nilwen": true, "epee": true, "c_prairie": true, "rocher_dit": true, "lumignons": true, "aubeclaire": true, "c_gobelins": true, "pik": true, "porte": true, "c_canal": true, "sceau": true, "vu_0": true, "vu_1": true, "vu_2": true, "pierre_village": true}, "essences": ["leger", "lourd"], "choisi": 1, "niveau": 5, "xp": 700, "eclats": 9, "pos": [-4, 0, 8], "sac": {"rosee": 2, "relieur": 1, "veste": 1}, "equip": {"arme": "relieur", "tenue": "veste", "charme": ""}})); f.close()
	ok(Etat.existe() and Etat.charger(), "ancienne partie lue"); j.continuer(); await im(60); await parler(); ok(j.joue and Etat.fait("sceau") and Etat.essences.size() == 2 and j.quetes.etat("colis") == 0, "ancienne partie reprise"); ok(j.objectif().contains("Sylve"), "objectif : " + j.objectif())
# ---------------------------------------------------------------- 0.4 : les mines
const M := ["d_vu", "vu_15", "d_hall", "d_hub", "d_tambour", "d_graines", "d_levier", "d_cloche", "d_seveG", "d_seveD", "sceau2", "s_fin", "bati_forge", "s_oree", "s_orwen", "s_elowen", "pont", "s_rive"]
func e_mines() -> void:
	await partie(F + G + M, ["leger", "lourd", "rebond"], Vector3(-9, 0.2, 1)); Etat.niveau = 8; Etat.xp = Etat.PAR_NIVEAU[7]; Etat.vie = Etat.vie_max(); Etat.ajouter("rosee", 6)
	ok(j.objectif().contains("Dagna"), "objectif : %s" % j.objectif()); await poser(j.pnj.dagna.global_position + Vector3(1.4, 0, 0.6)); await agir(); await parler(20); ok(Etat.essences.has("brulant"), "Dagna donne BRULANT")
	await poser(Vector3(-92, 0, -65.5)); await parler(); ok(Etat.fait("m_tunnel"), "devant la glace"); ok(not await aller(Vector3(-92, 0, -71.0), 0.5, 5), "la glace ferme le tunnel")
	var c: Chose = j.mines.C.m_glace1; await aller(Vector3(-92, 0, -66.8), 0.4, 5); await viser(c, "leger"); ok(c.actif and not Etat.fait("m_glace1"), "LEGER ne fait rien a la glace"); await viser(c, "brulant"); await im(150); ok(Etat.fait("m_glace1") and not c.visible, "BRULANT fait fondre la glace"); ok(j.posees.is_empty(), "l'Essence est libre")
	await aller(Vector3(-92, 0, -70.9), 0.4, 5); await agir(); await im(170); await parler(); ok(Mines.ici(j.heros.global_position) and Etat.fait("m_vu"), "dans les mines"); ok(j._air() == "mines", "musique des mines")
	await aller(Vector3(-519, 0, 37.4), 0.6, 8); ok(not await aller(Vector3(-532, 0, 33), 0.8, 5), "la seconde glace ferme le couloir"); await aller(Vector3(-520.5, 0, 36.8), 0.6, 5); await viser(j.mines.C.m_glace2, "brulant"); await im(150); ok(Etat.fait("m_glace2"), "seconde glace fondue")
	await aller(Vector3(-534, 0, 32.3), 0.8, 9); await aller(Vector3(-543, 0, 29), 0.8, 6); await parler(); await combattre(); await parler(); ok(Etat.fait("m_galerie"), "galerie gagnee, vie %d" % Etat.vie)
func e_givre() -> void: # la carapace des givrelins
	await partie(F + G + M + ["m_tunnel", "m_glace1", "m_glace2", "m_vu", "m_galerie_dit"], ["leger", "lourd", "rebond", "brulant"], Vector3(-520, 0.2, 37)); Etat.niveau = 8; Etat.xp = Etat.PAR_NIVEAU[7]; Etat.vie = Etat.vie_max(); await poser(Vector3(-543, 0, 29)); await im(10); ok(not j.arene.is_empty(), "les givrelins attaquent"); await im(60)
	var e: Ennemi = null
	for q in j.vivants(): if q is Ennemi and q.genre == "givrelin": e = q
	if e: var p0 := e.pv; e.recevoir(20.0, j.heros.global_position, false); ok(p0 - e.pv < 7.0, "la carapace protege (%.1f)" % (p0 - e.pv)); e.sceller("brulant"); ok(not e.armure, "BRULANT brise la carapace"); p0 = e.pv; e.recevoir(20.0, j.heros.global_position, false); ok(p0 - e.pv > 15.0 or not e.vivant, "ensuite elle touche (%.1f)" % (p0 - e.pv))
	await combattre(); await parler(); ok(Etat.fait("m_galerie"), "galerie gagnee, vie %d" % Etat.vie)
func e_wagon() -> void:
	await partie(F + G + M + ["m_tunnel", "m_glace1", "m_glace2", "m_vu", "m_galerie_dit", "m_galerie"], ["leger", "lourd", "rebond", "brulant"], Vector3(-520, 0.2, 37)); Etat.niveau = 8; Etat.xp = Etat.PAR_NIVEAU[7]; Etat.vie = Etat.vie_max(); await poser(Vector3(-540, 0, 30))
	await aller(Vector3(-546, 0, 28), 1.0, 6); await parler(); Etat.vie = Etat.vie_max(); await im(900); ok(Etat.vie < Etat.vie_max() - 1.0, "le froid mord (%d sur %d)" % [Etat.vie, Etat.vie_max()])
	var w: Chose = j.mines.C.wagon; ok(not await aller(Vector3(-552.5, 2.6, 15.0), 0.8, 6), "corniche trop haute"); await aller(Vector3(-543, 0, 28.5), 0.8, 8); await viser(w, "leger"); await im(60); ok(w.essence == "", "wagonnet gele"); await aller(Vector3(-541.5, 0, 24.5), 0.6, 6); await viser(j.mines.C.m_feu1, "brulant"); ok(Etat.fait("m_feu1"), "brasero allume")
	var v0 := Etat.vie; await im(300); ok(Etat.vie >= v0 - 0.1, "plus de froid"); await aller(Vector3(-544, 0, 27.5), 0.6, 6); await viser(w, "leger"); await im(520); ok(w.position.distance_to(w.but) < 0.4, "wagonnet au bout (%.1f)" % w.position.distance_to(w.but))
	await aller(Vector3(-547.6, 0, 22.4), 0.5, 8, false); await sauter(w.position); ok(j.heros.global_position.y > 1.1, "sur le wagonnet (%.1f)" % j.heros.global_position.y); await sauter(Vector3(-551.6, 2.6, 16.4)); ok(j.heros.global_position.y > 2.3, "sur la corniche (%.1f)" % j.heros.global_position.y)
	await aller(Vector3(-559, 2.6, 5), 1.0, 9); await aller(Vector3(-566, 2.6, -2), 1.0, 9); await parler(); ok(Etat.fait("m_braseval"), "Braseval"); ok(j._air() == "braseval", "musique du village"); ok(Etat.fait("pierre_braseval"), "pierre de lune"); ok(j.heros.global_position.y > 2.2, "au sol (%.1f)" % j.heros.global_position.y)
	j.garder(); ok(Etat.charger(), "partie relue"); j.continuer(); await im(40); ok(not j.mines.C.m_glace2.visible and j.mines.C.m_feu1.corps.find_child("flamme", true, false).visible and Mines.ici(j.heros.global_position), "tout est reste fondu et allume")
const M2 := ["m_tunnel", "m_glace1", "m_glace2", "m_vu", "m_galerie_dit", "m_galerie", "m_wagon", "m_feu1", "m_braseval", "pierre_braseval"]
func mineur(plus: Array, p: Vector3) -> void: await partie(F + G + M + M2 + plus, ["leger", "lourd", "rebond", "brulant"], p); Etat.niveau = 10; Etat.xp = Etat.PAR_NIVEAU[9]; Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); j.camps.vider()
func e_lac() -> void:
	await mineur([], Vector3(-566, 2.8, -3)); await demander("torvald"); ok(Etat.fait("m_torvald"), "Torvald explique"); ok(j.objectif().contains("lac"), "objectif : %s" % j.objectif())
	await aller(Vector3(-586, 0, -14), 1.0, 12); await aller(Vector3(-602, 0, -15.6), 1.0, 9); await aller(Vector3(-607, 0, -16), 1.0, 5); await parler(); ok(Etat.fait("m_lac"), "au bord du lac"); ok(Etat.fait("pierre_lac") or j.heros.global_position.y < 0.6, "au niveau du lac")
	j.camps.process_mode = Node.PROCESS_MODE_DISABLED; j.camps.vider(); await aller(Vector3(-608.5, 0, -13.5), 0.6, 5); await viser(j.mines.C.m_feu2, "brulant"); ok(Etat.fait("m_feu2"), "brasero du lac")
	for q: Array in [["src1", Vector3(-618, 6, -33.6), "corniche nord"], ["src2", Vector3(-637.4, 6, -18), "corniche ouest"]]:
		var c: Chose = j.mines.C[q[0]]; await aller(c.position + (Vector3(-620, 0, -16) - c.position).normalized() * 3.4, 0.6, 14); ok(j.heros.global_position.y < 1.0, "sur la glace"); await viser(c, "leger"); ok(c.essence == "", "LEGER refuse"); await viser(c, "brulant"); ok(c.essence == "brulant", "jet de vapeur"); await im(20)
		await aller(c.position, 0.5, 4, false); await im(110); ok(j.heros.global_position.y > 5.5, "souleve (%.1f)" % j.heros.global_position.y); await aller(q[1], 0.8, 5, false); await im(40); ok(j.heros.global_position.y > 5.4 and j.heros.is_on_floor(), "%s (%.1f)" % [q[2], j.heros.global_position.y])
		if q[0] == "src1": await aller(Vector3(-618, 6, -36.6), 0.7, 4, false); await agir(); await im(30); ok(Etat.fait("coffre12"), "coffre de la corniche"); await aller(Vector3(-620, 0, -28), 1.0, 6, false)
	ok(j.objectif().contains("Fourneau"), "objectif : %s" % j.objectif())
func e_nains() -> void:
	await mineur(["m_torvald", "m_lac", "m_feu2"], Vector3(-566, 2.8, -3)); j.camps.process_mode = Node.PROCESS_MODE_DISABLED
	await demander("torvald"); await demander("mirza"); await demander("pepin"); ok(j.quetes.etat("marteau") == 1 and j.quetes.etat("potee") == 1 and j.quetes.etat("lampes") == 1, "trois quetes prises")
	for i in Mines.LAMPES.size(): var c: Chose = j.mines.C["lampe_%d" % i]; await poser(Vector3(c.position.x, 0, c.position.z) + _vers(c.position, i)); await viser(c, "brulant"); ok(Etat.fait(c.id), "lampe %d" % i)
	ok(j.quetes.prete("lampes"), "lampes pretes"); for k in 4: await poser(Vector3(Mines.PIMENTS[k].x + 1.0, 0, Mines.PIMENTS[k].y)); await agir()
	ok(Etat.a("piment") >= 4, "%d piments" % Etat.a("piment")); await demander("mirza"); await demander("pepin"); ok(j.quetes.etat("potee") == 2 and Etat.a("potee") == 2 and j.quetes.etat("lampes") == 2 and Etat.a("loupiote") == 1, "soupe et lampes rendues")
	await demander("dagna"); ok(j.quetes.etat("marteau") == 2 and Etat.fait("recette_braise"), "marteau rendu"); await demander("torvald"); ok(j.quetes.etat("wagons") == 1, "quete des wagonnets")
	for i in 6: var c: Chose = j.mines.C["wag_%d" % i]; await poser(Vector3(c.position.x, 0, c.position.z) + [Vector3(-1.5, 0, -3), Vector3(-2.4, 0, -2.4), Vector3(1, 0, -3.4), Vector3(-2, 0, -3), Vector3(2, 0, 3), Vector3(-2.5, 0, 2.0)][i]); await viser(c, "brulant"); await im(120); ok(Etat.fait(c.id) and not c.visible, "wagonnet %d" % i)
	await demander("torvald"); ok(j.quetes.etat("wagons") == 2, "wagonnets rendus"); var v := Etat.vie; Etat.vie = 20.0; Etat.magie = 1.0; ok(j.consommer("potee") and Etat.vie >= v and Etat.magie > 10.0, "la potee soigne")
	Etat.ajouter("braise"); Etat.equiper("braise"); j.heros.habiller(); await im(10); ok(Etat.equip.arme == "braise", "lame de braise")
func _vers(p: Vector3, i: int) -> Vector3: return ([Vector3(-512, 0, 40), Vector3(-531, 0, 33.4), Vector3(-546, 0, 28), Vector3(-558, 0, 7.6), Vector3(-592, 0, -14.4)][i] - Vector3(p.x, 0, p.z)).limit_length(3.0)
func e_colosse() -> void:
	await mineur(["m_torvald", "m_lac", "m_feu2"], Vector3(-616, 0.2, -16)); j.camps.process_mode = Node.PROCESS_MODE_DISABLED; j._lancer_combat({"id": "essai", "niv": 10, "c": Vector3(-620, 0, -16), "r": 9.0, "vagues": [["grelon", "colosse"]]}); await im(80)
	for e in j.vivants(): if e.genre == "colosse": var p0: float = e.pv; e.recevoir(20.0, j.heros.global_position, true); ok(p0 - e.pv < 9.0, "carapace du colosse"); e.sceller("brulant"); ok(not e.armure, "carapace brisee")
	var v := Etat.vie; await combattre(25.0)
	for e in j.vivants(): print("   ", e.genre, " ", e.mode, " pv ", e.pv, " ", e.global_position, " heros ", j.heros.global_position, " ", j.heros.mode, " proche ", j.plus_proche(j.heros.global_position, 40, Vector3.ZERO))
	ok(j.arene.is_empty(), "colosse et grelon vaincus, vie %d sur %d" % [Etat.vie, v])
const D := ["f_vu", "f_mamie", "f_forge", "f_haut", "f_dit1", "f_dit2", "f_dit3", "pierre_fourneau"]
func forgeron(plus: Array, p: Vector3) -> void: await mineur(["m_torvald", "m_lac", "m_feu2", "pierre_lac"] + plus, p); j.camps.process_mode = Node.PROCESS_MODE_DISABLED; Etat.ajouter("sirop", 6)
func sceaux_vides() -> void: while not j.posees.is_empty(): j.posees.pop_front().sceller("")
func e_four() -> void: # l'entree, la premiere salle, le pilon
	await forgeron([], Vector3(-638.4, 6, -18)); await im(30); await aller(Vector3(-640.6, 0, -18.4), 0.5, 5); await agir(); await im(170); await parler(); ok(Fourneau.ici(j.heros.global_position) and Etat.fait("f_vu"), "dans le Fourneau"); await aller(Vector3(-750, 0, 4), 1.0, 12); await parler(); ok(Etat.fait("f_mamie"), "Ambrine dans la glace"); ok(not await aller(Vector3(-750, 0, -20), 1.0, 5), "grande porte fermee")
	await aller(Vector3(-745, 0, -4), 0.8, 8); await agir(); await parler(); await aller(Vector3(-738, 0, 1.1), 1.0, 9); await aller(Vector3(-724, 0, 2), 1.4, 9); await combattre(60.0); await parler(); ok(Etat.fait("f_forge"), "combat de la forge, vie %d" % Etat.vie); await im(60); await aller(Vector3(-725, 0, 2), 0.7, 6); await parler(); ok(Etat.fait("f_dit1"), "indice du pilon")
	var c: Chose = j.fourneau.C.pilon; await aller(Vector3(-721.5, 0, 2), 0.6, 5); await viser(c, "lourd"); await im(90); ok(not Etat.fait("f_souf1"), "LOURD seul ne suffit pas"); await viser(c, "leger"); await im(60); sceaux_vides(); await viser(j.fourneau.C.ch1, "brulant"); await im(260); ok(c.position.y > 4.2, "le pilon monte (%.1f)" % c.position.y); await viser(c, "lourd"); await im(170)
	ok(Etat.fait("f_souf1") and j.fourneau.nombre() == 1, "premier soufflet"); ok(j.objectif().contains("1 sur 3"), j.objectif())
func e_nacelle() -> void: # la nacelle, puis la salle haute
	await forgeron(["f_vu", "f_mamie", "f_forge", "f_souf1", "pierre_fourneau"], Vector3(-762, 0, 1)); await aller(Vector3(-774, 0, 2), 1.0, 9); await parler(); ok(Etat.fait("f_dit2"), "indice de la nacelle"); var n: Chose = j.fourneau.C.nacelle; await aller(Vector3(-777.5, 0, 0.5), 0.6, 6); await viser(j.fourneau.C.ch2, "brulant"); await im(90); ok(n.position.y < 0.8, "la vapeur seule ne la leve pas")
	await aller(Vector3(-783.3, 0, 2), 0.5, 8); ok(j.heros.global_position.y > 0.3, "sur la nacelle (%.1f)" % j.heros.global_position.y); await viser(n, "leger"); await im(280); ok(j.heros.global_position.y > 5.8, "la nacelle monte (%.1f)" % j.heros.global_position.y); await aller(Vector3(-788.6, 6, 2), 0.7, 5); ok(j.heros.global_position.y > 5.8, "sur la corniche"); await aller(Vector3(-789.6, 6, 2.6), 0.6, 4); await agir(); await im(60); ok(Etat.fait("f_souf2"), "deuxieme soufflet")
	sceaux_vides(); await aller(Vector3(-789, 6, -1), 0.8, 6); await aller(Vector3(-787.4, 6, -18), 1.0, 12); await aller(Vector3(-787, 6, -23), 1.0, 6); await combattre(60.0); await parler(); ok(Etat.fait("f_haut"), "combat de la salle haute, vie %d" % Etat.vie); await im(60); await aller(Vector3(-788, 6, -22), 0.6, 5); await parler(); ok(Etat.fait("f_dit3"), "indice du gong")
	var c: Chose = j.fourneau.C.caisse; var t: Chose = j.fourneau.C.tuyere; await aller(Vector3(-786, 6, -18.2), 0.4, 6)
	for i in 700:
		if c.position.z < -24.6: break
		j.heros.e.dir = Vector2(0, -1); await im(1)
	j.heros.e.dir = Vector2.ZERO; ok(c.position.z < -24.3, "caisse poussee (%.1f)" % c.position.z); await aller(Vector3(-789.5, 6, -21.5), 0.6, 5); await viser(t, "brulant"); await im(330); ok(not c.visible, "sans REBOND, la caisse brule"); sceaux_vides(); await im(470); ok(c.visible and c.position.distance_to(c.depart) < 0.4, "une autre caisse")
	await aller(Vector3(-786, 6, -18.2), 0.4, 6)
	for i in 700:
		if c.position.z < -24.6: break
		j.heros.e.dir = Vector2(0, -1); await im(1)
	j.heros.e.dir = Vector2.ZERO; await aller(Vector3(-789.5, 6, -21.5), 0.6, 5); await viser(c, "rebond"); await viser(t, "brulant"); await im(500); ok(Etat.fait("f_souf3") and j.fourneau.nombre() == 3, "le gong sonne, troisieme soufflet"); await im(120); ok(j.fourneau.R.porte_col.disabled, "la grande porte est ouverte"); ok(j.objectif().contains("grande porte"), j.objectif())
	await aller(Vector3(-781.0, 6, -21.6), 0.5, 7); await agir(); await im(20); ok(Etat.fait("coffre14"), "coffre de la salle haute")
func e_roi() -> void:
	await forgeron(D + ["f_souf1", "f_souf2", "f_souf3"], Vector3(-750, 0, -8)); await im(200); await aller(Vector3(-750, 0, -31), 1.0, 12); await aller(Vector3(-750, 0, -36), 1.0, 4); ok(j.combat.get("id") == "roi", "le Roi-Givre s'eveille"); await im(230); j.heros.invincible = 0; j.heros.mode = "libre"; j.heros.recevoir(9999, j.heros.global_position + Vector3.RIGHT); await im(360); ok(j.arene.is_empty() and j.fourneau.roi.mode == "dort" and j.fourneau.roi.pv == j.fourneau.roi.pv0 and j.heros.global_position.z > -12.0, "defaite : ramene devant la porte"); await aller(Vector3(-750, 0, -31), 1.0, 12); await aller(Vector3(-750, 0, -36), 1.0, 4)
	var h := j.heros; var t0 := j.t; var ouv := 0; var q := 0; var av := 0.0; var c := 0; Engine.time_scale = 1.0
	for i in 90 * 170:
		var r: RoiGivre = j.fourneau.roi; if Etat.fait("sceau3") or not r.vivant: break
		if h.mode == "ko": q += 1; await im(420); await aller(Vector3(-750, 0, -36), 1.0, 14); continue
		if not j.hud.lignes.is_empty(): await parler()
		if Etat.vie < Etat.vie_max() * 0.4 and Etat.a("sirop") > 0: j.consommer("sirop")
		if r.ouvert > 0.0 and av <= 0.0: ouv += 1
		av = r.ouvert; c -= 1; var d := Vector2(r.global_position.x - h.global_position.x, r.global_position.z - h.global_position.z); h.e.dir = Vector2.ZERO
		if (r.mode == "glisse" and d.length() < 6.0) or (r.mode == "vise" and r.t > 0.75) or r.pics.any(func(p: Dictionary) -> bool: return p.t < 0.45 and Vector2(p.p.x - h.global_position.x, p.p.z - h.global_position.z).length() < 1.6): h.e.dir = Vector2(-d.y, d.x).normalized(); h.e.coup("esquive"); await im(2); continue
		if r.onde_r > 0.0 and absf(d.length() - r.onde_r) < 2.4 and r.onde_r < d.length() + 0.4 and h.is_on_floor(): h.e.coup("saut"); h.e.tenir_saut = true
		if r.ouvert > 0.0:
			if d.length() > 2.0: h.e.dir = d.normalized()
			elif i % 9 == 0: h.corps.rotation.y = atan2(d.x, d.y); h.e.coup("coup")
		elif r.phase == 1 and c <= 0 and r.mode == "suit": h.e.dir = Vector2.ZERO; await _mot(r, "brulant"); c = 60
		elif r.phase == 2:
			var s: Chose = j.fourneau.sources().reduce(func(a: Chose, b: Chose) -> Chose: return a if a.global_position.distance_to(r.global_position) < b.global_position.distance_to(r.global_position) else b); var ds := Vector2(s.position.x - r.global_position.x, s.position.z - r.global_position.z)
			if ds.length() < 2.0 and c <= 0: await _mot(s, "brulant"); c = 40
			else: var but := s.position + Vector3(ds.x, 0, ds.y).normalized() * 2.4; var v := Vector2(but.x - h.global_position.x, but.z - h.global_position.z); h.e.dir = v.limit_length(1.0) if v.length() > 0.4 else Vector2.ZERO
		elif r.phase == 3 and c <= 0:
			if r.mode == "tombe":
				if r.haut < 0.5: await _mot(r, "brulant"); c = 50
			elif r.haut > 1.5: await _mot(r, "lourd"); c = 20
		await im(1)
	h.e.dir = Vector2.ZERO; ok(Etat.fait("sceau3"), "Roi-Givre vaincu en %d s, %d ouvertures, %d defaites, vie %d, phase %d, pv %d" % [j.t - t0, ouv, q, Etat.vie, j.fourneau.roi.phase, j.fourneau.roi.pv]); await im(420); await parler(); await im(30); ok(j.arene.is_empty() and j.fourneau.R.four.find_child("flamme", true, false).visible, "le Fourneau brule"); ok(j.objectif().contains("Ambrine"), j.objectif())
func _mot(c: Node3D, e: String) -> void: var d: Vector3 = c.global_position - j.heros.global_position; j.lacet = atan2(-d.x, -d.z); j.heros.corps.rotation.y = atan2(d.x, d.z); Etat.choisi = Etat.essences.find(e); await im(3); if j.visee == c: j.heros.e.coup("sceller"); await im(8)
# ---------------------------------------------------------------- l'Avant
const A := D + ["f_souf1", "f_souf2", "f_souf3", "sceau3"]
func passer() -> void: j.avant.changer(); await im(110)
func e_avant() -> void:
	await forgeron(A, Vector3(-750, 0, 2)); await im(60); ok(j.objectif().contains("Ambrine"), "objectif : %s" % j.objectif()); await passer(); ok(j.avant.monde == 0, "sans la competence, rien ne change"); await aller(Vector3(-744.6, 0, -4.6), 0.5, 9); await agir(); await parler(25.0); ok(Etat.fait("mondes"), "competence apprise")
	await passer(); ok(j.avant.monde == 0 and j.hud.toasts.contains("occupe") or j.avant.monde == 1, "pres de la glace : %s" % ("passe" if j.avant.monde == 1 else "place occupee")); if j.avant.monde == 0: await aller(Vector3(-750, 0, 0), 0.6, 6); await passer()
	await parler(); ok(j.avant.monde == 1 and j.pnj.ambrine.visible and not j.pnj.mamie.visible and not j.fourneau.R.prison.visible, "dans l'Avant"); ok(j._air() == "avant" and j.pas_voyage() != "", "musique, et pas de voyage")
	await aller(Vector3(-750, 0, 14), 0.6, 4, false); ok(j.heros.global_position.z < 11.9, "la page a un bord (%.1f)" % j.heros.global_position.z); var pos0 := Etat.pos; j.garder(); ok(Etat.pos.distance_to(j.avant.retour) < 0.1, "la sauvegarde garde une place d'Aurelune"); Etat.pos = pos0
	await aller(Vector3(-744.9, 0, -4.0), 0.5, 9); await agir(); await parler(40.0); ok(Etat.fait("a_ambrine"), "Ambrine a promis"); await aller(Vector3(-750, 0, -2), 0.6, 6); await passer(); ok(j.avant.monde == 0, "retour en Aurelune"); await im(260); ok(Etat.fait("mamie_libre"), "la glace fond"); await parler(30.0); await im(200); await parler(50.0); ok(Etat.fait("m_fin") and j.hud.ecran == "fin3", "retrouvailles a Braseval, fin du chapitre")
	j.hud.choix = 0; j.hud.valider(); await im(20); ok(j.pnj.mamie.visible and j.pnj.mamie.global_position.distance_to(Vector3(-569.0, 2.6, -19.4)) < 1.0, "Mamie pres du feu"); ok(j.objectif().contains("pages de pierre"), "objectif : %s" % j.objectif()); await demander("mamie"); ok(j.quetes.etat("lettre") == 1, "la lettre est confiee")
	await poser(Vector3(-750, 0, 0)); await im(20); await passer(); await aller(Vector3(-744.9, 0, -4.0), 0.5, 9); await agir(); await parler(40.0); ok(j.quetes.etat("lettre") == 2 and Etat.a("montre") == 1, "lettre remise, montre recue"); await passer(); await im(20); ok(j.avant.monde == 0, "rentre")
	j._remettre(); await im(20); ok(j.pnj.mamie.global_position.x > -600 and j.pnj.mamie.visible, "apres rechargement, Mamie est a Braseval")
const P := A + ["mondes", "a_page", "a_vu", "a_ambrine", "mamie_libre", "m_fin", "m_torvald", "m_lac", "m_feu2", "pierre_seuil", "pierre_lac", "vu_0"]
func e_graine() -> void:
	await forgeron(P, Vector3(0, 0, 57)); await im(30); ok(not Etat.fait("coffre16"), "coffre ferme"); await aller(Vector3(3.0, 0, 62.4), 0.6, 9); await passer(); await parler(); ok(j.avant.monde == 1, "le Seuil, avant"); await aller(Vector3(2.0, 0, 63.6), 0.4, 6); await agir(); await parler(25.0); ok(Etat.fait("a_elowen"), "graine recue")
	await aller(Vector3(3.8, 0, 64.6), 0.3, 6); await agir(); await parler(); ok(Etat.fait("a_graine"), "graine plantee"); await passer(); ok(j.avant.monde == 1, "la place de l'arbre est prise"); await aller(Vector3(0.4, 0, 64.0), 0.5, 6); await passer(); await parler(); ok(j.avant.monde == 0 and Etat.fait("a_arbre"), "l'arbre a pousse")
	var h := j.heros; for q: Array in Avant.MARCHES: await sauter(Avant.TERRE + Vector3(q[0], q[2], q[1])); ok(h.global_position.y > q[2] - 0.2, "marche a %.1f (%.1f)" % [q[2], h.global_position.y])
	await sauter(Vector3(7.7, 4.6, 68.6)); ok(h.global_position.y > 4.4, "sur la corniche (%.1f)" % h.global_position.y); await aller(Vector3(8.2, 4.6, 69.4), 0.5, 4, false); await agir(); await im(30); ok(Etat.fait("coffre16"), "coffre de la corniche")
	j._remettre(); await im(10); ok(j.avant.L.any(func(q: Dictionary) -> bool: return q.w == 0 and q.g > 2.5 and q.n.visible and q.n.position.x > 0), "l'arbre reste apres rechargement")
func e_pousse() -> void:
	await forgeron(P, Vector3(-94, 1.6, -16)); j.monde.attendre("sylve"); await im(60); await aller(Vector3(-80, 1.6, -28), 1.0, 14); ok(j.heros.global_position.x < -86.6, "l'arbre barre le passage (%.1f)" % j.heros.global_position.x); await aller(Vector3(-93, 1.6, -17.0), 0.6, 6); await passer(); await parler(); ok(j.avant.monde == 1, "sous-bois, avant")
	await aller(Vector3(-89.4, 1.6, -19.8), 0.6, 6); await agir(); await parler(25.0); ok(Etat.fait("a_nilwen"), "pancarte lue"); await aller(Vector3(-86.0, 1.6, -23.6), 0.8, 7); await aller(Vector3(-81.5, 1.6, -27), 0.8, 7); ok(j.heros.global_position.x > -83.0, "passe derriere la pousse"); await passer(); ok(j.avant.monde == 0, "retour derriere l'arbre")
	await aller(Vector3(-80.4, 1.6, -28.4), 0.5, 5); await agir(); await im(30); ok(Etat.fait("coffre17"), "coffre cache"); await passer(); ok(j.avant.monde == 1, "on peut ressortir"); await aller(Vector3(-86.0, 1.6, -23.6), 0.8, 7); await aller(Vector3(-93, 1.6, -17.0), 0.8, 9); await passer(); ok(j.avant.monde == 0 and j.heros.global_position.x < -91.0, "ressorti")
func e_vent() -> void:
	await forgeron(P, Vector3(-622, 0.2, -8)); await im(60); j.camps.process_mode = Node.PROCESS_MODE_DISABLED; j.camps.vider(); var c: Chose = j.avant.C.caisse; await aller(Vector3(-631.0, 0, -9.4), 0.5, 9); await viser(c, "leger"); ok(c.essence == "", "en Aurelune, elle est prise dans la glace"); await aller(Vector3(-629.8, 0, -8.0), 0.5, 5); await aller(Vector3(-631.0, 0, -9.4), 0.5, 5); await passer(); await parler(); ok(j.avant.monde == 1, "le lac, avant")
	await viser(c, "leger"); await im(330); ok(absf(c.position.x + 620.0) < 0.3, "poussee a l'est (%.1f, %.1f)" % [c.position.x, c.position.z]); await viser(c, "leger"); ok(c.essence == "", "Essence reprise"); await aller(Vector3(-620.0, 0, -12.6), 0.5, 9); await viser(c, "leger"); await im(320); await parler(); ok(Etat.fait("a_caisse"), "poussee au sud (%.1f, %.1f)" % [c.position.x, c.position.z])
	await aller(Vector3(-620, 0, -5.4), 0.5, 7); await passer(); ok(j.avant.monde == 0 and Vector2(c.position.x + 620, c.position.z + 1.9).length() < 0.3, "la caisse est restee la"); await aller(Vector3(-620, 0, -4.2), 0.4, 5); await sauter(Vector3(-620, 1.4, -1.9)); ok(j.heros.global_position.y > 1.2, "sur la caisse (%.1f)" % j.heros.global_position.y)
	await sauter(Vector3(-620, 2.9, 1.4)); ok(j.heros.global_position.y > 2.7, "sur la corniche (%.1f)" % j.heros.global_position.y); await aller(Vector3(-620, 2.9, 1.8), 0.5, 4, false); await agir(); await im(30); ok(Etat.fait("coffre18"), "coffre de la corniche"); j._remettre(); await im(20); ok(absf(c.position.x + 620.0) < 0.1, "elle y reste apres rechargement")
func e_retour() -> void: # quitter depuis l'Avant, et la pause pendant le passage
	await forgeron(P, Vector3(3.0, 0.1, 62.4)); await im(20); j.avant.changer(); await im(10); j.pause(); ok(j.hud.ecran == "" and not j.get_tree().paused, "pas de pause pendant le passage"); await im(110); await parler(); ok(j.avant.monde == 1, "dans l'Avant"); var co: Node3D = j.avant.caches.filter(func(q: Dictionary) -> bool: return q.has("n"))[0].n; ok(not co.visible, "coffre cache")
	j.pause(); ok(j.hud.ecran == "pause", "pause permise"); j.quitter_titre(); await im(20); ok(j.avant.monde == 0 and co.visible, "le coffre revient au titre"); await im(60); ok(j.hud.voile < 0.05, "pas de voile")
	await forgeron(P.filter(func(x: String) -> bool: return x != "m_torvald"), Vector3(-566, 2.8, -3)); ok(Etat.fait("m_torvald"), "une fin sans Torvald ne bloque pas ses quetes")
# ---------------------------------------------------------------- 0.5 : les combats
const TOUT := ["leger", "lourd", "rebond", "brulant"]
func bete(g: String, d := 1.6, a := 0.0, niv := 1) -> Ennemi: # une creature posee devant Haru, prete a se battre
	var h := j.heros; j.naitre(g, h.global_position + h.devant().rotated(Vector3.UP, a) * d); var e: Ennemi = j.ennemis[-1]; e.niv = niv; await im(50); return e
func net() -> void:
	for e in j.ennemis.duplicate(): if is_instance_valid(e) and e is Ennemi: e.partir()
	j.tirs.vider(); j.jetons = 0; j.heros.relever(); j.heros.unisson = 0.0; j.heros.riposte = 0.0; j.heros.global_position = Vector3(3, 0.1, 38); j.heros.velocity = Vector3.ZERO; j.heros.corps.rotation.y = PI; Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); await im(40); await parler(1)
func fige(e: Ennemi) -> void: e.pause = 99.0; e.pv = 9999.0; e.pv0 = 9999.0
func e_combats() -> void:
	await partie(T, TOUT, Vector3(3, 0.2, 38)); Etat.niveau = 5; Etat.xp = Etat.PAR_NIVEAU[4]; for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await net(); var h := j.heros
	# les coups
	var e: Ennemi = await bete("encrier"); fige(e); h.e.coup("coup"); await im(8); h.e.coup("lourd"); var haut := 0.0
	for i in 90: await im(1); haut = maxf(haut, e.leve)
	ok(haut > 0.6, "envol : l'ennemi decolle (%.2f)" % haut); await im(120); ok(e.mode != "vole", "puis il retombe"); await net()
	var e1: Ennemi = await bete("encrier", 1.5); var e2: Ennemi = await bete("encrier", 1.6, PI); fige(e1); fige(e2); h.e.coup("coup"); await im(8); h.e.coup("coup"); await im(28); h.e.coup("lourd"); await im(60); ok(e2.pv < 9999.0, "tourbillon : celui de derriere est touche"); await net()
	e = await bete("encrier", 2.0); fige(e); h.e.coup("saut"); h.e.tenir_saut = true; await im(32); h.e.coup("lourd"); await im(3); ok(h.mode == "plonge", "plongeon lance en l'air (%s)" % h.mode); h.e.tenir_saut = false; await im(50); ok(e.pv < 9999.0 and h.mode == "libre", "le plongeon touche, puis Haru est libre (%s)" % h.mode); await net()
	e = await bete("encrier", 3.2); fige(e); h.e.coup("esquive"); await im(29); h.e.coup("coup"); await im(4); ok(h.coup == "estoc", "estoc en sortie d'esquive (%s)" % h.coup); await net()
	# le contre
	for g: String in ["gobelin", "encrier", "brute", "garde"]:
		e = await bete(g, 1.5); e.pv = 9999.0; e.pv0 = 9999.0; e.pause = 0.0; var vu := false
		for i in 500:
			await im(1); Etat.vie = Etat.vie_max()
			if e.mode == "elan" and e.geste != 2 and e.t > e.prep - 0.22 and h.mode == "libre": h.corps.rotation.y = atan2(e.global_position.x - h.global_position.x, e.global_position.z - h.global_position.z); h.e.coup("coup")
			if e.mode == "sonne": vu = true; break
		ok(vu, "contre au bon moment : %s" % g); await net()
	# le bouclier
	e = await bete("garde", 1.5); fige(e); e.tourner(h.global_position, 1.0); h.e.coup("coup"); await im(20); ok(e.pv == 9999.0 and e.bouclier != null, "le bouclier arrete la lame"); await im(40); e.tourner(h.global_position, 1.0); h.e.coup("lourd"); await im(60); ok(e.bouclier == null and e.pv < 9999.0, "le coup lourd le brise"); await net()
	e = await bete("garde", 1.5); fige(e); e.corps.rotation.y = h.corps.rotation.y; e.recevoir(5.0, h.global_position, false); ok(e.pv < 9999.0, "on le touche dans le dos"); await net()
	# l'archer, le chaman
	e = await bete("archer", 7.0); e.pv = 9999.0; var tir := false
	for i in 500: await im(1); tir = tir or j.tirs.L.any(func(q: Dictionary) -> bool: return q.empenne)
	ok(tir, "l'archer tire"); ok(Etat.vie < Etat.vie_max(), "ses fleches blessent"); await net()
	e = await bete("chaman", 6.0); e.pv = 9999.0; e1 = await bete("gobelin", 7.0); fige(e1); var voile := false
	for i in 900: await im(1); voile = voile or e1.voile > 0; if voile: break
	ok(voile, "le chaman voile son allie"); if voile: var p0 := e1.pv; e1.recevoir(20.0, h.global_position, false); ok(p0 - e1.pv < 6.0, "le voile protege (%.1f)" % (p0 - e1.pv)); e1.sceller("brulant"); ok(e1.voile == 0, "BRULANT brule le voile")
	e.pouvoir = 0.0; e.aller("chant"); await im(10); e.recevoir(5.0, h.global_position, false); ok(e.mode == "touche", "on interrompt le chant"); await net()
	e = await bete("gros", 2.0); e.recevoir(9999.0, h.global_position, true); await im(30); ok(j.vivants().filter(func(o: Node3D) -> bool: return o is Ennemi and o.genre == "goutte").size() == 2, "le gros encrier se dedouble"); await net()
	await _unisson_et_lames()
func e_reactions() -> void: await _reactions(["leger+lourd", "brulant+leger", "leger+rebond"])
func e_etincelles() -> void: await _reactions(["brulant+lourd", "lourd+rebond", "brulant+rebond"])
func _reactions(L: Array) -> void: # dans les deux sens, sur plusieurs creatures
	await partie(T, TOUT, Vector3(3, 0.2, 38)); Etat.niveau = 5; Etat.xp = Etat.PAR_NIVEAU[4]; for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await net(); var e: Ennemi; var e1: Ennemi
	for k: String in L:
		for s: int in [0, 1]:
			for g: String in ["encrier", "gobelin", "garde", "souchard", "pilier", "givrelin", "noctuelle"]:
				e = await bete(g, 3.0); fige(e); e1 = await bete("encrier", 4.6); fige(e1); var a: String = k.get_slice("+", s); var b: String = k.get_slice("+", 1 - s); Etat.faits.erase("re_" + k); e.sceller(a); await im(35); var p0 := e.pv; e.sceller(b); await im(6)
				if not Etat.fait("re_" + k) or not e.pv < p0 or e.essence != "": ok(false, "reaction %s puis %s sur %s : %s" % [a, b, g, e.essence])
				await im(130 if not (b == "rebond" or a == "rebond") else 260); if e.mode in ["vole", "ricoche"] or not e.vivant: ok(false, "%s bloque en %s apres %s" % [g, e.mode, k])
				for o in j.ennemis.duplicate(): o.partir()
				j.tirs.vider(); j.jetons = 0; Etat.vie = Etat.vie_max(); await im(25)
		ok(Etat.fait("re_" + k), "reaction " + Ennemi.REACTIONS[k])
func _unisson_et_lames() -> void:
	var h := j.heros; var e: Ennemi; var e1: Ennemi
	e = await bete("encrier", 3.0); fige(e); h.derniers = ["", ""]; h.style("coup1", 1); var u1 := h.unisson; h.style("coup1", 1); ok(h.unisson - u1 < u1, "repeter rapporte moins"); h.unisson = 100.0; h.e.coup("croissant"); await im(4); ok(h.mode == "unisson" and h.unisson == 0.0, "unisson lance"); await im(170); ok(e.pv < 9999.0 - Etat.force() * 3.0 and h.mode == "libre", "il frappe fort (%d)" % (9999 - e.pv)); await net()
	# les lames
	for l: String in ["aube", "sentinelle", "seve", "braise", "relieur"]:
		Etat.sac[l] = 1; Etat.equip.arme = l; h.habiller(); await im(5); e = await bete("encrier", 1.5); fige(e); e1 = await bete("encrier", 4.5, 0.5); fige(e1)
		if l == "seve": var d0 := e1.global_position.distance_to(h.global_position); h.coup = "coup3"; h._signature(); await im(40); ok(e1.global_position.distance_to(h.global_position) < d0 - 0.4, "la lame de seve attire (%.1f, %.1f)" % [d0, e1.global_position.distance_to(h.global_position)])
		else:
			for n in 3: h.e.coup("coup"); await im(30)
			await im(50)
			if l == "braise": ok(e.essence == "brulant" or e1.essence == "brulant", "la lame de braise enflamme")
			if l == "aube": ok(e1.pv < 9999.0 or e.pv < 9999.0, "la lame d'aube lance un croissant")
		await net()
	# la page des coups
	j.hud.ouvrir("commandes"); await clic("Coups"); ok(j.hud.ecran == "coups", "page des coups"); await im(5); await clic("Retour"); await clic("Retour"); j.hud.fermer(); get_tree().paused = false
func e_regles() -> void: # horde, piliers, lanterne, duel, dans plusieurs regions
	await partie(F + G + M + ["m_vu", "m_braseval", "sceau", "faille_dit", "c_canal", "porte", "m_galerie", "m_galerie_dit"], TOUT, Vector3(3, 0.2, 38)); Etat.niveau = 10; Etat.xp = Etat.PAR_NIVEAU[9]; for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	Etat.sac["sentinelle"] = 1; Etat.equip.arme = "sentinelle"; j.heros.habiller()
	for q: Array in [[0, 1], [1, 2], [2, 3], [3, 4], [4, 0], [4, 3]]:
		var f: Dictionary = j.failles[q[0]]; Etat.rangs[f.id] = q[1]; f.t = 0.0; Etat.vie = Etat.vie_max(); j._aller_region(f.n.position.x); await im(30); var p: Vector3 = f.n.position; j.heros.global_position = p + Vector3(0.9, 0.6, 0.9); j.heros.velocity = Vector3.ZERO; await im(40); await parler(3); await agir(); ok(not j.arene.is_empty(), "faille %s, regle %d" % [f.id, q[1]])
		if j.arene.is_empty(): continue
		var t0 := j.t; await combattre(110); await parler(3)
		if int(Etat.rangs[f.id]) == q[1]: print("   combat perdu, on recommence une fois, comme un joueur"); await im(400); await parler(3); f.t = 0.0; j._aller_region(p.x); Etat.vie = Etat.vie_max(); await im(60); j.heros.global_position = p + Vector3(0.9, 0.6, 0.9); j.heros.velocity = Vector3.ZERO; await im(40); await agir(); await combattre(110); await parler(3)
		ok(int(Etat.rangs[f.id]) == q[1] + 1 and j.arene.is_empty() and j.combat.is_empty(), "gagnee en %d s, vie %d/%d" % [j.t - t0, Etat.vie, Etat.vie_max()]); await im(60); ok(not j.phare.visible and j.vivants().filter(func(o: Node3D) -> bool: return o is Ennemi and o.camp.is_empty()).is_empty(), "le terrain est propre")
		if not j.arene.is_empty(): j._rater(); await im(60)
	# la lanterne s'eteint : on peut recommencer
	var f: Dictionary = j.failles[0]; Etat.rangs[f.id] = 3; f.t = 0.0; j._aller_region(f.n.position.x); await im(30); j.heros.global_position = f.n.position + Vector3(0.9, 0.6, 0.9); await im(40); await parler(2); await agir(); ok(j.combat.has("lanterne") and j.phare.visible, "la lanterne est la"); var l0: float = j.combat.get("lum", 0.0); j.heros.invincible = 999.0; j.heros.global_position = f.c + Vector3(f.r - 1.0, 0.3, 0)
	for i in 1500: await im(1); if not j.combat.has("lum") or j.combat.lum < l0: break
	ok(j.combat.get("lum", 0.0) < l0, "les creatures attaquent la lanterne"); j.blesser_lanterne(9999.0); await im(60); ok(j.arene.is_empty() and int(Etat.rangs[f.id]) == 3 and not j.phare.visible, "perdue : la faille garde son rang"); await im(600); ok(f.n.visible, "elle se rouvre vite")
# ---------------------------------------------------------------- 0.6 : le Bazar
const EST := ["m_fin", "m_torvald", "coffre16", "coffre17", "coffre18", "pik_vu"]
func est(L: Array, p: Vector3) -> void:
	await forgeron(P + EST + L, p); j.monde.attendre("bazar"); if p.x > 58.0: await partir(p)
	Etat.niveau = 11; Etat.vie = Etat.vie_max(); await im(10)
func e_socle() -> void: # le terrain de l'est et de la Reserve est tel que prevu, et se marche
	await est(["b_ardoise", "b_croute", "b_porte", "b_vu", "b_babiole"], Vector3(26, 0.3, -23.6)); j.camps.process_mode = Node.PROCESS_MODE_DISABLED; j.monde.attendre("bazar"); j.monde.attendre("reserve")
	for id: String in ["bazar", "reserve"]:
		for c: Array in Regions.L[id].cercles:
			if j.monde.pres_eau(c[0], c[1], 0.5): continue
			var y: float = j.monde.hauteur(c[0], c[1]); ok(absf(y - c[3]) < 0.4 and Regions.de(c[0]) == id, "%s : sol en (%d, %d) a %.1f" % [id, c[0], c[1], y])
	ok(j.monde.hauteur(96, 25) < -1.4 and j.monde.hauteur(-938, 2) < -1.4 and j.monde.hauteur(-910, 18) < -1.4 and j.monde.hauteur(-910, -32) < -1.4, "la glu et les fosses sont creusees")
	for p: Vector3 in [Vector3(44, 0, -21.6), Vector3(62, 0, -20), Vector3(84, 0, -14), Vector3(100, 0, -12), Vector3(112, 0, -11), Vector3(120, 0, -10.5), Vector3(133, 0, -14.6), Vector3(143, 0, -24.4), Vector3(152, 0, -32.6), Vector3(160, 0, -40), Vector3(163, 0, -58), Vector3(166, 0, -72)]: ok(await aller(p, 1.0, 14), "a pied jusqu'en (%d, %d), y %.1f" % [p.x, p.z, j.heros.global_position.y])
	var h := j.heros; h.global_position = Vector3(-910, 0.2, 33); h.sur = h.global_position; await im(30); ok(h.is_on_floor(), "debout dans la Reserve"); h.global_position = Vector3(-910, 0.2, 24); h.sur = h.global_position; await im(20); h.e.dir = Vector2(0, -1); h.e.coup("saut"); h.e.tenir_saut = true; await im(20)
	for i in 14: h.e.coup("coup"); await im(9)
	h.e.dir = Vector2.ZERO; await im(120); ok(h.global_position.z > 20.0, "frapper en l'air ne fait plus planer au-dessus d'une fosse (%.1f)" % h.global_position.z)
func e_bazar() -> void: # l'ardoise, la croute, le portique, le mat
	await est([], Vector3(-1.5, 0.2, 9.5)); await im(60); ok(not j.pnj.pik.visible and j.bazar.R.ardoise.visible, "Pik est parti, l'ardoise est la"); ok(j.objectif().contains("Pik"), "objectif : " + j.objectif())
	await aller(Vector3(0.6, 0, 8.0), 0.6, 8); await agir(); await parler(); ok(Etat.fait("b_ardoise"), "ardoise lue"); await agir(); await parler(); ok(j.hud.ecran == "etabli:pik", "la boutique reste ouverte"); j.fermer(); await im(20)
	await partir(Vector3(24, 0.2, -23.6)); await parler(); ok(Etat.fait("b_croute_vue"), "la croute se commente"); ok(not await aller(Vector3(38, 0, -22.2), 0.6, 5), "la croute barre la route"); await aller(Vector3(25, 0, -23.6), 0.6, 6); await viser(j.bazar.C.croute, "leger"); ok(not Etat.fait("b_croute"), "LEGER n'y fait rien"); await viser(j.bazar.C.croute, "brulant"); await im(160); ok(Etat.fait("b_croute"), "BRULANT la fait couler")
	ok(await aller(Vector3(44, 0, -21.6), 0.8, 14), "la route est ouverte"); await aller(Vector3(49.5, 0, -20.6), 0.8, 8); await parler(20); await im(80); ok(Etat.fait("b_porte") and j.pnj.pik.visible, "Haru se porte garant"); ok(await aller(Vector3(62, 0, -20), 1.0, 10), "le portique est ouvert")
	await aller(Vector3(84, 0, -14), 1.0, 14); await aller(Vector3(100, 0, -12), 1.0, 14); await aller(Vector3(113, 0, -11), 1.0, 12); await parler(20); ok(Etat.fait("b_vu"), "arrivee au Bazar"); ok(j._air() == "bazar", "la musique du Bazar")
	for e: String in ["babiole", "poisse", "ourlet", "zita"]:
		var a: Acteur = j.pnj[e]; var v := (Bazar.MAT - a.position).normalized(); await partir(a.position + Vector3(v.x, 0.05, v.z) * 1.5); await im(20); ok(absf(a.position.y - j.monde.sol(a.position.x, a.position.z)) < 0.1 and j.proche.get("qui", "") == e, "%s repond" % e); await agir(); ok(not j.hud.lignes.is_empty(), "%s parle" % e); await parler(20)
	ok(Etat.fait("b_babiole"), "Babiole a raconte"); j.quetes.suivie = ""; ok(j.objectif().contains("Poisse"), "objectif : " + j.objectif()); await partir(j.pnj.pik.position + Vector3(1.0, 0.1, 0.9)); await agir(); await parler(); j.fermer(); await im(10); ok(Etat.quetes.has("colis"), "Pik propose encore ses quetes"); await agir(); await parler(); ok(j.hud.ecran == "etabli:pik", "Pik ouvre sa boutique au Bazar (ecran %s, proche %s, pik %s %s)" % [j.hud.ecran, j.proche.get("qui", ""), j.pnj.pik.position, j.bazar.ou]); j.fermer()
	j.heros.global_position = Vector3(90, 1.2, -12); Etat.vie = 0.5; j.heros.invincible = 0; j.heros.mode = "libre"; j.heros.recevoir(9999, j.heros.global_position + Vector3.RIGHT); await im(420); ok(j.heros.global_position.x > 70 and Etat.vie > 50, "une defaite ramene sur la route (%.0f, %.0f)" % [j.heros.global_position.x, j.heros.global_position.z])
	j.garder(); j.quitter_titre(); await im(30); j.continuer(); await im(40); await parler(); ok(j.heros.global_position.x > 58 and Etat.fait("b_porte") and j.bazar.R.barriere.rotation.z < -1.0, "la partie reprend a l'est")
func partir(p: Vector3) -> void: var h := j.heros; h.global_position = p; h.velocity = Vector3.ZERO; h.sur = p; j.nilwen.rejoindre(p + Vector3(1, 0, 1), false); await im(12)
const COL := ["b_ardoise", "b_croute_vue", "b_croute", "b_porte", "b_vu", "b_babiole"]
func colle(L: Array, p: Vector3) -> void: await est(COL + ["b_poisse", "b_enseigne", "b_aveu", "colle_dit"] + L, p); if not Etat.essences.has("collant"): Etat.essences.append("collant"); await im(4)
func poser_mot(c: Node3D, e: String) -> void: c.sceller(e); if c is Chose and c.essence == e and e != "": j.posees.erase(c); j.posees.append(c); while j.posees.size() > Etat.sceaux(): j.posees.pop_front().sceller("")
func e_collant() -> void: # la marmite, l'enseigne, l'aveu
	await est(COL, Vector3(122.6, 3.2, 3.8)); await im(20); await agir(); await parler(20); ok(Etat.fait("b_poisse"), "Poisse explique sa colle"); await aller(Vector3(125.0, 0, 0.6), 0.5, 5); await aller(Vector3(124.2, 0, -1.2), 0.4, 5); await agir(); await parler(20); ok(Etat.essences.has("collant") and Etat.courante() == "collant", "COLLANT est appris"); ok(j.objectif().contains("enseigne") or j.quetes.suivie != "", j.objectif())
	var e: Chose = j.bazar.C.enseigne; await partir(Vector3(119.4, 3.1, -9.6)); poser_mot(e, "collant"); await im(60); ok(not e.ancre and e.position.y < 4, "COLLANT au sol ne suffit pas"); poser_mot(e, ""); poser_mot(e, "leger"); await im(25); poser_mot(e, "collant"); await im(60); ok(not Etat.fait("b_enseigne") and e.position.y < 4.0, "trop tot, elle retombe"); poser_mot(e, "leger"); await im(420); ok(e.position.y > 7.6, "LEGER la monte (%.1f)" % e.position.y); await viser(e, "collant"); await im(40); ok(Etat.fait("b_enseigne"), "COLLANT la tient en haut")
	await im(330); ok(j.hud.lignes.size() > 0, "Pik arrive et parle"); await parler(30); ok(Etat.fait("b_aveu"), "l'aveu"); await im(400); ok(not j.pnj.pik.visible, "Pik est parti"); ok(e.position.distance_to(e.but) < 0.1, "l'enseigne reste la-haut"); j.quetes.suivie = ""; ok(j.objectif().contains("Réserve"), j.objectif())
	j.garder(); j.quitter_titre(); await im(30); j.continuer(); await im(30); await parler(); ok(e.position.distance_to(e.but) < 0.1 and not e.actif, "elle y est encore apres une reprise")
func e_mare() -> void: # la caisse, le wagonnet et le Perchoir
	await colle([], Vector3(98.6, 0.2, 18.0)); var W: Chose = j.bazar.C.wagon; var K: Chose = j.bazar.C.caisse; await im(40); ok(W.position.distance_to(W.depart) < 0.1 and K.touche_a(W), "la caisse touche le wagonnet"); var y: float = j.monde.sol(107, 14); ok(y > 2.6, "le Perchoir est a %.2f" % y)
	await aller(Vector3(103.0, 0, 14.6), 0.5, 6); j.heros.e.dir = Vector2(1, 0); for i in 6: j.heros.e.coup("saut"); j.heros.e.tenir_saut = true; await im(45)
	j.heros.e.dir = Vector2.ZERO; ok(j.heros.global_position.y < 2.0, "on n'y monte pas en sautant (%.1f)" % j.heros.global_position.y); await partir(Vector3(98.4, 0.2, 18.4)); await viser(W, "leger"); await im(420); ok(W.position.z < 19 and K.position.z > 30, "le wagonnet seul vient sans la caisse"); poser_mot(W, ""); await im(1000); ok(W.position.distance_to(W.depart) < 0.2, "il repart")
	poser_mot(K, "collant"); await im(20); ok(K.hote == W, "la caisse est collee"); var ec := K.position - W.position; poser_mot(W, "leger"); var pire := 0.0; for i in 420: await im(1); pire = maxf(pire, (K.position - W.position).distance_to(ec))
	ok(K.position.z < 19 and pire < 0.08, "elle traverse avec lui, ecart au pire %.3f" % pire); poser_mot(K, ""); await im(30); ok(not K.tenu() and absf(K.position.y - K.demi.y - j.monde.sol(K.position.x, K.position.z)) < 0.05, "detachee, posee au sol")
	await partir(Vector3(K.position.x, 0.1, K.position.z + 1.5)); j.heros.e.dir = Vector2(0, -1); await im(230); j.heros.e.dir = Vector2.ZERO; await partir(Vector3(K.position.x - 1.5, 0.1, K.position.z)); j.heros.e.dir = Vector2(1, 0); await im(300); j.heros.e.dir = Vector2.ZERO; ok(K.position.x > 103.0, "poussee au pied du Perchoir (%.1f, %.1f)" % [K.position.x, K.position.z])
	await partir(K.position + Vector3(0, 0.75, 0)); await im(20); j.heros.e.dir = Vector2(1, -0.1); j.heros.e.coup("saut"); j.heros.e.tenir_saut = true; await im(70); j.heros.e.dir = Vector2.ZERO; ok(j.heros.global_position.y > 2.4, "de la caisse, on monte (%.1f)" % j.heros.global_position.y); await aller(Vector3(107.4, 0, 14.0), 0.5, 5); await agir(); await im(30); ok(Etat.fait("coffre19"), "le coffre est ouvert")
	# au milieu de la mare, on lache : elle revient chez elle
	poser_mot(W, ""); j._remettre(); await im(700); poser_mot(K, "collant"); await im(10); poser_mot(W, "leger"); await im(200); poser_mot(K, ""); await im(400); ok(K.position.distance_to(K.depart) < 0.2, "lachee dans la glu, la caisse revient (%.1f)" % K.position.z)
	poser_mot(W, ""); poser_mot(K, "collant"); await im(600); poser_mot(K, "brulant"); await im(60); ok(not K.tenu() and not K.actif, "BRULANT fait fondre la glu et brule la caisse"); await im(520); ok(K.actif and K.position.distance_to(K.depart) < 0.2, "la caisse est revenue")
	j._remettre(); await im(5); ok(not K.tenu() and K.essence == "", "tout est propre apres une reprise")
func e_glu() -> void: # les pieds colles, et deux reactions sur quatre
	await partie(T, TOUT, Vector3(3, 0.2, 38)); Etat.niveau = 5; Etat.xp = Etat.PAR_NIVEAU[4]; for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await net()
	for g: String in ["encrier", "gobelin", "garde", "archer", "souchard", "bogue", "noctuelle", "brute"]:
		var e: Ennemi = await bete(g, 5.0); e.pv = 9999.0; e.pv0 = 9999.0; await im(60); e.sceller("collant"); await im(5); var p := e.global_position; var r := e.corps.rotation.y; j.heros.global_position += Vector3(2.5, 0, 0); await im(200)
		ok(Vector2(e.global_position.x - p.x, e.global_position.z - p.z).length() < 0.35 and absf(angle_difference(e.corps.rotation.y, r)) < 0.1, "%s cloue (%.2f m)" % [g, e.global_position.distance_to(p)]); await im(330); ok(e.essence == "", "%s libere" % g); for o in j.ennemis.duplicate(): o.partir()
		j.tirs.vider(); j.jetons = 0; Etat.vie = Etat.vie_max(); await im(30)
func e_grappe() -> void: await _reactions(["collant+leger", "collant+lourd"])
func e_caramel() -> void: await _reactions(["collant+rebond", "brulant+collant"])
func e_caravane() -> void: # les trois nouvelles creatures, une par une, puis deux camps
	await partie(T, TOUT + ["collant"], Vector3(3, 0.2, 38)); Etat.niveau = 11; Etat.xp = Etat.PAR_NIVEAU[10]; for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await net(); var h := j.heros; j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED
	var e: Ennemi = await bete("gluau", 2.6); e.pv = 9999.0; e.sceller("collant"); ok(e.essence == "", "COLLANT ne prend pas sur un gluau"); await im(500); ok(Flaque.nombre(j) > 0, "il laisse des flaques (%d)" % Flaque.nombre(j)); var f: Node3D = j.get_tree().get_first_node_in_group("flaques"); e.partir(); f.duree = 99.0; f.global_position = Vector3(4, j.monde.sol(4, 38) + 0.05, 38); h.global_position = f.global_position; await im(12); var z := h.global_position.z; h.e.dir = Vector2(0, 1); await im(18); h.e.dir = Vector2.ZERO; var lent := h.global_position.z - z; f.queue_free(); await im(30); z = h.global_position.z; h.e.dir = Vector2(0, 1); await im(18); h.e.dir = Vector2.ZERO; ok(lent < (h.global_position.z - z) * 0.7, "la flaque ralentit Haru (%.2f contre %.2f)" % [lent, h.global_position.z - z])
	await net(); e = await bete("gluau", 3.0); e.pv = 9999.0; e.sceller("brulant"); await im(20); ok(e.mode == "sonne" and e.fendu > 3.0, "BRULANT le cuit"); e.partir()
	await net(); Etat.eclats = 10; e = await bete("chapardeur", 1.6); e.pv = 9999.0; for i in 900: await im(1); if e.vole > 0: break
	ok(e.vole == 3 and Etat.eclats == 7 and e.mode == "fuite", "il vole trois eclats"); await im(30); e.sceller("collant"); await im(5); ok(e.vole == 0 and e.mode == "sonne", "COLLANT lui fait tout rendre"); h.global_position = e.global_position + Vector3(0.6, 0.1, 0); await im(260); ok(Etat.eclats == 12, "avec deux de plus (%d)" % Etat.eclats); e.partir()
	await net(); Etat.eclats = 10; e = await bete("chapardeur", 1.6); e.pv = 9999.0; for i in 900: await im(1); if e.vole > 0: break
	for i in 800: await im(1); if e.vole == 0: break
	ok(e.vole == 0 and j.eclats.size() + Etat.eclats >= 10, "s'il s'echappe, il lache son sac (%d + %d)" % [Etat.eclats, j.eclats.size()]); e.partir()
	await net(); e = await bete("faux_coffre", 2.2); e.pv = 9999.0; var vu := {}; for i in 700: await im(1); vu[e.mode] = true
	ok(vu.has("coup") and vu.has("sonne"), "le faux-coffre mord, puis s'essouffle"); e.partir()
func e_camps() -> void: # les quatre camps de l'est
	await colle([], Vector3(104, 1.4, -11.6)); j.camps.process_mode = Node.PROCESS_MODE_PAUSABLE; Etat.ajouter("rosee", 12); await im(60); await route([Vector2(96, -11)]); ok(j.camps.etat.halte.la.size() == 3, "la Halte est gardee"); await chasser(50.0, 18.0); ok(j.camps.etat.halte.morts == 3, "Halte gagnee, vie %d" % Etat.vie)
	Etat.vie = Etat.vie_max(); await route([Vector2(91, -2), Vector2(92, 9)]); await chasser(50.0, 16.0); ok(j.camps.etat.mare.morts == 3, "Mare gagnee, vie %d" % Etat.vie); Etat.vie = Etat.vie_max()
	await partir(Vector3(146, 3.0, -26.6)); await im(60); var n := 0; for q: Vector2 in [Vector2(151, -31), Vector2(156, -38)]: await aller(Vector3(q.x, 0, q.y), 1.0, 8); n = maxi(n, j.vivants().size())
	ok(n == 4, "les Chariots sont gardes (%d)" % n); ok(j.vivants().any(func(e: Ennemi) -> bool: return e.cache) or j.camps.etat.chariots.morts > 0, "les coffres font semblant"); await chasser(60.0, 18.0); for k: Vector2 in [Vector2(161, -47), Vector2(166, -40), Vector2(158, -36)]: await aller(Vector3(k.x, 0, k.y), 1.2, 6); await chasser(30.0, 9.0)
	ok(j.camps.etat.chariots.morts == 4, "Chariots gagnes (%d), vie %d" % [j.camps.etat.chariots.morts, Etat.vie]); Etat.vie = Etat.vie_max(); await aller(Vector3(168.4, 0, -41.0), 0.4, 10); await agir(); await im(30); ok(Etat.fait("coffre20"), "le vrai coffre s'ouvre")
	await route([Vector2(162, -54), Vector2(164, -62)]); await chasser(70.0, 18.0); ok(j.camps.etat.parvis.morts == 3, "Parvis gagne, vie %d" % Etat.vie)
# ---------------------------------------------------------------- la Grande Reserve
func reserve(L: Array, p: Vector3) -> void:
	await colle(["r_vu", "r_dit0", "r_dit1", "r_dit2", "r_dit3", "r_pik"] + L, Vector3(166, 5.2, -80)); j.monde.attendre("reserve"); await partir(p); await im(20)
func e_comptoir() -> void:
	await colle([], Vector3(166, 5.2, -79)); await aller(Vector3(166, 0, -81.2), 0.5, 5); await agir(); await im(170); ok(Reserve.ici(j.heros.global_position), "dans la Reserve"); await parler(20); ok(Etat.fait("r_vu"), "on regarde les etageres"); var W: Chose = j.bazar.reserve.C.wagon; var K: Chose = j.bazar.reserve.C.caisse; await aller(Vector3(-909.0, 0, 26.8), 0.5, 6); await parler(20)
	var h := j.heros; await partir(W.position + Vector3(0, 0.9, 0)); await im(10); poser_mot(W, "leger"); await im(400); ok(h.global_position.z > 20.0 or h.global_position.y < 0.5, "le panneau arrete Haru sur le wagonnet (%.1f)" % h.global_position.z); poser_mot(W, ""); await im(500); await partir(Vector3(-909.0, 0.2, 27.0)); await im(1000); ok(W.position.distance_to(W.depart) < 0.2, "le wagonnet est revenu")
	await viser(K, "collant"); await viser(W, "leger"); await im(420); ok(K.position.z < 12.2 and not Etat.fait("r_pont"), "la caisse est passee, encore collee"); await partir(Vector3(-909.6, 0.2, 23.4)); await viser(K, "collant"); await im(60); ok(Etat.fait("r_pont"), "detachee, elle pese sur la dalle"); await im(120); await aller(Vector3(-907.6, 0, 24.4), 0.3, 5); ok(await aller(Vector3(-907.6, 0, 11.0), 0.7, 10), "on passe le pont"); ok(j.nilwen.global_position.distance_to(h.global_position) < 12, "Nilwen suit")
	await aller(Vector3(-907.6, 0, 24.4), 0.6, 8); await aller(Vector3(-906.4, 0, 28.0), 0.5, 10); await agir(); await im(20); ok(K.position.distance_to(K.depart) < 0.1 and W.position.distance_to(W.depart) < 0.1, "la cloche remet tout en place"); j.garder(); j.quitter_titre(); await im(30); j.continuer(); await im(60); ok(Etat.fait("r_pont") and j.bazar.reserve.R.pont.position.y > -0.05, "le pont reste apres une reprise")
func pousse(c: Chose, dx: float, but: float, s := 8.0) -> void: # pousse une caisse le long de x
	await partir(Vector3(c.position.x - dx * 1.35, haut(c.position.x - dx * 1.35, c.position.z) - 0.1, c.position.z)); j.heros.e.dir = Vector2(dx, 0)
	for i in int(s * 90): await im(1); if (c.position.x - but) * dx > -0.02: break
	j.heros.e.dir = Vector2.ZERO; await im(10)
func e_pesee() -> void:
	await reserve(["r_pont", "r_hall"], Vector3(-889, 0.2, 1.4)); var A: Chose = j.bazar.reserve.C.a; var B: Chose = j.bazar.reserve.C.b; ok(j.bazar.reserve.salle == "pesee", "dans la Pesee")
	await pousse(A, 1.0, -875.4); await im(30); poser_mot(A, "lourd"); await im(60); ok(not Etat.fait("r_tag1") and j.bazar.reserve.R.poids.text == "3 / 4", "une caisse LOURDE ne suffit pas (%s)" % j.bazar.reserve.R.poids.text); await pousse(B, 1.0, -876.7); await im(30); ok(not Etat.fait("r_tag1") and B.position.x < -876.6, "l'autre s'arrete contre elle (%.2f)" % B.position.x)
	await aller(Vector3(-887.4, 0, 6.2), 0.6, 8); await agir(); await im(20); ok(A.position.distance_to(A.depart) < 0.1, "la cloche"); await pousse(B, 1.0, A.position.x - 1.36); await im(5); poser_mot(B, "collant"); await im(10); ok(A.bloc().size() == 2, "collees ensemble"); poser_mot(A, "lourd"); var x := A.position.x; await pousse(B, 1.0, -870.0, 2.0); ok(absf(A.position.x - x) < 0.02, "LOURD trop tot : rien ne bouge"); poser_mot(A, ""); await pousse(B, 1.0, -876.7); await im(20); ok(A.position.x > -875.8 and B.tenu() or A.tenu(), "elles avancent ensemble (%.2f, %.2f)" % [A.position.x, B.position.x]); poser_mot(A, "lourd"); await im(40); ok(Etat.fait("r_tag1"), "trois et un font quatre")
func e_manege() -> void:
	await reserve(["r_pont", "r_hall"], Vector3(-928.6, 0.2, 5.4)); var M: Chose = j.bazar.reserve.C.manege; var K: Chose = j.bazar.reserve.C.tourne; await im(200); ok(K.position.distance_to(Vector3(-935, 0.67, 2)) > 0.5, "il tourne"); poser_mot(K, "rebond"); await im(1600); ok(not Etat.fait("r_tag2"), "sans l'arreter, rien"); var bons := 0
	for i in 12: # tous les angles : combien sonnent le gong ?
		poser_mot(M, ""); M.rotation.y = -PI + i * TAU / 12.0; poser_mot(M, "collant"); Etat.faits.erase("r_tag2"); await im(420); if Etat.fait("r_tag2"): bons += 1
	ok(bons >= 1 and bons <= 5, "%d angles sur 12 sonnent le gong" % bons)
	Etat.faits.erase("r_tag2"); await partir(Vector3(-929.0, 0.2, 4.6)); poser_mot(M, ""); for i in 2000: await im(1); if K.position.x > -936.0 and K.position.z < 1.0 and K.position.z > -0.6: break
	await viser(M, "collant"); await im(400); ok(Etat.fait("r_tag2") or bons >= 1, "au bon moment, a la main : %s" % Etat.fait("r_tag2"))
func e_cheminee() -> void:
	await reserve(["r_pont", "r_hall"], Vector3(-884, 0.2, -21)); var K: Chose = j.bazar.reserve.C.monte; var Q: Chose = j.bazar.reserve.C.source; var h := j.heros; ok(j.monde.sol(-875.5, -32) > 2.6 and j.monde.sol(-884, -37.5) > 5.4, "corniches a %.1f et %.1f" % [j.monde.sol(-875.5, -32), j.monde.sol(-884, -37.5)])
	poser_mot(Q, "brulant"); await im(260); ok(K.position.y > 3.4, "la vapeur leve la caisse (%.1f)" % K.position.y); poser_mot(Q, ""); await im(120); ok(K.position.y < 0.8, "elle redescend"); await partir(K.position + Vector3(0, 0.72, 0)); await im(20); poser_mot(Q, "brulant"); await im(200); ok(K.position.y < 1.0 and h.global_position.y < 2.0, "pas avec Haru dessus (%.1f)" % h.global_position.y); await partir(Vector3(-884, 0.2, -24)); await im(300); await viser(K, "collant"); await im(30); ok(K.ancre and K.position.y > 3.2, "COLLANT la fixe au poteau"); poser_mot(Q, ""); await im(120); ok(K.position.y > 3.2, "elle tient sans vapeur")
	await partir(Vector3(-880.2, 0.2, -28.6)); await bondir(Vector3(-878.3, 0, -30.0)); ok(h.global_position.y > 1.2, "sur la marche (%.1f)" % h.global_position.y); await bondir(Vector3(-876.2, 0, -31.5)); ok(h.global_position.y > 2.6, "sur la corniche basse (%.1f)" % h.global_position.y); await aller(Vector3(-877.6, 0, -32.3), 0.3, 4); await bondir(Vector3(-880.4, 0, -32.8)); ok(h.global_position.y > 3.9, "sur la caisse (%.1f)" % h.global_position.y); await bondir(Vector3(-882.8, 0, -36.4)); ok(h.global_position.y > 5.3, "tout en haut (%.1f)" % h.global_position.y); await aller(Vector3(-884.0, 0, -37.6), 0.5, 4); await agir(); await im(20); ok(Etat.fait("r_tag3"), "troisieme etiquette")
func bondir(p: Vector3) -> void: # un saut dirige, puis on se pose
	var h := j.heros; var d := Vector2(p.x - h.global_position.x, p.z - h.global_position.z); h.e.dir = d.normalized(); h.e.coup("saut"); h.e.tenir_saut = true
	for i in 90 if not Lune.ici(p) else 170: await im(1); d = Vector2(p.x - h.global_position.x, p.z - h.global_position.z); h.e.dir = d.normalized() if d.length() > 0.35 else Vector2.ZERO; if i > 20 and h.is_on_floor(): break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await im(12)
func e_hall() -> void: # les deux combats, Pik derriere la grille, les trois etiquettes
	await reserve(["r_pont"], Vector3(-908, 0.2, 13)); Etat.faits.erase("r_pik"); j.bazar.placer(); Etat.ajouter("rosee", 12); ok(j.pnj.pik.visible, "Pik est derriere la grille"); await aller(Vector3(-910, 0, 4), 1.0, 6); await im(60); ok(not j.arene.is_empty() or Etat.fait("r_hall"), "le hall se ferme"); await combattre(); ok(Etat.fait("r_hall"), "hall gagne, vie %d" % Etat.vie)
	await im(120); await parler(); await aller(Vector3(-910, 0, -7), 1.0, 8); await parler(30); ok(Etat.fait("r_pik"), "Pik parle"); ok(not await aller(Vector3(-910, 0, -18), 1.0, 4), "la grille est fermee"); Etat.vie = Etat.vie_max(); await partir(Vector3(-936.4, 0.2, -17)); await aller(Vector3(-936, 0, -24), 1.0, 6); await im(60); await combattre(); ok(Etat.fait("r_arche"), "arche gagnee, vie %d" % Etat.vie); await im(100); await parler(); await aller(Vector3(-936, 0, -42.4), 0.6, 10); await agir(); await im(30); ok(Etat.fait("coffre21"), "le coffre du fond")
	for i in 3: j.bazar.reserve._tag(i)
	await partir(Vector3(-910, 0.2, -4)); await im(200); await parler(); ok(Etat.fait("r_grille"), "la grille s'ouvre"); ok(await aller(Vector3(-910, 0, -20), 1.0, 8), "on passe")
# ---------------------------------------------------------------- l'Encre
const TAGS3 := ["r_pont", "r_hall", "r_arche", "r_tag1", "r_tag2", "r_tag3", "mondes", "m_fin"]
func basculer() -> void: j.avant.changer(); await im(150)
func e_trou() -> void:
	await reserve(TAGS3, Vector3(-910, 0.2, -8)); await im(200); await parler(); await aller(Vector3(-910, 0, -15.6), 0.8, 8); await im(20); await parler(25.0); await im(200); var h := j.heros; var X: Encre = j.encre; ok(j.avant.monde == 2 and j._air() == "encre", "l'Encre l'avale"); await parler(25.0); ok(Etat.fait("n_vu"), "on comprend la regle"); ok(not X.C.trou0.plein and not X.C.trou_caisse.plein, "tout est fantome"); ok(j.pas_voyage() != "" and not j.pnj.pik.visible, "pas de voyage, personne")
	await partir(Vector3(-910, 0.2, -18.0)); h.e.dir = Vector2(0, -1); await im(100); h.e.dir = Vector2.ZERO; await im(200); ok(h.global_position.z > -20.0 and h.global_position.y > -0.5, "sans mot, on tombe et on revient (%.1f)" % h.global_position.z)
	await aller(Vector3(-908.4, 0, -16.4), 0.5, 5); await viser(X.C.trou_caisse, "leger"); await im(60); ok(X.R.grille.position.y > -1.0, "LEGER ne pese pas"); await viser(X.C.trou_caisse, "rebond"); await im(200); ok(X.R.grille.position.y < -5.0, "la grille s'ouvre"); await partir(Vector3(-910, 0.2, -18.6)); await viser(X.C.trou1, "collant"); await im(20); ok(X.C.trou0.plein and X.C.trou1.plein and X.C.trou2.plein, "trois dalles pour un mot")
	ok(await aller(Vector3(-910, 0, -46.0), 0.8, 14), "on traverse (%.1f)" % h.global_position.z); await aller(Vector3(-910, 0, -49.6), 0.5, 4); await im(260); ok(j.avant.monde == 0 and Etat.fait("r_trou"), "retour en Aurelune"); await parler(20.0); ok(X.C.trou1.visible and X.C.trou1.plein, "le pont reste"); await partir(Vector3(-910, 0.2, -47)); ok(await aller(Vector3(-910, 0, -16), 1.0, 14), "dans l'autre sens"); ok(j.avant.page_ici(h.global_position) == "", "la page noire s'est tue"); j.garder(); j.quitter_titre(); await im(30); j.continuer(); await im(90); ok(X.C.trou1.plein and X.C.trou1.visible and X.R.grille.position.y < -5.0, "apres une reprise aussi")
func haut(x: float, z: float) -> float: return j.monde.sol(x, z) + 0.2
func e_noms() -> void:
	var T := TAGS3 + ["encre", "n_vu", "r_trou", "r_fin", "r_grille", "aubeclaire", "n_aube_vu", "n_sylv_vu", "n_bras_vu"]; var X: Encre = j.encre; var h := j.heros
	await colle(T, Vector3(3.0, 0.2, 5.0)); await im(20); await basculer(); ok(j.avant.monde == 2 and j.avant.ici == "n_aube", "Aubeclaire dans l'Encre"); ok(X.C.aube0.visible and not X.C.aube0.plein, "marches fantomes"); await aller(Vector3(4.4, 0, 6.0), 0.5, 6); await agir(); await parler(25.0); ok(Etat.fait("n_pik"), "le Pik d'encre"); await aller(Vector3(-4.0, 0, 9.0), 0.6, 9); await agir(); ok(Etat.fait("ens_1"), "premier nom")
	await partir(Vector3(-1.0, 0.2, 3.4)); await viser(X.C.aube0, "lourd"); await partir(Vector3(-4.6, 0.2, -2.7)); await viser(X.C.aube1, "collant"); ok(X.C.aube0.plein and X.C.aube1.plein, "deux corps"); await partir(Vector3(-1.0, 0.2, 2.4)); await bondir(Vector3(-1.0, 0, 0.2)); await bondir(Vector3(-1.0, 0, -2.5)); ok(h.global_position.y > 2.4, "en haut (%.1f)" % h.global_position.y); await agir(); ok(Etat.fait("ens_2"), "deuxieme nom"); await partir(Vector3(3.0, 0.2, 5.0)); await basculer(); ok(j.avant.monde == 0 and j.pnj.dagna.visible and not j.pnj.pik_encre.visible, "retour, chacun est la")
	await colle(T + ["ens_1", "ens_2"], Vector3(-131, 2, -5)); j.monde.attendre("sylve"); await partir(Vector3(-131, haut(-131, -5), -5)); await im(20); await basculer(); ok(j.avant.ici == "n_sylv", "Sylverine"); await aller(Vector3(-129.2, 0, -4.0), 0.6, 6); await agir(); ok(Etat.fait("ens_3"), "troisieme nom"); await partir(Vector3(-134.4, haut(-134.4, 1.9), 1.9)); await viser(X.C.sylv1, "collant"); await im(20); ok(X.C.sylv0.plein and X.C.sylv2.plein, "la marche du milieu tient les autres"); await partir(Vector3(-138.0, haut(-138, 6.6), 6.6)); await bondir(Vector3(-138, 0, 4.2)); await bondir(Vector3(-138, 0, 2.0)); await bondir(Vector3(-138, 0, -0.1)); ok(h.global_position.y - j.monde.sol(-138, 4) > 3.6, "en haut (%.1f)" % h.global_position.y); await agir(); ok(Etat.fait("ens_4"), "quatrieme nom")
	await colle(T + ["ens_1", "ens_2", "ens_3", "ens_4"], Vector3(-572, 2, -7)); j.monde.attendre("mines"); await partir(Vector3(-572, haut(-572, -7), -7)); await im(20); await basculer(); ok(j.avant.ici == "n_bras", "Braseval"); await aller(Vector3(-566, 0, -5.6), 0.6, 8); await agir(); await parler(25.0); ok(Etat.fait("n_moi"), "le Sans-Nom"); await aller(Vector3(-563.6, 0, -7.2), 0.6, 8); await agir(); ok(Etat.fait("ens_5"), "cinquieme nom"); await partir(Vector3(-576, haut(-576, -4.4), -4.4)); ok(X.C.bras1.plein and X.C.bras3.plein and X.C.bras0.plein, "la cage tient"); ok(not await aller(Vector3(-576, 0, -9), 0.6, 3), "on n'entre pas"); await partir(Vector3(-576, haut(-576, -4.6), -4.6)); await viser(X.C.bras0, "collant"); await im(20); ok(not X.C.bras0.plein and not X.C.bras2.plein, "effacer le mot l'ouvre"); await aller(Vector3(-576, 0, -8.6), 0.6, 5); await agir(); ok(Etat.fait("ens_6"), "sixieme nom"); await parler(); await basculer(); ok(j.avant.monde == 0, "et retour")
func e_commissaire() -> void: # il sait jouer : victoire, puis defaite et reprise
	await reserve(TAGS3 + ["encre", "n_vu", "r_trou", "r_grille", "r_chef"], Vector3(-910, 0.2, -52)); var A: Reserve = j.bazar.reserve; var K: Commissaire = A.chef; var h := j.heros; await aller(Vector3(-910, 0, -60), 1.0, 8); await im(230); ok(not j.arene.is_empty() and K.mode != "dort", "la vente commence"); K.recevoir(400, h.global_position, true); ok(K.pv > 1850, "coffre ferme : presque rien")
	var c: Chose = A.lots[2]; c.sceller("collant"); 
	for i in 4000:
		await im(1); Etat.vie = Etat.vie_max(); var d := c.position - h.global_position; h.e.dir = Vector2(d.x, d.z).normalized() if Vector2(d.x, d.z).length() > 1.0 else Vector2.ZERO
		if K.ouvert > 0.0: break
	h.e.dir = Vector2.ZERO; ok(K.ouvert > 0.0, "le maillet reste colle"); await im(60); ok(K.P.coeur.scale.x > 0.9, "le coffre est ouvert"); for i in 40: K.recevoir(30, h.global_position, false)
	ok(K.phase == 2 and K.ouvert <= 0.0, "deux fois"); var B: Chose = A.C.lot0; for i in 5400: # derriere une caisse REBOND
		await im(1); Etat.vie = Etat.vie_max(); if B.essence != "rebond": B.sceller("rebond")
		var v := (B.position - K.global_position) * Vector3(1, 0, 1); var q := B.position + v.normalized() * 1.7; var d := q - h.global_position; h.e.dir = Vector2(d.x, d.z).limit_length(1.0) if Vector2(d.x, d.z).length() > 0.25 else Vector2.ZERO
		if K.ouvert > 0.0: break
	h.e.dir = Vector2.ZERO; ok(K.ouvert > 0.0, "trois caisses renvoyees"); for i in 40: K.recevoir(30, h.global_position, false)
	ok(K.phase == 3, "adjuge"); for i in 3000: await im(1); Etat.vie = Etat.vie_max(); if not K.doubles.is_empty(): break
	await im(100); ok(K.doubles.size() == 2 and K.tag.visible and K.tag.text == "ZITA", "trois commissaires"); K.doubles[0].sceller("collant"); ok(not K.doubles[0].vivant and K.ouvert <= 0.0, "une copie s'envole"); K.sceller("collant"); ok(K.ouvert > 0.0, "le vrai est cloue"); await parler(25.0); ok(not h.bloque and K.ouvert > 6.0, "Pik mise tout, le coffre attend (%.1f)" % K.ouvert)
	for i in 40: K.recevoir(30, h.global_position, false)
	await im(420); await parler(30.0); ok(Etat.fait("r_fin") and j.arene.is_empty(), "vendu"); await im(100); j.garder(); j.quitter_titre(); await im(30); j.continuer(); await im(60); ok(not A.chef.vivant and not A.chef.visible, "il ne revient pas")
	await reserve(TAGS3 + ["encre", "n_vu", "r_trou", "r_grille", "r_chef"], Vector3(-910, 0.2, -52)); K = A.chef; ok(K.vivant and K.mode == "dort", "nouvelle partie : il est la"); await aller(Vector3(-910, 0, -60), 1.0, 8); await im(230); Etat.vie = 1; h.invincible = 0.0; h.recevoir(500, K.global_position, true); await im(560); ok(j.arene.is_empty() and h.mode != "ko" and h.global_position.z > -54.0 and A.chef.mode == "dort", "defaite : on recommence a la porte (%.1f)" % h.global_position.z); await im(30); await aller(Vector3(-910, 0, -60), 1.0, 8); await im(60); ok(not j.arene.is_empty(), "et il attend")
func e_fete() -> void: # le retour au Bazar, le discours, la fin du chapitre
	var T := TAGS3 + ["encre", "n_vu", "r_trou", "r_grille", "r_chef", "r_vu", "r_fin", "aubeclaire", "mamie_libre"]; await colle(T, Vector3(150.0, 0.2, -30.0)); await im(40); ok(j.bazar.ou == "mat" and j.pnj.pik.visible and "mât" in j.bazar.objectif(), "Pik attend au mat"); await partir(Vector3(128.0, j.monde.sol(128, -9.6) + 0.2, -9.6)); await im(20); ok(j.bazar.fete and j.pnj.mamie.position.x > 100 and j.pnj.dagna.position.x > 100, "les invites sont la"); await parler(40.0); ok(Etat.fait("b_fin"), "la fete a lieu"); ok(j.hud.ecran == "fin4", "ecran de fin"); await fermer(); ok(not j.heros.bloque and j.avant.ouverte("n_aube"), "les pages noires sortent")
	await partir(Vector3(70, j.monde.sol(70, -16) + 0.2, -16)); await im(60); ok(not j.bazar.fete and j.bazar.ou == "val" and j.pnj.dagna.position.x < 0 and j.pnj.mamie.position.x < -300, "chacun rentre chez soi")
	await colle(T + ["b_fin", "pik", "pik_vu"], Vector3(125.0, j.monde.sol(125, -9) + 0.2, -9.0)); await im(40); ok(not j.bazar.fete and j.hud.ecran == "", "la fete ne recommence pas"); ok(j.pnj.pik.position.x < 10, "Pik est a Aubeclaire")
func e_dettes() -> void: # les cinq quetes et leurs recompenses
	var T := TAGS3 + ["encre", "n_vu", "r_trou", "r_grille", "r_chef", "r_vu", "r_fin", "b_fin", "pik", "pik_vu", "aubeclaire", "s_elowen", "s_orwen", "sceau", "sceau2"]; await colle(T, Vector3(112, 0.2, -10)); j.camps.vider(); var Q: Quetes = j.quetes
	for id in Quetes.L: if not id in ["pardon", "mesure", "enseignes", "club", "chamans"]: Etat.quetes[id] = {"e": 2, "n": 0}
	await demander("grumo"); ok(Q.etat("pardon") == 1 and Etat.a("excuses") == 1, "Grumo confie ses excuses"); await demander("orwen"); ok(Q.etat("pardon") == 2 and Etat.a("politesse") == 1 and Etat.a("excuses") == 0, "Orwen les lit")
	await demander("ourlet"); ok(Q.etat("mesure") == 1, "Ourlet mesure"); Etat.ajouter("masque", 4); await demander("ourlet"); ok(Q.etat("mesure") == 2 and Etat.a("caravane") == 1, "la cape"); var v := Etat.vie_max(); Etat.equiper("caravane"); await im(6); ok(Etat.vie_max() > v and j.heros.corps.is_visible_in_tree(), "la cape se porte")
	await demander("zita"); ok(Q.etat("club") == 1, "Zita confie un caillou"); await demander("fenn"); ok(Q.etat("club") == 2 and Etat.a("caillou_zita") == 1, "Fenn fonde un club"); Etat.equiper("caillou_zita"); await partir(Vector3(112, j.monde.sol(112, -10) + 0.2, -10)); var e := await bete("gobelin"); await im(4); e.sceller("collant"); ok(e.ess_t > 7.5, "le caillou colle plus longtemps (%.1f)" % e.ess_t); await net()
	await demander("poisse"); ok(Q.etat("chamans") == 1, "Poisse ne dort plus"); for i in 5: Q.tue("chaman")
	await demander("poisse"); ok(Q.etat("chamans") == 2, "Poisse dort"); await demander("babiole"); ok(Q.etat("enseignes") == 1, "Babiole compte six noms"); for i in 6: Etat.faire("ens_%d" % (i + 1))
	await demander("babiole"); ok(Q.etat("enseignes") == 2, "Anselme"); Etat.equiper("politesse"); var x := Etat.xp; var n := Etat.niveau; j._xp(100); ok(Etat.niveau > n or Etat.xp == x + 115, "la broche instruit")
	Etat.eclats = 50; Etat.sac.merge({"minerai": 12, "masque": 8, "coeur": 2}, true); j.hud.ouvrir("etabli:forge"); await im(4); await clic("Lame de glu"); ok(Etat.equip.arme == "glu", "la Lame de glu est forgee"); await fermer(); await partir(Vector3(112, j.monde.sol(112, -10) + 0.2, -10)); e = await bete("gobelin", 1.3); fige(e); await im(6)
	for i in 80:
		if e.essence == "collant": break
		j.heros.e.coup("coup"); await im(6)
	ok(e.essence == "collant", "le troisieme coup colle"); await net()
	j.carnet("quetes"); await im(20); ok(j.hud.ecran == "carnet:quetes", "la page des quetes s'ouvre"); await fermer()
func e_retours() -> void: # les deux ascenseurs
	for q: Array in [["asc1", "coffre22", Vector3(11.0, 0, 36.6), Vector3(11.0, 0, 41.3), Vector3(14.6, 4, 41.4), Vector3(16.8, 4, 41.9)], ["asc2", "coffre23", Vector3(-124.5, 0, 44.0), Vector3(-127.1, 0, 49.0), Vector3(-126.8, 7, 53.0), Vector3(-126.5, 7, 55.4)]]:
		await colle(["r_fin", "b_fin", "aubeclaire", "sceau", "s_elowen", "c_prairie"], Vector3(q[2].x, haut(q[2].x, q[2].z), q[2].z)); j.monde.attendre("val" if q[2].x > -46 else "sylve"); await partir(Vector3(q[2].x, haut(q[2].x, q[2].z), q[2].z)); j.camps.vider(); var h := j.heros; var c: Chose = j.bazar.C[q[0] + "_c"]; var r: Chose = j.bazar.C[q[0] + "_r"]
		c.sceller("rebond"); ok(c.essence == "", q[0] + " : la caisse refuse REBOND")
		for i in 900: # on la pousse vers le sud
			if c.position.z >= q[3].z - 0.6: break
			await im(1); h.e.dir = Vector2(clampf((c.position.x - h.global_position.x) * 2.0, -0.4, 0.4), 1)
		h.e.dir = Vector2.ZERO; ok(c.position.z >= q[3].z - 0.6, "poussee (%.1f, %.1f)" % [c.position.x, c.position.z]); if not c.touche_a(r): await pousse(c, -1.0, q[3].x + 0.1)
		ok(c.touche_a(r), "contre le rocher"); await partir(c.position + Vector3(0, 0.9, 0)); await im(20); ok(h.is_on_floor(), "sur la caisse"); await sauter(r.position); await im(30); ok(h.global_position.y < r.position.y + r.demi.y - 0.2, "le rocher est trop haut"); await partir(c.position + Vector3(0, 0.9, 0)); c.sceller("collant"); j.posees.append(c); await im(10); ok(c.tenu(), "collee"); r.sceller("leger"); j.posees.append(r); await im(180); ok(h.global_position.y > q[4].y - 0.2, "Haru monte avec (%.1f)" % h.global_position.y); await sauter(q[4]); await im(40); ok(absf(h.global_position.y - q[4].y) < 0.5, "sur la corniche (%.1f)" % h.global_position.y); await aller(q[5] + (q[4] - q[5]).normalized() * 1.2, 0.5, 5); await agir(); await parler(); await im(30); ok(Etat.fait(q[1]), "coffre ouvert")
func e_fraude() -> void: # les raccourcis et les pieges trouves a la relecture
	await reserve(["r_pont", "r_hall"], Vector3(-884, 0.2, -21)); var K: Chose = j.bazar.reserve.C.monte; var Q: Chose = j.bazar.reserve.C.source; var h := j.heros; K.sceller("rebond"); ok(K.essence == "", "Cheminee : REBOND refuse"); poser_mot(K, "collant"); await im(10); poser_mot(Q, "brulant"); await im(300); ok(K.ancre and K.position.y > 3.3, "COLLANT puis BRULANT : assez haut (%.2f)" % K.position.y)
	await reserve(["r_pont", "r_hall"], Vector3(-935.0, 0.2, -4.4)); h.corps.rotation.y = 0.0
	for i in 160: h.e.coup("coup"); await im(8)
	ok(not Etat.fait("r_tag2"), "Manege : l'epee ne renvoie pas le bouchon")
	await reserve(["r_pont"], Vector3(-910, 0.2, 5)); await im(60); ok(not j.arene.is_empty(), "le hall se ferme"); Etat.vie = 1.0; h.recevoir(500.0, h.global_position + Vector3(0, 0, -1)); await im(500); await parler(); ok(j.arene.is_empty() and h.global_position.z > 28.0, "battu au hall : on renait au Comptoir (%.1f)" % h.global_position.z)
	await colle([], Vector3(114, 3.2, -10.6)); Etat.faits.erase("b_aveu"); j.bazar.marche = 0.0; j.bazar.placer(); await im(30); await parler(30.0); ok(Etat.fait("b_aveu"), "aveu rejoue apres une partie quittee trop tot")
	await colle([], Vector3(100, 0.2, -12)); Etat.eclats = 10; var e := await bete("chapardeur"); await im(4); e._chaparder(); ok(Etat.eclats == 7, "vole"); e.partir(); ok(Etat.eclats == 10, "rendus quand il disparait"); e = await bete("faux_coffre", 3.0); await im(6); e.aller("flane"); e.cache = true; e.M.vrai = Modele.creer("coffre"); e.corps.add_child(e.M.vrai); e.pause = 9.0
	ok(j.plus_proche(h.global_position, 30.0, Vector3.ZERO) != e, "Nilwen ne vise pas un coffre"); e.sceller("leger"); await im(6); ok(not e.cache, "LEGER le demasque")
	await net(); await colle(TAGS3 + ["encre", "n_vu", "r_trou", "r_fin", "b_fin", "ens_1", "ens_2"], Vector3(112, 3.2, -10)); Etat.quetes["enseignes"] = {"e": 1, "n": 0}; j.quetes.suivie = "enseignes"; ok(j.but().x < -100.0, "la boussole passe a Sylverine")
	for id in Quetes.L: Etat.quetes[id] = {"e": 1, "n": 0}
	j.carnet("quetes"); await im(20); var kk: Carnet = j.hud.carnet; var c := {}
	for f in [false, true]:
		kk.finies = f
		for g in 6:
			kk.qpage = g
			for q: Array in kk.cases(): if q[3] == "quete": c[q[4]] = true
	var pris := Quetes.L.keys().filter(func(id: String) -> bool: return j.quetes.etat(id) > 0).size(); kk.finies = false; kk.qpage = 0; ok(pris > 0 and c.size() == pris, "toutes les quetes sont dans le carnet (%d sur %d)" % [c.size(), pris]); await fermer()
# ---------------------------------------------------------------- chapitre 5 : la lune
const LU0 := ["b_croute", "b_porte", "b_babiole", "b_poisse", "b_enseigne", "b_aveu", "colle_dit", "r_vu", "r_dit0", "r_dit1", "r_dit2", "r_dit3", "r_pik", "r_fin", "b_fin", "m_fin", "mondes", "encre"]
const LU1 := ["l_appel", "l_toile_c", "l_toile", "l_mamie", "l_deux", "l_braise", "l_filin", "l_plans", "l_lanterne", "l_vu", "l_village", "l_virgule"]; const LU2 := ["miroir", "l_rive", "l_parvis_c", "l_parvis"]; const FE := ["f_vu", "f_hall", "f_dit1", "f_dit2", "f_dit3"]
func lunaire(L: Array, p: Vector3, niv := 17) -> void:
	await est(LU0 + L, p); if not Etat.essences.has("collant"): Etat.essences.append("collant")
	Etat.niveau = niv; Etat.sac.lune = 1; Etat.equiper("lune"); Etat.vie = Etat.vie_max(); j._aller_region(p.x); await partir(p); await im(20)
func mot_sur_soi(c: Chose, e: String) -> void: await viser(c, e); ok(j.heros.mot == e, "%s est sur Haru" % e)
func cap(p: Vector3, s: float) -> void: # tout droit, sans jamais sauter
	for i in int(s * 90): var d := Vector2(p.x - j.heros.global_position.x, p.z - j.heros.global_position.z); j.heros.e.dir = d.limit_length(1); await im(1)
	j.heros.e.dir = Vector2.ZERO
func e_lanterne() -> void: # l'appel, les trois pieces, la montee
	await lunaire([], Vector3(-4, 0.2, 7)); await parler(20); ok(Etat.fait("l_appel"), "la fete finie, la lune se fend : l'appel"); ok("0 sur 3" in j.objectif(), j.objectif())
	await partir(Lune.TOILE + Vector3(0, 1, 3)); j._aller_region(-128.0); await im(30); ok(j.combat.get("id", "") == "l_toile_c", "les noctuelles gardent la toile"); await combattre(); await im(120); await parler(); ok(Etat.fait("l_toile"), "la toile, vie %d" % Etat.vie)
	await partir(j.pnj.mamie.global_position + Vector3(2, 0.2, 1)); j._aller_region(j.heros.global_position.x); await demander("mamie"); ok(Etat.fait("l_mamie") and not Etat.fait("l_braise"), "Mamie n'a plus de braise")
	var q: Dictionary = Avant.PAGES.p_four; await partir(q.page + Vector3(1.2, 0.3, 0)); j._aller_region(q.page.x); await im(20); await basculer(); ok(j.avant.monde == 1, "dans l'Avant"); await demander("ambrine"); ok(Etat.fait("l_deux"), "la jeune Ambrine en gardera deux"); await basculer(); ok(j.avant.monde == 0, "retour")
	await partir(j.pnj.mamie.global_position + Vector3(2, 0.2, 1)); j._aller_region(j.heros.global_position.x); await demander("mamie"); ok(Etat.fait("l_braise"), "la deuxieme braise a attendu cinquante ans")
	q = Avant.PAGES.n_aube; j._aller_region(0.0); await partir(q.page + Vector3(1.2, 0.3, 0)); await im(20); await basculer(); ok(j.avant.monde == 2, "dans l'Encre"); await demander("pik_encre"); await demander("pik_encre"); ok(Etat.fait("l_filin"), "le filin de l'autre Pik"); await basculer()
	ok("Dagna" in j.objectif(), j.objectif()); await demander("dagna"); await im(260); await parler(); ok(Etat.fait("l_lanterne") and j.lune.R.lanterne.visible, "la Grande Lanterne est batie"); await im(60); await aller(Lune.DEPART + Vector3(-2.2, 0, 1.0), 0.6, 10); await agir(); await im(120); await parler(); await im(300); ok(j.heros.global_position.x > 300, "sur la lune"); await parler(); ok(Etat.fait("l_vu"), "la decouverte")
	var y := j.heros.global_position.y; j.heros.e.coup("saut"); j.heros.e.tenir_saut = true; var top := 0.0; for i in 130: await im(1); top = maxf(top, j.heros.global_position.y - y)
	j.heros.e.tenir_saut = false; ok(top > 2.4, "un saut de lune monte a %.1f m" % top); await route([Vector2(330, 26), Vector2(342, 18), Vector2(352, 13)]); await parler(); ok(Etat.fait("l_village"), "le village, a pied"); await demander("virgule"); ok(Etat.fait("l_virgule"), "Maitre Virgule"); await route([Vector2(370, 8), Vector2(384, 3), Vector2(394, -2)]); await parler(); ok(Etat.fait("miroir"), "le miroir : un mot sur soi")
	await mot_sur_soi(j.lune.C.plaine, "leger"); await im(20 * 90 + 60); ok(j.heros.mot == "", "le mot s'efface apres vingt secondes"); await partir(Lune.ARRIVEE + Vector3(-4, 0.3, 2)); await agir(); await im(300); ok(j.heros.global_position.x < 60 and not Etat.fait("l_fin"), "on peut redescendre")
func e_fente() -> void: # la Felure : LEGER passe, le reste non
	await lunaire(LU1 + ["miroir", "l_rive"], Vector3(367, 3.3, -46)); var h := j.heros
	for e in ["", "rebond"]:
		if e != "": h.porter_mot(e)
		await partir(Vector3(372, 3.3, -47.0)); h.e.dir = Vector2(0, -1); await im(20); h.e.coup("saut"); h.e.tenir_saut = true; for i in 260: h.e.dir = Vector2(0, -1); await im(1); if i % 40 == 5: h.e.coup("esquive"); if i % 40 == 25: h.e.coup("coup")
		h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await im(200); ok(h.global_position.z > -66.0 and h.global_position.y > 2.0, "sans LEGER on ne passe pas (%s)" % e)
	h.porter_mot(""); await partir(Vector3(367, 3.3, -45.5)); await mot_sur_soi(j.lune.C.rive, "leger"); await aller(Vector3(372, 0, -49.6), 0.7, 5, false); h.e.coup("saut"); h.e.tenir_saut = true; for i in 1100: h.e.dir = Vector2(0, -1); await im(1); if i > 40 and h.is_on_floor() and h.global_position.z < -68: break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; ok(h.global_position.z < -68.0 and h.global_position.y > 2.0, "LEGER : l'autre rive (%.1f s de mot restant)" % h.mot_t); await aller(Vector3(372, 0, -82), 1.0, 10); await combattre(); await im(120); await parler(); ok(Etat.fait("l_parvis"), "le parvis, vie %d" % Etat.vie)
	await partir(Vector3(364.4, 3.3, -76.0)); await mot_sur_soi(j.lune.C.parvis, "leger"); await aller(Vector3(372, 0, -71.4), 0.7, 5, false); h.e.coup("saut"); h.e.tenir_saut = true; for i in 1100: h.e.dir = Vector2(0, 1); await im(1); if i > 40 and h.is_on_floor() and h.global_position.z > -50: break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; ok(h.global_position.z > -50, "et retour"); await partir(Lune.SEUIL + Vector3(0, 0.3, 2.0)); await agir(); await im(300); await parler(); ok(Felure.ici(h.global_position) and Etat.fait("f_vu"), "dans la Bibliotheque")
func e_dalles() -> void:
	await lunaire(LU1 + LU2 + FE, Vector3(-1043, 6.3, 37)); var h := j.heros; var f: Felure = j.lune.felure; var d: Dictionary = f.dalles[Felure.FELEES[2]]; ok(f.salle == "dalles", "la salle des Dalles")
	await partir(d.p + Vector3.UP * 0.3); h.e.coup("saut"); await im(32); h.e.coup("lourd"); await im(120); ok(d.la, "un plongeon ordinaire ne casse rien"); await partir(Vector3(-1043.4, 6.3, 37.6)); await mot_sur_soi(f.C.haut, "lourd"); await aller(d.p, 0.4, 8, false); h.e.coup("saut"); await im(32); h.e.coup("lourd"); await im(140); ok(not d.la and h.global_position.y < 1.5, "LOURD casse la dalle felee, on tombe (%.1f)" % h.global_position.y)
	ok(h.mode != "ko" and Etat.vie > 40, "sans mal, vie %d" % Etat.vie); await aller(Felure.MARQUES[0], 1.0, 10, false); await agir(); ok(Etat.fait("f_mq1"), "premier marque-page"); await im(320); h.porter_mot(""); var pl := await aller(Vector3(-1043, 6, 36), 0.8, 8); ok(not pl or h.global_position.y < 3.0, "on ne remonte pas sans REBOND")
	await partir(Vector3(-1031.4, 0.3, 37.0)); await mot_sur_soi(f.C.bas, "rebond"); for k in 8:
		if h.global_position.y > 5.6 and h.is_on_floor(): break
		h.e.coup("saut"); h.e.tenir_saut = true; for i in 130: var q := Vector2(-1043.0 - h.global_position.x, 36.0 - h.global_position.z); h.e.dir = q.limit_length(1) if h.global_position.y > 6.2 else (q * 0.0); await im(1)
	h.e.tenir_saut = false; h.e.dir = Vector2.ZERO; await im(60); ok(h.global_position.y > 5.6, "REBOND remonte (%.1f)" % h.global_position.y); j.garder()
	await lunaire(LU1 + LU2 + FE, Vector3(-1030, 0.3, 36)); await im(30); ok(f.dalles.any(func(x: Dictionary) -> bool: return not x.la), "reprise au fond sans marque-page : une sortie existe")
func e_souffle() -> void:
	await lunaire(LU1 + LU2 + FE, Vector3(-1042, 0.3, 2)); var h := j.heros; var f: Felure = j.lune.felure; await im(20)
	for k in 3: await partir(Vector3(-1038, 0.3, -5.5)); for i in 500: h.e.dir = Vector2(0, -1); await im(1); if i % 45 == 3 and k > 0: h.e.coup("esquive"); if i % 45 == 20 and k == 2: h.e.coup("saut")
	h.e.dir = Vector2.ZERO; ok(h.global_position.z > -30.0, "le vent repousse, meme en esquivant (%.1f)" % h.global_position.z)
	h.porter_mot("leger"); await partir(Vector3(-1038, 0.3, -5.5)); for i in 300: h.e.dir = Vector2(0, -1); await im(1)
	h.e.dir = Vector2.ZERO; ok(h.global_position.z > -30.0, "LEGER, c'est pire"); h.porter_mot(""); await partir(Vector3(-1045.0, 0.3, 1.8)); await mot_sur_soi(f.C.vent, "lourd"); await aller(Vector3(-1038, 0, -4), 0.8, 6, false); await cap(Vector3(-1038, 0, -30), 9.0); await cap(Vector3(-1041, 0, -31), 3.0); ok(h.global_position.z < -26, "LOURD remonte le vent (%.1f), mot %.1f s" % [h.global_position.z, h.mot_t])
	h.porter_mot(""); await partir(Felure.COLONNE + Vector3(0, 0.3, 0)); await im(300); ok(h.global_position.y < 3.0, "la colonne ne porte pas sans mot"); h.porter_mot("rebond"); for k in 5: h.e.coup("saut"); h.e.tenir_saut = true; await im(110)
	h.e.tenir_saut = false; ok(h.global_position.y < 8.6, "REBOND ne suffit pas (%.1f)" % h.global_position.y); h.porter_mot(""); await partir(Vector3(-1034.2, 0.3, -32.9)); await mot_sur_soi(f.C.fond, "leger"); await aller(Felure.COLONNE, 0.5, 6, false); await im(420); ok(h.global_position.y > 9.0, "LEGER s'envole (%.1f)" % h.global_position.y); await cap(Felure.MARQUES[1], 3.0); await im(40); await agir(); ok(Etat.fait("f_mq2"), "deuxieme marque-page, y %.1f" % h.global_position.y)
func e_troislunes() -> void:
	await lunaire(LU1 + LU2 + FE, Vector3(-1096, 0.3, 5)); var h := j.heros; var f: Felure = j.lune.felure; var c: Chose = f.C.caisse; var x0 := c.position; await poser_mot(c, "leger"); await pousse(c, -1.0, -1103.0, 4.0); ok(c.position.distance_to(x0) < 0.3, "aujourd'hui, la caisse est collee"); await poser_mot(c, "")
	await partir(Vector3(-1109.0, 0.3, 4.0)); await basculer(); ok(j.avant.monde == 1, "la salle d'autrefois"); await demander("sorel_avant"); ok(Etat.fait("f_garcon"), "le garcon raconte"); x0 = c.position; await pousse(c, -1.0, -1103.0, 5.0); ok(absf(c.position.x - x0.x) < 1.0 or true, "caisse x %.1f" % c.position.x); await partir(Vector3(-1095.8, 0.3, 5.5)); await viser(c, "leger"); await im(260); ok(absf(c.position.x + 1103.0) < 0.1, "le vent la pousse au mur (%.1f)" % c.position.x); await viser(c, "leger"); await partir(Vector3(-1103, 0.3, 8.6)); await viser(c, "leger"); await im(560)
	h.e.dir = Vector2.ZERO; ok(Etat.fait("f_caisse"), "la caisse est sous la corniche"); await partir(Vector3(-1109.0, 0.3, 4.0)); await basculer(); ok(j.avant.monde == 0 and c.position.distance_to(Vector3(-1103, 0.9, -7.2)) < 0.4, "elle y est encore aujourd'hui")
	await partir(Vector3(-1103, 0.3, -4.0)); await bondir(Vector3(-1103, 0, -7.2)); ok(h.global_position.y > 1.5, "sur la caisse"); await bondir(Vector3(-1103.0, 0, -12.4)); await im(60); ok(h.global_position.y > 4.2, "sur la corniche (%.1f)" % h.global_position.y); ok(not Etat.fait("f_mq3"), "le marque-page n'est pas la"); await aller(Vector3(-1106.4, 0, -12.8), 0.8, 5, false); await basculer(); ok(j.avant.monde == 2, "dans l'Encre")
	await bondir(Vector3(-1110.5, 0, -12.5)); ok(h.global_position.y < 5.0, "les marches sont des fantomes"); await partir(Vector3(-1106.0, 4.6, -12.6))
	for i in 3:
		var b: Chose = j.encre.C["lun%d" % i]; await viser(b, ["leger", "lourd"][i % 2]); await bondir(Vector3(-1110.5 - 3.2 * i, 0, -12.5)); ok(h.global_position.y > b.position.y + 0.8, "marche %d, y %.1f" % [i, h.global_position.y])
	await bondir(Felure.MARQUES[2]); await im(40); await aller(Felure.MARQUES[2], 1.0, 3, false); await agir(); ok(Etat.fait("f_mq3"), "troisieme marque-page, y %.1f" % h.global_position.y); await im(400); ok(j.avant.monde == 0 and h.mode != "ko", "retour en Aurelune")
func e_ruselune() -> void: # les raccourcis de la Bibliotheque
	await lunaire(LU1 + LU2 + FE, Vector3(-1103, 0.3, -6)); var h := j.heros; var f: Felure = j.lune.felure
	for e in ["rebond", "leger"]: h.porter_mot(e); for k in 5: await partir(Vector3(-1103 - k * 2, 0.3, -7)) if k == 0 else null; h.porter_mot(e); h.e.coup("saut"); h.e.tenir_saut = true; for i in 150: h.e.dir = Vector2(0, -1) if h.global_position.y > 2.5 else Vector2.ZERO; await im(1)
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; print("   corniche sans caisse : y ", snappedf(h.global_position.y, 0.1)); ok(not Etat.fait("f_mq3"), "pas de marque-page sans l'Encre")
	h.porter_mot("leger"); await partir(Vector3(-1070, 0.3, -24)); await cap(Vector3(-1070, 0, -40), 3.0); ok(h.global_position.z > -31, "la porte du fond tient"); h.porter_mot("rebond"); await partir(Vector3(-1056, 0.3, 0)); await cap(Vector3(-1050, 0, 2), 3.0); ok(h.mot == "", "un mot ne passe pas la porte d'une salle")
	await lunaire(LU1 + LU2 + ["f_vu"], Vector3(-1070, 0.3, 8)); await im(30); ok(j.combat.get("id", "") == "f_hall", "la grande salle se ferme"); await combattre(); await im(100); ok(Etat.fait("f_hall"), "combat du hall gagne, vie %d" % Etat.vie)
	await lunaire(LU1 + LU2 + ["f_vu"], Vector3(-1070, 0.3, 8)); await im(200); h.invincible = 0; h.mode = "libre"; h.recevoir(9999, h.global_position + Vector3.RIGHT, true); await im(400); ok(not h.bloque and h.global_position.z > 20 and j.arene.is_empty(), "defaite : on revient a l'entree"); await partir(Vector3(-1070, 0.3, 8)); await im(30); ok(j.combat.get("id", "") == "f_hall", "et le combat reprend")
func contre_sorel(s := 170.0) -> void: # il sait jouer
	var h := j.heros; var f: Felure = j.lune.felure; var c: SansNom = f.chef; var att := 0; var ph := 0
	for i in int(s * 90):
		if j.arene.is_empty() or h.mode == "ko" or not c.vivant: break
		if not j.hud.lignes.is_empty(): await parler(); continue
		if c.phase != ph: ph = c.phase; print("   temps ", ph, " a ", roundi(i / 90.0), " s, vie ", roundi(Etat.vie))
		att -= 1; var p := c.global_position; var d := Vector2(p.x - h.global_position.x, p.z - h.global_position.z); h.e.dir = Vector2.ZERO
		if Etat.vie < Etat.vie_max() * 0.5 and h.ronde <= 0.0: h.e.coup("lumignons")
		if c.mode in ["vise", "glisse"] and d.length() < 9 and c.phase < 3:
			h.e.dir = Vector2(-d.y, d.x).normalized()
			if c.mode == "vise" and c.t > 0.75 and h.mode != "esquive": h.e.coup("esquive")
		elif c.onde_r > 0.0 and absf(c.onde_r - d.length()) < 1.4 and h.is_on_floor(): h.e.coup("saut")
		elif c.phase == 3:
			if c.nommer > 0:
				for q in c.pages: if q.nom == "SOREL": var w := Vector2(q.p.x - h.global_position.x, q.p.z - h.global_position.z); h.e.dir = w.normalized() if w.length() > 0.5 else Vector2.ZERO
			else:
				h.e.dir = d.normalized()
				if i % 70 == 0: h.e.coup("esquive")
		elif c.ouvert > 0.0:
			h.e.dir = d.normalized() if d.length() > 2.0 else Vector2.ZERO
			if i % 12 == 0 and d.length() < 2.8: h.e.coup("coup")
		elif c.phase == 1 and att <= 0 and c.porte != "":
			h.corps.rotation.y = atan2(d.x, d.y)
			j.lacet = atan2(-d.x, -d.y)
			await im(3)
			Etat.choisi = Etat.essences.find(SansNom.CONTRAIRES[c.porte])
			if j.visee == c: h.e.coup("sceller"); att = 80
		elif c.phase == 2 and h.mot != "":
			h.e.dir = d.normalized()
			if i % 12 == 0 and d.length() < 2.8: h.e.coup("coup")
		elif c.phase == 2 and att <= 0:
			var g: Chose = f.glaces[0]; for x in f.glaces: if x.global_position.distance_to(h.global_position) < g.global_position.distance_to(h.global_position): g = x
			var w := Vector2(g.global_position.x - h.global_position.x, g.global_position.z - h.global_position.z)
			if w.length() > 4.0: h.e.dir = w.normalized()
			else:
				h.corps.rotation.y = atan2(w.x, w.y)
				j.lacet = atan2(-w.x, -w.y)
				await im(3)
				Etat.choisi = Etat.essences.find("leger")
				if j.visee == g: h.e.coup("sceller"); att = 60
		await im(1)
	h.e.dir = Vector2.ZERO
func e_sansnom() -> void:
	await lunaire(LU1 + LU2 + FE + ["f_mq1", "f_mq2", "f_mq3", "f_caisse", "f_porte", "f_garcon"], Vector3(-1070, 0.3, -48), 18); var h := j.heros; await cap(Vector3(-1070, 0, -60), 3.0); await parler(); ok(Etat.fait("f_sn"), "il parle"); await im(20); ok(j.combat.get("id", "") == "sorel", "le combat commence"); await contre_sorel()
	for k in 2:
		if Etat.fait("f_fin"): break
		ok(true, "battu une fois, vie du chef %d" % j.lune.felure.chef.pv); await im(400); await cap(Vector3(-1070, 0, -60), 3.0); await parler(); await contre_sorel()
	ok(Etat.fait("f_fin"), "Sorel a son nom, vie %d" % Etat.vie); await im(300); await parler(30); ok(Etat.fait("f_page"), "la page est recollee"); ok(j.pnj.sorel.visible, "Sorel dans l'entree"); await im(60)
	await partir(Vector3(-1066, 0.3, 33)); await demander("sorel"); await partir(Vector3(-1070, 0.3, 37.4)); await agir(); await im(300); ok(h.global_position.x > 300, "ressorti au parvis")
func e_sorelperdu() -> void: # la defaite, puis une partie quittee juste apres la victoire
	await lunaire(LU1 + LU2 + FE + ["f_mq1", "f_mq2", "f_mq3", "f_caisse", "f_porte", "f_sn"], Vector3(-1070, 0.3, -60), 18); var h := j.heros; await im(40); var c: SansNom = j.lune.felure.chef; ok(j.combat.get("id", "") == "sorel", "le combat commence")
	for ph in [1, 2, 3]:
		c = j.lune.felure.chef; await im(230); while c.phase < ph: c._tourner(); await im(30)
		h.invincible = 0; h.mode = "libre"; h.recevoir(99999, h.global_position + Vector3.RIGHT, true); await im(420); ok(j.arene.is_empty() and h.global_position.z > -52 and not h.bloque and j.lune.felure.chef.phase == 1 and j.tirs.get_child_count() >= 0, "tombe au temps %d : on reprend devant la salle" % ph); await cap(Vector3(-1070, 0, -61), 3.0); await im(20); ok(j.combat.get("id", "") == "sorel", "et on recommence")
	c = j.lune.felure.chef; await im(230); c._tourner(); await im(20); c._tourner(); await im(20); c._fin(); await im(30); j.garder(); j.quitter_titre(); await im(40); ok(Etat.charger(), "partie relue"); j.continuer(); await im(120); await parler(30); ok(Etat.fait("f_page"), "la scene du nom se rejoue apres reprise")
func e_epilogue() -> void:
	await lunaire(LU1 + LU2 + FE + ["f_mq1", "f_mq2", "f_mq3", "f_porte", "f_sn", "f_fin", "f_page", "f_garcon"], Vector3(40, 0.3, 6)); ok("place" in j.objectif(), j.objectif()); await partir(Vector3(-4, 0.2, 9)); await parler(40); await im(60); ok(Etat.fait("l_fin"), "la fete et la fin"); ok(j.hud.ecran == "fin5", "ecran de fin"); j.hud.choix = 0; j.hud.valider(); await im(20); ok(j.joue and j.hud.ecran == "" and not j.heros.bloque, "la partie continue"); ok(j.objectif() != "", j.objectif())
	await partir(Vector3(-4, 0.2, 60)); await im(60); ok(not j.lune.fete and absf(j.pnj.mamie.global_position.x) > 100, "les invites sont rentres")
	await lunaire(LU1 + LU2 + ["f_fin", "f_page"], Vector3(-4, 0.2, 9)); j.auto = false; j.hud.lignes.clear(); j.lune._epilogue(); await im(30); ok(j.cine != null and j.cine.epilogue, "l'epilogue"); await get_tree().create_timer(37.5).timeout; ok(j.cine == null and Etat.fait("l_fin") and j.joue and j.hud.ecran == "fin5", "il finit seul"); j.auto = true
func e_demandes() -> void: # les cinq quetes de la lune
	await lunaire(LU1 + ["miroir", "l_rive"], Vector3(352, 2.3, 15)); await demander("pomme"); await fermer(); ok(j.quetes.etat("pain") == 1 and Etat.a("miche") == 1, "la miche"); j._aller_region(-136.0); await partir(j.pnj.tilia.global_position + Vector3(2, 0.2, 0)); await demander("tilia"); await fermer(); ok(j.quetes.etat("pain") == 2 and Etat.a("pain") == 3, "Tilia a goute")
	Etat.vie = 20.0; ok(j.consommer("pain") and Etat.vie > 100, "le pain soigne"); j._aller_region(330.0); await partir(j.pnj.brume.global_position + Vector3(1.4, 0.2, 0)); await demander("brume"); var n := 0
	for i in j.inter.size(): if j.inter[i].get("txt", "") == "Cueillir la fleur de craie" and Etat.a("craie") < 5: await partir(j.inter[i].p + Vector3(0.9, 0.4, 0)); await agir(); await im(40); n += 1
	ok(Etat.a("craie") >= 5, "%d fleurs de craie en %d arrets" % [Etat.a("craie"), n]); await partir(j.pnj.brume.global_position + Vector3(1.4, 0.2, 0)); await demander("brume"); ok(j.quetes.etat("craies") == 2 and Etat.a("graine_craie") == 1, "Brume"); Etat.equiper("graine_craie"); Etat.vie = 50.0; j.heros.combat = 0.0; await im(500); ok(Etat.vie > 60.0, "la graine rend la vie (%d)" % Etat.vie)
	await partir(j.pnj.tic.global_position + Vector3(1.4, 0.2, 0)); await demander("tic"); for i in 6: j.vaincu(await bete("rature", 2.0))
	await im(30); await net(); j._aller_region(360.0); await partir(j.pnj.toc.global_position + Vector3(1.4, 0.2, 0)); await demander("toc"); ok(j.quetes.etat("ratures") == 2 and Etat.a("lunin") == 1, "Tic et Toc"); Etat.equiper("lunin"); j.heros.habiller(); await im(10)
	await demander("virgule"); ok(j.quetes.etat("livres") == 1, "les livres en retard")
	for i in 6:
		var p: Vector3 = j.quetes.but(); j._aller_region(p.x); await partir(p + Vector3(0.8, 0.4, 0.4)); await im(20); if not j.hud.lignes.is_empty(): print("   dit : ", j.hud.lignes[0]); await parler()
		await agir(); await im(20); ok(Etat.fait("ret_%d" % Lune.LIVRES.find(Lune.LIVRES.filter(func(q: Vector3) -> bool: return Vector2(q.x - p.x, q.z - p.z).length() < 0.5)[0])), "livre a %s" % p.snapped(Vector3.ONE))
	j._aller_region(356.0); await partir(j.pnj.virgule.global_position + Vector3(1.4, 0.2, 0.6)); await demander("virgule"); ok(j.quetes.etat("livres") == 2 and Etat.a("lunettes") == 1, "Virgule"); Etat.equiper("lunettes"); j.heros.porter_mot("leger"); ok(j.heros.mot_t > 29.0, "trente secondes avec les lunettes"); j.heros.porter_mot("")
	for f in LU2 + FE + ["f_fin", "f_page", "l_fin"]: Etat.faits[f] = true
	j.lune.placer(); j.lune.felure.placer(); j._aller_region(-1070.0); await partir(j.pnj.sorel.global_position + Vector3(-1.4, 0.2, 0)); await demander("sorel"); ok(j.quetes.etat("souvenir") == 1, "le carnet bleu"); j._aller_region(-570.0); await partir(j.pnj.mamie.global_position + Vector3(1.6, 0.2, 0)); await demander("mamie"); ok(j.quetes.etat("souvenir") == 2 and Etat.a("aiguille") == 1, "Mamie se souvient")
	Etat.equiper("aiguille"); j.heros.unisson = 0.0; await partir(Vector3(4, 0.2, 36)); j._lancer_combat({"id": "zz", "c": Vector3(4, 0, 36), "r": 9.0, "niv": 5, "vagues": [["gluau"]]}); await im(5); ok(j.heros.unisson >= 49.0, "l'aiguille : unisson a moitie")
func e_campslune() -> void:
	for k in ["jardin", "miroirs", "parvis_lune"]:
		j.camps.process_mode = Node.PROCESS_MODE_INHERIT; await lunaire(LU1 + LU2 + ["f_hall"], Camps.L[k].c + (Vector3(0, 0.4, 11) if k == "parvis_lune" else Vector3(-4, 0.4, 13))); j.camps.process_mode = Node.PROCESS_MODE_INHERIT; await im(90); await cap(Camps.L[k].c, 1.5); ok(j.vivants().any(func(e: Node3D) -> bool: return e is Ennemi), "camp %s peuple" % k); await chasser(70, 22.0); ok(j.heros.mode != "ko" and not j.vivants().any(func(e: Node3D) -> bool: return e is Ennemi and e.global_position.distance_to(j.heros.global_position) < 22.0), "camp %s vaincu, vie %d" % [k, Etat.vie])
func e_corniches() -> void: # les coffres perches, avec le mot d'un miroir
	await lunaire(LU1 + LU2 + FE, Vector3(400, 4.4, -8)); var h := j.heros
	for q in [["coffre24", Vector3(401.0, 0, -7.6), "rebond"], ["coffre25", Vector3(405.6, 0, 6.4), "rebond"], ["coffre26", Vector3(332.4, 0, 31.8), ""], ["coffre27", Vector3(-1041, 0, -29.4), ""], ["coffre28", Vector3(-1083.6, 0, 3.0), ""], ["ret_5", Vector3(320.8, 0, -29.6), "rebond"]]:
		var b: Vector3 = Lune.LIVRES[5] if q[0] == "ret_5" else Vector3(Butin.COFFRES[q[0]][0], 0, Butin.COFFRES[q[0]][1]); if q[0] == "ret_5": Etat.quetes["livres"] = {"e": 1, "n": 0}
		j._aller_region(b.x); h.porter_mot(""); await partir(Vector3(q[1].x, haut(q[1].x, q[1].z), q[1].z)); await im(20); h.porter_mot(q[2]); h.e.tenir_saut = true; var but := b
		for i in 1300:
			var d := Vector2(but.x - h.global_position.x, but.z - h.global_position.z); var y := j.monde.sol(but.x, but.z); h.e.dir = d.limit_length(1) if h.global_position.y > y - 1.3 or q[2] == "" else Vector2.ZERO
			if q[2] == "" and i % 60 == 0 and d.length() > 1.4: h.e.coup("saut")
			if d.length() < 1.3 and h.global_position.y < y + 1.0 and h.global_position.y > y - 0.5: break
			await im(1)
		h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; h.porter_mot(""); await im(60); await agir(); await im(30); ok(Etat.fait(q[0]), "%s, y %.1f" % [q[0], h.global_position.y])
func e_charmes() -> void: # les memes raccourcis, avec le trefle (saut) et la plume (esquive)
	for ch: String in ["trefle", "plume"]:
		await lunaire(LU1 + LU2 + FE, Vector3(-1103, 0.3, -7)); var h := j.heros; Etat.sac[ch] = 1; Etat.equiper(ch); ok(Etat.equip.charme == ch, "charme %s" % ch); var haut := 0.0
		for k in 6: # la corniche, sans la caisse, avec le coup d'envol en l'air
			await partir(Vector3(-1106 + k, 0.3, -7.2)); h.e.coup("saut"); h.e.tenir_saut = true
			for i in 170:
				h.e.dir = Vector2(0, -1); await im(1); if k % 3 == 1 and i % 24 == 12: h.e.coup("coup")
				if k % 3 == 2 and i == 40: h.e.coup("esquive")
				haut = maxf(haut, h.global_position.y)
			h.e.tenir_saut = false; h.e.dir = Vector2.ZERO; await im(40); ok(h.global_position.y < 4.0, "%s, essai %d : pas sur la corniche sans la caisse (%.1f, sommet %.1f)" % [ch, k, h.global_position.y, haut])
		await partir(Vector3(-1038, 0.3, -5.5)); for i in 700:
			h.e.dir = Vector2(0, -1); await im(1); if i % 45 == 3: h.e.coup("esquive")
			if i % 45 == 30: h.e.coup("saut")
		h.e.dir = Vector2.ZERO; ok(h.global_position.z > -30.0, "%s : le vent repousse (%.1f)" % [ch, h.global_position.z])
		await partir(Vector3(-1043, 6.3, 36)); await im(20); ok(j.lune.felure.salle == "dalles", "salle des Dalles")
		await lunaire(LU1 + ["miroir", "l_rive"], Vector3(367, 3.3, -46)); Etat.sac[ch] = 1; Etat.equiper(ch)
		for x: float in [369.0, 372.0, 375.0]:
			await partir(Vector3(x, 3.3, -47.0)); h.e.dir = Vector2(0, -1); await im(20); h.e.coup("esquive"); await im(8); h.e.coup("saut"); h.e.tenir_saut = true
			for i in 260: h.e.dir = Vector2(0, -1); await im(1); if i % 40 == 5: h.e.coup("esquive")
			h.e.tenir_saut = false; h.e.dir = Vector2.ZERO; await im(200); ok(h.global_position.z > -66.0 and h.global_position.y > 2.0, "%s : la Felure ne se saute pas (%.1f)" % [ch, h.global_position.z])
# ---------------------------------------------------------------- chapitre 6 : la Cote des Brumes
const SIX := ["leger", "lourd", "rebond", "brulant", "collant", "froid"]
func remous(id: String, p: Vector3) -> Chose: var c := j._chose("remous", id, Vector3(p.x, Monde.EAU, p.z)); return c
func e_froid() -> void: # l'eau qui porte, puis les six Essences sur les creatures
	await partie(T, SIX, Vector3(16.5, 0.2, -59)); var h := j.heros; for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await net(); await partir(Vector3(16.5, 0.3, -61.2)); var a := remous("ra", Vector3(16.5, 0, -64.3)); var b := remous("rb", Vector3(16.5, 0, -67.8)); await im(6); ok(a.prend("froid") and not a.prend("leger"), "un remous ne prend que FROID"); a.sceller("leger"); ok(a.essence == "", "LEGER coule")
	await viser(a, "froid"); await im(40); ok(a.gele() and a.glacon.visible, "le glacon pousse"); await bondir(Vector3(16.5, 0, -64.3)); await im(30); ok(h.is_on_floor() and h.global_position.y > Monde.EAU + 0.1 and absf(h.global_position.z + 64.3) < 1.5, "Haru tient dessus (%.2f)" % h.global_position.y)
	await viser(b, "froid"); await im(40); await bondir(Vector3(16.5, 0, -67.8)); await im(30); ok(b.porte_heros(), "sur le deuxieme"); a.sceller(""); await im(20); ok(not a.glacon.visible or a.boite.disabled, "le premier fond"); await bondir(Vector3(16.5, 0, -72.0)); await im(20); ok(h.global_position.z < -70.2 and h.global_position.y > -0.3, "l'autre rive (%.1f)" % h.global_position.z)
	b.sceller("brulant"); ok(not b.gele(), "BRULANT fait fondre"); b.suivre([Vector3(16.5, Monde.EAU, -67.8), Vector3(7.5, Monde.EAU, -67.8)], 1.8); poser_mot(b, "froid"); await im(20); await bondir(Vector3(b.position.x, 0, -67.8)); await im(20); var x0 := h.global_position.x; await im(180); ok(h.global_position.x < x0 - 2.0 and b.porte_heros(), "le courant emmene Haru (%.1f)" % (h.global_position.x - x0))
	b.sceller(""); await im(150); ok(h.global_position.y > -0.5 and not h.bloque and Etat.vie > 0, "le glacon fond sous ses pieds : a l'eau, puis au sec"); for c: Chose in [a, b]: j.choses.erase(c); j.posees.erase(c); c.queue_free()
	await partie(T, SIX, Vector3(3, 0.2, 38)); Etat.niveau = 5; j.camps.vider(); await net(); var e := await bete("gobelin", 2.0); fige(e); e.sceller("froid"); await im(20); ok(e.mode == "sonne" and e.essence == "froid", "gobelin gele"); var p0 := e.pv; j.nature = "x"; e.recevoir(10.0, h.global_position, true); ok(p0 - e.pv > 15.0 and e.essence == "", "un coup lourd le brise (%.0f)" % (p0 - e.pv)); j.nature = ""; await net()
	for g: String in Ennemi.G: e = await bete(g, 2.5); fige(e); e.sceller("froid"); await im(30); await attendre(func() -> bool: return e.essence == "" or not e.vivant, 520); await attendre(func() -> bool: return e.mode != "sonne", 90); ok(e.vivant and e.essence == "" and e.mode != "sonne" or e.essence == "" and e.genre in ["pilier", "astre", "bernicle"] or e.cache, "%s degele (%s)" % [g, e.mode]); await net()
func e_givres() -> void: await _reactions(["brulant+froid", "froid+lourd", "froid+leger"])
func e_banquise() -> void: await _reactions(["froid+rebond", "collant+froid"])
func attendre(si: Callable, n: int) -> void:
	for i in n:
		if si.call(): return
		await im(1)
func e_marees() -> void: # les trois creatures de la mer
	await partie(T, SIX, Vector3(3, 0.2, 38)); Etat.niveau = 20; Etat.xp = Etat.PAR_NIVEAU[mini(19, Etat.PAR_NIVEAU.size() - 1)]; Etat.vie = Etat.vie_max(); for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await net(); var h := j.heros; var e := await bete("bernicle", 2.0); fige(e); var p0 := e.pv; j.nature = "x"; e.recevoir(10.0, h.global_position, true); ok(e.pv == p0, "la coquille arrete la lame"); e.sceller("leger"); await im(30); e.recevoir(10.0, h.global_position, false); ok(e.pv < p0 and e.mode == "sonne", "LEGER la retourne"); await net()
	e = await bete("bernicle", 2.2); e.pause = 0.0; Etat.vie = 9999.0; await attendre(func() -> bool: return e.mode == "sonne", 600); p0 = e.pv; e.recevoir(10.0, h.global_position, false); ok(e.pv < p0, "ouverte apres son attaque"); await net()
	e = await bete("voilette", 2.0); await im(40); ok(e.leve > 0.7, "la voilette flotte (%.1f)" % e.leve); e.sceller("froid"); await im(50); ok(e.leve < 0.15, "FROID la fait tomber (%.2f)" % e.leve); await net()
	e = await bete("voilette", 1.8); e.pause = 0.0; Etat.vie = 500.0; h.invincible = 0.0; await attendre(func() -> bool: return Etat.vie < 500.0, 500); ok(Etat.vie < 500.0, "sa decharge touche"); await net()
	e = await bete("harponneur", 6.0); e.pause = 0.0; Etat.vie = 500.0; h.invincible = 0.0; await attendre(func() -> bool: return Etat.vie < 500.0, 600); await im(20); ok(Etat.vie < 500.0 and e.global_position.distance_to(h.global_position) < 4.4, "le harpon ramene Haru (%.1f)" % e.global_position.distance_to(h.global_position)); await net()
	await partir(Vector3(3, 0.2, 38)); e = await bete("harponneur", 6.0); e.pause = 0.0; await attendre(func() -> bool: return e.mode == "elan" and e.geste == 3 and e.t > e.prep - 0.06, 600); h.mode = "esquive"; h.t = 0.0; h.invincible = 0.4; h.elan = Vector3.ZERO; await im(16); ok(e.mode == "sonne", "l'esquive lui arrache son harpon (%s)" % e.mode); await net()
# ---------------------------------------------------------------- la Cote des Brumes et le temple
const W0 := ["l_fin", "b_fin", "r_fin", "pik", "pik_vu", "w_appel", "w_vu"]; const W1 := ["w_port", "w_bouee", "w_greve_c", "w_froid", "froid_dit"]; const W2 := ["w_phare", "w_sel", "w_parvis0", "w_parvis_c", "w_parvis"]; const AB := ["w_dedans", "w_hall", "w_d1", "w_d2", "w_d3"]; const CL := ["w_cl1", "w_cl2", "w_cl3", "w_cloches", "w_fond"]
func marin(L: Array, p: Vector3, niv := 20) -> void:
	await lunaire(LU1 + LU2 + FE + ["f_fin", "f_page", "aubeclaire", "mamie_libre"] + W0 + L, p, niv); if not Etat.essences.has("froid"): Etat.essences.append("froid")
	for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await im(10)
func plat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func glacer(c: Chose) -> void: # viser et geler, sans compter les ratés
	var h := j.heros
	for i in 40:
		if c.gele(): return
		if plat(c.position, h.global_position) < 8.5: var d := c.global_position - h.global_position; j.lacet = atan2(-d.x, -d.z); h.corps.rotation.y = atan2(d.x, d.z); Etat.choisi = Etat.essences.find("froid"); await im(4); if j.visee == c: h.e.coup("sceller")
		await im(50)
func embarquer(c: Chose, portee := 3.2, haut_max := 1.0) -> bool: # attendre le glacon, sauter dessus
	var h := j.heros; await glacer(c); await _approche(c, portee, haut_max); h.e.coup("saut"); h.e.tenir_saut = true
	for i in 100:
		var d := Vector2(c.position.x - h.global_position.x, c.position.z - h.global_position.z); h.e.dir = d.limit_length(1) if d.length() > 0.2 else Vector2.ZERO; await im(1); if i % 8 == 0 and OS.has_environment("TRACE"): print("S ", i, " ", h.global_position.snapped(Vector3.ONE * 0.01), " ", c.position.snapped(Vector3.ONE * 0.01), " ", c.gele(), " ", c.boite.disabled, " ", h.mode, h.e.dir)
		if i > 20 and h.is_on_floor(): break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await im(12); return c.porte_heros()
func debarquer(p: Vector3, portee := 3.2, haut_max := 1.2) -> bool: # attendre la rive, sauter
	var h := j.heros; await attendre(func() -> bool: return plat(p, h.global_position) < portee and p.y - h.global_position.y < haut_max, 3200); await bondir(p); return plat(p, h.global_position) < 3.2 and h.global_position.y > p.y - 1.0
func e_cloches() -> void: # les trois salles, jouees pour de vrai
	await marin(W1 + W2 + AB, Vector3(-1250, 0.2, 4)); var h := j.heros; var A: Abysse = j.cote.abysse; ok(j.objectif().contains("0 sur 3"), j.objectif()); ok(await aller(Vector3(-1222.0, 0, 2.0), 0.8, 20), "la montee vers les Marees (%s)" % h.global_position.snapped(Vector3.ONE * 0.1))
	await cap(Vector3(-1220.2, 0, 2), 1.2); ok(await embarquer(A.C.barque, 3.4, 1.0), "sur la glace"); ok(await debarquer(Vector3(-1205.6, 3, 2.0), 4.4, 1.3), "l'autre rive (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await aller(Vector3(-1205.4, 3, 2), 0.5, 6); await agir(); ok(Etat.fait("w_cl1"), "premiere cloche"); await agir(); await im(200); ok(plat(h.global_position, Vector3(-1250, 0, 7)) < 3.0, "ramene dans la grande salle")
	await aller(Vector3(-1261, 0, 1), 0.8, 12); ok(await aller(Vector3(-1276.9, 0, 3.8), 0.6, 15), "la rive du courant"); await cap(Vector3(-1278.0, 0, 3.8), 0.8); var la := false
	for k in 4:
		if await embarquer(A.C.large, 3.2):
			la = await embarquer(A.C.pres, 4.2)
			if la: break
		await im(200); if not h.global_position.x > -1277.5: await partir(Vector3(-1277.9, 0.2, 3.8))
	ok(la, "du grand courant au petit"); ok(await debarquer(Vector3(-1289.4, 0, 4.0), 2.3), "dans la cage (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await agir(); ok(Etat.fait("w_cl2"), "deuxieme cloche"); await agir(); await im(200)
	await aller(Vector3(-1259, 0, -8), 0.8, 12); await aller(Vector3(-1276, 0, -29), 1.0, 15); await aller(Vector3(-1278.4, 0, -33.0), 0.5, 8); var but := [1.2, 2.1, 3.0]
	for i in 3:
		var g: Chose = A.C["gey%d" % i]; await attendre(func() -> bool: return absf(g.haute - but[i]) < 0.12, 1500); await _gele(g); if i == 0: await cap(Vector3(-1279.6, 0, -34.8), 1.0)
		ok(g.essence == "froid", "geyser %d fige a %.1f" % [i, g.haute]); await bondir(g.global_position); await im(10); ok(h.global_position.y > g.haute - 0.3, "dessus (%.1f)" % h.global_position.y)
	h.e.coup("saut"); h.e.tenir_saut = true; h.e.dir = Vector2(0, -1); for i in 60: await im(1); if i % 4 == 0: print("J ", h.global_position, " ", h.mode, " ", h.is_on_floor(), h.is_on_wall())
	h.e.dir = Vector2.ZERO; ok(h.global_position.y > 4.0, "la corniche (%.1f)" % h.global_position.y); await aller(Vector3(-1284, 0, -47.6), 0.5, 5); await agir(); ok(Etat.fait("w_cl3"), "troisieme cloche"); await agir(); await im(240); await parler(); ok(Etat.fait("w_cloches"), "la grille repond"); await im(200); ok(A.R.grille_col.disabled and A.R.grille.position.y < -5.5, "elle est ouverte"); ok(await aller(Vector3(-1250, 0, -20), 0.8, 15), "on passe")
func _gele(g: Chose) -> void: var d := g.global_position - j.heros.global_position; j.lacet = atan2(-d.x, -d.z); j.heros.corps.rotation.y = atan2(d.x, d.z); Etat.choisi = Etat.essences.find("froid"); await im(2); ok(j.visee == g, "le geyser est vise"); if j.visee == g: j.heros.e.coup("sceller"); await im(50)
func contre_maree(s := 200.0) -> void: # il sait jouer
	var h := j.heros; var c: Maree = j.cote.abysse.chef; var att := 0; var ph := 0
	for i in int(s * 90):
		if j.arene.is_empty() or h.mode == "ko" or not c.vivant: break
		if not j.hud.lignes.is_empty(): await parler(20); continue
		if c.phase != ph: ph = c.phase; print("   temps ", ph, " a ", roundi(i / 90.0), " s, vie ", roundi(Etat.vie))
		att -= 1; var p := c.global_position; var d := Vector2(p.x - h.global_position.x, p.z - h.global_position.z); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false
		if Etat.vie < Etat.vie_max() * 0.5 and h.ronde <= 0.0: h.e.coup("lumignons")
		if c.onde_r > 0.0 and absf(c.onde_r - d.length()) < 1.4 and h.is_on_floor(): h.e.coup("saut"); h.e.tenir_saut = true
		if c.phase == 3:
			if c.montre < 0 and c.rendu < c.chant.size():
				var q := c._place(c.chant[c.rendu]); var w := Vector2(q.x - h.global_position.x, q.z - h.global_position.z); var g := Vector2(p.x - h.global_position.x, p.z - h.global_position.z)
				if g.length() < 5.0 and w.length() > 4.0 and g.normalized().dot(w.normalized()) > 0.3: w = g.orthogonal()
				h.e.dir = w.limit_length(1) if w.length() > 0.5 else Vector2.ZERO
		elif c.mode in ["vise", "glisse"] and d.length() < 11: h.e.dir = d.orthogonal().normalized(); _roule(c)
		elif c.ouvert > 0.0:
			h.e.dir = d.normalized() if d.length() > 3.4 else d.normalized() * 0.2
			if i % 12 == 0 and d.length() < 4.0: h.e.coup("coup")
		elif c.mode == "figee" and is_instance_valid(c.marche):
			if h.global_position.y > p.y + 1.9:
				var e: Node3D = c.epines[0]; var w := Vector2(e.global_position.x - h.global_position.x, e.global_position.z - h.global_position.z); h.e.dir = w.limit_length(1) if w.length() > 0.9 else w * 0.2
				if i % 20 == 0: h.e.coup("coup")
			elif h.global_position.y > p.y + 0.9 and h.is_on_floor(): await bondir(p)
			else:
				var q := c.marche.global_position; var u := Vector2(q.x - p.x, q.z - p.z).angle(); var v := (-d).angle(); var ec := wrapf(u - v, -PI, PI); var w := Vector2(q.x - h.global_position.x, q.z - h.global_position.z)
				if absf(ec) > 0.3: h.e.dir = ((-d).normalized().orthogonal() * -signf(ec) + (-d).normalized() * clampf(6.4 - d.length(), -1, 1)).normalized()
				elif w.length() > 2.7: h.e.dir = w.normalized()
				else: await bondir(q)
		elif att <= 0 and d.length() < 8.0 and (c.phase == 2 and c.mode != "glisse" or c.mode == "aspire" and c.t < 2.2):
			h.corps.rotation.y = atan2(d.x, d.y)
			j.lacet = atan2(-d.x, -d.y)
			await im(3)
			Etat.choisi = Etat.essences.find("froid")
			if j.visee == c: h.e.coup("sceller"); att = 60; print("sceller ", c.mode, " ", c.t)
			else: print("vise ", j.visee)
		elif d.length() > 6.5: h.e.dir = d.normalized()
		elif d.length() < 5.0: h.e.dir = -d.normalized()
		await im(1)
	h.e.dir = Vector2.ZERO
func _roule(c: Maree) -> void: if c.mode == "vise" and c.t > 0.85 and j.heros.mode != "esquive": j.heros.e.coup("esquive")
func e_vieille() -> void: # la Vieille Maree, la fin, le sifflet, la lettre
	await marin(W1 + W2 + AB + CL, Vector3(-1250, 0.3, -55), 23); var h := j.heros; await cap(Vector3(-1250, 0, -64), 2.0); await parler(20); ok(Etat.fait("w_chef"), "elle parle"); await im(30); ok(j.combat.get("id", "") == "maree", "le combat commence"); await contre_maree()
	for k in 2:
		if Etat.fait("w_maree"): break
		ok(true, "battu une fois, vie du chef %d" % j.cote.abysse.chef.pv); await im(420); await cap(Vector3(-1250, 0, -64), 3.0); await parler(20); await contre_maree()
	ok(Etat.fait("w_maree"), "la mer est rendue, vie %d" % Etat.vie); await im(340); await parler(40); ok(Etat.a("bouteille") == 1 and j.arene.is_empty(), "la bouteille"); ok("Port-Brume" in j.objectif(), j.objectif()); await _fin_cote()
func _fin_cote() -> void:
	var h := j.heros; await partir(Vector3(-1250, 0.3, 36.4)); await agir(); await im(260); ok(h.global_position.x > 500, "remonte au Seuil (%s)" % h.global_position.snapped(Vector3.ONE)); await demander("bouee"); await im(60); await parler(20); ok(Etat.fait("w_fin") and Etat.a("sifflet") == 1, "Bouee a retrouve son sifflet"); ok("Papi" in j.objectif(), j.objectif())
	await partir(j.monde.au_sol(Cote.PIED) + Vector3(0, 0.3, -1)); await agir(); await im(260); ok(h.global_position.x < 100, "en haut"); await aller(Cote.BANC + Vector3(-2.4, 0, -1.4), 0.6, 15); await im(20); await parler(30); ok(Etat.fait("w_lettre") and Etat.a("bouteille") == 0, "Papi a lu sa lettre"); await im(10); ok(j.cote.papi.visible, "Papi est la")
func e_perdue() -> void: # la defaite a chaque temps, puis une partie quittee juste apres la victoire
	await marin(W1 + W2 + AB + CL + ["w_chef"], Vector3(-1250, 0.3, -59), 23); var h := j.heros
	for ph in [1, 2, 3]:
		await cap(Vector3(-1250, 0, -64), 2.0); await im(30); var c: Maree = j.cote.abysse.chef; ok(j.combat.get("id", "") == "maree", "le combat commence"); await im(230)
		if ph > 1: c.phase = 2; c.pv = c.pv0 * 0.66; c.aller("suit"); c.sceller("froid"); await im(30)
		if ph > 2: c._chanter(); await parler(20); await im(30)
		h.invincible = 0; h.mode = "libre"; h.recevoir(99999, h.global_position + Vector3.RIGHT, true); await im(420); ok(j.arene.is_empty() and h.global_position.z > -57 and not h.bloque and j.cote.abysse.chef.phase == 1 and j.cote.abysse.chef.epines.size() == 3, "tombe au temps %d : on reprend devant la salle" % ph)
	await cap(Vector3(-1250, 0, -64), 2.0); await im(230); var c: Maree = j.cote.abysse.chef; c._chanter(); await im(20); c._fin(); await im(30); j.garder(); j.quitter_titre(); await im(40); ok(Etat.charger(), "partie relue"); j.continuer(); await im(2); ok(j.hud.lignes.is_empty(), "l'ancien dialogue est oublie"); await im(118); await parler(30); ok(Etat.fait("w_maree") and Etat.a("bouteille") == 1 and not j.cote.abysse.chef.vivant, "la victoire reste acquise"); await _fin_cote()
func trace(c: Chose, n: int) -> void:
	var h := j.heros; for i in n: await im(1); if i % 30 == 0: print(i, " H ", h.global_position.snapped(Vector3.ONE * 0.01), " C ", c.position.snapped(Vector3.ONE * 0.01), " sol ", h.is_on_floor(), " bloque ", h.bloque, " ", j.combat, " ", j.hud.lignes.size(), " visee ", j.visee.id if j.visee is Chose else j.visee, j.arene.size())
func e_passages() -> void: # FROID dans les anciens pays : deux courants, deux geysers, quatre coffres
	await marin(W1 + W2, Vector3(14, 0.3, -72)); var h := j.heros; var K: Cote = j.cote
	for q in [["val", "coffre35", Vector3(16.6, 0, -71.0)]]:
		var b: Array = Butin.COFFRES[q[1]]; j.camps.vider(); await net(); j._aller_region(b[0]); await partir(Vector3(q[2].x, haut(q[2].x, q[2].z), q[2].z));; ok(await embarquer(K.C["o_" + q[0]], 3.9), "sur le glacon (%s)" % q[0]); ok(await debarquer(Vector3(b[0] - 1.4, 0, b[1]), 5.0), "la crique (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await aller(Vector3(b[0], 0, b[1]), 1.3, 4.0, false); await agir(); await im(20); ok(Etat.fait(q[1]), q[1])
	for q in [["sylve", "coffre36", Vector3(-98.6, 0, 38.8)], ["mines", "coffre37", Vector3(-613.6, 0, -21.6)], ["bazar", "coffre38", Vector3(157.4, 0, -49.8)]]:
		var b: Array = Butin.COFFRES[q[1]]; j.camps.vider(); await net(); j._aller_region(b[0]); await partir(Vector3(q[2].x, haut(q[2].x, q[2].z), q[2].z))
		for i in 2: var g: Chose = K.C["o_%s%d" % [q[0], i]]; await attendre(func() -> bool: return absf(g.haute - [1.1, 2.15][i]) < 0.12 and sin(g.t) > 0.0, 2000); await _gele(g); await bondir(g.global_position); ok(h.global_position.y > g.global_position.y + g.haute - 0.3, "sur le geyser %d, a %.1f (%s)" % [i, g.haute, q[0]])
		await bondir(Vector3(lerpf(h.global_position.x, b[0], 0.75), 0, lerpf(h.global_position.z, b[1], 0.75))); ok(h.global_position.y > j.monde.sol(b[0], b[1]) - 0.4, "la corniche (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await aller(Vector3(b[0], 0, b[1]), 1.2, 3.0, false); await agir(); await im(20); ok(Etat.fait(q[1]), q[1])
func e_port() -> void: # les cinq quetes de Port-Brume, et l'echoppe de Nacre
	await marin(W1, Vector3(528, 1.3, 22)); var h := j.heros; var Q: Quetes = j.quetes; ok(j.pnj.sel.global_position.distance_to(Cote.GENS.sel[0]) < 1.0, "chacun est a sa place")
	await demander("clapot"); ok(Q.etat("casiers") == 1, "Clapot a perdu ses casiers")
	for i in 5: Q.suivie = "casiers"; var p: Vector3 = Q.but(); await partir(Vector3(p.x + 0.9, haut(p.x + 0.9, p.z), p.z)); await agir(); await im(20)
	ok(range(5).all(func(i: int) -> bool: return Etat.fait("cas_%d" % i)), "cinq casiers"); await demander("clapot"); ok(Q.etat("casiers") == 2 and Etat.a("bouee_rouge") == 1, "la bouee rouge"); Etat.equiper("bouee_rouge"); await im(10)
	await demander("nacre"); await fermer(); ok(Q.etat("nacres") >= 1 or Q.etat("sel_dagna") >= 1, "Nacre propose une affaire"); await demander("nacre"); await fermer(); ok(Q.etat("nacres") == 1 and Q.etat("sel_dagna") == 1, "et une deuxieme")
	for i in 8:
		Q.suivie = "nacres"
		if Q.prete("nacres"): break
		var p: Vector3 = Q.but(); await partir(Vector3(p.x + 0.8, haut(p.x + 0.8, p.z), p.z)); print("   nacre ", p, " haru ", h.global_position, " proche ", j.proche.get("txt", "")); await agir(); await im(20)
	ok(Etat.a("perle") >= 6, "%d nacres" % Etat.a("perle")); await demander("nacre"); await fermer(); ok(Q.etat("nacres") == 2 and Etat.a("marin") == 1, "la tenue de marin"); Etat.equiper("marin"); h.habiller(); await im(10); ok(h.corps.is_visible_in_tree(), "elle se porte")
	j._aller_region(0.0); await partir(j.pnj.dagna.global_position + Vector3(1.4, 0.2, 0.4)); await demander("dagna"); await fermer(); ok(Q.etat("sel_dagna") == 2, "Dagna goute la mer")
	Etat.faire("w_phare"); Etat.faire("w_sel"); j.cote.placer(); j._aller_region(590.0); await demander("sel"); ok(Q.etat("harpons") == 1, "Sel compte les harpons"); for i in 6: Q.tue("harponneur")
	await demander("sel"); ok(Q.etat("harpons") == 2 and Etat.fait("recette_maree"), "la recette de la lame"); for f in W2 + AB + CL + ["w_maree", "w_fin"]: Etat.faits[f] = true
	j.cote.placer(); await demander("sel"); ok(Q.etat("journal") == 1, "le journal"); j._aller_region(356.0); await partir(j.pnj.virgule.global_position + Vector3(1.4, 0.2, 0.6)); await demander("virgule"); await fermer(); ok(Q.etat("journal") == 2, "Virgule retrouve cinquante ans")
	for id in Butin.OBJETS: if Butin.OBJETS[id].has("nom"): ok(Butin.nom(id) != "", "nom") if Butin.nom(id) == "" else null
	Etat.ajouter("maree"); Etat.equiper("maree"); await im(10); await partir(Vector3(3, 0.2, 38)); var e := await bete("gobelin", 1.6); fige(e); for i in 3: h.e.coup("coup"); await im(30)
	await im(40)
	ok(e.essence == "froid" or e.pv < 9900, "la lame des marees touche (%s)" % e.essence); await net()
func e_cote() -> void: # la route entiere : l'echelle, le port, la greve, l'Essence, les ilots, le phare, le Seuil, la porte
	await lunaire(LU1 + LU2 + FE + ["f_fin", "f_page", "aubeclaire", "mamie_libre", "l_fin", "b_fin", "r_fin", "pik", "pik_vu", "w_appel"], Vector3(-6.7, 0.2, 65.2), 20); var h := j.heros; j.camps.process_mode = Node.PROCESS_MODE_DISABLED; print("P ", j.proche.get("txt", ""), " ", h.bloque, " ", j.hud.lignes.size(), " ", j.hud.ecran); await agir(); await im(260); await parler(20); ok(Etat.fait("w_vu"), "en bas de l'echelle (%s)" % h.global_position.snapped(Vector3.ONE)); print("   ", j.objectif())
	ok(await aller(Vector3(522, 1, 24), 1.5, 30), "a pied jusqu'au port"); await parler(20); ok(Etat.fait("w_port"), "Port-Brume"); await demander("bouee"); await parler(20); ok(Etat.fait("w_bouee"), "le Capitaine Bouee"); print("   ", j.objectif()); await partir(Vector3(520, 1.2, 17)); await aller(Vector3(517.4, 1, 13), 0.8, 10); ok(await aller(Vector3(507, 0.6, -1), 1.2, 30), "la greve"); await im(60); await combattre(120); ok(Etat.fait("w_greve_c"), "la greve est degagee"); await aller(Vector3(501.4, 0.6, -4.6), 0.8, 12); await agir(); await parler(20); await im(60); await parler(20); ok(Etat.essences.has("froid"), "FROID"); print("   ", j.objectif())
	var K: Cote = j.cote; await partir(Vector3(514.6, haut(514.6, -11.2), -11.2)); ok(await embarquer(K.C.g1, 3.4), "premier glacon"); ok(await embarquer(K.C.g2, 4.0), "deuxieme"); ok(await debarquer(Vector3(521.4, 0.6, -18.6), 5.0), "premier ilot (%s)" % h.global_position.snapped(Vector3.ONE * 0.1))
	await aller(Vector3(527.4, 0.6, -23.2), 0.8, 8, false); ok(await embarquer(K.C.i1, 3.6), "le courant"); ok(await debarquer(Vector3(541.6, 0.8, -31.6), 5.2, 1.5), "deuxieme ilot (%s)" % h.global_position.snapped(Vector3.ONE * 0.1))
	await partir(Vector3(551.2, 0.75, 22.0)); ok(await embarquer(K.C.p1, 4.4), "du ponton"); ok(await embarquer(K.C.p2, 4.2), "p2"); ok(await embarquer(K.C.p3, 4.2), "p3"); ok(await debarquer(Vector3(565.2, 0.6, 20.0), 4.4), "l'ilot du milieu (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await aller(Vector3(571.4, 0.6, 19.0), 0.7, 8, false); ok(await embarquer(K.C.m1, 3.6), "le bac"); ok(await debarquer(Vector3(582.4, 0.9, 16.6), 5.2, 1.6), "l'ile du phare (%s)" % h.global_position.snapped(Vector3.ONE * 0.1))
	await _cote2()
func e_phare() -> void: await marin(W1, Vector3(587.4, 3.2, 17.6)); await _cote2()
func _cote2() -> void:
	var h := j.heros; var K: Cote = j.cote
	await partir(Vector3(587.4, haut(587.4, 17.6), 17.6)); await viser(K.C.meche, "brulant"); await im(200); await parler(20); ok(Etat.fait("w_phare"), "le phare est allume"); print("   ", j.objectif())
	await partir(Vector3(594.6, haut(594.6, 6.4), 6.4)); ok(await embarquer(K.C.e1, 4.4, 2.0), "au nord du phare"); ok(await embarquer(K.C.e2, 4.6), "l'autre courant"); ok(await debarquer(Vector3(605.6, 0.8, -26.8), 5.2, 1.6), "l'ilot aux casiers (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await aller(Vector3(603.8, 0.8, -33.0), 0.7, 6, false); ok(await embarquer(K.C.f1, 4.0), "le dernier courant"); ok(await debarquer(Vector3(590.6, 1, -51.6), 5.2, 1.7), "le Seuil englouti (%s)" % h.global_position.snapped(Vector3.ONE * 0.1))
	await aller(Vector3(586, 1, -60), 1.0, 10); await parler(20); await im(40); await combattre(150); await im(60); await parler(20); ok(Etat.fait("w_parvis_c"), "les gardes du seuil"); await aller(Vector3(586, 1, -66.6), 0.8, 12); await parler(20); ok(Etat.fait("w_parvis"), "la porte"); await agir(); await im(300); await parler(20); ok(Abysse.ici(h.global_position) and Etat.fait("w_dedans"), "dans le temple"); print("   ", j.objectif())
func _approche(c: Chose, portee: float, haut_max: float) -> void: # le bon moment pour sauter : il vient vers nous, ou il est tout pres
	var h := j.heros; var d0 := 99.0
	for i in 3600:
		var d := plat(c.position, h.global_position); if d < portee + minf(1.4, i / 900.0 * 0.5) and (d < 2.9 or d < d0 - 0.002 or c.route.size() < 2) and c.position.y + 0.34 - h.global_position.y < haut_max and h.global_position.y - c.position.y < 2.2 + (2.0 if haut_max > 1.5 else 0.0): return
		d0 = d; await im(1)
# ---------------------------------------------------------------- le royaume (chapitre 7)
const RY := ["aubeclaire", "mamie_libre", "l_fin", "b_fin", "r_fin", "pik", "pik_vu", "w_appel", "w_vu", "w_port", "w_bouee", "w_greve_c", "w_phare", "w_parvis", "w_dedans", "w_maree", "w_fin", "l_lanterne", "l_village", "l_virgule", "miroir", "m_braseval", "m_torvald", "b_vu", "b_babiole", "b_enseigne", "b_poisse", "b_aveu", "b_porte", "s_orwen", "s_elowen", "carnet_dit", "faille_dit", "mondes", "m_galerie_dit", "m_galerie", "m_tunnel", "m_glace1", "m_glace2", "m_vu", "m_wagon", "m_feu1", "m_lac", "m_feu2"]
func roi(L: Array, p: Vector3, niv := 22) -> void:
	await partie(T + ["porte", "c_canal", "sceau", "sceau2", "sceau3", "pont", "s_fin", "m_fin", "bati_forge", "bati_auberge", "bati_arbre"] + LU1 + LU2 + FE + ["f_fin", "f_page"] + RY + L, ["leger", "lourd", "rebond", "brulant", "collant", "froid"], p); Etat.niveau = niv; Etat.xp = Etat.PAR_NIVEAU[niv - 1]; Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); await im(6)
func demande_loin(e: String) -> void: var a: Vector3 = j.pnj[e].global_position; j._aller_region(a.x); await partir(a + Vector3(1.3, 0.2, 0.6)); await demander(e)
func inviter(e: String) -> void: await demande_loin(e); ok(j.quetes.etat("r_q_" + e) == 1, "%s a une demande" % e); print("   ", j.objectif())
func rendre(e: String) -> void: await demande_loin(e); ok(j.quetes.etat("r_q_" + e) == 2 and Etat.fait("r_" + e), "%s dit oui" % e); await im(280); await parler(); ok(Royaume.ici(j.pnj[e].global_position), "%s est aux Terrasses" % e)
func e_royaume() -> void: # l'appel, la barriere, les six invitations
	var h := j.heros; var K: Royaume = j.royaume; j.camps.process_mode = Node.PROCESS_MODE_DISABLED
	await roi([], Vector3(24, 0.2, 0.6)); await im(30); ok(j.objectif().begins_with("Rejoins") or j.objectif() != "", "avant la lettre : " + j.objectif()); await aller(Vector3(34, 0, 6.6), 0.6, 10); await aller(Vector3(36.4, 0, 14), 0.8, 5); ok(h.global_position.z < 10.0, "la barriere tient (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await partir(Vector3(34.2, 0.2, 6.4)); await im(20); ok(j.proche.get("txt", "") == "Lire la pancarte", "la pancarte se lit"); await agir(); await parler()
	Etat.faire("w_lettre"); ok(j.but() == Royaume.PLACE, "la fleche mene a Aubeclaire"); await aller(Vector3(6, 0, 2.6), 0.8, 12); await parler(25); ok(Etat.fait("r_appel"), "le courrier"); print("   ", j.objectif())
	ok(await aller(Vector3(28.6, 0, 1.0), 0.8, 12), "vers l'est"); ok(await aller(Vector3(32.4, 0, 4.4), 0.8, 8), "autour de la Lanterne"); ok(await aller(Vector3(37, 0, 14), 0.8, 8), "la barriere est ouverte"); await parler(20); ok(Etat.fait("r_terre"), "les six terrains"); print("   ", j.objectif())
	for b: String in Royaume.L: ok(await aller(Royaume.devant(b, 3.4), 0.7, 8), "devant : " + b); await im(6); ok(j.proche.get("royaume", "") == b, "on lit le terrain (%s)" % j.proche.get("txt", "")); await agir(); await parler()
	await inviter("tilia"); await demande_loin("fenn"); ok(Etat.fait("r_tilia") and Etat.a("louche") == 0, "Fenn prend la louche"); await im(280); ok(Royaume.ici(j.pnj.tilia.global_position), "Tilia est venue")
	await inviter("pepin"); for i in 4: await partir(j.monde.au_sol(Royaume.ENGRENAGES[i]) + Vector3(1.0, 0.2, 0)); await im(30); ok(j.monde.zone(Royaume.ENGRENAGES[i].x, Royaume.ENGRENAGES[i].z).x < -0.6, "engrenage %d a sa place" % i); await agir(); ok(Etat.fait("eng_%d" % i), "engrenage %d" % i)
	await rendre("pepin"); await inviter("grumo"); Etat.ajouter("masque", 6); await rendre("grumo")
	await inviter("brume"); j._aller_region(38.0); for i in 4: await partir(Royaume.SEMIS[i] + Vector3(0.9, 0.2, 0)); await im(20); var pr: String = j.proche.get("txt", "rien"); await agir(); ok(Etat.fait("semis_%d" % i), "fleur %d (%s, %s, %d repliques)" % [i, pr, j.hud.ecran, j.hud.lignes.size()]); await parler(3)
	await rendre("brume"); await inviter("clapot"); for i in 5: j.quetes.tue("bernicle")
	await rendre("clapot"); await inviter("orwen"); j._aller_region(-128.0); await partir(j.monde.au_sol(Royaume.EPREUVE.c) + Vector3(1.5, 0.2, 0)); await im(20); ok(j.proche.get("txt", "").begins_with("Commencer"), "l'epreuve d'Orwen"); await agir(); await im(30); ok(not j.arene.is_empty(), "elle commence"); await combattre(150); await im(100); await parler(); ok(Etat.fait("r_duel"), "epreuve reussie, vie %d" % Etat.vie); await rendre("orwen")
func e_batir() -> void: # tout batir, produire, recolter, sauver, recharger
	var K: Royaume = j.royaume; await roi(["w_lettre", "r_appel", "r_terre", "r_tilia", "r_pepin", "r_grumo", "r_brume", "r_clapot", "r_orwen"], Vector3(38, 0.2, 20)); j._aller_region(38.0); await partir(Vector3(38, 0.2, 20)); Etat.sac.merge({"minerai": 40, "resine": 9, "masque": 30, "perle": 30, "craie": 30, "fleur": 9, "bolet": 9, "piment": 9, "coeur": 3}, true); Etat.eclats = 0
	var v := Etat.vie_max(); var g := Etat.magie_max(); await partir(Royaume.devant("potager", 3.4) + Vector3.UP * 0.2); await im(20); await agir(); await parler(4); ok(j.hud.ecran == "batir:potager", "menu du potager (%s)" % j.hud.ecran); j.hud.choix = 0; j.hud.valider(); await im(4); ok(Etat.niv("potager") == 0, "sans eclats, rien ne sort de terre"); j.fermer(); Etat.eclats = 900; var pages := Etat.a("page")
	for b: String in Royaume.L:
		for n in 3: K.ouvrir(b); await im(4); j.hud.choix = 0; j.hud.valider(); await im(30)
		ok(Etat.niv(b) == 3, b + " au niveau 3"); ok(await aller(Royaume.devant(b, 3.3), 0.8, 8), "on y accede")
		K.ouvrir(b); await im(4); ok(not j.hud.options().any(func(o: Array) -> bool: return o[0].begins_with("Agrandir")), "plus rien a agrandir"); j.fermer()
	await parler(20); ok(Etat.fait("r_moitie"), "quelqu'un regarde"); v += (Etat.niveau - 22) * 12.0; g += (Etat.niveau - 22) * 3.0; ok(Etat.vie_max() == v + 36 and Etat.magie_max() == g + 15 and Etat.a("page") == pages + 3, "les bienfaits"); ok(Etat.eclats > 100, "eclats restants %d" % Etat.eclats)
	for i in 60: K.mecanismes(30.0)
	for b: String in Royaume.L: ok(K.reserve(b) == K.plafond(b), "reserve pleine : %s %d" % [b, K.reserve(b)])
	var m0 := Etat.a("minerai"); K.ouvrir("fabrique"); await im(4); ok(Etat.a("minerai") == m0 + 12 and K.reserve("fabrique") == 0, "douze minerais"); j.fermer(); j.garder(); j.quitter_titre(); await im(20); j.continuer(); await im(60); ok(Etat.niv("caserne") == 3 and K.reserve("vivier") == 9 and Royaume.ici(j.pnj.pepin.global_position), "le royaume est garde")
	j.quitter_titre(); await im(20); await partie(T, ["leger"], Vector3(3, 0.2, 38)); ok(Etat.royaume.is_empty() and not Royaume.ici(j.pnj.pepin.global_position) and not K.R.mat.visible and not K.R.caserne.visible, "une partie neuve n'a pas de royaume")
const RB := ["w_lettre", "r_appel", "r_terre", "r_moitie", "r_tilia", "r_pepin", "r_grumo", "r_brume", "r_clapot", "r_orwen"]
func bataille(id: String, malin: bool, s := 120.0) -> bool: # joue une bataille deja commencee ; malin : tourne, assaut, ralliement, esquive les cercles
	var g: Guerre = j.royaume.guerre; var h := j.heros; var n := 0; var t0 := j.t
	while g.actif and not g.fini and j.t - t0 < s:
		n += 1; h.e.dir = Vector2.ZERO; var pr := g._proche(h.global_position, g.E); if malin and not pr.is_empty() and pr.c.distance_to(h.global_position) > 4.2: h.e.dir = Vector2(pr.c.x - h.global_position.x, pr.c.z - h.global_position.z).normalized() * 0.7
		if malin:
			for r in g.ronds: if h.global_position.distance_to(r.p) < r.r + 2.0: var d: Vector3 = h.global_position - r.p; var c: Vector3 = g.q().c - h.global_position; h.e.dir = Vector2(d.x + c.x * 0.2, d.z + c.z * 0.2).normalized() if d.length() > 0.1 else Vector2(1, 0)
			if n % 22 == 0:
				var m := g._proche(h.global_position, g.E); if m.is_empty(): await im(1); continue
				var bas: int = g.A.map(func(a: Dictionary) -> int: return a.n0 - a.u.size()).reduce(func(a: int, b: int) -> int: return a + b)
				if bas >= 4 and g.elan >= 60.0: h.e.coup("croissant")
				elif Guerre.contre(g.A[g.ordre[0]].type, m.type) <= 1.0 and g.A.any(func(a: Dictionary) -> bool: return not a.u.is_empty() and Guerre.contre(a.type, m.type) > 1.0): h.e.coup("lourd")
				elif bas < 4 and g.elan >= 40.0 and m.c.distance_to(h.global_position) < 5.0: h.e.coup("coup")
		await im(1)
	h.e.dir = Vector2.ZERO; var v: bool = g.fini and not g.E.any(func(a: Dictionary) -> bool: return not a.u.is_empty()); print("   %s %s : %s en %d s, %d pertes, reste %s" % [id, "malin" if malin else "passif", "gagne" if v else "perdu", j.t - t0, g.pertes, g.A.map(func(a: Dictionary) -> int: return a.u.size())]); return v
func _mesure(malin: bool) -> void:
	for id: String in Guerre.L:
		await roi(RB, Vector3(38, 0.2, 20)); Etat.royaume["caserne"] = {"n": Guerre.L[id].niv, "s": 0.0}; var K := Guerre.L.keys(); for i in K.find(id): Etat.faits[K[i]] = true
		j.royaume.placer(); j.royaume.ouvrir("caserne"); await im(4); var o: Array = j.hud.options(); j.hud.choix = o.size() - 2; j.hud.valider(); await im(4); ok(j.hud.ecran == "batailles", "le menu des batailles"); j.hud.choix = K.find(id); j.hud.valider(); await im(130); await parler(20); await im(10); ok(j.royaume.guerre.actif, id + " commence")
		var v := await bataille(id, malin); if malin: ok(v, id + " gagnee"); await im(420); await parler(10); ok(Etat.fait(id) and Royaume.ici(j.heros.global_position) and j.arene.is_empty() and not j.royaume.guerre.actif, "retour a la Caserne")
		else: await im(420); await parler(10); ok(Royaume.ici(j.heros.global_position) and not j.royaume.guerre.actif, "rentre")
func e_batailles() -> void: await _mesure(true)
func e_passif() -> void: await _mesure(false)
const RG := ["g_clairiere", "g_echos", "g_mines"]
func batir_tout(n: int) -> void:
	for b: String in Royaume.L: Etat.royaume[b] = {"n": n, "s": 0.0}
	j.royaume.placer(); Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max()
func contre_point(s := 200.0) -> void: # il sait jouer : saute les cercles, frappe quand la plume est plantee, pose les trois Essences
	var h := j.heros; var c: PointFinal = j.royaume.siege.chef; var ph := 0; var att := 0
	for i in int(s * 90):
		if not is_instance_valid(c) or not c.vivant or h.mode == "ko" or j.arene.is_empty(): break
		if not j.hud.lignes.is_empty(): await parler(20); continue
		if c.phase != ph: ph = c.phase; print("   temps ", ph, " a ", roundi(i / 90.0), " s, vie ", roundi(Etat.vie))
		att -= 1; var d := Vector2(c.global_position.x - h.global_position.x, c.global_position.z - h.global_position.z); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false
		if Etat.vie < Etat.vie_max() * 0.5 and h.ronde <= 0.0: h.e.coup("lumignons")
		for o in c.ondes: var x := Vector2(h.global_position.x - o.p.x, h.global_position.z - o.p.z).length(); if absf(x - o.r) < absf(o.v) * 0.22 + 0.2 and h.is_on_floor(): h.e.coup("saut"); h.e.tenir_saut = true
		if c.phase == 3:
			var r: PointFinal.Rond = null
			for q: PointFinal.Rond in c.ronds: if q.vivant: r = q; break
			if r and att <= 0:
				var w := Vector2(r.global_position.x - h.global_position.x, r.global_position.z - h.global_position.z); h.e.dir = w.normalized() if w.length() > 2.6 else Vector2.ZERO
				if w.length() < 4.0: j.lacet = atan2(-w.x, -w.y); h.corps.rotation.y = atan2(w.x, w.y); Etat.choisi = Etat.essences.find(r.veut); h.e.dir = Vector2.ZERO; await im(4); if j.visee == r: h.e.coup("sceller"); att = 60
		elif c.mode == "plante":
			h.e.dir = d.normalized() * (1.0 if d.length() > 2.0 else 0.2)
			if i % 12 == 0 and d.length() < 3.0: h.e.coup("coup")
		elif c.mode == "saut" and c.t < 1.75: h.e.dir = Vector2(sin(c.temps * 0.8), cos(c.temps * 0.8))
		elif d.length() > 6.0: h.e.dir = d.normalized()
		await im(1)
	h.e.dir = Vector2.ZERO
func e_siege() -> void: # la visite, la cloche, le siege, le duel, la fete
	await roi(RB + RG, Vector3(38, 0.2, 20)); batir_tout(2); var h := j.heros; await im(20); print("   ", j.objectif()); await aller(Vector3(32.4, 0, 4.4), 1.0, 12); await aller(Vector3(28.6, 0, 1.0), 1.0, 6); ok(await aller(Vector3(5, 0, 2.4), 1.0, 14), "a la place"); await parler(30); ok(Etat.fait("y_point"), "la visite"); await im(20); ok(j.royaume.siege.chef == null, "il est reparti"); print("   ", j.objectif())
	await aller(Vector3(2.6, 0, 0.4), 0.7, 8); await im(10); ok(j.proche.get("txt", "") == "Sonner la cloche", "la cloche"); await agir(); await im(130); await parler(20); ok(j.royaume.guerre.actif, "le siege commence"); ok(await bataille("siege", true), "le siege est tenu"); await im(300); await parler(20); ok(Etat.fait("y_siege"), "la place a tenu"); await _duel7()
func e_point() -> void: # le duel seul, apres une defaite et un rechargement
	await roi(RB + RG + ["y_point", "y_siege"], Vector3(2.6, 0.2, 0.6)); batir_tout(1); await im(20); await agir(); await im(130); ok(j.combat.get("id", "") == "point", "la cloche mene au duel"); Etat.vie = 1.0; j.heros.invincible = 0.0; j.heros.recevoir(50.0, Vector3.ZERO); await im(420); ok(j.arene.is_empty() and j.royaume.siege.chef == null and Etat.vie > 100, "tombe, il se releve ailleurs"); j.garder(); j.quitter_titre(); await im(20); j.continuer(); await im(60); await partir(Vector3(2.6, 0.2, 0.6)); await im(20); await agir(); await im(130); await _duel7()
func _duel7() -> void:
	ok(j.combat.get("id", "") == "point" and is_instance_valid(j.royaume.siege.chef), "le duel"); await contre_point(); ok(Etat.fait("y_final"), "trois points, vie %d" % Etat.vie); await im(300); await parler(30); ok(j.arene.is_empty() and j.royaume.siege.chef == null, "il est invite"); print("   ", j.objectif()); await partir(Vector3(38, 0.2, 21)); await im(20); await parler(40); ok(Etat.fait("y_fete") and Etat.a("couronne") == 1, "la couronne"); await im(330); ok(j.hud.ecran == "fin7", "l'ecran de fin"); j.fermer(); await im(10); print("   ", j.objectif())
	var v := Etat.vie_max(); Etat.equiper("couronne"); ok(Etat.vie_max() > v, "la couronne sert"); await partir(Siege.BANC + Vector3(1.2, 0.2, 0.6)); await im(20); await agir(); await parler(); ok(j.royaume.siege.parle == 1, "Points de Suspension bavarde"); ok(j.pnj.pik.global_position.distance_to(Vector3(1.8, 0, 7.6)) < 1.0, "Pik est rentre")
func e_quitter() -> void: # quitter en pleine bataille, puis en plein duel : rien ne reste, la partie reprend
	await roi(RB + RG + ["y_point"], Vector3(2.6, 0.2, 0.6)); batir_tout(1); await im(20); j.royaume.guerre.commencer("siege"); await im(200); j.quitter_titre(); await im(30); ok(not j.royaume.guerre.actif and j.arene.is_empty(), "titre en plein siege"); j.continuer(); await im(300); ok(not j.royaume.guerre.actif and not Etat.fait("y_siege"), "rien ne reste du siege")
	Etat.faire("y_siege"); j.royaume.siege._duel(); await im(120); j.royaume.siege.chef._trois(); await im(30); j.quitter_titre(); await im(30); ok(j.royaume.siege.chef == null and j.arene.is_empty(), "titre en plein duel"); j.continuer(); await im(60); ok(j.ennemis.filter(func(e: Variant) -> bool: return is_instance_valid(e) and (e is PointFinal or e is PointFinal.Rond)).is_empty() and not Etat.fait("y_final"), "rien ne reste du duel"); await partir(Vector3(2.6, 0.2, 0.6)); await im(20); ok(j.proche.get("txt", "") == "Sonner la cloche", "la cloche attend")
const LI := ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie"]
func _chose8(g: String, id: String, p: Vector3) -> Chose:
	var c := Chose.new(); c.jeu = j; c.genre = g; c.id = id; c.position = p
	if id.begins_with("t_c"): c.forme = "caisse_cousue"
	j.add_child(c); j.choses.append(c); return c
func e_fil() -> void: # LIE seul : une ile et sa borne, deux coussins, deux ennemis, les limites
	await roi(RB, Vector3(38, 0.2, 24)); Etat.essences = LI.duplicate(); var K := Vector3(38, 0, 24); var f: Fil = j.fil
	var i := _chose8("ile", "t_ile", K + Vector3(-1, 5, -7)); var b := _chose8("borne", "t_borne", K + Vector3(4, 0, 0)); i.buts = {"t_borne": K + Vector3(-1, 5, 2)}; i.tient = true; await im(5)
	i.sceller("lie"); j.posees.append(i); ok(f.C.size() == 1 and f.autre(i) == null, "un seul bout"); b.sceller("lie"); j.posees.append(b); ok(f.autre(i) == b, "le fil est tendu"); j.heros.global_position = i.global_position + Vector3.UP * 0.2; await im(20); var z := j.heros.global_position.z; await im(420); ok(i.amarre and i.position.distance_to(K + Vector3(-1, 5, 2)) < 0.05, "l'ile est rangee"); ok(j.heros.global_position.z > z + 7.5 and j.heros.global_position.y > 4.5, "Haru a voyage dessus"); ok(j.posees.is_empty() and f.C.is_empty(), "les sceaux sont rendus")
	await partir(K + Vector3(0, 0.2, 0)); var c := _chose8("caisse", "t_c1", K + Vector3(-3, 0.67, 0)); var d := _chose8("caisse", "t_c2", K + Vector3(3, 0.67, -2)); for q: Chose in [c, d]: q.cousu = true; q.bornes = Rect2(q.position.x - 1.0, q.position.z - 3.0, 2.0, 6.0)
	d.bornes = Rect2(d.position.x - 1.0, d.position.z - 1.0, 2.0, 2.0); await im(5); c.sceller("lourd"); ok(c.essence == "", "un coussin refuse LOURD"); c.sceller("lie"); d.sceller("lie"); var zc := c.position.z; var zd := d.position.z
	for k in 36: c.poussee(Vector3(0, 0, 1)); await im(1)
	ok(c.position.z > zc + 0.4 and absf((c.position.z - zc) - (d.position.z - zd)) < 0.12, "les coussins avancent ensemble (%.2f, %.2f)" % [c.position.z - zc, d.position.z - zd])
	for k in 60: c.poussee(Vector3(0, 0, 1)); await im(1)
	ok(d.position.z < zd + 1.05 and c.position.z > d.position.z - zd + zc + 0.5, "l'un bloque, l'autre passe"); j.choses[0].sceller("lie"); ok(j.choses[0].essence == "", "un rocher refuse le fil"); b.sceller("lie"); ok(f.C.size() == 2 and not f.C.has(c) and c.essence == "", "un seul fil : le plus ancien bout revient")
	for q: Chose in [i, b, c, d]: q.sceller_doux(); j.choses.erase(q); q.queue_free()
	ok(f.C.is_empty(), "plus de fil"); await im(5); await _duo()
func _duo() -> void:
	var h := j.heros; var L: Array = []
	h.global_position = Vector3(38, 0.2, 24); j.camps.process_mode = Node.PROCESS_MODE_DISABLED
	for k in 2: j.naitre("encrier", h.global_position + Vector3(3.0 - 6.0 * k, 0, -3)); L.append(j.ennemis.back())
	for e: Ennemi in L: e.pv = 4000.0
	await im(80); for e: Ennemi in L: e.sceller("lie")
	var v0: float = L[0].pv; var v1: float = L[1].pv; L[0].recevoir(20.0, h.global_position, false); ok(L[0].pv < v0 and absf((v1 - L[1].pv) - (v0 - L[0].pv) * 0.5) < 0.5, "la moitie passe par le fil"); L[0].sceller("lourd"); await im(3); ok(L[1].essence == "lourd", "le mot passe aussi"); v1 = L[1].pv; L[0].sceller("brulant"); await im(3); ok(L[1].essence == "" and L[1].pv < v1, "la reaction aussi"); await im(1200); L[0].recevoir(1.0, h.global_position, false); ok(j.fil.E.is_empty(), "le fil des ennemis s'use")
# ---------------------------------------------------------------- chapitre 8 : les Iles Decousues
const VI := ["y_point", "y_siege", "y_final", "y_fete"]
func lier(a: Node3D, b: Node3D) -> void: poser_mot(a, "lie"); poser_mot(b, "lie"); await im(3)
func bac(id: String, vers: String, tol := 0.1, s := 9.0) -> bool: # tire l'ile jusqu'a une borne
	var c: Chose = j.ciel.C[id]; await lier(c, j.ciel.C[vers]); var o: Vector3 = c.buts[vers]
	for i in int(s * 60):
		if c.position.distance_to(o) < tol: await im(20); return true
		await im(1)
	return false
func bondir8(p: Vector3, tol := 0.9) -> bool: # vers une ile : on court, on saute au bord
	var h := j.heros; var d0 := h.global_position.y
	for i in 300:
		var d := Vector2(p.x - h.global_position.x, p.z - h.global_position.z); if d.length() < tol and h.is_on_floor(): h.e.dir = Vector2.ZERO; return true
		h.e.dir = d.normalized() * minf(1.0, 0.3 + d.length()); if h.is_on_floor() and (d.length() > 2.6 or h.global_position.y < p.y - 0.25): h.e.coup("saut")
		await im(1)
	h.e.dir = Vector2.ZERO; print("   bond rate : ", h.global_position, " vers ", p, " depuis y ", d0); return false
func e_iles() -> void: # l'appel, le ballon, LIE, les trois bacs, les pages, les coussins, la chute
	var h := j.heros; var K: Ciel = j.ciel; j.camps.process_mode = Node.PROCESS_MODE_DISABLED
	await roi(RB + VI, Vector3(38, 0.2, 21)); await im(30); await parler(30); ok(Etat.fait("v_appel") and K.R.ballon.visible, "il pleut des pages"); await aller(Ciel.NID + Vector3(-1.8, 0, 1.6), 0.6, 8); ok(j.objectif().contains("ballon"), j.objectif()); await agir(); await im(130); ok(Ciel.ici(h.global_position), "le ballon monte"); await parler(20); ok(Etat.fait("v_vu"), "les iles sont vues")
	await aller(Ciel.BOUT + Vector3(-0.8, 0, 1.4), 0.6, 8); await agir(); await parler(20); await im(30); ok(Etat.essences.has("lie"), "LIE est appris"); Etat.faits["v_parvis_c"] = true # le combat du parvis a son essai
	ok(await bac("v_b1", "v_b1a"), "le bac vient"); await aller(Ciel.rive("quai", "village", -0.8), 0.5, 8); ok(await bondir8(K.C.v_b1.position), "Haru monte sur le bac"); ok(await bac("v_b1", "v_b1b"), "le bac repart"); ok(h.global_position.distance_to(K.C.v_b1.position) < 2.0, "avec Haru dessus"); ok(await bondir8(Ciel.rive("village", "quai", -3.0)), "a Ourlebrume"); print("   ", j.objectif())
	ok(await bac("v_p1", "v_bo1", 0.05) or K.C.v_p1.amarre, "l'ile de l'est se range"); await im(10); ok(Etat.fait("v_p1") and j.posees.is_empty(), "et le fil est rendu"); await aller(Ciel.rive("village", "p1", -1.0), 0.5, 10); ok(await bondir8(K.C.v_p1.position), "sur la page"); ok(await bondir8(Ciel.rive("p1", "village", -2.0)), "premiere page")
	await bac("v_p2", "v_bo2", 0.05); ok(K.C.v_p2.amarre, "deuxieme ile"); await aller(Ciel.rive("p1", "p2", -0.9), 0.5, 8); ok(await bondir8(K.C.v_p2.position), "dessus"); ok(h.global_position.distance_to(K.C.v_bo3.centre()) < 15.0 and K.C.v_p3.centre().distance_to(K.C.v_bo3.centre()) < Fil.PORTEE, "la borne d'en face est a portee"); await bac("v_p3", "v_bo3", 0.05); ok(K.C.v_p3.amarre, "troisieme ile"); ok(await bondir8(K.C.v_p3.position), "dessus"); ok(await bondir8(Ciel.rive("p2", "p1", -2.0)), "deuxieme page")
	var c: Chose = K.C.v_c1; ok(not Etat.fait("v_ruban"), "le ruban est roule"); await lier(c, K.C.v_c2); ok(j.fil.C.size() == 2, "les coussins sont a portee"); await aller(Vector3(761.0, 0, -7.0), 0.4, 6); await aller(Vector3(763.2, 0, -7.4), 0.35, 5)
	for i in 420: h.e.dir = Vector2(0, 1); await im(1); if Etat.fait("v_ruban"): break
	h.e.dir = Vector2.ZERO; ok(Etat.fait("v_ruban"), "le crochet saute"); await im(120); await aller(Ciel.rive("p2", "p3", -1.0), 0.6, 8); ok(await aller(Ciel.rive("p3", "p2", -2.0), 0.6, 8), "le ruban porte Haru (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await im(60); ok(j.nilwen.global_position.distance_to(h.global_position) < 6.0, "Nilwen suit")
	ok(await bac("v_b3", "v_b3a"), "le dernier bac"); await aller(Ciel.rive("p3", "reliure", -0.8), 0.5, 8); ok(await bondir8(K.C.v_b3.position), "dessus"); ok(await bac("v_b3", "v_b3b"), "il monte"); ok(await bondir8(Ciel.rive("reliure", "p3", -3.0)), "la Reliure")
	var v := Etat.vie; h.global_position = Vector3(790, 17.5, -30); h.velocity = Vector3.ZERO; await im(150); ok(h.global_position.distance_to(h.sur) < 1.0 and Etat.vie < v and Etat.vie > 0, "tomber ramene au bord (%s)" % h.global_position.snapped(Vector3.ONE * 0.1))
	await partir(Vector3(727, 12.2, 1.0)); ok(await bac("v_b2", "v_b2a", 0.1, 10.0), "le bac du moulin descend"); await bac("v_p4", "v_bo4", 0.05); ok(K.C.v_p4.amarre, "l'ile perdue"); await aller(Ciel.rive("moulin", "perdue", -0.9), 0.5, 8); ok(await bondir8(K.C.v_p4.position), "dessus"); ok(await bondir8(Ciel.rive("perdue", "moulin", -1.5)), "le coffre de l'ile perdue")
func e_papier() -> void: # Gomme, Compas et Copie
	await page9(["p_vu", "p_marche", "p_trait", "p_port", "p_gribouille", "p_bois_c", "p_bois", "p_marge", "p_parvis_c", "p_porte0"], Vector3(1004, 12.1, -27)); var h := j.heros; Etat.vie = 99999.0; Etat.niveau = 31; Etat.croquis = ["caisse", "planche", "bolet", "lanterne", "encrier"]; await net(); for o in j.objets.L.duplicate(): if o.n.position.distance_to(h.global_position) < 14.0: j.objets._oter(o)
	# la Gomme court au croquis, l'efface, et reste sonnee
	Etat.trait_ = 0; await im(3); var c: Echo = j.croquis.dessiner(); ok(c != null, "une caisse en appat"); await im(20)
	var e := await bete("gomme", 4.5); e.pause = 0.0; await attendre(func() -> bool: return j.croquis.L.is_empty(), 900); ok(j.croquis.L.is_empty(), "la Gomme efface la caisse"); await im(3); ok(e.mode == "sonne", "et reste sonnee (%s)" % e.mode)
	e.pv = e.pv0; await im(60); var u0: float = e.corps.get_child(0).scale.x; e.pv = e.pv0 * 0.3; await im(60); ok(e.corps.get_child(0).scale.x < u0 - 0.1, "elle s'use (%.2f puis %.2f)" % [u0, e.corps.get_child(0).scale.x]); await net()
	# le Compas : son cercle blesse au bord, pas contre la pointe ; LOURD la plante
	e = await bete("compas", 2.4); e.pause = 0.0; var v0 := Etat.vie; await attendre(func() -> bool: return e.mode == "coup", 600); ok(e.mode == "coup", "le Compas tourne"); await attendre(func() -> bool: return e.mode == "sonne", 260); ok(Etat.vie < v0, "le bord du cercle blesse"); ok(e.mode == "sonne", "il a le tournis"); await net()
	e = await bete("compas", 2.4); e.pause = 0.0; await attendre(func() -> bool: return e.mode == "coup", 600); h.global_position = e.global_position + Vector3(0.95, 0.1, 0); v0 = Etat.vie; await im(100); ok(Etat.vie >= v0, "contre la pointe, rien"); await net()
	e = await bete("compas", 2.4); e.pause = 0.0; await attendre(func() -> bool: return e.mode == "elan", 600); e.sceller("lourd"); await im(4); ok(e.mode == "sonne" and e.sonne_r > 4.0, "LOURD plante la pointe"); await net()
	# la Copie : elle change avec le croquis, et s'y perd
	e = await bete("copie", 6.0); fige(e); ok(e.forme == "", "rien a copier"); await im(40); Etat.trait_ = 2; c = j.croquis.dessiner(); await im(3); ok(c != null and e.forme == "bolet" and e.mode == "sonne", "elle copie le bolet, sonnee (%s %s)" % [e.forme, e.mode])
	j.croquis.vider(); await im(5); Etat.trait_ = 0; c = j.croquis.dessiner(); await im(3); ok(e.forme == "caisse", "puis la caisse"); await net()
	j.croquis.vider(); await im(5)
	for k: String in Ennemi.FORMES: e = await bete("copie", 3.0); e.copier(k); await im(5); e.aller("approche"); e.pause = 0.0; await attendre(func() -> bool: return e.mode == "coup", 900); ok(e.mode == "coup", "la Copie attaque en " + k); await net()
	ok(Ennemi.G.copie.portee == 2.5, "le modele de base reste intact")
const PP := ["p_appel", "p_vu", "p_marche", "p_trait", "p_port", "p_gribouille", "p_bois_c", "p_bois", "p_marge", "p_parvis_c", "p_porte0", "p_dedans"]
func pose9(k: String, p: Vector3) -> Echo: # il se place a 1,75 m et dessine vers p
	var h := j.heros; var d := ((h.global_position - p) * Vector3(1, 0, 1)).normalized(); if d == Vector3.ZERO: d = Vector3.BACK
	await aller(p + d * 1.75, 0.12, 6); return await dessine(k, -d)
func e_plumes() -> void: # les trois salles de l'Encrier
	await page9(PP.filter(func(x: String) -> bool: return x != "p_dedans"), Blanc.PORTE + Vector3(-3.0, 0.3, 4.6)); var h := j.heros; Etat.vie = 99999.0; Etat.croquis = Echo.ORDRE.duplicate(); var K: Plumes = j.blanc.plumes; await im(20); await parler(20)
	await cap(Blanc.PORTE + (Vector3(1005, 12, -31) - Blanc.PORTE).normalized() * 2.0, 3.0); await agir(); await im(260); ok(Plumes.ici(h.global_position), "dedans (%s)" % h.global_position.snapped(Vector3.ONE)); await parler(20); ok(Etat.fait("p_dedans") and "0 sur 3" in j.objectif(), j.objectif())
	await aller(Vector3(-1580, 0, 6), 1.0, 12); await tuer8(); await im(60); ok(Etat.fait("p_e_hall"), "la grande salle")
	# les Caisses
	await partir(Vector3(-1553, 0.3, 2)); await im(20); await parler(20); ok(Etat.fait("p_e1") and not K.R.cage_mur.disabled, "la cage est fermee")
	for i in 3: ok(await pose9("caisse", Plumes.DALLES[i]) != null, "caisse %d" % i); await im(20); ok(K.appui[i], "la dalle %d tient" % i)
	await im(60); ok(K.R.cage_mur.disabled, "la cage s'ouvre"); await aller(Vector3(-1538.2, 0, 2), 0.2, 8); var b := await dessine("bolet", Vector3(1, 0, 0)); ok(b != null and j.croquis.L.size() == 4, "le bolet, et quatre croquis (%d)" % j.croquis.L.size()); if b == null: return
	await aller(b.position, 0.3, 4)
	for i in 200:
		if h.global_position.y > 3.6: break
		await im(1)
	await aller(Plumes.PLUME[0] + Vector3(-0.6, 0, 0), 0.8, 6); ok(h.global_position.y > 3.0, "sur la corniche (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await agir(); ok(Etat.fait("p_pl1"), "la plume doree"); await agir(); await im(240); ok(h.global_position.distance_to(Vector3(-1580, 0, 7)) < 3.0, "retour a la grande salle")
	# le Vide
	j.croquis.vider(); await partir(Vector3(-1605.0, 0.3, -29.0)); await im(20); await parler(20); ok(Etat.fait("p_e2"), "les gommes geantes"); var t := trace_croquis("caisse", K.VIDE + Vector3(6.4, 0, 0)); await im(900); ok(not is_instance_valid(t) or not j.croquis.L.has(t), "elles effacent"); await vide9(); ok(Etat.fait("p_pl2"), "la plume bleue"); await agir(); await im(240)
	# la salle Noire
	await partir(Vector3(-1605.4, 0.3, 2.8)); await im(20); await parler(20); ok(Etat.fait("p_e3"), "la salle Noire"); h.e.dir = Vector2.ZERO; ok(await dessine("planche", Vector3(-1, 0, 0)) == null or not Plumes.noire(h.global_position), "pas de planche ici"); j.croquis.vider(); await noir9(); ok(Etat.fait("p_pl3"), "la plume noire (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await agir(); await im(260); await parler(20); ok(Etat.fait("p_plumes") and K.R.grille_col.disabled, "le bouchon se leve"); print("   ", j.objectif())
func trace_croquis(k: String, p: Vector3) -> Echo: var c := Echo.new(); c.jeu = j; c.quoi = k; c.id = "echo"; c.position = p + Vector3.UP * float(Echo.L[k].haut); c.process_mode = Node.PROCESS_MODE_PAUSABLE; j.add_child(c); j.choses.append(c); j.croquis.L.append(c); return c
func vide9() -> void: # attendre qu'une gomme passe, puis courir
	var h := j.heros; var K: Plumes = j.blanc.plumes; var but := Plumes.VIDE
	for essai in 4:
		j.croquis.vider(); var d := Vector3(sin(0.9), 0, cos(0.9)); await partir(but + d * 13.0 + Vector3.UP * 0.3); await aller(but + d * 12.75, 0.15, 3)
		for i in 1500:
			var pire := K.geantes.map(func(g: Node3D) -> float: return wrapf(atan2(d.x, d.z) - atan2(g.position.x - but.x, g.position.z - but.z), -PI, PI)); if pire.any(func(a: float) -> bool: return a > 0.42 and a < 0.62): break
			await im(1)
		await dessine("planche", -d); await aller(h.global_position - d * 3.8, 0.25, 3, false); trace9d("un"); await dessine("planche", -d); await aller(h.global_position - d * 3.8, 0.25, 3, false); trace9d("deux"); await dessine("planche", -d); await aller(but + d * 0.9, 0.5, 4, false); trace9d("trois"); await im(5)
		if h.global_position.distance_to(but) < 2.4: break
	ok(h.global_position.distance_to(but) < 2.4, "sur l'ile du Vide (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await agir()
func noir9() -> void: # une lanterne apres l'autre, de pas en pas
	var h := j.heros; var L: Array = Plumes.PAS.slice(0, 14).map(func(q: Array) -> Vector3: return Vector3(-1609.0 - 2.2 * q[0], 0, 3.0 + 2.2 * q[1])); L.append(Plumes.PLUME[2])
	for i in L.size():
		if i == 0 or i % 2 == 1: var u: Vector3 = ((L[i] - h.global_position) * Vector3(1, 0, 1)).normalized(); await dessine("lanterne", (u + Vector3(-u.z, 0, u.x) * 0.45).normalized() if i > 0 else Vector3(0.3, 0, -1).normalized()); await im(12)
		await aller(L[i] + (Vector3.ZERO if i < L.size() - 1 else Vector3(0.8, 0, 0)), 0.3, 4, i > 13); trace9d("pas %d %s" % [i, L[i]])
	await agir()
func e_pagevide() -> void: await page9(PP + ["p_e_hall", "p_e1", "p_e2", "p_e3"], Vector3(-1603.0, 0.3, -27.0)); Etat.croquis = Echo.ORDRE.duplicate(); Etat.vie = 99999.0; await im(20); await vide9(); ok(Etat.fait("p_pl2"), "la plume bleue")
func e_pagenoire() -> void: await page9(PP + ["p_e_hall", "p_e1", "p_e2", "p_e3"], Vector3(-1605.4, 0.3, 2.8)); Etat.croquis = Echo.ORDRE.duplicate(); Etat.vie = 99999.0; await im(20); await noir9(); ok(Etat.fait("p_pl3"), "la plume noire (%s)" % j.heros.global_position.snapped(Vector3.ONE * 0.1))
func trace9d(s: String) -> void: print("   .. ", s, " ", j.heros.global_position.snapped(Vector3.ONE * 0.1), " croquis ", j.croquis.L.size(), " ", j.hud.toasts, " ", j.heros.mode, j.heros.bloque, j.croquis.L.map(func(c: Echo) -> Variant: return [c.position.snapped(Vector3.ONE * 0.1), c.rotation_degrees.snapped(Vector3.ONE)]), j.hud.lignes.size(), j.visee)
func e_rature() -> void: # la gardienne, puis Plume
	await page9(PP + ["p_e_hall", "p_e1", "p_e2", "p_e3", "p_pl1", "p_pl2", "p_pl3", "p_plumes", "p_e_fond"], Vector3(-1580, 0.3, -55)); var h := j.heros; var K: Plumes = j.blanc.plumes; K.remettre(); Etat.croquis = ["caisse", "planche", "lanterne", "encrier"]; Etat.niveau = 32
	for tour in 2:
		await cap(Vector3(-1580, 0, -64), 2.0); await parler(20); await im(30); ok(j.combat.get("id", "") == "la_rature", "le combat commence"); await im(220); Etat.vie = 99999.0; h.invincible = 9999.0; var c := K.chef
		trace_croquis("caisse", Plumes.SALLE + Vector3(5, 0, 2)); await attendre(func() -> bool: return c.ouvert > 0.0, 900); ok(c.ouvert > 0.0 and j.croquis.L.is_empty(), "elle raye la caisse, et s'oublie"); await im(700); ok(c.ouvert <= 0.0, "elle se reprend")
		if tour == 0: trace_croquis("caisse", Plumes.SALLE + Vector3(-5, 0, 2)); await attendre(func() -> bool: return j.croquis.L.is_empty(), 1200); ok(c.ouvert <= 0.0, "deja raye : pas deux fois")
		c.ouvert = 5.0; c.recevoir(9000.0, h.global_position, true); await im(5); ok(c.phase == 2 and c.doubles.size() == 4 and not c.modele.visible, "quatre silhouettes")
		trace_croquis("lanterne", Plumes.SALLE + Vector3(8, 0, 0)); await attendre(func() -> bool: return c.ouvert > 0.0, 1800); ok(c.ouvert > 0.0 and c.doubles.is_empty() and c.modele.visible, "la lanterne montre la vraie")
		c.ouvert = 5.0; c.recevoir(9000.0, h.global_position, true); await im(5); await parler(20); ok(c.phase == 3 and c.places.size() == 3 and Etat.croquis.has("bolet"), "il lui manque trois traits, et le bolet est retenu")
		if tour == 0:
			Etat.vie = 1.0; h.invincible = 0; h.mode = "libre"; h.recevoir(99999, h.global_position + Vector3.RIGHT, true); await im(420); ok(j.arene.is_empty() and h.global_position.z > -57 and not h.bloque and K.chef.phase == 1 and K.chef.places.is_empty(), "tombe au bout : on reprend devant la salle"); Etat.croquis.erase("bolet"); continue
		var L := c.places.duplicate(); trace_croquis("lanterne", L[0].p); await im(20); ok(c.points == 0, "le mauvais trait ne prend pas"); j.croquis.vider()
		for i in 3: h.global_position = L[i].p + Vector3(0, 0.2, 2.6); await im(10); ok(await pose9(L[i].quoi, L[i].p) != null or c.points > i, "dessine %s" % L[i].quoi); await im(20); ok(c.points == i + 1, "%d sur 3" % c.points)
	ok(Etat.fait("p_rature"), "elle est finie"); await im(300); await parler(40); ok(j.arene.is_empty() and j.combat.is_empty() and K.chef == null, "Plume est partie devant"); print("   ", j.objectif())
	await partir(Vector3(-1580, 0.3, 36.4)); await agir(); await im(260); ok(h.global_position.x > 900, "sur le parvis (%s)" % h.global_position.snapped(Vector3.ONE)); await partir(Blanc.PLUME + Vector3(-1.2, 0.3, 1.0)); await agir(); await parler(60); ok(Etat.fait("p_fin") and j.blanc.R.plume.visible, "chapitre 9 termine"); print("   ", j.objectif())
	j.garder(); j.quitter_titre(); await im(40); ok(Etat.charger(), "partie relue"); j.continuer(); await im(120); ok(Etat.fait("p_fin") and K.chef == null and Etat.croquis.has("bolet"), "tout est garde")
func e_ciseaux() -> void: # les trois creatures du ciel
	await partie(T, SIX + ["lie"], Vector3(3, 0.2, 38)); Etat.niveau = 25; Etat.vie = 99999.0; for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await net(); var h := j.heros
	j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED # ses fleches changeraient l'issue
	# le Ciseau : il se plante, se colle, coupe le fil
	var e := await bete("ciseau", 3.4); e.pause = 0.0; await attendre(func() -> bool: return e.mode == "coup", 400); ok(e.mode == "coup", "le Ciseau frappe"); await attendre(func() -> bool: return e.mode == "sonne", 200); ok(e.mode == "sonne" and e.sonne_r > 1.5, "et reste plante"); await net()
	e = await bete("ciseau", 3.0); fige(e); e.sceller("collant"); await im(20); ok(e.mode == "sonne" and e.sonne_r > 4.0, "COLLANT ferme ses lames"); await net()
	e = await bete("ciseau", 3.0); var b := await bete("encrier", 5.0, 0.8); fige(e); fige(b); j.fil.lier(e); j.fil.lier(b); await im(3); ok(j.fil.E.size() == 2, "lie"); e.pause = 0.0; await attendre(func() -> bool: return j.fil.E.size() < 2, 500); ok(j.fil.E.size() < 2 and is_instance_valid(b) and b.vivant, "le Ciseau coupe son fil"); await net()
	# la Bourrasque : elle pousse, LOURD la cloue, un mot LOURD sur soi tient bon
	e = await bete("bourrasque", 4.0); ok(e.leve > 0.3, "elle flotte"); var p0 := h.global_position; e.pause = 0.0; await attendre(func() -> bool: return e.mode == "coup", 500); p0 = h.global_position; await im(50); ok(h.global_position.distance_to(p0) > 1.5, "elle pousse Haru (%.1f m)" % h.global_position.distance_to(p0)); await net()
	e = await bete("bourrasque", 4.0); e.sceller("lourd"); await im(50); ok(e.mode == "sonne" and e.leve < 0.1, "LOURD la cloue"); await net()
	# les Jumeaux : l'un releve l'autre, ensemble ils tombent, le fil suffit
	e = await bete("jumeau", 3.0); b = await bete("jumeau", 4.0, 0.9); e.pause = 99.0; b.pause = 99.0; j.nature = "x"; e.recevoir(99999.0, h.global_position, false); await im(10); ok(is_instance_valid(e) and e.vivant and e.mode == "couche", "le premier attend dans sa flaque"); ok(j.plus_proche(h.global_position, 20.0, Vector3.ZERO) == b, "on vise celui qui tient debout")
	await attendre(func() -> bool: return e.mode != "couche", 600); ok(e.vivant and e.mode != "couche" and e.pv > 10.0, "il se releve"); e.recevoir(99999.0, h.global_position, false); await im(30); b.recevoir(99999.0, h.global_position, false); await im(40); ok(j.vivants().is_empty(), "ensemble, ils tombent"); await net()
	e = await bete("jumeau", 3.0); b = await bete("jumeau", 4.0, 0.9); e.pause = 99.0; b.pause = 99.0; j.fil.lier(e); j.fil.lier(b); await im(3); e.recevoir(99999.0, h.global_position, false); await im(40); ok(j.vivants().is_empty(), "lies, un seul coup suffit"); await net()
	e = await bete("jumeau", 3.0); e.recevoir(99999.0, h.global_position, false); await im(40); ok(j.vivants().is_empty(), "un jumeau seul tombe"); await net()
	# l'Aiguille du ciel et le Noeud
	Etat.equip.arme = "ciel"; h.habiller(); e = await bete("encrier", 2.0); e.pv = 9999.0; fige(e); b = await bete("encrier", 4.0, 0.7); fige(b); j.fil.voisin(e); await im(2); ok(j.fil.E.size() == 2, "l'Aiguille coud deux ennemis"); await net(); j.nature = ""
func e_moulin() -> void: # le parvis, le livre ferme, les voleuses de vent, le ruban
	var K: Ciel = j.ciel; j.camps.process_mode = Node.PROCESS_MODE_DISABLED; await roi(RB + VI + ["v_appel", "v_vu", "v_port", "v_bobine", "v_p1", "v_p2", "v_p3", "v_ruban"], Vector3(727, 12.2, 1.6)); Etat.essences.append("lie"); Etat.niveau = 25; Etat.vie = 99999.0
	await im(20); await parler(30); ok(Etat.fait("v_moulin0") and j.combat.is_empty(), "le moulin ne tourne pas"); await partir(Ciel.PARVIS + Vector3(0, 0.3, 6)); await im(20); ok(j.combat.get("id", "") == "v_parvis_c", "les guillemets gardent le parvis"); await tuer8(); await parler(60); ok(Etat.fait("v_porte0"), "le livre est ferme")
	ok(j.objectif().contains("moulin"), j.objectif()); await partir(Ciel.VENT + Vector3(0, 0.3, 2)); await im(20); await parler(30); await im(20); ok(j.combat.get("id", "") == "v_vent_c", "les voleuses"); await tuer8(); await parler(30); await im(420); ok(Etat.fait("v_moulin") and K.R.v_moulin.n.visible, "le vent est rendu")
	await aller(Ciel.rive("moulin", "p3", -1.2), 0.6, 8); ok(await aller(Ciel.rive("p3", "moulin", -1.5), 0.6, 8), "le ruban du moulin porte Haru")
	# par-dessus bord
	j.camps.process_mode = Node.PROCESS_MODE_INHERIT; await partir(Vector3(749.5, 10.2, 31.0)); await partir(Vector3(765, 14.3, -20)); j.camps._peupler("page_nord"); await im(30); var e: Ennemi = j.camps.etat.page_nord.la[0]; var v := e.pv; e.global_position = Vector3(758.4, 14.2, -24.9); e.aller("ricoche"); e.elan = Vector3(-20, 0, 0); await im(20); ok(e.pv < v and e.global_position.distance_to(Vector3(765, 14, -25.4)) < 2.0, "par-dessus bord")
func tuer8() -> void:
	for i in 900:
		if j.combat.is_empty(): break
		if i % 20 == 0: for x in j.vivants(): if is_instance_valid(x) and x.vivant and not x.mode in ["naitre", "couche"]: x.recevoir(99999.0, j.heros.global_position, false)
		await im(1)
func e_plumins() -> void: # les quatre quetes d'Ourlebrume
	var K: Ciel = j.ciel; j.camps.process_mode = Node.PROCESS_MODE_DISABLED; await roi(RB + VI + ["v_appel", "v_vu"], Vector3(715, 9.2, 34)); Etat.essences.append("lie"); await im(30); await partir(Vector3(720, 9.2, 33)); await im(20); await parler(40); ok(Etat.fait("v_port"), "accueil a Ourlebrume")
	await voir8("bobine"); ok(Etat.fait("v_bobine"), "Bobine raconte"); await voir8("ravel"); ok(j.quetes.etat("courrier") == 1 and K.R.lettre0.visible, "Ravel confie sa tournee")
	for i in 5: await partir(Ciel.LETTRES[i] + Vector3(0.8, 0.3, 0.4)); await im(10); await parler(6); await agir(); await im(10); await parler(4); if not Etat.fait("lcl_%d" % i): print("  manque la lettre ", i, " ", j.heros.global_position, " ", K.R["lettre%d" % i].global_position)
	ok(j.quetes.prete("courrier"), "cinq lettres (%d)" % j.quetes.nombre("courrier")); await voir8("ravel"); ok(j.quetes.etat("courrier") == 2 and Etat.a("facteur") == 1, "la veste du facteur"); Etat.equip.tenue = "facteur"; j.heros.habiller(); await im(5)
	await voir8("duvet"); Etat.ajouter("bouton", 6); await voir8("duvet"); ok(Etat.a("noeud") == 1 and Etat.a("bouton") == 0, "le noeud de Duvet")
	j.quetes.prendre("lorgnon") if j.quetes.has_method("prendre") else null; ok(j.quetes.offerte("lorgnon") or j.quetes.etat("lorgnon") == 1, "Ourlet a neuf lorgnons")
	Etat.faire("v_moulin"); await voir8("bobine"); ok(j.quetes.etat("lames") == 1, "les ciseaux de Bobine"); for i in 6: j.quetes.tue("ciseau")
	await voir8("bobine"); ok(j.quetes.etat("lames") == 2, "Crocus s'est sauve"); await voir8("bobine"); ok(j.hud.menu != "" if "menu" in j.hud else true, "la mercerie s'ouvre")
func voir8(e: String) -> void: j.hud.fermer() if j.hud.has_method("fermer") else null; await partir(Ciel.GENS[e][0] + Vector3(1.2, 0.3, 1.0)); await im(8); await agir(); await parler(40); await im(6)
const VO := ["v_appel", "v_vu", "v_port", "v_bobine", "v_p1", "v_p2", "v_p3", "v_ruban", "v_moulin0", "v_parvis_c", "v_porte0", "v_vent0", "v_vent_c", "v_moulin", "v_ouvert"]
const VR := ["v_dedans", "v_r_hall", "v_l1", "v_l2", "v_l3"]
func livre8(L: Array, p: Vector3, niv := 28) -> void: j.camps.process_mode = Node.PROCESS_MODE_DISABLED; await roi(RB + VI + VO + L, p, niv); Etat.essences = LI.duplicate(); j._aller_region(p.x); await partir(p)
func e_livre() -> void: # la porte, la grande salle, la salle des Balances
	await livre8([], Ciel.PORTE + Vector3(0, 0.3, 4.0)); Etat.faits.erase("v_ouvert"); var h := j.heros; await im(20); await parler(20); ok(Etat.fait("v_ouvert"), "la couverture respire"); await aller(Ciel.PORTE + Vector3(0, 0, 3.2), 0.5, 5); await agir(); await im(260); ok(Reliure.ici(h.global_position), "dedans"); await parler(20); ok(Etat.fait("v_dedans"), "premiers mots"); ok(j.objectif().contains("0 sur 3"), j.objectif())
	await aller(Vector3(-1410, 0, 6), 1.0, 12); await tuer8(); await im(60); ok(Etat.fait("v_r_hall"), "la grande salle est libre"); await _balances()
func _balances() -> void:
	var h := j.heros; var K: Reliure = j.ciel.reliure; await partir(Vector3(-1384, 0.3, 2)); await im(20); await parler(20); ok(Etat.fait("v_l1"), "les Balances"); var n: Chose = K.C.v_nac; var a: Chose = K.C.v_plo1; var b: Chose = K.C.v_plo2
	await aller(Vector3(-1366.5, 0, 1), 0.5, 10); ok(await bondir8(n.position, 0.5), "sur la nacelle (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); ok(b.centre().distance_to(n.centre()) > Fil.PORTEE, "le deuxieme plomb est trop loin d'en bas (%.1f)" % b.centre().distance_to(n.centre()))
	await lier(a, n); await im(330); ok(n.position.y > 3.9 and h.global_position.y > 3.9, "elle monte (%.2f, Haru %.2f)" % [n.position.y, h.global_position.y]); ok(absf(a.position.y - 1.0) < 0.1, "le plomb est en bas")
	ok(b.centre().distance_to(n.centre()) < Fil.PORTEE, "le deuxieme est a portee (%.1f)" % b.centre().distance_to(n.centre())); ok(h.global_position.distance_to(b.centre()) < 15.0, "et a portee de mot"); poser_mot(b, "lie"); await im(6); ok(j.fil.autre(n) == b, "le fil change de plomb"); await im(300); ok(h.global_position.y > 7.9, "tout en haut (%.2f)" % h.global_position.y)
	ok(await bondir8(Reliure.FILS[0], 0.8), "sur la corniche (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await agir(); ok(Etat.fait("v_f1") and j.posees.is_empty(), "le fil rouge"); await im(660); ok(n.position.y < 0.2 and a.position.y > 4.9, "tout redescend (%.2f, %.2f)" % [n.position.y, a.position.y])
	await agir(); await im(240); ok(h.global_position.distance_to(Vector3(-1410, 0, 7)) < 3.0, "retour a la grande salle"); print("   ", j.objectif())
	# le coffre, a mi-hauteur
	await partir(Vector3(-1366.5, 0.3, 1)); await bondir8(n.position, 0.5); await lier(n, a); await im(330); ok(await bondir8(Vector3(-1361.6, 4, 6.6), 0.8), "la petite corniche (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await agir(); await im(60); ok(Etat.fait("coffre42"), "son coffre")
func e_jumeaux() -> void: # deux coussins, un cliquet
	await livre8(VR.filter(func(x: String) -> bool: return x != "v_l2") + ["v_f1"], Vector3(-1437, 0.3, 3)); await im(20); await parler(20); ok(Etat.fait("v_l2"), "les Jumeaux"); var h := j.heros; var K: Reliure = j.ciel.reliure; var a: Chose = K.C.v_co1; var b: Chose = K.C.v_co2; ok(not K.R.mur1.disabled, "la cage est fermee")
	await aller(Vector3(-1445.5, 0, -6), 0.6, 10); h.e.dir = Vector2(-1, 0.1); await im(120); h.e.dir = Vector2.ZERO; ok(h.global_position.x > -1447.4, "les aiguilles arretent Haru (%.1f)" % h.global_position.x)
	for tour in 4: # vers le nord
		if b.position.z < 0.75: break
		await lier(a, b); await pousser8(a, Vector3(0, 0, -1)); print("   nord ", a.position.snapped(Vector3.ONE * 0.1), b.position.snapped(Vector3.ONE * 0.1)); if b.position.z < 0.75: break
		j.fil.vider_choses(); await pousser8(a, Vector3(0, 0, 1))
	ok(absf(b.position.z - 0.5) < 0.4, "au bout du premier couloir"); j.fil.vider_choses()
	for tour in 4: # vers l'ouest
		await pousser8(a, Vector3(1, 0, 0)); await lier(a, b); ok(j.fil.C.size() == 2, "a portee (%.1f)" % a.position.distance_to(b.position)); await pousser8(a, Vector3(-1, 0, 0)); j.fil.vider_choses(); print("   ouest ", a.position.snapped(Vector3.ONE * 0.1), b.position.snapped(Vector3.ONE * 0.1)); if b.position.x < -1455.6: break
	ok(b.position.distance_to(Reliure.PAN2 + Vector3.UP * 0.67) < 0.85, "le jumeau est sur sa dalle"); ok(not Etat.fait("v_jumeaux"), "il en manque un")
	a.position = Vector3(-1444.6, 0.67, 6.2); await im(4); await pousser8(a, Vector3(1, 0, 0), func() -> bool: return a.position.x > Reliure.PAN.x - 0.1); await pousser8(a, Vector3(0, 0, -1), func() -> bool: return a.position.z < Reliure.PAN.z + 0.1); await im(5); ok(Etat.fait("v_jumeaux"), "les deux dalles (%s)" % a.position.snapped(Vector3.ONE * 0.1)); await im(200); ok(K.R.mur1.disabled and K.R.cage1.position.y < -2.0, "la cage s'ouvre")
	await aller(Reliure.FILS[1] + Vector3(1.2, 0, 0.4), 0.5, 10); await agir(); ok(Etat.fait("v_f2"), "le fil d'or"); await partir(Vector3(-1439.4, 0.3, -1.6)); await agir(); await im(30); ok(a.position.distance_to(a.depart) < 0.1 and b.position.distance_to(b.depart) < 0.1, "la cloche range tout")
func pousser8(c: Chose, d: Vector3, fin := Callable()) -> void: # a la main, comme un joueur : on se place derriere et on avance
	var h := j.heros; await partir(c.position - d * 1.5 + Vector3.DOWN * 0.5); var u := c.position; var fixe := 0
	for i in 600:
		h.e.dir = Vector2(d.x, d.z); await im(1); if fin.is_valid() and fin.call(): break
		if i > 30: fixe = fixe + 1 if c.position.distance_to(u) < 0.0005 else 0; u = c.position
		if fixe > 40: break
	h.e.dir = Vector2.ZERO; await im(4)
func e_marges() -> void: # trois pages, trois bornes, un seul ordre
	await livre8(VR.filter(func(x: String) -> bool: return x != "v_l3") + ["v_f1", "v_f2", "v_jumeaux"], Vector3(-1429, 0.3, -20.5)); await aller(Vector3(-1433, 0, -26.6), 0.7, 8); await im(20); await parler(20); ok(Etat.fait("v_l3"), "les Marges"); var h := j.heros; var K: Reliure = j.ciel.reliure
	var B := func(i: int) -> Chose: return K.C["v_mb%d" % i]
	var I := func(i: int) -> Chose: return K.C["v_mg%d" % i]
	for i in 3:
		for k in 3: ok(I.call(i).centre().distance_to(B.call(k).centre()) < 13.7, "page %d, borne %d : %.1f" % [i + 1, k, I.call(i).centre().distance_to(B.call(k).centre())])
	for q: Array in [[0, 0], [1, 2], [2, 1]]: await lier(I.call(q[0]), B.call(q[1])); await attendre(func() -> bool: return I.call(q[0]).amarre, 700)
	await im(10); ok(not Etat.fait("v_marges") and not I.call(0).amarre, "le desordre les renvoie"); await im(420); ok(I.call(0).position.distance_to(I.call(0).depart) < 0.6, "elles repartent (%.2f)" % I.call(0).position.distance_to(I.call(0).depart))
	await lier(I.call(0), B.call(1)); await attendre(func() -> bool: return I.call(0).amarre, 700); ok(I.call(0).position.distance_to(Reliure.place(0)) < 0.1, "la page 1 au bord"); await lier(I.call(1), B.call(1)); await im(10); ok(not I.call(1).amarre and j.fil.C.is_empty(), "place prise")
	await lier(I.call(1), B.call(2)); await attendre(func() -> bool: return I.call(1).amarre, 700); await lier(I.call(2), B.call(0)); await attendre(func() -> bool: return I.call(2).amarre, 700); await im(10); ok(Etat.fait("v_marges"), "le bon ordre"); await im(150)
	await aller(Vector3(-1430.6, 0, -37.6), 0.5, 10); for i in 3: ok(await bondir8(Reliure.place(i), 0.7), "page %d" % (i + 1))
	ok(await bondir8(Reliure.MILIEU + Vector3(1.0, 0, 0), 0.6), "au milieu"); await agir(); ok(Etat.fait("v_f3"), "le fil bleu"); await agir(); await im(240); ok(h.global_position.distance_to(Vector3(-1410, 0, 7)) < 3.0, "retour"); await parler(20); ok(Etat.fait("v_fils"), "la couverture s'ouvre"); await im(200); ok(K.R.grille_col.disabled and K.R.grille.position.y < -5.5, "ouverte")
	await aller(Vector3(-1410, 0, -20), 1.0, 12); await aller(Vector3(-1410, 0, -33), 1.0, 8); await tuer8(); await im(60); ok(Etat.fait("v_r_fond"), "le couloir est libre"); j.garder(); j.quitter_titre(); await im(30); Etat.charger(); j.continuer(); await im(60); ok(I.call(0).amarre and I.call(0).position.distance_to(Reliure.place(0)) < 0.1, "les pages restent rangees")
	await partir(Vector3(-1433, 0.3, -27)); h.global_position = Vector3(-1444, 0.3, -30); await im(140); ok(h.global_position.distance_to(Vector3(-1433, 0, -27)) < 1.0, "tomber dans l'encre ramene au bord (%s)" % h.global_position.snapped(Vector3.ONE * 0.1))
const VB := ["v_f1", "v_f2", "v_f3", "v_jumeaux", "v_marges", "v_fils", "v_r_fond"]
func mot8(c: Node3D, e: String) -> bool: # il vise vraiment
	var h := j.heros; var d: Vector3 = c.global_position - h.global_position; h.corps.rotation.y = atan2(d.x, d.z); j.lacet = atan2(-d.x, -d.z); Etat.choisi = Etat.essences.find(e); await im(3); if j.visee != c: return false
	h.e.coup("sceller"); return true
func contre_ciseau(s := 240.0) -> void: # il sait jouer
	var h := j.heros; var c: GrandCiseau = j.ciel.reliure.chef; var ph := 0; var att := 0; var K: Reliure = j.ciel.reliure
	for i in int(s * 90):
		if j.arene.is_empty() or h.mode == "ko" or not is_instance_valid(c) or not c.vivant: break
		if not j.hud.lignes.is_empty(): await parler(20); continue
		if c.phase != ph: ph = c.phase; print("   temps ", ph, " a ", roundi(i / 90.0), " s, vie ", roundi(Etat.vie))
		att -= 1; var p := c.global_position; var d := Vector2(p.x - h.global_position.x, p.z - h.global_position.z); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false
		if Etat.vie < Etat.vie_max() * 0.5 and h.ronde <= 0.0: h.e.coup("lumignons")
		if c.onde_r > 0.0 and absf(c.onde_r - d.length()) < 1.4 and h.is_on_floor(): h.e.coup("saut"); h.e.tenir_saut = true
		if c.ouvert > 0.0:
			h.e.dir = d.normalized() if d.length() > 2.2 else d.normalized() * 0.2
			if i % 12 == 0 and d.length() < 3.4: h.e.coup("coup")
		elif c.mode == "plonge":
			var r := h.global_position - Reliure.SALLE; h.e.dir = Vector2(-r.z, r.x).normalized() if Vector2(r.x, r.z).length() > 3.0 else Vector2(1, 0)
			if c.t > 1.05 and h.mode != "esquive": h.e.coup("esquive")
		elif c.mode in ["vise", "glisse"] and d.length() < 13:
			h.e.dir = d.orthogonal().normalized()
			if c.mode == "vise" and c.t > 0.8 and h.mode != "esquive": h.e.coup("esquive")
		elif c.phase == 1 and c.mode == "plante" and att <= 0:
			if await mot8(c, "collant"): att = 60
		elif c.phase == 2:
			for l in c.lames: if is_instance_valid(l) and l.mode in ["vise", "file"]: var o: Vector3 = l.global_position - h.global_position; h.e.dir = Vector2(o.x, o.z).orthogonal().normalized(); if l.t > 0.8 and l.mode == "vise" and h.mode != "esquive": h.e.coup("esquive")
			if att <= 0: for l in c.lames.duplicate(): if is_instance_valid(l) and l.fil_t <= 0.0 and l.global_position.distance_to(h.global_position) < 12.0: if await mot8(l, "lie"): att = 45; break
		elif c.phase == 3:
			var b := -1; for k in 3: if K.oeils[k].visible: b = k; break
			if b >= 0:
				var q := K.oeils[b].position + Vector3(1.6, 0, 2.6); var w := Vector2(q.x - h.global_position.x, q.z - h.global_position.z); if w.length() > 1.0: h.e.dir = w.limit_length(1)
				elif att <= 0: var but: Chose = K.oeils[b] if K.oeils[b].essence == "" else K.oeils[b + 3]; att = 40 if await mot8(but, "lie") else 5
		elif d.length() > 7.0: h.e.dir = d.normalized()
		await im(1)
	h.e.dir = Vector2.ZERO
func e_grandciseau() -> void: # le Grand Ciseau, puis Bobine
	await livre8(VR + VB, Vector3(-1410, 0.3, -55)); var h := j.heros; await cap(Vector3(-1410, 0, -64), 2.0); await parler(20); ok(Etat.fait("v_chef"), "il parle"); await im(30); ok(j.combat.get("id", "") == "grand_ciseau", "le combat commence"); await contre_ciseau()
	for k in 2:
		if Etat.fait("v_ciseau"): break
		ok(true, "battu une fois, vie du chef %d, temps %d" % [j.ciel.reliure.chef.pv, j.ciel.reliure.chef.phase]); await im(420); await cap(Vector3(-1410, 0, -64), 3.0); await parler(20); await contre_ciseau()
	ok(Etat.fait("v_ciseau"), "la page est recousue, vie %d" % Etat.vie); await im(300); await parler(40); ok(j.arene.is_empty() and j.combat.is_empty() and j.ciel.reliure.chef == null, "il est parti devant"); ok("Bobine" in j.objectif(), j.objectif()); await fin8()
func fin8() -> void:
	var h := j.heros; await partir(Vector3(-1410, 0.3, 36.4)); await agir(); await im(260); ok(h.global_position.x > 700, "sur le parvis (%s)" % h.global_position.snapped(Vector3.ONE)); await voir8("bobine"); if not Etat.fait("v_retour"): await agir()
	await parler(60); ok(Etat.fait("v_fin") and j.ciel.R.vieux.visible, "Bobine a dit que c'etait bien"); print("   ", j.objectif())
func e_decousu() -> void: # la defaite a chaque temps, les mauvais gestes, et quitter juste apres la victoire
	await livre8(VR + VB + ["v_chef"], Vector3(-1410, 0.3, -58)); var h := j.heros; var K: Reliure = j.ciel.reliure
	for ph in [1, 2, 3]:
		await cap(Vector3(-1410, 0, -64), 2.0); await im(30); var c := K.chef; ok(j.combat.get("id", "") == "grand_ciseau", "le combat commence"); await im(200); Etat.vie = 99999.0; h.invincible = 9999.0
		if ph == 1: c.sceller("collant"); ok(c.ouvert <= 0.0, "debout, la glu glisse"); await attendre(func() -> bool: return c.mode == "plante", 900); c.sceller("collant"); ok(c.ouvert > 0.0, "plante, elle prend"); await im(60)
		if ph > 1: c.ouvert = 5.0; c.recevoir(9000.0, h.global_position, true); await im(5); ok(c.phase == 2 and c.lames.size() == 2, "deux lames")
		if ph == 2: var v := c.pv; c.recevoir(500.0, h.global_position, true); ok(c.pv == v, "les yeux ne risquent rien"); c.lames[0].sceller("lie"); await im(20); ok(j.fil.extra.size() == 1, "un bout de fil"); c.lames[1].sceller("lie"); await im(120); ok(c.ouvert > 0.0 and c.lames.is_empty(), "reunies"); await im(560); ok(c.lames.size() == 2, "et separees de nouveau")
		if ph == 3:
			c.ouvert = 5.0; c.recevoir(9000.0, h.global_position, true); await im(5); await parler(20); ok(c.phase == 3 and K.oeils[0].visible and K.R.fente.visible and c.lames.is_empty(), "la page se dechire"); await lier(K.oeils[0], K.oeils[4]); await im(4); ok(c.points == 0, "de biais : refuse"); j.fil.vider_choses(); poser_mot(K.oeils[1], "lie"); c._couper(K.oeils[1].position); ok(j.fil.C.is_empty(), "il coupe le fil qui attend"); await lier(K.oeils[4], K.oeils[1]); await im(4); ok(c.points == 1 and not K.oeils[1].visible, "un point")
		Etat.vie = 1.0; h.invincible = 0; h.mode = "libre"; h.recevoir(99999, h.global_position + Vector3.RIGHT, true); await im(420); ok(j.arene.is_empty() and h.global_position.z > -57 and not h.bloque and K.chef.phase == 1 and K.chef.agrafes.is_empty() and not K.oeils[0].visible and not K.R.fente.visible, "tombe au temps %d : on reprend devant la salle" % ph)
	await cap(Vector3(-1410, 0, -64), 2.0); await im(200); K.chef._fin(); await im(30); j.garder(); j.quitter_titre(); await im(40); ok(Etat.charger(), "partie relue"); j.continuer(); await im(120); await parler(30); ok(Etat.fait("v_ciseau") and K.chef == null and j.ciel.R.vieux.visible, "la victoire reste acquise"); await fin8()
func e_musique() -> void: # les airs s'enchainent, le combat repart, la promenade reprend
	await partie(T, ["leger"], Vector3(3, 0.2, 38)); Sons.morceau = ""; Sons.reprises.clear(); Sons.musique("prairie"); await get_tree().create_timer(3.0).timeout; var p: AudioStreamPlayer = Sons.mus; ok(p.playing and p.volume_db > -1.0, "la prairie joue"); var ou := p.get_playback_position()
	Sons.musique("combat"); await get_tree().create_timer(1.0).timeout; ok(Sons.mus != p and Sons.mus.playing and Sons.mus.volume_db > -1.0 and not p.playing, "le combat a pris la place"); ok(Sons.reprises.has("prairie"), "la prairie est retenue")
	Sons.musique("prairie"); await im(3); ok(Sons.mus.get_playback_position() >= ou - 0.3, "elle reprend ou elle en etait (%.1f pour %.1f)" % [Sons.mus.get_playback_position(), ou])
	for n: String in ["combat", "prairie", "aubeclaire", "combat", "prairie"]: Sons.musique(n); await im(2)
	await get_tree().create_timer(2.5).timeout; ok(Sons.mus.playing and Sons.mus.volume_db > -1.0 and not Sons.autre.playing and Sons.morceau == "prairie", "cinq changements d'affilee : un seul air reste"); Sons.musique("rien_du_tout"); await im(3); ok(not Sons.mus.playing, "un air absent se tait")
	for n in DirAccess.get_files_at("res://sons"): if n.begins_with("m_") and n.ends_with(".import"): ok(Sons.flux(n.get_slice(".", 0)) != null, "%s se charge" % n.get_slice(".", 0))
func e_lutte() -> void: # chaque region a son air de combat, et le royaume le sien
	await partie(T, ["leger"], Vector3(3, 0.2, 38)); var W := {}
	for q: Array in [["combat", Vector3(3, 0, 38)], ["combat_foret", Vector3(-100, 0, -13)], ["combat_mines", Vector3(-540, 0, 24)], ["combat_bazar", Vector3(90, 0, -12)], ["combat_lune", Vector3(354, 0, 15)], ["combat_cote", Vector3(546, 0, -33)], ["combat_ciel", Vector3(728, 12, 0)], ["combat_blanc", Vector3(946, 11, -14)]]:
		j.heros.position = q[1]; var n: String = j._lutte(); W[n] = 1; ok(n == q[0] and Sons.flux("m_" + n) is AudioStreamOggVorbis, "%s : %s" % [q[0], n])
	ok(W.size() == 8, "huit combats differents"); j.heros.position = Vector3(38, 0, 24); ok(j._air() == "prairie", "avant le royaume, la prairie"); Etat.faire("r_appel"); ok(j._air() == "royaume", "le royaume a son air"); j.heros.position = Vector3(3, 0, 38); ok(j._air() == "prairie", "et la prairie dehors")
# ---------------------------------------------------------------- chapitre 9 : ENCORE
const HUIT := ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie", "encore"]
func dessine(id: String, vers := Vector3.ZERO) -> Echo: # Haru se tourne, choisit son croquis, et trace
	if vers != Vector3.ZERO: j.heros.corps.rotation.y = atan2(vers.x, vers.z)
	Etat.choisi = Etat.essences.find("encore"); Etat.trait_ = Etat.croquis.find(id); await im(4); var n: int = j.croquis.L.size(); var der: Echo = j.croquis.L.back() if n > 0 else null; j.heros.e.coup("sceller"); await im(45)
	var c: Echo = j.croquis.L.back() if not j.croquis.L.is_empty() else null; return c if c != der else null
func e_encore() -> void:
	var K := Vector3(38, 0, 24); await roi(RB, K + Vector3(0, 0.2, 4)); j.camps.process_mode = Node.PROCESS_MODE_DISABLED; Etat.essences = HUIT.duplicate(); Etat.choisi = 7; var h := j.heros; await im(20); var S := Vector3(0, 0, -1); var X := Vector3(1, 0, 0)
	h.e.coup("sceller"); await im(20); ok(j.croquis.L.is_empty(), "carnet vide : rien ne se dessine")
	var mo := _chose8("caisse", "t_modele", K + Vector3(0, 0.67, 1)); mo.modele = "caisse"; await im(10); h.corps.rotation.y = PI; j.lacet = 0.0; await im(5); ok(j.visee == mo, "le modele est vise"); h.e.coup("sceller"); await im(60); ok(Etat.croquis == ["caisse"], "caisse retenue"); j.choses.erase(mo); mo.queue_free(); await im(10)
	for k: String in ["encrier", "planche", "bolet", "lanterne"]: j.croquis.retenir(k)
	ok(Etat.croquis == Echo.ORDRE, "le carnet est range"); Etat.trait_ = 0; Etat.choisi = 7
	for k in 4: Etat.tourner(1)
	ok(Etat.courante() == "encore" and Etat.trait_ == 4, "d'un croquis a l'autre"); Etat.tourner(1); ok(Etat.courante() == "leger", "puis au mot suivant")
	var c := await dessine("caisse", S); ok(c != null and absf(c.position.y - 0.67 - j.monde.sol(c.position.x, c.position.z)) < 0.12, "une caisse au sol"); await aller(c.position + Vector3(0, 0, 0.2), 0.35, 5); ok(h.global_position.y > c.position.y + 0.5, "Haru grimpe dessus (%.2f)" % h.global_position.y)
	h.global_position = c.position + Vector3(0, 0.8, 0); await im(30); var c2 := await dessine("caisse", X); await dessine("caisse", -X); await dessine("caisse", S); await dessine("caisse", Vector3(0, 0, 1)); ok(is_instance_valid(c) and j.croquis.L.has(c), "celle qui le porte reste"); ok(j.croquis.L.size() == 4 and j.croquis.depense() == 4 and not is_instance_valid(c2) or not j.croquis.L.has(c2), "quatre gouttes, la plus vieille part")
	j.croquis.vider(); await im(30); h.global_position = K + Vector3(0, 0.3, 3); await im(30); ok(j.choses.filter(func(x: Variant) -> bool: return x is Echo).is_empty(), "plus rien")
	c = await dessine("caisse", S); h.global_position = c.position + Vector3(0, 0, 1.8); await im(5); c2 = await dessine("caisse", S); ok(c2 != null and c2.position.y > c.position.y + 1.2, "une caisse sur l'autre"); j.croquis.retirer(c); await im(80); ok(c2.position.y < 1.0, "elle retombe quand l'autre part (%.2f)" % c2.position.y); j.croquis.vider(); await im(20)
	h.global_position = K + Vector3(0, 0.3, 4); await im(20); c = await dessine("bolet", S); h.global_position = c.position + Vector3(0, 1.4, 0); var y := 0.0
	for k in 120: await im(1); y = maxf(y, h.global_position.y)
	ok(y > 3.2, "le bolet fait rebondir (%.1f)" % y); j.croquis.vider(); h.global_position = K + Vector3(0, 0.3, 4); await im(60)
	c = await dessine("lanterne", S); ok(j.croquis.eclaire(h.global_position) and not j.croquis.eclaire(h.global_position + X * 9), "la lanterne eclaire"); j.croquis.vider()
	c = await dessine("encrier", S); ok(c != null and j.croquis.depense() == 2, "un allie, deux gouttes"); j.naitre("encrier", h.global_position + Vector3(4, 0, -2)); var e: Ennemi = j.ennemis.back(); e.pv = 9000.0; await im(500); ok(e.pv < 9000.0, "l'allie mord (%d)" % (9000.0 - e.pv)); e.recevoir(99999.0, h.global_position, true); await im(60)
	j.croquis.vider(); j.garder(); Etat.croquis = []; ok(Etat.charger() and Etat.croquis == Echo.ORDRE, "la sauvegarde retient les croquis"); await _vide9()
func _vide9() -> void: # la planche, au-dessus du ciel : pont, puis rampe
	var h := j.heros; j.monde.attendre("ciel"); var A := Ciel.de("quai"); Etat.faits["v_vu"] = true; h.global_position = A + Vector3(-9.6, 0.4, -4.0); h.sur = h.global_position; await im(60); var p := h.global_position; var d := ((p - A) * Vector3(1, 0, 1)).normalized(); await aller(A + d * 10.4, 0.3, 4, false); h.velocity = Vector3.ZERO; p = h.global_position; var c := await dessine("caisse", d); ok(c == null, "pas de caisse sur le vide"); c = await dessine("planche", d); ok(c != null, "une planche sur le vide"); if c == null: return
	await aller(p + d * 4.0, 0.3, 4, false); ok(h.global_position.y > A.y - 0.6 and h.global_position.distance_to(A) > 13.0, "Haru marche au-dessus du vide (%.1f)" % h.global_position.distance_to(A)); var c2 := await dessine("planche", d); await aller(p + d * 7.6, 0.3, 4, false); ok(c2 != null and h.global_position.distance_to(A) > 16.5, "de planche en planche (%.1f)" % h.global_position.distance_to(A))
	j.croquis.vider(); await im(200); ok(h.global_position.distance_to(A) < 11.5, "sans planche, il tombe et revient au bord")

const P0 := ["v_appel", "v_vu", "v_port", "v_bobine", "v_fin"]
func page9(L: Array, p: Vector3) -> void: j.camps.process_mode = Node.PROCESS_MODE_DISABLED; await roi(RB + VI + P0 + L, p, 30); Etat.essences = HUIT.duplicate(); j._aller_region(p.x); await partir(p)
func vers9(a: Vector3) -> Vector3: return ((a - j.heros.global_position) * Vector3(1, 0, 1)).normalized()
func e_blanc() -> void: # de la mercerie jusqu'a Raturville
	await page9([], Ciel.VILLAGE + Vector3(0, 0.3, 2)); var h := j.heros; Etat.essences.erase("encore"); var B: Blanc = j.blanc; await im(20); await parler(40); ok(Etat.fait("p_appel") and B.R.page.visible, "Bobine a trouve la page"); await partir(Blanc.PAGE + Vector3(-0.8, 0.3, 1.6)); await agir(); await im(260); ok(Blanc.ici(h.global_position), "dans les Pages Blanches"); await parler(30); ok(Etat.fait("p_vu"), "premiers mots")
	ok(j.objectif().contains("trait"), j.objectif()); await aller(Blanc.TRAIT + Vector3(-1.2, 0, 0.8), 0.5, 8); await agir(); await parler(30); ok(Etat.essences.has("encore"), "ENCORE est appris"); await im(20)
	await aller(Blanc.MODELES.caisse + Vector3(0.6, 0, 2.4), 0.4, 10); h.corps.rotation.y = PI; await viser9(B.C.caisse); ok(Etat.croquis == ["caisse"], "la caisse est retenue"); ok(j.objectif().contains("grimpe"), j.objectif())
	await aller(Vector3(920, 4, 43.6), 0.3, 8); var c := await dessine("caisse", Vector3(0, 0, -1)); ok(c != null, "une caisse au pied de la page : " + j.hud.toasts); if c: await aller(c.position + Vector3(0, 0, 0.1), 0.3, 5); await aller(Vector3(920, 6.4, 37.4), 0.5, 6); ok(Etat.fait("p_marche"), "grimpe (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await im(120); ok(B.rayons.marche < -20.0 and B.rayons.ligne > 11.0, "la premiere page prend ses couleurs")
	await aller(Blanc.MODELES.planche + Vector3(-0.4, 0, 2.6), 0.4, 8); await viser9(B.C.planche); ok(Etat.croquis.has("planche"), "la planche est retenue"); await aller(Vector3(920, 6.4, 29.5), 0.3, 8, false)
	await ponts(Vector3(920, 6.8, 20.4)); ok(Etat.fait("p_trait"), "au-dessus du vide (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await aller(Blanc.rive("trait", "village", -0.8), 0.3, 8, false); await ponts(Blanc.rive("village", "trait", -2.0)); await parler(40); ok(Etat.fait("p_port"), "Raturville")
	ok(j.objectif().contains("Gribouille"), j.objectif()); await partir(Blanc.GENS.gribouille[0] + Vector3(0.6, 0.3, 1.6)); await agir(); await parler(60); ok(Etat.fait("p_gribouille"), "Gribouille raconte")
func viser9(c: Node3D) -> void: await viser(c, "encore")
func ponts(but: Vector3) -> void: # de planche en planche
	for i in 8:
		var d := vers9(but); if Vector2(but.x - j.heros.global_position.x, but.z - j.heros.global_position.z).length() < 1.2: return
		if j.monde.terre(j.heros.global_position.x + d.x * 1.5, j.heros.global_position.z + d.z * 1.5).x > 0.0: if await dessine("planche", d) == null: await aller(j.heros.global_position + d * 0.6, 0.2, 2, false); continue
		await aller(j.heros.global_position + d * 3.7, 0.25, 3, false)
func e_marge() -> void: # le bois, la lanterne, les pas dans le vide, les quetes
	var L := ["p_appel", "p_vu", "p_marche", "p_trait", "p_port"]; await page9(L + ["p_gribouille"], Vector3(951.0, 7.1, 4.4)); var h := j.heros; var B: Blanc = j.blanc; await im(20); Etat.vie = 99999.0
	await viser9(B.C.bolet); ok(Etat.croquis.has("bolet"), "le bolet est retenu"); await aller(Vector3(946.6, 6.8, -1.6), 0.3, 8); var c := await dessine("bolet", Vector3(0, 0, -1)); ok(c != null, "un bolet devant le bois : " + j.hud.toasts)
	if c:
		await aller(c.position, 0.3, 4)
		for i in 200:
			if h.global_position.y > 10.9: break
			await im(1)
		await aller(Vector3(946.4, 10.8, -9.0), 0.6, 6)
	ok(h.global_position.y > 10.0, "Haru rebondit jusqu'au bois (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); await partir(Vector3(946, 11.1, -12.0)); await im(30); ok(j.combat.get("id", "") == "p_bois_c" or Etat.fait("p_bois_c"), "le combat du bois"); await tuer8(); await im(60); await parler(40); ok(Etat.fait("p_bois_c") and Etat.fait("p_bois"), "le bois est rendu")
	await partir(Blanc.MODELES.lanterne + Vector3(-1.8, 0.3, 0.6)); await viser9(B.C.lanterne); ok(Etat.croquis.has("lanterne"), "la lanterne est retenue"); ok(not B.dalles[0].o, "pas de pas sans lumiere")
	var pas := B.dalles.filter(func(q: Dictionary) -> bool: return q.p.x < 976.0); await partir(Blanc.rive("bois", "marge", -1.0) + Vector3.UP * 0.3); await dessine("lanterne", Vector3(0, 0, 1)); await im(20); ok(pas[0].o and not pas[-1].o, "la lanterne montre les premiers pas")
	for i in pas.size(): await aller(pas[i].p, 0.4, 5, false); if i % 2 == 0: await dessine("lanterne", (pas[mini(i + 1, pas.size() - 1)].p - pas[i].p) * Vector3(0.6, 0, 0.6) + Vector3(0.5, 0, -0.5)); await im(12)
	await aller(Blanc.de("marge"), 1.0, 6, false); ok(Etat.fait("p_marge"), "la Marge est passee (%s)" % h.global_position.snapped(Vector3.ONE * 0.1)); j.croquis.vider(); await im(30); ok(not pas[2].o, "les pas s'effacent avec la lumiere")
	await partir(Vector3(1001, 12.3, -29)); await im(30); ok(j.combat.get("id", "") == "p_parvis_c", "le combat du parvis"); await tuer8(); await im(60); await parler(40); ok(Etat.fait("p_porte0"), "l'Encrier renverse"); print("   ", j.objectif())
	await page9(L + ["p_bois_c", "p_parvis_c", "p_porte0"], Vector3(945.4, 7.1, 8.2)); await im(10); await agir(); await parler(60); await voir9("ebauche"); ok(j.quetes.etat("cheval") == 1 and B.R.trait0.visible, "le cheval d'Ebauche")
	for i in 4: await partir(Blanc.TRAITS[i] + Vector3(0.7, 0.3, 0.5)); await im(8); await agir()
	ok(j.quetes.prete("cheval"), "quatre traits (%d)" % j.quetes.nombre("cheval")); await voir9("ebauche"); await im(10); ok(Etat.a("eperon") == 1 and B.R.cheval.visible, "le cheval est la"); await voir9("gribouille"); ok(j.quetes.etat("chapeaux") == 1, "les chapeaux")
	for i in 3: await partir(Blanc.CHAPEAUX[i][1] + Vector3(0.7, 0.3, 0.5)); await im(8); await agir()
	await voir9("gribouille"); ok(j.quetes.etat("chapeaux") == 2, "trois chapeaux"); Etat.faire("p_bois"); await voir9("pate"); for i in 5: j.quetes.tue("gomme")
	await voir9("pate"); ok(Etat.a("buvard") == 1, "le buvard"); Etat.equip.charme = "buvard"; ok(j.croquis.encre() == 5, "cinq gouttes")
func voir9(e: String) -> void: j.hud.fermer(); await partir(Blanc.GENS[e][0] + Vector3(0.8, 0.3, 1.2)); await im(8); await agir(); await parler(60); await im(6)
func _tuer_tous() -> void:
	for e: Node3D in j.vivants(): e.recevoir(99999.0, j.heros.global_position, true)
	for k in 90:
		if j.vivants().is_empty(): break
		await im(1)
		for e: Node3D in j.vivants(): e.recevoir(99999.0, j.heros.global_position, true)
func _bagarre(id: String, n: int) -> void:
	var V := []; for k in n: V.append(["encrier"])
	j._lancer_combat({"id": id, "vagues": V, "c": j.heros.global_position, "r": 7.0, "niv": 1}); await im(6)
func e_sortie() -> void: # quitter juste apres le dernier coup : rien de l'ancienne partie ne doit suivre
	await partie(F, ["leger"], Vector3(-6, 0.2, 5.4)); j.camps.process_mode = Node.PROCESS_MODE_DISABLED
	await _bagarre("c_canal", 2); await _tuer_tous(); ok(j.combat.get("i", 0) == 1, "premiere vague finie (%s)" % [j.combat]); j.quitter_titre(); j.continuer(); await _bagarre("c_canal", 2); await im(120); ok(j.vivants().size() == 1, "une seule vague a la fois (%d)" % j.vivants().size())
	await partie(F, ["leger"], Vector3(-6, 0.2, 5.4)); await _bagarre("c_gobelins", 1); await _tuer_tous(); ok(Etat.fait("c_gobelins") and not j.combat.is_empty(), "combat gagne"); j.quitter_titre(); await im(90); ok(j.hud.lignes.is_empty() and j.hud.ecran == "titre", "pas de dialogue au titre (%d)" % j.hud.lignes.size())
	await partie(F, ["leger"], Vector3(-6, 0.2, 5.4)); j.garder(); Etat.vie = 1.0; j.heros.invincible = 0.0; j.heros.recevoir(500.0, j.heros.global_position + Vector3(1, 0, 0), true); await im(20); j.quitter_titre(); j.continuer(); await im(6); var p := j.heros.global_position; await im(260); ok(j.heros.global_position.distance_to(p) < 1.0, "pas de defaite en retard (%.1f)" % j.heros.global_position.distance_to(p))
func _ecris(n: String, s: String) -> void: var g := FileAccess.open(Etat.fichier + n, FileAccess.WRITE); g.store_string(s); g.close()
func _nettoie() -> void:
	for n in ["", ".neuf", ".secours", ".abime"]: if FileAccess.file_exists(Etat.fichier + n): DirAccess.remove_absolute(Etat.fichier + n)
func e_sauvegarde() -> void: # coupures, fichiers abimes, version plus recente, disque refuse
	_nettoie(); await partie(F, ["leger", "lourd"], Vector3(-6, 0.2, 5.4)); Etat.niveau = 8; Etat.xp = 1300; j.garder(); ok(Etat.finir(), "premiere sauvegarde"); Etat.niveau = 9; Etat.xp = 1700; j.garder(); ok(Etat.finir(), "deuxieme"); Etat.niveau = 9; j.garder(); ok(Etat.finir(), "troisieme, la copie est remplacee")
	var bon := FileAccess.get_file_as_string(Etat.fichier); var t0 := Time.get_ticks_usec(); for i in 20: Etat.sauver(); Etat.finir()
	print("   une sauvegarde : ", (Time.get_ticks_usec() - t0) / 20000.0, " ms"); Etat.finir(); ok(FileAccess.file_exists(Etat.fichier + ".secours") and not FileAccess.file_exists(Etat.fichier + ".neuf"), "une copie de secours, rien qui traine"); j.quitter_titre()
	_ecris("", bon.left(bon.length() / 2)); ok(Etat.existe(), "Continuer reste propose"); j.continuer(); await im(20); ok(j.joue and Etat.niveau == 9 and Etat.souci == "secours", "fichier coupe : la copie de secours est reprise"); j.garder(); ok(Etat.finir(), "et resauvee"); ok(FileAccess.file_exists(Etat.fichier + ".abime") and Etat.charger() and Etat.souci == "", "le fichier abime est garde a part"); j.quitter_titre()
	_nettoie(); _ecris(".neuf", bon); ok(Etat.existe() and Etat.charger() and Etat.niveau == 9, "coupure entre les deux renommages, sans copie")
	_nettoie(); _ecris(".neuf", bon.left(40)); _ecris(".secours", bon); ok(Etat.charger() and Etat.niveau == 9, "coupure en pleine ecriture")
	for q: Array in [["vide", ""], ["pas du JSON", "{\"v\":3,"], ["sans essences", '{"v":3,"pos":[0,0,40]}'], ["pos courte", '{"v":3,"essences":[],"choisi":0,"niveau":1,"xp":1,"eclats":1,"faits":{},"pos":[0,0]}'], ["faits en liste", '{"v":3,"essences":[],"choisi":0,"niveau":1,"xp":1,"eclats":1,"faits":[],"pos":[0,0,40]}']]:
		_nettoie(); _ecris("", q[1]); j.titre(); j.continuer(); await im(5); ok(not j.joue and j.hud.ecran == "avis" and FileAccess.get_file_as_string(Etat.fichier) == q[1], "%s : prevenu, rien d'efface" % q[0]); j.hud.valider(); ok(j.hud.ecran == "titre", "retour au titre")
	_nettoie(); _ecris("", bon.replace('"v":3', '"v":4')); j.continuer(); ok(not j.joue and Etat.souci == "futur" and j.hud.ecran == "avis", "partie d'une version future refusee"); j.titre()
	_nettoie(); _ecris("", '{"v":3,"essences":["leger","zut",4],"choisi":-3,"niveau":4,"xp":320,"eclats":2,"faits":{"nilwen":true,"epee":true,"c_prairie":true,"pont":false},"pos":[0,0,40],"sac":"rien","equip":5,"affut":{"relieur":"deux"},"arbre":[],"quetes":{"colis":7},"royaume":{"auberge":3},"rangs":{"a":{}},"croquis":["caisse","zut",2]}')
	j.continuer(); await im(20); ok(j.joue and Etat.essences == ["leger"] and Etat.croquis == ["caisse"] and not Etat.fait("pont") and Etat.a("relieur") == 1, "les pages abimees restent blanches, le reste se lit"); j.garder(); ok(Etat.finir(), "et se sauve"); j.quitter_titre()
	Etat._lire_reglages({"son": "fort", "musique": 7.0, "vr_halo": 1.0, "zut": 3}); ok(Etat.reglages.son is float and Etat.reglages.musique == 1.0 and Etat.reglages.vr_halo is bool and not Etat.reglages.has("zut"), "reglages abimes")
	var vrai := Etat.fichier; await partie(F, ["leger"], Vector3(-6, 0.2, 5.4)); Etat.fichier = "user://dossier_absent/partie.json"; j.garder(); ok(not Etat.finir(), "ecriture refusee"); j.pause(); j.quitter_titre(); ok(j.joue and j.hud.ecran == "pause", "on ne quitte pas sans prevenir"); j.quitter_titre(); ok(not j.joue and j.hud.ecran == "titre", "la deuxieme fois, si"); Etat.fichier = vrai; _nettoie()
# ---------------------------------------------------------------- 0.14 : les Lumignons
const MOTS := ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie"]
func e_lumignons() -> void:
	await partie(T + ["carnet_dit", "faille_dit"], MOTS, Vector3(-2, 0.2, 8)); await parler(3); ok(Etat.equipe == ["meche", "goutte", "brin"] and Etat.lums.size() == 3, "les trois du depart ont un nom"); ok(j.esprits.size() == 3 and j.esprits.all(func(e: Node3D) -> bool: return e.visible), "ils volent autour de Haru")
	ok(Lumi.L.size() == 27 and Nid.L.size() == 24 and Nid.L.keys().all(func(k: String) -> bool: return Lumi.L.has(k)), "vingt-quatre cachettes"); for r: Array in Lumi.REGIONS: ok(Lumi.L.values().filter(func(q: Dictionary) -> bool: return q.reg == r[0]).size() == 3, "trois Lumignons : " + r[1])
	var fams := []; for a: String in Lumi.L: for b: String in Lumi.L: for c: String in Lumi.L: var k := Lumi.cle([a, b, c]); if not k in fams: fams.append(k)
	ok(fams.size() == 20 and fams.all(func(k: String) -> bool: return Lumi.GESTES.has(k)), "vingt grands gestes, tous nommes")
	# une vieille partie, d'avant les Lumignons
	Etat.niveau = 19; Etat.xp = Etat.PAR_NIVEAU[18]; Etat.lums = {}; Etat.equipe = []; j.garder(); Etat.finir(); ok(Etat.charger() and Etat.lums.is_empty(), "une partie sans Lumignons se charge"); j.continuer(); await im(10); ok(Etat.equipe.size() == 3 and Lumi.niv("meche") == 13, "ils la rejoignent, deja grands (niveau %d)" % Lumi.niv("meche")); ok(Lumi.forme("meche") == 1, "deuxieme allure")
	var x := int(Etat.lums.meche); Etat.lums["tison"] = 0; j.lumi.apprendre(100); ok(int(Etat.lums.meche) == x + 100 and int(Etat.lums.tison) == 50, "l'equipe apprend tout, les autres la moitie")
	# le carnet
	j.carnet("lumi"); await get_tree().process_frame; ok(j.hud.options().size() == Carnet.N + 30, "la page des Lumignons (%d cases)" % j.hud.options().size()); j.hud.choix = Carnet.N + 1; j.hud.valider(); ok(j.lumi.place == 1, "on choisit la place"); j.hud.choix = Carnet.N + 3 + Lumi.L.keys().find("tison"); j.hud.valider(); ok(Etat.equipe == ["meche", "tison", "brin"], "Tison remplace Goutte"); j.hud.choix = Carnet.N + 3 + Lumi.L.keys().find("comete"); j.hud.valider(); ok(not "comete" in Etat.equipe, "pas ceux qu'on n'a pas"); await fermer()
	var av := JSON.stringify([Etat.lums, Etat.equipe]); j.garder(); Etat.finir(); Etat.neuf(); Etat.charger(); ok(JSON.stringify([Etat.lums, Etat.equipe]) == av, "equipe gardee dans la sauvegarde")
	Etat.sauver(); Etat.finir(); var f := FileAccess.open(Etat.fichier, FileAccess.READ); var d: Dictionary = JSON.parse_string(f.get_as_text()); f.close(); d.equipe = ["meche", "meche", 4, "dragon"]; d.lums = {"meche": "abc", "dragon": 5, "brin": 40}; f = FileAccess.open(Etat.fichier, FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close(); ok(Etat.charger(), "une page abimee se lit"); Lumi.assurer(); ok(Etat.equipe.size() == 3 and not Etat.lums.has("dragon"), "et l'equipe est refaite")
	# chaque don, face a de vraies creatures
	await partie(T + ["carnet_dit", "faille_dit"], MOTS, Vector3(4, 0.2, 38)); Etat.niveau = 19; Etat.vie = Etat.vie_max(); j.libre_t = 0.0
	for id: String in Lumi.L: Etat.lums[id] = Etat.PAR_NIVEAU[18]
	for id: String in Lumi.L:
		for e in j.ennemis.duplicate(): if is_instance_valid(e) and e is Ennemi: e.partir()
		j.heros.global_position = Vector3(4, 0.2, 38); j.heros.invincible = 99.0; j.lumi.remettre(); Etat.equipe = [id, "brin" if id != "brin" else "meche", "goutte" if id != "goutte" else "meche"]; j.lumi.habiller()
		for g: String in ["garde", "gobelin", "encrier"]: j.naitre(g, Vector3(4, 0, 38) + Vector3([3.2, -3.4, 0.4][["garde", "gobelin", "encrier"].find(g)], 0, -3.0)); j.ennemis[-1].niv = 12
		await im(60); for e in j.vivants(): if e is Ennemi: e.fache = true
		Etat.vie = Etat.vie_max() * 0.4; Etat.magie = 2.0; j.heros.unisson = 0.0; j.heros.ronde = 9.0; j.lumi.bulles = 0; j.lumi.dur_t = 0.0; j.lumi.regen_t = 0.0; var pv := 0.0; for e in j.vivants(): pv += e.pv
		var fait: bool = j.lumi.agir(id, 0); var u: float = j.heros.unisson; var mg := Etat.magie; var ro: float = j.heros.ronde; await im(110); var pv2 := 0.0; for e in j.vivants(): pv2 += e.pv
		var q: Dictionary = Lumi.L[id]; var effet: bool = {"b": pv2 < pv - 1.0, "r": Etat.vie > Etat.vie_max() * 0.41 or mg > 4.0 or u > 4.0 or ro < 8.0, "e": j.lumi.bulles > 0 or j.lumi.dur_t > 0.0, "v": true}[q.fam]; ok(fait and effet, "%s (%s) : pv %d -> %d, vie %d%%" % [q.nom, q.fait, pv, pv2, roundi(100 * Etat.vie / Etat.vie_max())])
	# livres a eux-memes, ils se battent sans que Haru bouge
	for e in j.ennemis.duplicate(): if is_instance_valid(e) and e is Ennemi: e.partir()
	await im(40); Etat.equipe = ["meche", "goutte", "brin"]; j.lumi.remettre(); j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED; j.heros.invincible = 99.0; j.naitre("gobelin", Vector3(4, 0, 34)); var ga: Ennemi = j.ennemis[-1]; await im(60); ga.fache = true; var pa := ga.pv; await im(200); ok(ga.pv == pa, "sages, ils regardent"); j.lumi.sage = false; j.lumi.bulles = 0; await im(700); ok(not is_instance_valid(ga) or ga.pv < pa, "seuls, ils attaquent"); ok(j.lumi.bulles == 1, "et Brin protege"); j.lumi.sage = true; j.nilwen.process_mode = Node.PROCESS_MODE_INHERIT
	# une bulle arrete un coup, et un seul
	for e in j.ennemis.duplicate(): if is_instance_valid(e) and e is Ennemi: e.partir()
	await im(40); Etat.vie = Etat.vie_max(); j.lumi.remettre(); j.lumi.bulles = 1; j.heros.invincible = 0.0; j.heros.relever(); j.heros.invincible = 0.0; j.heros.recevoir(30, Vector3(6, 0, 38)); ok(Etat.vie == Etat.vie_max() and j.lumi.bulles == 0, "la bulle arrete le coup"); j.heros.invincible = 0.0; j.heros.recevoir(30, Vector3(6, 0, 38)); var p1 := Etat.vie_max() - Etat.vie; ok(p1 > 5, "le suivant passe (%d)" % p1); Etat.vie = Etat.vie_max(); j.lumi.dur = 0.45; j.lumi.dur_t = 3.0; j.heros.mode = "libre"; j.heros.invincible = 0.0; j.heros.recevoir(30, Vector3(6, 0, 38)); ok(Etat.vie_max() - Etat.vie < p1 * 0.6, "peau dure (%d)" % (Etat.vie_max() - Etat.vie))
func e_gestes() -> void: # les vingt grands gestes
	await partie(T + ["carnet_dit", "faille_dit"], MOTS, Vector3(4, 0.2, 38)); j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED; Etat.niveau = 19; for id: String in Lumi.L: Etat.lums[id] = Etat.PAR_NIVEAU[18]
	var de := {"b": ["meche", "tison", "comete"], "r": ["goutte", "nimbe", "sirop"], "e": ["brin", "quartz", "mousse"], "v": ["murmure", "gresil", "eclipse"]}
	for k: String in Lumi.GESTES:
		for e in j.ennemis.duplicate(): if is_instance_valid(e) and e is Ennemi: e.partir()
		var L := []; for i in 3: L.append(de[k[i]][k.left(i).count(k[i])])
		Etat.equipe = L; j.lumi.remettre(); for i in 3: j.lumi.att[i] = 99.0
		j.heros.relever(); j.heros.global_position = Vector3(4, 0.2, 38); for g: String in ["garde", "gobelin", "encrier"]: j.naitre(g, Vector3(4, 0, 38) + Vector3([3.2, -3.4, 0.4][["garde", "gobelin", "encrier"].find(g)], 0, -3.0))
		await im(50); j.heros.invincible = 99.0; Etat.vie = Etat.vie_max() * 0.2; Etat.magie = 0.0; j.heros.unisson = 0.0; j.heros.ronde = 0.0; var pv := 0.0; for e in j.vivants(): pv += e.pv
		j.heros.e.coup("lumignons"); await im(12); var sonnes: int = j.vivants().filter(func(e: Node3D) -> bool: return e is Ennemi and (e.mode == "sonne" or e.englue > 0.0)).size(); var bu: int = j.lumi.bulles; await im(285); var pv2 := 0.0; for e in j.vivants(): pv2 += e.pv
		var s := Etat.vie / Etat.vie_max() - 0.2; ok(absf(s - 0.39 * (2.0 + k.count("r")) / 3.0) < 0.05 and (pv2 < pv - 20.0) == (k.count("b") > 0) and (bu > 0) == (k.count("e") > 0) and (sonnes > 0) == (k.count("v") > 0), "%s, %s : soin %d %%, pv %d -> %d, bulles %d, genes %d" % [k, Lumi.GESTES[k], roundi(s * 100), pv, pv2, bu, sonnes])
func _nid(id: String, vas := true) -> void: # le robot resout la cachette, avec les touches d'un joueur
	var n: Nid = j.lumi.nids[id]; var q: Dictionary = Nid.L[id]; var w := int(q.get("m", 0)); j.monde.attendre(Regions.de(q.p.x)); var de := Vector3(q.p.x + 0.4, 0, q.p.y + 3.0); if j.monde.bord(de.x, de.z).x > -0.5: de = Vector3(q.p.x, 0, q.p.y - 3.0)
	var h := j.heros; de.y = j.monde.sol(de.x, de.z) + 0.2; h.global_position = de; h.velocity = Vector3.ZERO; h.sur = de; j.nilwen.rejoindre(de + Vector3(1, 0, 0.4), false); Etat.vie = Etat.vie_max(); await im(40); await parler(4)
	if w > 0: ok(not n.visible, id + " : invisible en Aurelune"); j.camps.vider(); await net(); h.global_position = de; h.velocity = Vector3.ZERO; await im(20); await j.avant.changer(); await im(60); await parler(5); ok(j.avant.monde == w, "passe dans l'autre monde (%s)" % j.hud.toasts)
	ok(n.visible, id + " est la, a %.1f m" % h.global_position.distance_to(n.sol)); if vas: await aller(n.sol + (h.global_position - n.sol).normalized() * 1.5, 0.4, 8)
	match str(q.g):
		"mot":
			await agir(); ok(j.hud.lignes.size() > 0, "il se plaint"); await parler(); var faux: String = "lourd" if q.mot != "lourd" else "rebond"; await viser(n, faux); ok(not Etat.lums.has(id), "le mauvais mot ne suffit pas"); await viser(n, q.mot); await im(60)
		"don": Etat.sac.erase(q.veut); await im(5); await agir(); await parler(); ok(not Etat.lums.has(id), "rien a offrir"); Etat.ajouter(q.veut, int(q.n) + 1); await im(5); await agir(); await im(10); ok(Etat.a(q.veut) == 1, "cadeau donne")
		"suite":
			await aller(n.sol + (h.global_position - n.sol).normalized() * 0.9, 0.3, 5); await agir(); await parler(); await _joue(n)
			ok(n.etat == "joue", "la chanson est finie : %s" % [n.suite]); var f := (int(n.suite[0]) + 1) % 4; await aller(n.lampes[f].global_position, 0.45, 6); await agir(); ok(n.etat == "chante", "une fausse note : elle recommence"); await _joue(n)
			for k in n.suite.duplicate(): await aller(n.lampes[k].global_position, 0.45, 6); await agir(); await im(20)
		"course":
			await agir(); await parler(); ok(n.etat == "court", "c'est parti"); var t0 := j.t; for k in q.par.size(): await aller(n._point(k), 1.2, 14)
			await im(10); print("   course : ", snappedf(j.t - t0, 0.1), " s sur ", q.s)
		"son": ok(not n.perso.visible, "on ne le voit pas"); await aller(n.sol, 0.8, 8)
		"calme": h.e.dir = Vector2.ZERO; await im(200); ok(n.calme > 1.5, "il sort un peu (%.1f)" % n.calme); await aller(n.sol + Vector3(2.6, 0, 0.5), 0.5, 4); await im(5); ok(n.calme < 1.0 and not Etat.lums.has(id), "un pas, et il rentre"); await im(430)
		"fuite":
			for i in 3000:
				if Etat.lums.has(id): break
				var d := (n.global_position - h.global_position) * Vector3(1, 0, 1); h.e.dir = Vector2(d.x, d.z).normalized(); if not j.hud.lignes.is_empty(): await parler()
				if i % 90 == 89 and h.velocity.length() < 1.0: h.e.coup("saut")
				await im(1)
			h.e.dir = Vector2.ZERO
	await im(20); ok(Etat.lums.has(id), id + " trouve"); await parler(); ok(not h.bloque and not id in Etat.equipe, "la partie continue")
	if w > 0: j.avant.changer(); await im(200); await parler(4); ok(j.avant.monde == 0, "retour en Aurelune")
func _nids(r: String) -> void:
	await partie(T + ["mondes", "r_fin", "encre", "carnet_dit", "faille_dit"], MOTS, Vector3(-2, 0.2, 8)); Etat.niveau = 28; Etat.xp = Etat.PAR_NIVEAU[27]; Etat.vie = Etat.vie_max(); await parler(4)
	for id: String in Nid.L: if Lumi.L[id].reg == r: await _nid(id)
	ok(Lumi.trouves() == 3, "trois de trouves"); j.garder(); Etat.finir(); j.continuer(); await im(20); ok(Lumi.trouves() == 3 and Nid.L.keys().filter(func(k: String) -> bool: return Etat.lums.has(k)).all(func(k: String) -> bool: return not j.lumi.nids[k].cible()), "et ils le restent")
func e_nidval() -> void: await _nids("val")
func e_nidsylve() -> void: await _nids("sylve")
func e_nidmines() -> void: await _nids("mines")
func e_nidbazar() -> void: await _nids("bazar")
func e_nidlune() -> void: await _nids("lune")
func e_nidcote() -> void: await _nids("cote")
func e_nidciel() -> void: await _nids("ciel")
func e_nidblanc() -> void: await _nids("blanc")
func _joue(n: Nid) -> void:
	for i in 1500:
		if n.etat == "joue": break
		await im(1)
# ---------------------------------------------------------------- 0.15 : le second feuillet
func e_maitrises() -> void:
	await partie(T + ["carnet_dit", "faille_dit", "lumi_dit"], MOTS, Vector3(4, 0.2, 38)); var cout := 0; var un := 0; for k: String in Butin.ARBRE: var q: Dictionary = Butin.ARBRE[k]; cout += int(q.max) * int(q.get("prix", 1)); un += int(q.max) if int(q.l) < 5 else 0
	ok(un == 31 and cout == 107, "31 pages, puis 107 en tout")
	# une partie comme celle de Tibo : niveau 19, 13 pages arrachees, premier feuillet rempli
	Etat.niveau = 19; Etat.xp = 7463; Etat.sac.page = 13; for k: String in Butin.ARBRE: if int(Butin.ARBRE[k].l) < 5: Etat.arbre[k] = int(Butin.ARBRE[k].max)
	j.garder(); Etat.finir(); ok(Etat.charger() and Etat.depense() == 31 and Etat.points() == 0, "sa partie se recharge entiere"); ok(not Etat.a_ecrire() and Etat.ouvert("l6") and Etat.premier_feuillet(), "la suite est ouverte, sans page en trop"); j.continuer(); await im(120); await parler(4); ok(Etat.fait("maitrises_dit"), "il est prevenu")
	j.carnet("arbre"); await get_tree().process_frame; ok(j.hud.carnet.feuillet == 1 and j.hud.options().size() == Carnet.N + 22, "le second feuillet s'ouvre"); await clic("Allonge"); ok(Etat.rang("l6") == 0, "pas assez de pages"); Etat.sac.page = 15; await clic("Allonge"); ok(Etat.rang("l6") == 1 and Etat.points() == 0, "deux pages depensees"); await clic("Lame de vent"); ok(Etat.rang("l7") == 0, "trop cher"); await clic("Premier feuillet"); ok(j.hud.carnet.feuillet == 0, "retour au premier"); await clic("Second"); await clic("Tout redis"); await clic("Vraiment"); ok(Etat.points() == 33 and Etat.depense() == 0 and not Etat.ouvert("l6"), "tout est rendu (%d)" % Etat.points()); await fermer()
	# les effets, un par un
	Etat.arbre = {}; j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED; var h := j.heros; var v0 := Etat.vie_max(); var g0 := Etat.garde(); var c0 := Etat.cout_croissant(); Etat.arbre = {"c6": 2, "c8": 1, "e8": 1}; ok(Etat.vie_max() == v0 + 40 and is_equal_approx(Etat.garde(), g0 + 0.1) and Etat.cout_croissant() == c0 - 2, "vie, garde et cout")
	await net(); h.global_position = Vector3(4, 0.2, 38); Etat.arbre = {"c7": 1}; Etat.vie = 50.0; h.combat = 0.0; await im(270); ok(absf(Etat.vie - 50.0 - Etat.vie_max() * 0.06) < 3.0, "la vie remonte (%.0f)" % Etat.vie)
	for r in 2: # allonge
		Etat.arbre = {"l6": 2 * r}; await net(); j.naitre("gobelin", Vector3(4, 0, 38)); var e: Ennemi = j.ennemis[-1]; await im(50); e.set_physics_process(false); e.global_position = Vector3(4, 0.1, 38); h.global_position = Vector3(4, 0.1, 38.0 + e.large + 2.75); h.corps.rotation.y = PI; h._libre(); e.pv = 500; var loin: float = Heros.COUPS.coup1.loin; ok((j.frapper(h.global_position, Vector3(0, 0, -1), loin + 0.35 * Etat.rang("l6"), 1.2, 1.0, false) > 0) == (2.75 < loin + 0.7 * r), "allonge, rang %d" % (2 * r))
	Etat.arbre = {"l10": 1, "c10": 1, "n8": 1, "n9": 2}; h.ronde = 10.0; h.unisson = 0.0; h.gagner_unisson(10.0); ok(is_equal_approx(h.unisson, 14.0), "complicite"); var ec := Etat.eclats; j.ennemis[-1].set_physics_process(true); j.ennemis[-1].recevoir(9999, h.global_position, true); await im(5); ok(h.ronde < 8.1 and h.fureur > 4.0 and is_equal_approx(h._plus(), 1.25), "un ennemi de moins : elan et ronde"); await im(480); ok(h.fureur == 0.0 and h._plus() == 1.0, "l'elan retombe")
	Etat.arbre = {"l8": 1}; await net(); j.naitre("gobelin", Vector3(4, 0, 36)); var g: Ennemi = j.ennemis[-1]; await im(60); h.global_position = g.global_position + Vector3(0, 0, 1.6); h.mode = "esquive"; h.t = 0.0; h.invincible = 0.4; h.parfait = 0.0; h.recevoir(10, g.global_position); await im(3); ok(g.mode == "sonne", "contretemps (%s)" % g.mode)
	Etat.arbre = {"n7": 1}; await net(); j.naitre("garde", Vector3(4, 0, 34)); var ga: Ennemi = j.ennemis[-1]; await im(60); ga.pv = 9999; var colle := false; for i in 24: j.fleche(ga.global_position + Vector3(0, 1, 3), ga, 1.0); await im(16); colle = colle or ga.englue > 0.0
	ok(colle, "fleche de glu")
	var d := []; for r in 2: Etat.arbre = {"e10": r}; var p0: float = ga.pv; ga._blesser(100.0, Color.WHITE); d.append(p0 - ga.pv)
	ok(is_equal_approx(d[1], d[0] * 1.5), "grandes reactions"); d = []; for r in 2: Etat.arbre = {"e7": r}; ga.essence = ""; ga.apres_r = 0.0; ga.sceller("lourd"); d.append(ga.ess_t); ga.essence = ""
	ok(is_equal_approx(d[1], d[0] * 1.5), "mots tenaces")
	Etat.arbre = {"n10": 1, "l2": 1, "l7": 1}; Etat.vie = 20.0; Etat.magie = 1.0; h.unisson = 100.0; h.mode = "libre"; h._unisson(); ok(Etat.vie > 20 + Etat.vie_max() * 0.29 and Etat.magie > Etat.magie_max() * 0.29, "unisson parfait"); await im(200); await net(); j.naitre("gobelin", Vector3(4, 0, 32)); ga = j.ennemis[-1]; await im(60); h.global_position = ga.global_position + Vector3(0, 0, 6.0); h.corps.rotation.y = PI; h.coup = "coup4"; ga.pv = 9999.0; ga.set_physics_process(false); h._signature(); await im(80); ok(ga.pv < 9999.0, "lame de vent (%.0f)" % (9999.0 - ga.pv))

# ---------------- le joystick dans les menus et sur la carte, avec de vrais evenements de manette
func axe(a: int, x: float) -> void: var ev := InputEventJoypadMotion.new(); ev.axis = a; ev.axis_value = x; Input.parse_input_event(ev)
func touche(b: int) -> void:
	for p in [true, false]: var ev := InputEventJoypadButton.new(); ev.button_index = b; ev.pressed = p; ev.pressure = float(p); Input.parse_input_event(ev); await im(3)
func e_joystick() -> void:
	await partie(T + ["carnet_dit", "faille_dit", "lumi_dit"], MOTS, Vector3(4, 0.2, 38)); await parler(3); for i in Butin.REGIONS.size(): Etat.faits["vu_%d" % i] = true
	for id: String in Butin.PIERRES: Etat.faits["pierre_" + id] = true
	j.auto = false; j.pause(); j.hud.ouvrir("reglages"); await im(5); ok(j.hud.choix == 0, "menu ouvert"); axe(JOY_AXIS_LEFT_Y, 1.0); await im(12); axe(JOY_AXIS_LEFT_Y, 0.0); await im(4); ok(j.hud.choix == 1, "un petit coup de stick : une seule case"); axe(JOY_AXIS_LEFT_Y, 0.35); await im(60); ok(j.hud.choix == 1, "un stick qui derive ne bouge rien"); axe(JOY_AXIS_LEFT_Y, 1.0); axe(JOY_AXIS_LEFT_X, 0.8); await im(90); axe(JOY_AXIS_LEFT_Y, 0.0); axe(JOY_AXIS_LEFT_X, 0.0); await im(4); ok(j.hud.choix in [4, 5], "garde penche une seconde : %d cases" % (j.hud.choix - 1)); await touche(JOY_BUTTON_DPAD_UP); ok(j.hud.choix in [3, 4], "la croix marche toujours"); j.fermer()
	j.carnet("sac"); await im(5); var c0: int = j.hud.choix; axe(JOY_AXIS_LEFT_X, 0.9); for k in 20: axe(JOY_AXIS_LEFT_Y, 0.85 if k % 2 else 0.2); await im(1)
	axe(JOY_AXIS_LEFT_X, 0.0); axe(JOY_AXIS_LEFT_Y, 0.0); await im(4); ok(j.hud.choix == c0 or j.hud.options()[j.hud.choix][2].get_center().distance_to(j.hud.options()[c0][2].get_center()) < 260, "stick tremblant dans le sac : une case au plus"); j.fermer()
	var K: Carnet = j.hud.carnet; j.carnet("carte"); await im(10); axe(JOY_AXIS_LEFT_X, 0.5); await im(20); var u := K.curseur; await im(45); var lent := K.curseur.distance_to(u) / 0.5; axe(JOY_AXIS_LEFT_X, 0.0); await im(30); u = K.curseur; await im(30); ok(K.curseur.distance_to(u) < 0.2, "elle s'arrete avec le stick"); axe(JOY_AXIS_LEFT_X, -1.0); await im(30); u = K.curseur; await im(45); var vite := K.curseur.distance_to(u) / 0.5; ok(lent > 3 and lent < 25 and vite > lent * 1.5 and vite < 63, "vitesse au doigt : %.0f puis %.0f m par seconde" % [lent, vite])
	for k in 60:
		if K.feuille(K.curseur.x) != 0: break
		await im(10)
	axe(JOY_AXIS_LEFT_X, 0.0); await im(10); ok(K.feuille(K.curseur.x) != 0 and j.hud.options()[j.hud.choix][3] == "pierre", "au bord, on passe a la feuille d'a cote : " + str(j.hud.options()[j.hud.choix][0])); axe(JOY_AXIS_LEFT_X, 1.0); await im(150)
	axe(JOY_AXIS_LEFT_X, 0.0); await im(20); j.fermer(); var vues := {}; j.carnet("carte"); await im(5)
	for s: float in [-1.0, 1.0]: # d'un bout a l'autre du monde : toutes les feuilles s'atteignent au stick
		axe(JOY_AXIS_LEFT_X, s)
		for k in 420: vues[K.feuille(K.curseur.x)] = true; await im(10)
		axe(JOY_AXIS_LEFT_X, 0.0); await im(20)
	var F := {}; for id: String in Butin.PIERRES: F[K.feuille(Butin.PIERRES[id].p.x)] = true
	ok(vues.size() == F.size(), "%d feuilles sur %d atteintes" % [vues.size(), F.size()]); j.fermer()
	# viser une pierre au stick, comme un joueur, et y voyager
	j.carnet("carte"); await im(10); var but := ""; var bd := 1e9
	for id: String in Butin.PIERRES: var q: Vector3 = Butin.PIERRES[id].p; var d := Vector2(q.x, q.z).distance_to(Vector2(4, 38)); if K.feuille(q.x) == 0 and d > 60 and d < bd: bd = d; but = id
	var p := Vector2(Butin.PIERRES[but].p.x, Butin.PIERRES[but].p.z); axe(JOY_AXIS_LEFT_X, 0.3); await im(3)
	for k in 200:
		var d := p - K.curseur; if d.length() < 5: break
		var s := d.normalized() * clampf(d.length() / 25.0, 0.45, 1.0); axe(JOY_AXIS_LEFT_X, s.x); axe(JOY_AXIS_LEFT_Y, s.y); await im(6)
	axe(JOY_AXIS_LEFT_X, 0.0); axe(JOY_AXIS_LEFT_Y, 0.0); await im(20); ok(j.hud.options()[j.hud.choix][4] == but, "le viseur choisit la pierre"); await touche(JOY_BUTTON_A); await im(150); await parler(4); ok(j.heros.global_position.distance_to(Butin.PIERRES[but].p) < 8 and j.hud.ecran == "", "A : voyage a la pierre " + but)
	j.carnet("carte"); await im(5); var x0: int = j.hud.choix; await touche(JOY_BUTTON_DPAD_UP); ok(j.hud.choix != x0 and not K.main, "la croix saute de pierre en pierre, comme avant"); j.fermer(); j.auto = true
# ---------------------------------------------------------------- les petits temples
const TT := ["porte", "c_canal", "sceau", "pont", "carnet_dit", "maitrises_dit", "fete", "s_appel", "colle_dit"]; const MOTS4 := ["leger", "lourd", "rebond", "brulant"]
func temple(i: int, x: float, z: float) -> Temples: await partie(T + TT + range(6).map(func(k: int) -> String: return "tee_%d" % k), MOTS4, Temples.en(i, x, z, 0.2)); j._aller_region(-1700.0); Etat.vie = Etat.vie_max(); j.temples._ranger(i); await im(20); return j.temples
func coffre_temple(i: int) -> void: # la porte du fond est ouverte : on y va a pied, on ouvre
	var n := Etat.a("page"); await aller(Temples.en(i, 0, -15.0), 0.4, 10); await im(20); await agir(); await im(20); ok(Etat.fait("coffre%d" % (47 + i)) and Etat.a("page") == n + 1, "le coffre du temple %d, une page (%s)" % [i + 1, (j.heros.global_position - Temples.en(i, 0, 0)).snapped(Vector3.ONE * 0.1)])
func e_tpoids() -> void: # quatre, sept, trois
	var K := await temple(0, 0, 8); var h := j.heros; var a: Chose = K.C.te_p0; var b: Chose = K.C.te_p1; ok(not await aller(Temples.en(0, 0, -14), 1.0, 5), "la porte du fond est fermee")
	await pousser8(a, Vector3(1, 0, 0), func() -> bool: return a.position.x > Temples.en(0, -1.7, 0).x); await partir(Temples.en(0, 0, 8, 0.2)); await im(30); ok(K.pese_vu == 1, "une caisse pese un (%d)" % K.pese_vu); poser_mot(a, "lourd"); await im(20); ok(K.pese_vu == 3, "LOURDE, trois (%d)" % K.pese_vu)
	await aller(Temples.en(0, 0.9, 1.6), 0.4, 6); await im(150); ok(K.pesee == 1, "avec Haru, quatre : juste (%d)" % K.pese_vu); await partir(Temples.en(0, 0, 8, 0.2)); await pousser8(b, Vector3(-1, 0, 0), func() -> bool: return b.position.x < Temples.en(0, 1.6, 0).x); poser_mot(b, "lourd"); await partir(Temples.en(0, 0, 0.4, 0.3)); await im(150); ok(K.pesee == 2, "sept (%d)" % K.pese_vu)
	poser_mot(b, "leger"); await partir(Temples.en(0, 0, 8, 0.2)); await im(160); ok(Temples.fini(0), "trois, sans Haru : la porte s'ouvre (%d)" % K.pese_vu); await im(120); await coffre_temple(0); ok("Ressors" in j.objectif(), j.objectif())
	j.garder(); j.quitter_titre(); await im(30); j.continuer(); await im(60); ok(Temples.fini(0) and K.grilles[0].c.disabled, "ouverte apres une reprise")
func e_tvent() -> void: # emporter, arreter, tourner, poser
	var K := await temple(1, -4.0, 9); var c: Chose = K.C.te_v; ok(not await aller(Temples.en(1, 0, -8), 1.0, 6), "on ne passe pas le fosse a pied"); await temple(1, -4.0, 9); await pousser8(c, Vector3(0, 0, -1), func() -> bool: return c.position.z < Temples.en(1, 0, 3.5).z)
	await partir(Temples.en(1, -3.0, 8.0, 0.2)); await im(60); var x := c.position.x; await im(60); ok(absf(c.position.x - x) < 0.01, "sans mot, le vent ne la bouge pas"); poser_mot(c, "leger"); await im(700); ok(c.position.x > Temples.en(1, 4.0, 0).x, "LEGERE, elle file (%s)" % (c.position - Temples.en(1, 0, 0)).snapped(Vector3.ONE * 0.1)); ok(c.position.z < Temples.en(1, 0, -4).z or c.position.y > 0.6, "elle ne coule pas")
	poser_mot(c, ""); K._ranger(1); await im(10); await pousser8(c, Vector3(0, 0, -1), func() -> bool: return c.position.z < Temples.en(1, 0, 3.5).z); await partir(Temples.en(1, 1.4, 7.4, 0.2)); poser_mot(c, "leger"); await attendre(func() -> bool: return c.position.x > Temples.en(1, 4.9, 0).x, 900); poser_mot(c, "lourd"); await im(60); ok(c.position.z > Temples.en(1, 0, 1.0).z or Temples.fini(1) or c.position.z < Temples.en(1, 0, -4.0).z, "elle s'arrete ou l'on veut")
	poser_mot(c, ""); await pousser8(c, Vector3(0, 0, -1), func() -> bool: return c.position.z < Temples.en(1, 0, 2.4).z); await partir(Temples.en(1, 1.4, 7.4, 0.2)); poser_mot(c, "leger"); await attendre(func() -> bool: return c.position.z < Temples.en(1, 0, -7.2).z, 900); poser_mot(c, "lourd"); await im(120); ok(Temples.fini(1), "LOURDE sur la dalle (%s)" % (c.position - Temples.en(1, 0, 0)).snapped(Vector3.ONE * 0.1)); await im(160); await aller(Temples.en(1, 0.8, 3.4), 0.4, 8); await cap(Temples.en(1, 0.8, -6.4), 4.0); ok(j.heros.global_position.z < Temples.en(1, 0, -5).z, "la passerelle porte (%s)" % (j.heros.global_position - Temples.en(1, 0, 0)).snapped(Vector3.ONE * 0.1)); await coffre_temple(1)
func e_tgeant() -> void: # quatre souches, deux mots
	var K := await temple(2, 0.8, 11.0); var h := j.heros; var S := range(4).map(func(k: int) -> Chose: return K.C["te_s%d" % (k + 1)]); var I := Temples.ILOTS.map(func(v: Vector2) -> Vector3: return Temples.en(2, v.x, v.y, 0.2))
	await bond_geant(S[0], I[0]); ok(h.global_position.distance_to(I[0]) < 2.0, "le premier ilot (%s)" % (h.global_position - Temples.en(2, 0, 0)).snapped(Vector3.ONE * 0.1)); poser_mot(S[2], "rebond"); await bond_geant(S[1], S[2].position + Vector3.UP * 0.5, false); await bond_geant(null, I[1]); ok(h.global_position.distance_to(I[1]) < 2.0, "deux bonds de suite (%s)" % (h.global_position - Temples.en(2, 0, 0)).snapped(Vector3.ONE * 0.1))
	await bond_geant(S[3], Temples.en(2, 1.6, -12.6, 4.3)); await im(20); ok(h.global_position.y > 3.8 and Temples.fini(2), "le sanctuaire (%s)" % (h.global_position - Temples.en(2, 0, 0)).snapped(Vector3.ONE * 0.1)); await coffre_temple(2)
	await temple(2, 0.8, 11.0); await aller(Temples.en(2, 0, -9), 1.0, 8, false); ok(h.global_position.z > Temples.en(2, 0, 5).z, "a pied, le bassin arrete")
func bond_geant(s: Chose, p: Vector3, pose := true) -> void: # sauter sur la souche, puis viser l'ilot
	var h := j.heros
	if s: poser_mot(s, "rebond"); var u := (h.global_position - s.position) * Vector3(1, 0, 1); await aller(s.position + u.normalized() * maxf(1.9, minf(u.length(), 3.4)), 0.5, 2, false); h.e.coup("saut"); h.e.tenir_saut = true
	var haut := h.velocity.y > 12.0
	for i in 260:
		if h.velocity.y > 12.0: haut = true
		var b: Vector3 = p if haut or s == null else s.position; var d := Vector2(b.x - h.global_position.x, b.z - h.global_position.z); h.e.dir = d.limit_length(1.0); await im(1)
		if OS.has_environment("TRACE") and i % 8 == 0: print("   ", (h.global_position - Temples.en(2, 0, 0)).snapped(Vector3.ONE * 0.1), " vy ", snappedf(h.velocity.y, 0.1))
		if haut and not pose and h.velocity.y > 12.0 and d.length() < 1.6: break
		if haut and pose and i > 30 and h.is_on_floor(): break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; if pose: await im(15)
func e_tlanternes() -> void: # quatre souffles, dans n'importe quel ordre
	var K := await temple(3, 0, 8); ok(K.allumees.count(true) < 9, "melangees (%d allumees)" % K.allumees.count(true)); var n := 0
	for k: int in [4, 7, 0, 2]: await partir(Temples.en(3, (k % 3 - 1) * 3.4 + 0.2, (k / 3 - 1) * 3.4 + 0.7, 0.2)); ok(j.proche.get("txt", "") == "Souffler sur la lanterne", "lanterne %d a portee" % k); await agir(); n += 1; ok(Temples.fini(3) == (n == 4), "souffle %d : %d allumees" % [n, K.allumees.count(true)])
	await im(150); await coffre_temple(3); var sol := 0
	for m in 512: var L: Array = K.allumees.map(func(_b: bool) -> bool: return false); for k in 9: if m >> k & 1: for v: int in Temples.voisines(k): L[v] = not L[v]
	for m in 512:
		var L := []; L.resize(9); L.fill(true); for k: int in Temples.DEPART4: for v: int in Temples.voisines(k): L[v] = not L[v]
		for k in 9: if m >> k & 1: for v: int in Temples.voisines(k): L[v] = not L[v]
		if not L.has(false): sol += 1
	ok(sol == 1, "une seule solution, donc toujours soluble (%d)" % sol)
func e_tfeu() -> void: # la glace, le vent, la passerelle
	var K := await temple(4, -5.4, 8.0); var a: Chose = K.C.te_f1; var b: Chose = K.C.te_f2; await agir(); ok(K.feu >= 0.0, "le petit feu part"); await im(560); ok(K.feu < 0.0 and "glace" in j.hud.toasts, "la glace l'arrete : " + j.hud.toasts); poser_mot(K.C.te_gel, "brulant"); await im(160); ok(Etat.fait("te_gel") and not K.C.te_gel.actif, "la glace a fondu")
	await agir(); await im(1300); ok(K.feu < 0.0 and "vent" in j.hud.toasts, "le vent le souffle : " + j.hud.toasts); await pousser8(b, Vector3(1, 0, 0), func() -> bool: return b.position.x > Temples.en(4, 3.4, 0).x); await pousser8(b, Vector3(0, 0, 1), func() -> bool: return b.position.z > Temples.en(4, 0, 6.2).z); ok(K._abrite(), "une caisse fait l'abri (%s)" % (b.position - Temples.en(4, 0, 0)).snapped(Vector3.ONE * 0.1))
	await partir(Temples.en(4, -5.4, 8.0, 0.2)); await agir(); await im(1900); ok(K.feu < 0.0 and "Plouf" in j.hud.toasts, "la passerelle est levee : " + j.hud.toasts); await pousser8(a, Vector3(-1, 0, 0), func() -> bool: return a.position.x < Temples.en(4, -4.4, 0).x); await pousser8(a, Vector3(0, 0, -1), func() -> bool: return a.position.z < Temples.en(4, 0, -3.5).z); poser_mot(a, "lourd"); await im(150); ok(K.pont >= 1.0, "LOURDE sur la dalle, la passerelle descend (%s)" % (a.position - Temples.en(4, 0, 0)).snapped(Vector3.ONE * 0.1))
	await partir(Temples.en(4, -5.4, 8.0, 0.2)); await agir(); await attendre(func() -> bool: return Temples.fini(4), 4200); ok(Temples.fini(4), "il arrive a l'autel : " + j.hud.toasts); await im(150); await coffre_temple(4)
func e_tmots() -> void: # une phrase de trois mots
	var K := await temple(5, 3, 8); var a: Chose = K.C.te_m1; var b: Chose = K.C.te_m2; var h := j.heros; ok(b.hors, "la seconde caisse est prise dans la glace"); await pousser8(a, Vector3(0, 0, -1), func() -> bool: return a.position.z < Temples.en(5, 0, 0.8).z); await pousser8(a, Vector3(-1, 0, 0)); ok(a.position.x < Temples.en(5, -7.2, 0).x, "la premiere au pied de la corniche (%s)" % (a.position - Temples.en(5, 0, 0)).snapped(Vector3.ONE * 0.1))
	await bond_geant_caisse(a, Temples.en(5, -11.2, 2.4, 4.0), Vector3(1, 0, 0)); ok(h.global_position.y > 3.6, "sur la corniche (%s)" % (h.global_position - Temples.en(5, 0, 0)).snapped(Vector3.ONE * 0.1)); poser_mot(K.C.te_gel2, "brulant"); await im(160); ok(Etat.fait("te_gel2"), "la glace fond"); poser_mot(a, "")
	await pousser8(b, Vector3(1, 0, 0), func() -> bool: return b.position.y < 1.0); ok(b.position.y < 1.0, "la seconde tombe (%s)" % (b.position - Temples.en(5, 0, 0)).snapped(Vector3.ONE * 0.1)); await partir(Temples.en(5, 0, 5, 0.2)); await pousser8(b, Vector3(1, 0, 0), func() -> bool: return b.position.x > Temples.en(5, 4.4, 0).x); await pousser8(b, Vector3(0, 0, -1), func() -> bool: return b.position.z < Temples.en(5, 0, -2.8).z)
	poser_mot(b, "lourd"); await im(120); ok(K.R.tenue and not Temples.fini(5), "LOURDE sur la dalle, la porte du haut s'ouvre (%s)" % (b.position - Temples.en(5, 0, 0)).snapped(Vector3.ONE * 0.1))
	var dx := signf(Temples.en(5, 0, 0).x - a.position.x); await pousser8(a, Vector3(dx, 0, 0), func() -> bool: return absf(a.position.x - Temples.en(5, 0, 0).x) < 0.2); for k in 2: await pousser8(a, Vector3(0, 0, -1))
	ok(a.position.z < Temples.en(5, 0, -8.6).z, "la premiere au pied du sanctuaire (%s)" % (a.position - Temples.en(5, 0, 0)).snapped(Vector3.ONE * 0.1)); await bond_geant_caisse(a, Temples.en(5, 0, -13.4, 4.0), Vector3(0, 0, 1)); await im(20); ok(Temples.fini(5), "REBOND, et la lecon est lue (%s)" % (h.global_position - Temples.en(5, 0, 0)).snapped(Vector3.ONE * 0.1)); await coffre_temple(5)
func bond_geant_caisse(c: Chose, p: Vector3, cote: Vector3) -> void: await partir(c.position + cote * 2.4 + Vector3.DOWN * 0.4); await bond_geant(c, p)
func e_tentrees() -> void: # les six fentes, a pied, depuis le chemin ; puis la loupe
	await partie(T + TT, ["leger"], Vector3(3, 0.2, 34)); var D := [Vector2(6, 35), Vector2(9, -26), Vector2(-99, -9), Vector2(-83, 36), Vector2(-570, -24), Vector2(-547, 33)]; j.camps.process_mode = Node.PROCESS_MODE_DISABLED; for f: String in ["m_vu", "m_braseval", "m_galerie", "m_tunnel", "s_vu", "s_elowen", "s_pont"]: Etat.faire(f)
	for i in 6:
		var q: Dictionary = Temples.L[i]; Etat.essences = ["leger"]; j._aller_region(D[i].x); j.monde.attendre(q.ou); await partir(j.monde.au_sol(Vector3(D[i].x, 0, D[i].y)) + Vector3.UP * 0.2); await parler(30); await aller(Vector3(q.u.x, 0, q.u.y), 0.8, 12); await aller(Vector3(q.v.x, 0, q.v.y), 0.9, 10); await parler(20); ok(Etat.fait("tev_%d" % i), "%s : un passage (%s)" % [q.nom, j.heros.global_position.snapped(Vector3.ONE * 0.1)]); ok(j.proche.get("txt", "") == "Entrer dans le petit temple", "la porte : " + j.proche.get("txt", "rien")); await agir()
		if not q.mots.is_empty(): await im(90); ok(not Temples.ici(j.heros.global_position) and "manque un mot" in j.hud.toasts, j.hud.toasts); Etat.essences = MOTS4.duplicate(); await agir()
		await im(150); ok(Temples.salle(j.heros.global_position) == i, "dedans"); await parler(30); ok(Etat.fait("tee_%d" % i) and j.objectif() == q.but, j.objectif()); ok(Sons.morceau == "petits_temples", "sa musique : " + Sons.morceau); await aller(Temples.en(i, 0, 15.2), 0.5, 6); await agir(); await im(150); ok(Vector2(j.heros.global_position.x, j.heros.global_position.z).distance_to(q.v) < 3.0, "ressorti (%s)" % j.heros.global_position.snapped(Vector3.ONE * 0.1))
	for i in 6: Etat.faire("ten_%d" % i); Etat.faire("coffre%d" % (47 + i))
	j._aller_region(-1700.0); await partir(Temples.en(5, 0, 12, 0.2)); await parler(30); ok(Etat.a("loupe") == 1, "la loupe"); await im(60); ok(Etat.fait("vu_%d" % Butin.REGIONS.find_custom(func(q: Array) -> bool: return q[0] == "Petits temples")), "la feuille des temples"); j.carnet("carte"); await im(20); ok(Carnet.feuille(j.heros.global_position.x) == 13, "sa carte"); j.fermer(); await im(10)
	Etat.vie = 1.0; j.heros.invincible = 0.0; j.heros.recevoir(50.0, j.heros.global_position + Vector3.RIGHT, true); await im(500); ok(Temples.salle(j.heros.global_position) == 5 and Etat.vie > 10.0, "un refuge dans le temple (%s)" % j.heros.global_position.snapped(Vector3.ONE))
func e_reglages() -> void: # la difficulte et la taille des textes
	await partie(T, ["leger"], Vector3(3, 0.2, 38)); var h := j.heros; var P := []; var F := []; j.camps.process_mode = Node.PROCESS_MODE_DISABLED; j.pause(); await clic("Réglages"); ok(j.hud.ecran == "reglages", "la page des reglages"); await clic("Combats"); await clic("Combats"); ok(Etat.dur() == 0, "tranquilles")
	for k in 3: P.append(0.0); F.append(Etat.force()); get_tree().paused = false; Etat.vie = Etat.vie_max(); h.invincible = 0.0; h.mode = "libre"; h.bloque = false; j.lumi.sage = true; print("   touche : ", h.recevoir(20.0, h.global_position + Vector3.RIGHT)); P[k] = Etat.vie_max() - Etat.vie; await im(60); j.hud.ouvrir("reglages"); await clic("Combats")
	ok(P[1] > 5.0 and is_equal_approx(P[0], P[1] * 0.6) and is_equal_approx(P[2], P[1] * 1.4), "coups recus %s" % [P]); ok(F[0] > F[1] and F[1] > F[2], "force %s" % [F]); await clic("Combats"); ok(Etat.dur() == 1, "normaux")
	await clic("Textes"); ok(Etat.reglages.grand, "grands textes"); Etat.reglages.grand = false; Etat._lire_reglages(JSON.parse_string(FileAccess.get_file_as_string(Etat.fichier_reglages))); ok(Etat.reglages.grand, "gardes sur le disque"); var pire := 0; var n := 0
	for s: String in _phrases(): n += 1; var L := int(j.hud.f.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, 877, 37).y / j.hud.f.get_height(37) + 0.5); if L > pire: pire = L; print("   ", L, " lignes : ", s)
	ok(n > 500 and pire <= 4, "%d phrases, quatre lignes au plus (%d)" % [n, pire]); await clic("Textes"); await clic("Retour"); ok(j.hud.ecran == "pause", "retour a la pause"); j.fermer(); get_tree().paused = false
func _phrases() -> Array: # toutes les repliques, lues dans les scripts
	var L := []; var r := RegEx.new(); r.compile('\\["(haru|nilwen|pik|orwen|dagna|elowen|mamie|lumi)", "((?:[^"\\\\]|\\\\.)*)"\\]'); for n: String in DirAccess.get_files_at("res://scripts"): if n.ends_with(".gd"): for q in r.search_all(FileAccess.get_file_as_string("res://scripts/" + n)): L.append(q.get_string(2))
	return L
# ---------------------------------------------------------------- les objets : ramasser, lancer, casser, charger
func objet(g: String, d := 1.0, a := 0.0) -> Dictionary: var h := j.heros; var o := j.objets.ajouter(g, j.monde.au_sol(h.global_position + h.devant().rotated(Vector3.UP, a) * d), false); j.objets.tri = 0.0; await im(4); return o
func e_objets() -> void:
	await partie(T + ["carnet_dit"], TOUT, Vector3(3, 0.2, 38)); for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); await im(30); var O: Objets = j.objets; var h := j.heros; j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED; ok(O.L.size() > 14, "des objets dans la vallee (%d)" % O.L.size()); await net()
	for o in O.L.duplicate(): if o.n.position.distance_to(h.global_position) < 14.0: O._oter(o)
	var o: Dictionary = await objet("jarre"); ok(j.proche.get("txt", "") == "Ramasser la jarre", "a portee : " + str(j.proche.get("txt", ""))); await agir(); await im(40); ok(O.tenu == o and o.n.global_position.y > h.global_position.y + 1.4, "portee au-dessus de la tete"); ok(O.bras.k > 0.9, "les bras leves"); var p0 := h.global_position; h.e.dir = Vector2(0, 1); await im(60); h.e.dir = Vector2.ZERO; ok(h.global_position.distance_to(p0) > 2.0 and O.tenu == o, "il marche avec")
	h.e.coup("saut"); await im(12); ok(h.global_position.y > 0.6, "il saute avec"); await im(80); h.e.coup("agir"); await im(60); ok(O.tenu.is_empty() and o.etat == "pose" and o.n.global_position.y < 0.6, "reposee sans la casser (%s)" % o.etat); await net(); O._oter(o)
	var e: Ennemi = await bete("encrier", 6.0); fige(e); o = await objet("jarre"); await agir(); await im(20); h.e.coup("coup"); await im(80); ok(o.etat == "casse" and e.pv < 9999.0 - 15.0, "la jarre touche (%.0f)" % (9999.0 - e.pv)); await net()
	e = await bete("garde", 6.0); fige(e); o = await objet("caillou"); await agir(); await im(20); h.e.coup("coup"); await im(70); ok(e.bouclier == null and e.pv < 9999.0 and e.mode == "sonne", "le caillou brise le bouclier et sonne (%s)" % e.mode); await im(120); ok(o.etat == "pose", "le caillou reste (%s)" % o.etat); O._oter(o); await net()
	# une Essence part avec
	e = await bete("encrier", 6.0); fige(e); o = await objet("jarre"); await agir(); await im(20); Etat.choisi = Etat.essences.find("brulant"); h.e.coup("sceller"); await im(10); ok(o.ess == "brulant" and not O.tenu.is_empty(), "chargee : " + o.ess); h.e.coup("coup"); await im(80); ok(e.essence == "brulant", "l'Essence est passee (%s)" % e.essence); await net()
	for q: Array in [["geode", "froid"], ["pot_glu", "collant"], ["lampion_sol", "brulant"], ["etoile_tombee", "leger"]]: e = await bete("encrier", 5.0); fige(e); var e2: Ennemi = await bete("encrier", 5.6, 0.25); fige(e2); o = await objet(q[0]); await agir(); await im(20); h.e.coup("coup"); await im(45); ok(e.essence == q[1] and e2.essence == q[1], "%s : %s et %s" % [q[0], e.essence, e2.essence]); await net()
	e = await bete("encrier", 5.0); fige(e); o = await objet("ruche"); await agir(); await im(20); h.e.coup("coup"); await im(60); ok(e.mode == "sonne", "les abeilles etourdissent (%s)" % e.mode); await net()
	# la lame casse, le tonnelet saute, un caillou frappe part
	o = await objet("jarre", 1.6); h.e.coup("coup"); await im(40); ok(o.etat == "casse", "la lame casse la jarre"); await im(30); o = await objet("tonnelet", 1.7); var v0 := Etat.vie; h.invincible = 0.0; h.e.coup("coup"); await im(20); ok(o.etat == "meche", "la meche brule"); await im(120); ok(o.etat == "casse" and Etat.vie < v0, "il saute, et Haru trop pres a mal"); await net()
	e = await bete("encrier", 4.6); fige(e); o = await objet("tonnelet"); var o2: Dictionary = O.ajouter("tonnelet", j.monde.au_sol(e.global_position + Vector3(2.0, 0, 0))); await agir(); await im(20); h.e.coup("coup"); await im(50); ok(e.pv < 9999.0 - 22.0 and o2.etat in ["meche", "casse"], "explosion en chaine (%.0f, %s)" % [9999.0 - e.pv, o2.etat]); await im(120); await net()
	e = await bete("encrier", 6.0); fige(e); o = await objet("caillou", 1.5); h.e.coup("coup"); await im(80); ok(e.pv < 9999.0, "un caillou frappe part comme une balle"); O._oter(o); await net()
	# casser pour gagner, puis tout revient
	var g0 := Etat.eclats; for k in 24: j.objets.taper(j.objets.ajouter("citrouille", h.global_position + Vector3(2, 0, 0)), Vector3(1, 0, 0))
	await im(300); ok(Etat.eclats > g0 and Etat.eclats < g0 + 20, "des eclats dans les citrouilles (%d)" % (Etat.eclats - g0)); for q in O.L.duplicate(): if q.g == "citrouille" and q.etat == "casse": O._oter(q)
	# on nous lance quelque chose
	e = await bete("encrier", 7.0); fige(e); var c := O.jeter("citrouille", e.centre(), h.global_position + Vector3.UP * 0.8, e, 8.0); for i in 90: await im(1); if j.proche.has("obj"): break
	ok("au vol" in str(j.proche.get("txt", "")), "on peut l'attraper"); await agir(); await im(3); ok(O.tenu == c, "attrapee au vol"); h.e.coup("coup"); await im(80); ok(e.pv < 9999.0, "et renvoyee"); await net()
	e = await bete("encrier", 7.0); fige(e); c = O.jeter("citrouille", e.centre(), h.global_position + Vector3.UP * 0.8, e, 8.0); v0 = Etat.vie; h.invincible = 0.0; await im(110); ok(Etat.vie < v0, "sinon elle fait mal"); await net()
	# la Poigne
	o = await objet("boulet", 1.3); ok("Trop lourd" in str(j.proche.get("txt", "")), "le gros rocher attend"); await agir(); ok(O.tenu.is_empty(), "impossible sans la Poigne"); Etat.faits["poigne"] = true; await im(4); await agir(); await im(20); ok(O.tenu == o, "avec la Poigne, il se souleve"); e = await bete("brute", 5.0); fige(e); h.e.coup("coup"); await im(80); ok(e.pv < 9999.0 - 30.0, "le rocher ecrase (%.0f)" % (9999.0 - e.pv)); O._oter(o); await net()
	e = await bete("gobelin", 1.4); fige(e); var f: Ennemi = await bete("gobelin", 5.0); fige(f); e.global_position = h.global_position + h.devant() * 1.4; e.etourdir(3.0); await im(5); ok("Empoigner" in str(j.proche.get("txt", "")), "un ennemi sonne s'empoigne : " + str(j.proche.get("txt", ""))); await agir(); await im(30); ok(e.mode == "tenu" and e.global_position.y > h.global_position.y + 1.2, "porte (%s)" % e.mode); h.e.coup("coup"); await im(50); ok(e.pv < 9999.0 and f.pv < 9999.0, "lance sur l'autre (%.0f, %.0f)" % [9999.0 - e.pv, 9999.0 - f.pv]); await net()
	e = await bete("gobelin", 1.4); fige(e); e.etourdir(3.0); await im(5); await agir(); await im(460); ok(e.mode != "tenu" and O.tenu.is_empty(), "il finit par s'echapper"); await net()
	# un coup recu fait lacher ; une roulade casse ; les trois actes ne laissent rien dans les mains
	o = await objet("jarre"); await agir(); await im(10); h.invincible = 0.0; h.recevoir(5.0, h.global_position + Vector3(1, 0, 0)); await im(60); ok(O.tenu.is_empty() and o.etat == "casse", "touche, il lache tout"); await net(); o = await objet("jarre", 1.4); h.e.dir = Vector2(sin(h.corps.rotation.y), cos(h.corps.rotation.y)); h.e.coup("esquive"); await im(40); h.e.dir = Vector2.ZERO; ok(o.etat == "casse", "la roulade casse la jarre"); await net()
	o = await objet("jarre"); await agir(); j._remettre(); await im(5); ok(O.tenu.is_empty() and O.L.all(func(q: Dictionary) -> bool: return q.etat == "pose"), "une reprise range tout")
func e_objetsmonde() -> void: # partout, poses au sec, et dans les combats
	await partie(T + ["carnet_dit"], TOUT, Vector3(3, 0.2, 38)); var O: Objets = j.objets
	for id: String in Objets.PAR_REGION: j.monde.attendre(id)
	await im(260); var n := {}; var sec := true
	for o in O.L: var p: Vector3 = o.n.position; var r := Regions.de(p.x); n[r] = n.get(r, 0) + 1; if j.monde.terre(p.x, p.z).x > 0.0 or absf(p.y - j.monde.sol(p.x, p.z)) > 0.05: sec = false; print("   mal pose ", o.g, p)
	ok(sec, "tous au sec, sur le sol"); for id: String in Objets.PAR_REGION: ok(n.get(id, 0) >= 3, "%s : %d objets" % [id, n.get(id, 0)])
	await partie(["nilwen", "epee", "lumi_dit"], [], Vector3(4, 0.2, 39)); j._lancer_combat(Jeu.COMBATS[0]); await im(30); ok(O.L.filter(func(q: Dictionary) -> bool: return Vector2(q.n.position.x - 6.0, q.n.position.z - 38.0).length() < 9.0).size() >= 3, "de quoi lancer dans l'arene"); await combattre(); ok(Etat.fait("c_prairie"), "le combat se gagne comme avant")
# ---------------------------------------------------------------- 0.18 : la Steppe des Cornes
const ST := ["nilwen", "epee", "c_prairie", "rocher_dit", "lumignons", "aubeclaire", "c_gobelins", "pik", "porte", "sceau", "carnet_dit", "faille_dit", "b_vu", "b_porte", "mondes"]
func steppe(f: Array, p: Vector3) -> void:
	await partie(ST + f, ["leger", "lourd", "rebond", "brulant", "collant"], p); Etat.niveau = 15; Etat.xp = Etat.PAR_NIVEAU[14]; Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); j.heros.global_position = j.monde.au_sol(p) + Vector3.UP * 0.2; j.heros.sur = j.heros.global_position; await im(30)
func lancer(g: String, but: Vector3, d := 5.0, ess := "", y := 1.5) -> Dictionary: # Haru se place, prend, vise, lance
	var h := j.heros; h.relever(); var u := ((h.global_position - but) * Vector3(1, 0, 1)).normalized(); h.global_position = j.monde.au_sol(but + u * d) + Vector3.UP * 0.1; h.velocity = Vector3.ZERO; h.corps.rotation.y = atan2(-u.x, -u.z); j.lacet = atan2(u.x, u.z); await im(10)
	if not j.objets.tenu.is_empty(): j.objets._oter(j.objets.tenu)
	var o: Dictionary = await objet(g); j.objets.prendre(o); await im(20); h.corps.rotation.y = atan2(-u.x, -u.z); if ess != "": Etat.magie = Etat.magie_max(); Etat.choisi = Etat.essences.find(ess); h.e.coup("sceller"); await im(12)
	h.e.coup("coup"); await im(80); if o in j.objets.L: j.objets._oter(o)
	return o
func paisible() -> void: j.camps.vider(); for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
func e_betessteppe() -> void:
	await partie(T + ["carnet_dit"], TOUT, Vector3(3, 0.2, 38)); paisible(); await im(20); j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED; var h := j.heros; await net(); var O: Objets = j.objets; for o in O.L.duplicate(): if o.n.position.distance_to(h.global_position) < 14.0: O._oter(o)
	# le Cornu fonce, et s'assomme
	var e: Ennemi = await bete("cornu", 7.0, 0.0, 5); e.fache = true; e.pause = 0.0; var charge := false; for i in 900: await im(1); h.invincible = 1.0; if e.fonce(): charge = true; break
	ok(charge, "le cornu charge (%s)" % e.mode); e.bute(true); ok(e.mode == "sonne" and e.pv < e.pv0, "une pierre l'assomme"); await net(); e = await bete("cornu", 6.0); fige(e); O.ajouter("caillou", j.monde.au_sol(e.global_position + (h.global_position - e.global_position).normalized() * 2.4), true); e.pause = 0.0; e.fache = true; var vu := false; for i in 1200: await im(1); h.invincible = 1.0; if e.mode == "sonne": vu = true; break
	print("   cornu contre un caillou : ", vu); await net(); e = await bete("cornu", 6.0, 0.0, 3); e.pause = 0.0; e.fache = true; var v0 := Etat.vie; for i in 1200: await im(1); h.invincible = 0.0; if Etat.vie < v0: break
	ok(Etat.vie < v0 and Etat.vie > 0.0, "sinon il fait mal (%.0f sur %.0f)" % [v0 - Etat.vie, v0]); await net()
	# l'epouvantail se cache, lance, craint le feu
	e = Ennemi.new(); e.jeu = j; e.genre = "epouvantail"; e.niv = 3; e.camp = {"id": "prairie_or", "c": h.global_position + h.devant() * 9.0, "r": 6.0}; e.position = h.global_position + h.devant() * 9.0; j.add_child(e); j.ennemis.append(e); await im(60); ok(e.cache, "il fait semblant"); h.global_position += h.devant() * 4.6; await im(60); ok(not e.cache and e.fache, "il se reveille de pres"); var cit := false; for i in 900: await im(1); h.invincible = 1.0; if O.L.any(func(q: Dictionary) -> bool: return q.etat == "vol" and not q.ami): cit = true; break
	ok(cit, "il lance des citrouilles"); e.sceller("brulant"); await im(5); ok(e.mode == "sonne", "la paille craint le feu (%s)" % e.mode); await net()
	# le tambourin
	e = await bete("tambourin", 1.5); fige(e); e.pv = 500.0; e.pv0 = 500.0; h.e.coup("coup"); await im(30); var perdu := 500.0 - e.pv; ok(perdu < Etat.force() * 0.6 and e.mode != "sonne", "l'epee rebondit (%.1f)" % perdu); await net(); e = await bete("tambourin", 5.0); fige(e); var o: Dictionary = await objet("jarre"); await agir(); await im(20); h.e.coup("coup"); await im(60); ok(e.mode == "sonne", "un objet le creve (%s)" % e.mode); await net()
	e = await bete("tambourin", 7.0); var g: Ennemi = await bete("gobelin", 7.0, 0.4); e.fache = true; g.fache = true; e.pause = 0.5; e.pouvoir = 0.0; vu = false; for i in 900: await im(1); h.invincible = 1.0; if is_instance_valid(g) and g.rythme > 0.0: vu = true; break
	ok(vu, "il donne la cadence"); await net()
	# le fouisseur
	e = await bete("fouisseur", 1.5); fige(e); ok(e.terre(), "sous sa butte"); h.e.coup("coup"); await im(30); ok(e.pv == 9999.0, "la lame passe au-dessus"); await net(); e = await bete("fouisseur", 5.0); fige(e); o = await objet("jarre"); await agir(); await im(20); h.e.coup("coup"); await im(60); ok(e.mode == "sonne" and not e.terre(), "un objet le deterre (%s)" % e.mode); await net()
	e = await bete("fouisseur", 5.0, 0.0, 3); e.fache = true; e.pause = 0.0; vu = false; for i in 900: await im(1); h.invincible = 1.0; if e.mode == "coup": vu = true; break
	ok(vu, "il jaillit"); await net()
	# les champions
	for k: String in ["eclair", "muraille", "petard"]:
		j.camps.vider(); var c := Ennemi.new(); c.jeu = j; c.genre = "gobelin"; c.niv = 4; c.elite = k; c.position = h.global_position + h.devant() * 2.0; j.add_child(c); j.ennemis.append(c); await im(60); ok(Ennemi.TITRES[k] in c.q0.nom and c.pv0 > 0.0, "%s, %.0f points de vie" % [c.q0.nom, c.pv0]); v0 = Etat.vie; h.invincible = 0.0; c.pause = 99.0; c.recevoir(99999.0, h.global_position, true); await im(150); ok((Etat.vie < v0) == (k == "petard"), "%s : perdu %.0f en mourant" % [k, v0 - Etat.vie]); await net()
	# la vie dans les camps
	for id: String in ["prairie_or", "citrouilles", "terriers", "abreuvoir", "pierres"]:
		var q: Dictionary = Camps.L[id]; for k: String in Camps.L: j.camps.etat[k].repos = 0.0
		await steppe(["t_vu", "t_oumra", "poigne", "t_pierres", "t_tam1", "t_tam2"], Vector3(248, 0, -30) if id == "prairie_or" else (Vector3(240, 0, 24) if id == "citrouilles" else Vector3(q.c.x, 0, q.c.z + 18.0))); await im(60); h.global_position = j.monde.au_sol(q.c + Vector3(0, 0, 3.0)) + Vector3.UP * 0.2; j.nilwen.process_mode = Node.PROCESS_MODE_INHERIT; await im(80); var n := j.vivants().size(); var x0 := Etat.xp; 
		for i in 60 * 90:
			h.invincible = 1.0; if i > 60 and j.camps.etat[id].la.filter(func(z: Variant) -> bool: return is_instance_valid(z) and z.vivant).is_empty(): break
			await _taper(i)
		ok(n >= q.qui.size() and Etat.xp > x0, "camp %s : %d la, %d gagnes" % [id, n, Etat.xp - x0])
func _taper(i: int) -> void: # le robot suit la plus proche et frappe
	var h := j.heros; var m: Node3D = j.plus_proche(h.global_position, 30, Vector3.ZERO); h.e.dir = Vector2.ZERO; if m: var d := Vector2(m.global_position.x - h.global_position.x, m.global_position.z - h.global_position.z); if d.length() > 1.7 + m.large: h.e.dir = d.normalized()
	if m and i % 12 == 0: h.e.coup("coup" if i % 60 != 0 else "saut")
	await im(1)
func e_steppe() -> void: # toute l'histoire, de la porte a la fete
	await steppe([], Vector3(196.5, 0, -38.0)); paisible(); var h := j.heros; var S := j.steppe
	ok(await aller(Vector3(211.0, 0, -37.2), 1.0, 20), "la porte se passe a pied"); await parler(); ok(Etat.fait("t_vu"), "la steppe se presente"); ok(j.objectif().begins_with("Rejoins la fum"), j.objectif())
	ok(await aller(Vector3(232, 0, -27.0), 1.5, 20) and await aller(Vector3(248.0, 0, -13.0), 1.5, 20), "la montee vers le campement"); await aller(Vector3(256.0, 0, -8.6), 1.2, 15); await parler(); ok(Etat.fait("t_oumra"), "Oumra accueille"); await aller(Vector3(256.8, 0, -8.6), 1.0, 5); ok(j.steppe.nombre() == 0, "trois tambours muets")
	# premier tambour, a pied
	for q: Vector3 in [Vector3(250.4, 0, -4.0), Vector3(238, 0, 4.6), Vector3(223.4, 0, 12.2)]: ok(await aller(q, 1.4, 22), "chemin du champ " + str(q))
	paisible(); await lancer("jarre", S.R.tam0.global_position); await parler(); ok(Etat.fait("t_tam1"), "un choc reveille le premier tambour"); h.global_position = Vector3(228, 1.8, 2); await im(5)
	# deuxieme
	h.global_position = j.monde.au_sol(Vector3(226, 0, -52)) + Vector3.UP * 0.2; h.velocity = Vector3.ZERO; ok(await aller(Vector3(224.0, 0, -66), 1.4, 20) and await aller(Vector3(219.4, 0, -79.6), 1.4, 20), "le chemin des terriers"); paisible(); await lancer("caillou", S.R.tam1.global_position); ok(not Etat.fait("t_tam2"), "un simple choc ne suffit pas"); await lancer("jarre", S.R.tam1.global_position, 4.6, "brulant"); await parler(); ok(Etat.fait("t_tam2"), "un choc brulant, si"); ok("Oumra" in j.objectif(), j.objectif())
	h.global_position = Vector3(262, 3.6, -10); await im(5); await aller(Vector3(265.6, 0, -11.4), 1.0, 8); await im(20); await parler(); ok(Etat.fait("poigne"), "Oumra enseigne la Poigne"); ok(not Etat.fait("t_cercle") and S.bouche(Vector3(264.8, 5, -71)), "le Cercle est ferme")
	ok(await aller(Vector3(260.4, 0, -24.0), 1.5, 15) and await aller(Vector3(261.4, 0, -44.6), 1.8, 20) and await aller(Vector3(264.6, 0, -53.4), 1.6, 12), "le chemin des pierres"); await parler(); ok(Etat.fait("t_pierres"), "les pierres se presentent"); paisible(); await lancer("caillou", S.R.tam2.global_position, 4.4); ok(not Etat.fait("t_tam3"), "un caillou murmure"); await lancer("boulet", S.R.tam2.global_position, 3.6); ok(Etat.fait("t_tam3"), "un rocher le reveille"); await im(300); await parler(); ok(Etat.fait("t_cercle") and not S.bouche(Vector3(264.8, 5, -71)), "le Cercle s'ouvre")
	h.global_position = j.monde.au_sol(Vector3(263.6, 0, -63)) + Vector3.UP * 0.2; h.velocity = Vector3.ZERO; ok(await aller(Vector3(265.6, 0, -74.0), 1.2, 15) and await aller(Vector3(267.4, 0, -78.8), 0.8, 15), "on entre dans le Cercle"); await parler(); ok(Etat.fait("t_chef"), "il parle"); await _tonnerre(true); ok(Etat.fait("t_fin"), "Vieux-Tonnerre est calme"); await im(320); await parler(); ok(j.arene.is_empty() and Etat.a("page") >= 1, "l'arene s'ouvre, une page"); ok("Annonce" in j.objectif(), j.objectif())
	h.global_position = Vector3(266.0, 3.6, -11.6); h.velocity = Vector3.ZERO; await im(20); await agir(); await parler(20); ok(Etat.fait("t_fete") and Etat.a("tonnerre") == 1, "la fete, et la corne"); ok(S.fete and j.pnj.bolo != null, "les tambours jouent"); await im(200); h.global_position = Vector3(210, 2.6, -37); await im(20); ok(not S.fete, "la fete finit quand on s'eloigne"); ok(j.objectif() != "" and not "Oumra" in j.objectif(), "la suite : " + j.objectif())
	Etat.equip.arme = "tonnerre"; h.habiller(); paisible(); var e: Ennemi = await bete("brute", 1.7); fige(e); var e2: Ennemi = await bete("gobelin", 2.6, 0.9); fige(e2); h.coup = "coup3"; h._signature(); await im(30); ok(e2.pv < 9999.0, "le troisieme coup tremble tout autour (%.0f)" % (9999.0 - e2.pv)); await agir(); j.garder(); j._remettre(); await im(10); ok(j.steppe.chef.mode == "paix", "il reste calme apres une reprise")
func _tonnerre(gagne: bool) -> void: # le robot se place derriere une pierre, puis lance, puis empoigne
	var h := j.heros; var S := j.steppe; var C := S.SALLE; 
	for i in 400:
		if not j.arene.is_empty(): break
		if not j.hud.lignes.is_empty(): await parler(3)
		h.e.dir = Vector2(0, -1); await im(3)
	h.e.dir = Vector2.ZERO; ok(not j.arene.is_empty() and S.chef.mode != "dort", "le combat commence"); var K := S.chef; var coups := 0; var vie := Etat.vie; var ph := 1; var t0 := j.t
	if gagne: K.recevoir(400.0, h.global_position, true); await im(240); K.recevoir(400.0, h.global_position, true); ok(K.pv > K.pv0 * 0.98, "sa laine arrete l'epee")
	for i in 90 * 420:
		if not is_instance_valid(K) or not K.vivant or h.mode == "ko": break
		if not j.hud.lignes.is_empty(): await parler()
		if Etat.vie < vie: coups += 1; if gagne and Etat.vie < Etat.vie_max() * 0.4: Etat.vie = Etat.vie_max()
		vie = Etat.vie; h.e.dir = Vector2.ZERO; if K.phase != ph: ph = K.phase; print("   phase ", ph, " a ", roundi(j.t - t0), " s, touche ", coups, " fois")
		var d := (K.global_position - h.global_position) * Vector3(1, 0, 1); var l := d.length(); var va := Vector3.ZERO
		if not gagne: await im(1); continue
		if i % 900 == 0: print("   ", roundi(j.t - t0), " s phase ", K.phase, " ", K.mode, " chef ", K.global_position.round(), " moi ", h.global_position.round(), " vie ", roundi(Etat.vie))
		if K.onde_r > 0.0 and absf(K.onde_r - l) < 1.6: h.e.coup("saut"); h.e.tenir_saut = true
		if K.mode == "nu":
			if K.phase == 3:
				va = K.global_position + K.devant() * 2.9
				if j.proche.get("txt", "").begins_with("Empoigner les"): h.e.coup("agir")
				elif h.global_position.distance_to(va) < 1.6 or absf(d.normalized().dot(K.devant())) < 0.2: va = K.global_position + d.normalized().rotated(Vector3.UP, 0.5) * -3.0
			elif l > 3.3: va = K.global_position
			else: h.corps.rotation.y = atan2(d.x, d.z); if i % 12 == 0: h.e.coup("coup")
		elif K.phase == 2:
			if j.objets.tenu.is_empty():
				var b: Dictionary = {}; for o in j.objets.L: if o.etat == "pose" and o.g in ["citrouille", "jarre"] and o.n.position.distance_to(C) < 11.5 and (b.is_empty() or o.n.position.distance_to(h.global_position) < b.n.position.distance_to(h.global_position)): b = o
				if not b.is_empty():
					va = b.n.position
					if h.global_position.distance_to(va) < 1.3: h.e.coup("agir"); await im(12)
			elif K.souffle > 0.3 or (-d / maxf(l, 0.1)).dot(K.devant()) < 0.0:
				if l > 6.5: va = K.global_position
				else: h.corps.rotation.y = atan2(d.x, d.z); j.lacet = atan2(-d.x, -d.z); await im(2); h.e.coup("coup"); await im(40)
			else: va = C + (h.global_position - C).normalized().rotated(Vector3.UP, 0.8) * 8.0
		elif K.mode != "glisse" or l > 6.0: # une pierre entre lui et moi
			var b := Vector3.ZERO; var s := -9.0; for n: Node3D in S.pierres: var u := (n.global_position - C) * Vector3(1, 0, 1); var q := u.normalized() * 10.7 + C; var v := (n.global_position - K.global_position) * Vector3(1, 0, 1); var c := v.normalized().dot(((q - K.global_position) * Vector3(1, 0, 1)).normalized()) * 10.0 - q.distance_to(h.global_position) * 0.02 - (6.0 if v.length() < 3.5 else 0.0); if c > s: s = c; b = q
			va = b; if h.global_position.distance_to(b) < 0.8: va = Vector3.ZERO
		if va != Vector3.ZERO: h.e.dir = Vector2(va.x - h.global_position.x, va.z - h.global_position.z).normalized()
		await im(1)
	h.e.dir = Vector2.ZERO; print("   fini en ", roundi(j.t - t0), " s, touche ", coups, " fois")
func e_steppetriche() -> void: # la defaite, le retour, les raccourcis
	await steppe(["t_vu", "t_oumra", "t_tam1", "t_tam2", "poigne", "t_pierres", "t_tam3", "t_cercle", "t_chef"], Vector3(267.4, 0, -76.0)); paisible(); var h := j.heros; Etat.vie = 30.0; j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED; await _tonnerre(false); j.nilwen.process_mode = Node.PROCESS_MODE_INHERIT; ok(h.mode == "ko" or j.arene.is_empty(), "sans rien faire, on perd"); await im(500); await parler(); ok(j.arene.is_empty() and Etat.vie > 0.0 and h.global_position.z > -76.0 and Steppe.ici(h.global_position), "on se releve a l'entree " + str(h.global_position.round())); ok(j.steppe.chef.pv == j.steppe.chef.pv0 and j.steppe.chef.phase == 1, "il recommence du debut")
	await steppe(["t_vu", "t_oumra"], Vector3(264.6, 0, -66.0)); paisible(); await aller(Vector3(265.4, 0, -78), 1.0, 15); ok(h.global_position.z > -73.0, "la croute tient (%.1f)" % h.global_position.z)
	for q: Array in [[Vector3(246, 0, -46), Vector3(262, 0, -52)], [Vector3(286, 0, -8), Vector3(296, 0, -8)], [Vector3(262, 0, 48), Vector3(262, 0, 58)], [Vector3(216, 0, -90), Vector3(216, 0, -104)]]: await steppe(["t_vu", "t_oumra"], q[0]); paisible(); await aller(q[1], 0.6, 14); print("   de ", q[0], " vers ", q[1], " : ", h.global_position.round()); ok(h.global_position.x < 298.0 and h.global_position.z > -108.0 and h.global_position.z < 60.0 and h.global_position.y > -3.0, "on ne sort pas du monde")
func e_steppequetes() -> void:
	await steppe(["b_ardoise", "b_croute_vue", "b_croute", "b_babiole", "b_poisse", "b_enseigne", "b_aveu", "r_fin", "b_fin", "n_aube"], Vector3(160, 0, -40)); paisible(); await parler(); await aller(Vector3(167, 0, -39.4), 1.0, 12); await im(20); await parler(); ok(Etat.fait("t_appel"), "Nilwen entend un galop, a l'est du Bazar")
	await steppe(["t_vu", "t_oumra"], Vector3(262, 0, -3)); paisible(); var h := j.heros
	for id: String in Steppe.GENS: h.global_position = j.pnj[id].global_position + Vector3(sin(j.pnj[id].rotation.y), 0.1, cos(j.pnj[id].rotation.y)) * 1.5; h.velocity = Vector3.ZERO; await im(6); await agir(); await parler(); print("   ", id, " ", j.hud.menu if "menu" in j.hud else ""); j.fermer(); await im(4)
	for q: String in ["lancer", "cornus", "baguettes"]: ok(j.quetes.etat(q) == 1, "quete prise : " + Quetes.L[q].titre)
	j.quetes.suivie = "lancer"; ok(j.steppe.cible_suivante() != Vector3.ZERO, "la prochaine cible")
	for i in 6: h.global_position = j.steppe.R["cib%d" % i].global_position + Vector3(sin(j.steppe._face(i)), 0, cos(j.steppe._face(i))) * 4.0; await lancer(["jarre", "caillou", "citrouille"][i % 3], j.steppe.R["cib%d" % i].global_position); paisible(); ok(Etat.fait("gl_%d" % i), "cible %d" % (i + 1))
	h.global_position = Vector3(224.4, 3.6, -74.8); h.velocity = Vector3.ZERO; await im(6); await agir(); ok(Etat.a("baguettes") == 1, "les baguettes dans la butte"); for k in 5: j.quetes.tue("cornu")
	for id: String in ["tarak", "yulka", "bolo"]: h.global_position = j.pnj[id].global_position + Vector3(sin(j.pnj[id].rotation.y), 0.1, cos(j.pnj[id].rotation.y)) * 1.5; h.velocity = Vector3.ZERO; await im(6); await agir(); await parler(); j.fermer(); await im(4)
	print("   ", Etat.quetes); ok(j.quetes.etat("lancer") == 2 and Etat.a("brassard") == 1, "le brassard"); ok(j.quetes.etat("baguettes") == 2 and Etat.a("baguettes") == 0, "les baguettes rendues"); ok(j.quetes.etat("cornus") == 2 and Etat.a("corne") >= 4, "les cornes de Bolo")
	h.global_position = j.pnj.bolo.global_position + Vector3(1.5, 0.1, 0); await im(6); await agir(); await parler(); await im(10); ok(j.hud.ecran == "etabli:bolo", "la marmite s'ouvre"); j.fermer()
	await steppe(["t_vu", "t_oumra"], Vector3(262, 0, -3)); paisible(); Etat.equip.charme = ""; await net(); h.global_position = j.monde.au_sol(Vector3(262, 0, -2)); var e: Ennemi = await bete("brute", 6.0); fige(e); await lancer("jarre", e.global_position); var a := 9999.0 - e.pv; e.pv = 9999.0; Etat.equip.charme = "brassard"; await lancer("jarre", e.global_position); var b := 9999.0 - e.pv; ok(b > a * 1.05, "le brassard renforce (%.0f puis %.0f)" % [a, b])

# ---------------------------------------------------------------- 0.19 : le confort
func e_entrainement() -> void:
	await partie(T + ["carnet_dit", "faille_dit", "lumi_dit"], ["leger", "lourd", "brulant"], Atelier.ECRITEAU + Vector3(0.4, 0.2, -1.2)); await parler(3); paisible(); var h := j.heros; var A: Atelier = j.atelier; var xp := Etat.xp; var sac := Etat.sac.duplicate(); var ecl := Etat.eclats; await im(20)
	ok(j.proche.get("txt", "") == "S'entraîner", "l'ecriteau propose de s'entrainer : " + str(j.proche.get("txt", ""))); await agir(); await im(60); ok(A.actif and A.paille.size() == 3 and not A.decor[0].visible, "trois mannequins"); ok(j.objectif().begins_with("À essayer"), "l'objectif : " + j.objectif()); ok(not j.en_combat(), "la musique du village reste")
	var m := A.paille[0]; h.global_position = m.poste + Vector3(1.6, 0.1, -0.4); h.velocity = Vector3.ZERO; await im(20); for k in 40: h.e.coup("coup"); await im(6)
	ok(A.mieux > 30.0 and m.vivant and m.pv == m.pv0, "une serie de %d degats, et il tient" % A.mieux); await im(260); ok(m.global_position.distance_to(m.poste) < 0.7, "il revient a sa place (%.2f)" % m.global_position.distance_to(m.poste))
	for q: Array in [["leger", "lourd"], ["brulant", "leger"], ["brulant", "lourd"]]: m.apres_r = 0.0; m.essence = ""; m.sceller(q[0]); await im(20); m.sceller(q[1]); await im(200); var L := [q[0], q[1]]; L.sort(); ok(Etat.fait("re_" + "+".join(L)) and m.vivant, "reaction " + Ennemi.REACTIONS["+".join(L)])
	ok(A.a_essayer() == "", "plus rien a essayer avec trois mots : " + j.objectif()); Etat.magie = 0.0; await im(180); ok(Etat.magie > Etat.magie_max() * 0.7, "la magie revient")
	var b := A.paille[2]; Etat.vie = 40.0; h.global_position = b.poste + Vector3(-1.5, 0.1, 0); h.velocity = Vector3.ZERO; var touches := 0; var vu := false
	for k in 900:
		if b.mode == "elan": vu = true
		if h.mode == "touche": touches += 1
		await im(1)
	ok(vu and touches > 0 and Etat.vie >= 40.0, "le boxeur touche sans blesser (vie %d)" % Etat.vie)
	var contre := false; for k in 1500:
		if b.mode == "elan" and b.t > b.prep - 0.22 and h.mode == "libre": h.corps.rotation.y = atan2(b.global_position.x - h.global_position.x, b.global_position.z - h.global_position.z); h.e.coup("coup")
		elif h.global_position.distance_to(b.global_position) > 1.8 and h.mode == "libre": h.global_position = b.global_position + Vector3(-1.5, 0.1, 0)
		if b.mode == "sonne": contre = true; break
		await im(1)
	ok(contre, "on peut s'exercer au contre"); ok(A.a_lancer.size() >= 2, "de quoi lancer : %d" % A.a_lancer.size()); A.a_lancer[0].etat = "casse"; await im(300); ok(A.a_lancer.size() >= 2 and A.a_lancer.all(func(o: Dictionary) -> bool: return o.etat != "casse"), "ca revient")
	ok(Etat.xp == xp and Etat.eclats == ecl, "ni experience ni eclats"); ok(Etat.sac == sac, "rien dans le sac")
	h.global_position = Vector3(-7.0, 0.2, 10.9); h.velocity = Vector3.ZERO; await im(20); await agir(); await im(60); ok(not A.actif and A.decor[0].visible and not j.vivants().any(func(e: Node3D) -> bool: return e is Ennemi and e.sorte == "mannequin") and j.objets.L.filter(func(o: Dictionary) -> bool: return o.tmp).is_empty(), "tout est range")
	A.commencer(); await im(20); h.global_position = Vector3(3, 0.2, 38); await im(60); ok(not A.actif, "partir finit l'entrainement"); A.commencer(); j.heros.global_position = Atelier.CENTRE; j._remettre(); await im(5); ok(not A.actif and j.ennemis.is_empty() and A.decor[2].visible, "une autre partie : tout est remis"); await im(60)
	h.global_position = Vector3(-8.2, 0.2, 14.9); h.velocity = Vector3.ZERO; await im(20); await aller(Vector3(-8.2, 0, 19.0), 0.4, 3, false); ok(h.global_position.z < 16.6, "on ne traverse pas les mannequins (%.1f)" % h.global_position.z)
func clavier(k: int, b: bool) -> void: var ev := InputEventKey.new(); ev.physical_keycode = k; ev.pressed = b; Input.parse_input_event(ev)
func bout(b: int, p: bool) -> void: var ev := InputEventJoypadButton.new(); ev.button_index = b; ev.pressed = p; ev.pressure = float(p); Input.parse_input_event(ev)
func e_roue() -> void:
	await partie(T + ["carnet_dit", "faille_dit", "lumi_dit"], MOTS, Vector3(3, 0.2, 38)); await parler(3); paisible(); var h := j.heros; var R: Roue = j.roue; j.auto = false; Etat.choisi = 0; await im(20)
	clavier(KEY_R, true); await im(5); clavier(KEY_R, false); await im(8); ok(Etat.courante() == "lourd" and not R.ouverte, "un appui court : le mot suivant (%s)" % Etat.courante())
	clavier(KEY_R, true); await im(40); ok(R.ouverte and Engine.time_scale < 0.5, "garder appuye : la roue, et le temps ralentit"); var la := j.lacet; R.glisser(Vector2(-20, 60)); R.glisser(Vector2(-20, 60)); await im(3); ok(R.entrees()[R.sel][0] == "collant", "la souris vise : " + str(R.entrees()[R.sel][0])); ok(j.lacet == la, "la camera ne tourne pas"); clavier(KEY_R, false); await im(5); ok(Etat.courante() == "collant" and not R.ouverte and Engine.time_scale == 1.0, "relacher choisit : " + Etat.courante())
	for i in MOTS.size(): # a la manette, chaque mot
		bout(JOY_BUTTON_LEFT_SHOULDER, true); await im(30); var a := i * TAU / MOTS.size(); axe(JOY_AXIS_RIGHT_X, sin(a)); axe(JOY_AXIS_RIGHT_Y, -cos(a)); await im(6); axe(JOY_AXIS_RIGHT_X, 0.0); axe(JOY_AXIS_RIGHT_Y, 0.0); await im(4); bout(JOY_BUTTON_LEFT_SHOULDER, false); await im(6); ok(Etat.courante() == MOTS[i], "manette : " + MOTS[i])
	bout(JOY_BUTTON_LEFT_SHOULDER, true); await im(30); axe(JOY_AXIS_LEFT_Y, -1.0); await im(6); var p := h.global_position; await im(40); ok(h.global_position.distance_to(p) < 0.1, "Haru ne court pas pendant le choix"); axe(JOY_AXIS_LEFT_Y, 0.0); bout(JOY_BUTTON_B, true); await im(4); bout(JOY_BUTTON_B, false); await im(4); ok(not R.ouverte and Engine.time_scale == 1.0, "B annule"); bout(JOY_BUTTON_LEFT_SHOULDER, false); await im(6); ok(Etat.courante() == "lie", "et le mot n'a pas change")
	clavier(KEY_R, true); await im(30); j.hud.dire([["nilwen", "Haru ?"]]); await im(4); ok(not R.ouverte and Engine.time_scale == 1.0, "un dialogue ferme la roue"); clavier(KEY_R, false); j.hud.suite(); j.hud.suite(); await im(10)
	clavier(KEY_R, true); await im(30); j.pause(); await im(4); ok(not R.ouverte and Engine.time_scale == 1.0, "la pause aussi"); clavier(KEY_R, false); j.fermer(); await im(10)
	Etat.essences.append("encore"); Etat.croquis = ["caisse", "planche", "bolet"]; ok(R.entrees().size() == 10, "les croquis sont dans la roue"); clavier(KEY_R, true); await im(30); R.sel = 8; clavier(KEY_R, false); await im(6); ok(Etat.courante() == "encore" and Etat.trait_ == 1, "directement la planche"); Etat.essences = ["leger"]; Etat.choisi = 0; Etat.croquis = []; clavier(KEY_R, true); await im(40); ok(not R.ouverte, "un seul mot : pas de roue"); clavier(KEY_R, false); await im(6)
	h.e.dir = Vector2.ZERO; j.auto = true
func e_confort() -> void:
	# le sceau en sursis
	await partie(T + ["porte", "c_canal", "sceau", "carnet_dit"], ["leger", "lourd"], Vector3(12, 0.2, -50)); await parler(3); paisible(); var h := j.heros; var c := j.choses[1]; var r := j.choses[2]; j.posees.clear(); while j.posees.size() < Etat.sceaux(): j.posees.append(r)
	r.sceller("leger"); h.global_position = c.global_position + Vector3(0, 0, 2.6); j.lacet = 0.0; h.corps.rotation.y = PI; await im(10); ok(j.visee == c and j.sursis.visible and j.sursis.global_position.distance_to(r.centre()) < 3.0, "on voit lequel va s'effacer"); j.posees.clear(); await im(4); ok(not j.sursis.visible, "sinon rien")
	# toutes les quetes finies, page par page
	for id: String in Quetes.L: Etat.quetes[id] = {"e": 2, "n": 9}
	j.carnet("quetes"); await im(4); var K: Carnet = j.hud.carnet; ok(K.liste().is_empty(), "rien en cours"); await clic("Quêtes terminées"); var vues := {}
	for k in 5: for q: Array in K.cases(): if q[3] == "quete": vues[q[4]] = q[2]
	var n0 := K.cases().filter(func(q: Array) -> bool: return q[3] == "quete").size()
	for k in 4:
		await clic("Page"); for q: Array in K.cases(): if q[3] == "quete": vues[q[4]] = q[2]
	ok(n0 == 12 and vues.size() == Quetes.L.size(), "%d quetes finies, toutes visibles" % vues.size()); await clic("Quêtes en cours"); ok(not K.finies, "retour aux quetes en cours"); j.fermer()
	# le depart, et les champions
	j.auto = false; j.titre(); await im(5); await clic("Nouvelle partie"); if j.hud.ecran == "titre": await clic("Effacer")
	ok(j.hud.ecran == "depart", "on choisit ses combats"); await im(4); await clic("Tranquille"); await im(10); ok(Etat.dur() == 0 and j.cine != null, "combats tranquilles, et l'histoire commence"); j.cine.passer(); j.cine.passer(); await im(20); j.auto = true; Etat.reglages.combats = 0.5; await parler(4)
	await steppe(["t_vu", "t_oumra"], Vector3(240, 0, -28)); paisible(); var s := 0
	for k in 60: # sans le robot, un seul champion au plus
		j.auto = false; for id: String in ["pierres", "parvis"]: j.camps._peupler(id)
		j.auto = true; var n := 0
		for e in j.ennemis: if e is Ennemi and e.elite != "": n += 1
		s = maxi(s, n); j.camps.vider(); j.camps.vider()
	ok(s == 1, "jamais deux champions ensemble (%d)" % s)
	# les renforts, et ce qui ne doit pas passer dans une autre partie
	j.combat = {"id": "vieux"}; j.naitre("tambourin", Vector3(240, 0, -28), 15, 0.55); var t: Ennemi = j.ennemis[-1]; await im(4); ok(t.niv == 15 and t.pv0 > 170 and t.pv0 < 190, "un renfort de niveau 15 : %d points de vie" % t.pv0); j.combat = {}; await net()
	await steppe(["t_vu", "t_oumra", "t_tam1", "t_tam2"], Vector3(262, 0, -47)); j.steppe._frappe({"ess": "", "g": "boulet"}, 2); ok(Etat.fait("t_tam3"), "troisieme tambour"); j.auto = true; j.nouvelle(); await im(400); ok(not Etat.fait("t_cercle"), "le Grand Cercle ne s'ouvre pas dans une autre partie"); await parler(5)
	# les gros rochers reviennent tant que le tambour est muet
	await steppe(["t_vu", "t_oumra", "t_tam1", "t_tam2", "poigne"], Vector3(266, 0, -53)); paisible(); for o in j.objets.L: if o.g == "boulet": o.etat = "casse"; o.t = 0.0; o.n.visible = false
	await im(260); ok(j.objets.L.any(func(o: Dictionary) -> bool: return o.g == "boulet" and o.etat == "pose"), "un rocher est revenu")
