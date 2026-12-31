extends Node
# captures : -- nom nom... ; chaque nom est une scene preparee ci-dessous
var j: Jeu; var ou := ""
func im(n: int) -> void: for i in n: await get_tree().process_frame
func ici(p: Vector3, lac: float, tan := -0.25, tourne := PI) -> void: j.heros.global_position = p; j.heros.velocity = Vector3.ZERO; j.heros.sur = p; j.pivot = p; j.lacet = lac; j.tangage = tan; j.heros.corps.rotation.y = tourne + lac; if j.nilwen.visible: j.nilwen.rejoindre(p + Vector3(1.4, 0, -0.6).rotated(Vector3.UP, lac), false)
func partie(L: Array, ess := []) -> void:
	j.nouvelle(); j.hud.lignes.clear(); j.intro = false; j.hud.noir = 0.0; j.hud.parle = ""
	for f in L: Etat.faits[f] = true
	Etat.essences = ess.duplicate(); j._remettre(); j.heros.relever(); j.heros.bloque = false; j.nilwen.rejoindre(j.heros.global_position, false)
func _ready() -> void:
	Etat.fichier = "user://photo.json"; Etat.fichier_reglages = "user://essai_reglages.json"; j = load("res://jeu.tscn").instantiate(); add_child(j); await im(20); ou = ProjectSettings.globalize_path("res://") + "../captures/"
	for n in OS.get_cmdline_user_args():
		if j.cine: j.cine.queue_free(); j.cine = null; j.auto = true; j.cam.fov = 55; await im(3)
		Etat.neuf(); if n == "titre": await im(30)
		else: await call("s_" + n)
		RenderingServer.force_draw(); get_viewport().get_texture().get_image().save_jpg(ou + n + ".jpg", 0.93); print("PHOTO ", n, " ", Engine.get_frames_per_second(), " i/s ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, "k tri ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " dessins")
	get_tree().quit()
const B := ["nilwen", "epee", "c_prairie"]; const V := ["nilwen", "epee", "c_prairie", "rocher_dit", "lumignons", "aubeclaire"]; const T := ["nilwen", "epee", "c_prairie", "rocher_dit", "lumignons", "aubeclaire", "c_gobelins", "pik"]
func s_reveil() -> void: partie(["nilwen", "epee"]); ici(Vector3(0.6, 0.1, 57), 0.45, -0.16); j.hud.dire([["nilwen", "Tu LIS les Essences ? Alors la légende dit vrai. Prends cette épée, Relieur. On a un royaume à recoudre."]]); j.hud.ecrit = 999; j.nilwen.global_position = Vector3(-0.4, 0, 54.6); await im(70)
func s_prairie() -> void: partie(B); ici(Vector3(3, 0.1, 47), 0.05, -0.2); await im(60)
func s_combat() -> void: partie(["nilwen", "epee"]); ici(Vector3(4, 0.1, 39), 0.1, -0.35); j._lancer_combat(Jeu.COMBATS[0]); await im(50); j.heros.global_position = j.ennemis[1].global_position + Vector3(0.2, 0, 1.7); j.heros.e.coup("coup"); await im(9)
func s_rocher() -> void: partie(B, ["leger"]); ici(Vector3(3.6, 0.1, 31), 0.35, -0.12); j.choses[0].sceller("leger"); await im(110)
func s_village() -> void: partie(V + ["bati_auberge", "bati_forge", "bati_arbre", "pik", "c_gobelins"], ["leger"]); ici(Vector3(-2, 0.1, 13), 0.35, -0.16); await im(60)
func s_chantier() -> void: partie(V, ["leger"]); ici(Vector3(-4, 0.1, 9), 0.7, -0.2); await im(60)
func s_gobelins() -> void: partie(V, ["leger"]); ici(Vector3(12, 0.1, -23), 0.1, -0.3); j._lancer_combat({"id": "c_gobelins", "c": Vector3(12, 0, -26), "r": 11.0, "vagues": [["gobelin", "gobelin", "gobelin"]]}); await im(60); j.ennemis[0].sceller("leger"); await im(40)
func s_temple() -> void: partie(T, ["leger", "lourd"]); ici(Vector3(11, 0.1, -46), -0.35, -0.3); j.choses[1].position = Vector3(15, 0.8, -53.5); j.choses[1].sceller("lourd"); await im(40)
func s_canal() -> void: partie(T + ["porte"], ["leger", "lourd"]); ici(Vector3(12, 0.5, -62.7), 0.25, -0.3); await im(30); j.choses[2].sceller("leger"); await im(110)
func s_balance() -> void: partie(T + ["porte", "c_canal"], ["leger", "lourd"]); ici(Vector3(13, 0.1, -80), 0.0, -0.12); await im(60)
func s_gardien() -> void: partie(T + ["porte", "c_canal"], ["leger", "lourd"]); ici(Vector3(12, 4.1, -105), 0.12, -0.12); await im(40); j.gardien.mode = "marche"; await im(20); j.gardien.sceller("leger"); await im(50)
func s_carte() -> void: partie(V + ["bati_auberge", "bati_forge", "bati_arbre"], []); j.joue = false; j.hud.visible = false; j.set_process(false); var c := j.cam; c.look_at_from_position(Vector3(50, 62, 66), Vector3(3, 0, -14)); j.ambiance.env.fog_density = 0.25; await im(50); j.set_process(true); j.hud.visible = true; j.ambiance.env.fog_density = 0.55
func s_debut() -> void: j.nouvelle(); j.hud.lignes.clear(); j._reveil(); await im(170); j.hud.suite(); j.hud.suite(); j.hud.ecrit = 999; await im(20)
func s_dagna() -> void: partie(["nilwen", "epee", "c_prairie", "rocher_dit"], ["leger"]); ici(Vector3(-7.4, 0.1, 9.5), 0.5, -0.16, PI); j._arrivee(); j.hud.suite(); j.hud.suite(); j.hud.ecrit = 999; await im(70)
func s_visages() -> void: # Haru et Nilwen de pres, dans la prairie
	partie(["nilwen", "epee"]); ici(Vector3(2.6, 0.1, 44), 0.0, -0.1); await im(30); j.joue = false; j.hud.visible = false; j.set_process(false); j.nilwen.set_physics_process(false); j.heros.set_physics_process(false); j.nilwen.global_position = Vector3(3.55, 0, 43.9); j.nilwen.a.rotation.y = -0.45; j.nilwen.a.jouer("repos"); j.heros.corps.rotation.y = 0.45; j.heros.corps.jouer("repos"); j.heros.corps.set_process(false); j.cam.look_at_from_position(Vector3(3.05, 1.25, 46.6), Vector3(3.05, 1.12, 43.9)); j.cam.fov = 40; await im(40)
func plein() -> void: # une partie avancee, pour montrer les menus
	partie(T + ["porte", "c_canal", "sceau", "bati_auberge", "bati_forge", "bati_arbre", "carnet_dit", "faille_dit", "pik_vu"], ["leger", "lourd"]); Etat.niveau = 8; Etat.xp = 980; Etat.eclats = 27; Etat.sac = {"relieur": 1, "aube": 1, "sentinelle": 1, "veste": 1, "manteau": 1, "plastron": 1, "grelot": 1, "anneau": 1, "plume": 1, "rosee": 3, "encre_claire": 2, "tourte": 1, "encre": 9, "masque": 4, "fleur": 6, "minerai": 5, "coeur": 1, "page": 2}; Etat.equip = {"arme": "aube", "tenue": "veste", "charme": "plume"}; Etat.affut = {"aube": 2}; Etat.arbre = {"l1": 2, "l2": 1, "e1": 1, "c1": 1, "n1": 1}
	for i in 6: Etat.faits["vu_%d" % i] = true
	for p in Butin.PIERRES: Etat.faits["pierre_" + p] = p != "terrasse"
	Etat.faits.erase("pierre_terrasse"); Etat.vie = 70; j.heros.habiller(); j.heros.epee.visible = true; ici(Vector3(-4.5, 0.1, 7), 0.3, -0.2); await im(40)
func menu(e: String, n: int) -> void: await plein(); j.hud.ouvrir(e); if n >= 0: j.hud.choix = n; await im(5)
func s_sac() -> void: await menu("carnet:sac", 5)
func s_equip() -> void: await menu("carnet:equip", 5)
func s_arbre() -> void: await menu("carnet:arbre", 7)
func s_plan() -> void: await menu("carnet:carte", 8)
func s_forge() -> void: await menu("etabli:forge", 2)
func s_cuisine() -> void: await menu("etabli:auberge", 2)
func s_pik() -> void: await menu("etabli:pik", 3)
func s_commandes() -> void: await menu("commandes", 0)
func s_reglages() -> void: await menu("reglages", 0)
func s_grands() -> void: Etat.reglages.grand = true; await s_porche6()
func s_pierre() -> void: await plein(); ici(Vector3(8.6, 0.1, 37.4), -0.75, -0.12); await im(80)
func s_faille() -> void: await plein(); ici(Vector3(0.4, 0.1, 36.6), 0.45, -0.12); await im(80)
func s_tenue() -> void: await plein(); Etat.equip.tenue = "plastron"; Etat.equip.arme = "sentinelle"; j.heros.habiller(); ici(Vector3(-3, 0.1, 10), 0.4, -0.12, 0.6); await im(60)
func s_copains() -> void: await plein(); ici(Vector3(-4, 0.1, 9.4), 0.3, -0.1, 0.4); j.pnj.dagna.position = Vector3(-5.4, 0, 8.8); j.pnj.dagna.rotation.y = 0.3; j.pnj.pik.position = Vector3(-2.8, 0, 8.4); j.pnj.pik.rotation.y = 0.2; j.pnj.pik.jouer("joie"); j.nilwen.global_position = Vector3(-6.6, 0, 8.2); j.hud.visible = false; j.set_process(false); j.cam.look_at_from_position(Vector3(-3.6, 1.7, 13.6), Vector3(-4.3, 0.85, 8.8)); await im(50); j.set_process(true); await im(0)
# ---------------------------------------------------------------- 0.3 : la foret, l'arbre, l'ouverture
const S := ["nilwen", "epee", "c_prairie", "rocher_dit", "lumignons", "aubeclaire", "c_gobelins", "pik", "porte", "c_canal", "sceau", "bati_auberge", "bati_forge", "bati_arbre", "carnet_dit", "faille_dit", "pik_vu", "pont", "s_rive", "s_oree", "s_orwen", "s_elowen"]
const D := ["d_vu", "d_hall", "d_tambour", "d_hub", "d_graines", "d_levier"]
func foret(p: Vector3, lac: float, tan := -0.15, plus := [], t := 60, tourne := PI) -> void:
	partie(S + plus, ["leger", "lourd", "rebond"] if not plus.is_empty() else ["leger", "lourd"]); for i in Butin.REGIONS.size(): Etat.faits["vu_%d" % i] = true
	for q: String in Butin.PIERRES: Etat.faits["pierre_" + q] = true
	Etat.niveau = 6; Etat.xp = 1; Etat.vie = Etat.vie_max(); p.y = j.monde.sol(p.x, p.z) + 0.1; j._aller_region(p.x); ici(p, lac, tan, tourne); await im(t)
func s_y_pont() -> void: await foret(Vector3(-30, 0, 8.4), 1.45); Etat.faits.erase("pont"); await im(140)
func s_y_oree() -> void: await foret(Vector3(-62, 0, 5), 1.35, -0.08)
func s_y_sousbois() -> void: await foret(Vector3(-91, 0, -9), 1.15, -0.08, [], 100)
func s_y_porte() -> void: await foret(Vector3(-113.5, 0, -10), 1.35, -0.06)
func s_y_sylverine() -> void: await foret(Vector3(-124, 0, -3), 1.55, -0.10)
func s_y_etang() -> void: await foret(Vector3(-82, 0, 27), 2.4, -0.16, [], 100)
func s_y_champ() -> void: await foret(Vector3(-119, 0, 38), 1.75, -0.1, [], 100)
func s_y_allee() -> void: await foret(Vector3(-139, 0, -38), 0.05, -0.02)
func s_y_mere() -> void: await foret(Vector3(-138, 0, -66), 0.0, 0.12)
func s_y_falaise() -> void: await foret(Vector3(-93, 0, -46), 0.0, 0.02, [], 100)
func s_y_hall() -> void: await foret(Vector3(-420, 0, 31), 0.0, -0.1, D)
func s_y_hub() -> void: await foret(Vector3(-416, 0, 9), 0.25, -0.05, D)
func s_y_tambour() -> void: await foret(Vector3(-399.5, 0, 5.4), -1.3, -0.12, D)
func s_y_graines() -> void: await foret(Vector3(-439, 0, 0.5), 1.35, -0.2, D, 200)
func s_y_levier() -> void: await foret(Vector3(-394.5, 0, -19), -0.1, -0.02, D)
func s_y_ronce() -> void: await foret(Vector3(-420, 0, -30.5), 0.0, -0.06, D + ["d_seveG", "d_seveD", "d_cloche"], 260)
func s_y_coeur() -> void: await foret(Vector3(-420, 0, -30.5), 0.0, -0.06, D + ["d_seveG", "d_seveD", "d_cloche"], 200); j.heros.invincible = 99; ici(Vector3(-419, 0.1, -42), 0.0, -0.05); j.sylve.ronce.graine(); await im(80)
func s_y_elfes() -> void:
	await foret(Vector3(-136, 0, -3), 0.2, -0.1); j.hud.visible = false; j.set_process(false); var i := 0
	for e: String in ["orwen", "elowen", "tilia", "fenn"]: var a: Node3D = j.pnj[e]; a.position = Vector3(-138.2 + i * 1.35, j.monde.sol(-138 + i * 1.35, -7), -7); a.rotation.y = 0.25 - i * 0.16; i += 1
	j.heros.visible = false; j.nilwen.visible = false; var y: float = j.monde.sol(-136.2, -7); j.cam.look_at_from_position(Vector3(-136.2, y + 1.7, -1.6), Vector3(-136.2, y + 0.95, -7)); j.cam.fov = 48; await im(40); j.set_process(true)
func s_quetes() -> void: await foret(Vector3(-136, 0, 0), 0.4); j.quetes.suivre("ambre"); Etat.quetes = {"colis": {"e": 2, "n": 0}, "ambre": {"e": 1, "n": 0}, "patrouille": {"e": 1, "n": 3}, "lumignons": {"e": 1, "n": 0}}; Etat.sac["resine"] = 2; j.quetes.suivie = "ambre"; j.hud.ouvrir("carnet:quetes"); j.hud.choix = 5; await im(5)
func s_monde() -> void: await foret(Vector3(-99, 0, -13), 0.4); j.hud.ouvrir("carnet:carte"); await im(60)
func film(s: float) -> void: j.auto = false; j.hud.ecran = ""; j.ouverture(); await im(int(s * 60))
func s_c1() -> void: await film(5.0)
func s_c2() -> void: await film(11.5)
func s_c3() -> void: await film(16.0)
func s_c4() -> void: await film(22.0)
func s_c5() -> void: await film(27.0)
func s_c6() -> void: await film(33.5)
func s_c7() -> void: await film(38.5)
func s_y_parle() -> void: await foret(Vector3(-136, 0, 0), 0.4); j.hud.dire([["orwen", "Halte. Encore toi, Nilwen ? Et tu ramènes un Relieur."], ["nilwen", "Bonjour à toi aussi, petit frère."]]); j.hud.ecrit = 999.0; await im(5)
func s_y_patrouille() -> void: await s_quetes(); j.hud.choix = 6; await im(5)
# ---------------------------------------------------------------- 0.4 : les mines
func mine(p: Vector3, lac: float, tan := -0.12, plus := [], t := 70) -> void: await foret(p, lac, tan, ["sceau2", "s_fin", "m_tunnel", "m_vu", "m_galerie_dit"] + plus, 5); Etat.essences = ["leger", "lourd", "rebond", "brulant"]; Etat.choisi = 3; await im(t)
func s_z_glace() -> void: await mine(Vector3(-91.4, 0, -66.4), -0.12, -0.16)
func s_z_tunnel() -> void: await mine(Vector3(-514, 0, 39.4), 1.25, -0.06, ["m_glace1"])
func s_z_galerie() -> void: await mine(Vector3(-537, 0, 31), 1.15, -0.12, ["m_glace1", "m_glace2", "m_galerie", "m_wagon"])
func s_z_wagon() -> void: await mine(Vector3(-544.5, 0, 25.5), 0.75, -0.10, ["m_glace1", "m_glace2", "m_galerie", "m_wagon", "m_feu1"], 10); j.mines.C.wagon.sceller("leger"); await im(330)
func s_z_combat() -> void: await mine(Vector3(-543, 0, 31), 0.6, -0.2, ["m_glace1", "m_glace2"], 10); j._lancer_combat(Mines.COMBATS[0]); await im(80)
func s_z_braseval() -> void: await mine(Vector3(-563.5, 0, -0.5), 0.45, -0.08, ["m_glace1", "m_glace2", "m_galerie", "m_wagon", "m_feu1", "m_braseval", "pierre_braseval"])
const Z := ["m_glace1", "m_glace2", "m_galerie", "m_wagon", "m_feu1", "m_braseval", "pierre_braseval", "m_torvald", "m_lac", "m_feu2"]
func s_z_nains() -> void: await mine(Vector3(-564.4, 0, -7.0), 0.62, -0.12, Z)
func s_z_torvald() -> void: await mine(Vector3(-567.2, 0, -16.2), -0.55, -0.12, Z, 10); j.pnj.torvald.rotation.y = -0.4; j.hud.dire([["torvald", "Porte-le-lui. Et ne dis pas que je l'ai ciré."]]); await im(80)
func s_z_lac() -> void: await mine(Vector3(-606.5, 0, -16.5), 1.35, -0.10, Z, 60)
func s_z_vapeur() -> void: await mine(Vector3(-616.8, 0, -23.0), 0.12, -0.02, Z, 10); j.mines.C.src1.sceller("brulant"); await im(90)
func s_z_colosse() -> void: await mine(Vector3(-614, 0, -14), 1.3, -0.16, Z, 40); j._lancer_combat({"id": "essai", "niv": 10, "c": Vector3(-620, 0, -16), "r": 9.0, "vagues": [["grelon", "colosse", "givrelin"]]}); await im(95)
func s_z_fourneau() -> void: await mine(Vector3(-636.6, 6, -18.0), 1.5, 0.05, Z)
const FO := Z + ["f_vu", "f_mamie", "f_forge", "f_haut", "f_dit1", "f_dit2", "f_dit3", "pierre_fourneau"]
func s_y_salle() -> void: await mine(Vector3(-752, 0, 5.5), -0.35, -0.10, FO + ["f_souf1"])
func s_y_mamie() -> void: await mine(Vector3(-745.0, 0, -3.6), -0.75, -0.10, FO)
func s_y_pilon() -> void: await mine(Vector3(-724.5, 0, 4.0), -1.2, -0.04, FO, 10); j.fourneau.C.ch1.sceller("brulant"); await im(170)
func s_y_nacelle() -> void: await mine(Vector3(-777.0, 0, 3.0), 1.3, 0.0, FO, 10); j.fourneau.C.ch2.sceller("brulant"); j.fourneau.C.nacelle.sceller("leger"); await im(130)
func s_y_gong() -> void: await mine(Vector3(-786.5, 6, -20.0), 0.0, -0.18, FO, 10); var c: Chose = j.fourneau.C.caisse; c.position = Vector3(-786, 6.67, -25); c.sceller("rebond"); j.fourneau.C.tuyere.sceller("brulant"); await im(140)
func s_y_trone() -> void: await mine(Vector3(-750, 0, -33), 0.0, -0.04, FO, 40)
func s_y_roi() -> void: await mine(Vector3(-750, 0, -37), 0.0, -0.12, FO + ["f_souf1", "f_souf2", "f_souf3"], 210); j.fourneau.roi.aller("lances"); await im(70)
func s_y_roi2() -> void: await mine(Vector3(-750, 0, -37), 0.0, -0.12, FO + ["f_souf1", "f_souf2", "f_souf3"], 210); j.fourneau.roi.fendre(); await im(25)
func s_y_feu() -> void: await mine(Vector3(-748, 0, -42), 0.15, -0.02, FO + ["f_souf1", "f_souf2", "f_souf3", "sceau3"], 60)
const AV := FO + ["f_souf1", "f_souf2", "f_souf3", "sceau3", "mondes", "a_page", "a_vu", "a_val", "a_bois", "a_lac", "m_torvald", "m_braseval", "m_lac", "m_feu2", "pierre_seuil"]
func av(p: Vector3, lac: float, tan: float, id: String, plus := [], t := 60) -> void: await mine(p, lac, tan, AV + plus, 20); (j.avant.mettre(1, id) if id != "" else null); await im(t)
func s_x_page() -> void: await av(Vector3(-748, 0, 9.5), -0.9, -0.10, "", ["m_fin", "mamie_libre", "a_ambrine"])
func s_x_salle() -> void: await av(Vector3(-752.4, 0, 5.4), -0.5, -0.10, "p_four")
func s_x_ambrine() -> void: await av(Vector3(-746.0, 0, -4.2), -1.15, -0.08, "p_four"); j.hud.dire([["ambrine", "Ambrine tout court. Première de la forge, à dix-neuf ans, et la plus modeste aussi."]]); j.hud.ecrit = 999; await im(80)
func s_x_seuil() -> void: await av(Vector3(5.5, 0, 57.5), 0.35, 0.06, "p_val")
func s_x_jardin() -> void: await av(Vector3(-0.6, 0, 64.0), -1.75, -0.10, "p_val")
func s_x_arbre() -> void: await av(Vector3(0.2, 0, 63.4), -2.0, 0.06, "", ["a_graine", "a_elowen", "a_arbre", "mamie_libre", "m_fin", "a_ambrine"])
func s_x_or() -> void: await av(Vector3(-95.0, 0, -12.6), -0.75, 0.05, "", ["mamie_libre", "m_fin", "a_ambrine"], 120)
func s_x_pousse() -> void: await av(Vector3(-92.6, 0, -18.0), -0.95, -0.12, "p_sylve")
func s_x_lac() -> void: await av(Vector3(-630.6, 0, -11.4), -1.9, -0.12, "p_lac")
func s_x_lac2() -> void: await av(Vector3(-621.5, 0, -8.4), PI + 0.1, -0.12, "", ["a_caisse", "mamie_libre", "m_fin", "a_ambrine"])
func s_x_fin() -> void: await av(Vector3(-564.8, 0, -15.2), 0.75, -0.10, "", ["mamie_libre", "a_ambrine"], 10); j.avant._fin(); j.hud.suite(); j.hud.suite(); j.hud.ecrit = 999; await im(80)
const TOUT := ["m_fin", "mamie_libre", "a_ambrine", "s_fin"]
func s_x_m1() -> void:
	await av(Vector3(-746, 0, 4), 0.4, -0.1, "", TOUT, 10); Quetes.L.keys().map(func(q: String) -> void: Etat.quetes[q] = {"e": 1, "n": 1})
	j.hud.ouvrir("carnet:quetes"); await im(30)
func s_x_m2() -> void:
	await av(Vector3(-746, 0, 4), 0.4, -0.1, "", TOUT, 10); Butin.ORDRE.map(func(q: String) -> void: Etat.sac[q] = 1)
	j.hud.ouvrir("carnet:equip"); j.hud.choix += 14; await im(30)
func s_x_m3() -> void:
	await av(Vector3(-746, 0, 4), 0.4, -0.1, "", TOUT, 10); j.hud.ouvrir("fin3"); await im(30)
func s_x_m4() -> void:
	await av(Vector3(-746, 0, 4), 0.4, -0.1, "", TOUT, 10); range(Butin.REGIONS.size()).map(func(i: int) -> void: Etat.faits["vu_%d" % i] = true)
	j.hud.ouvrir("carnet:carte"); await im(60)
# ---------------------------------------------------------------- 0.5 : les combats
func lice(p: Vector3, lac: float, tan := -0.3, lame := "relieur") -> void: # un terrain vide, Haru au milieu
	await plein(); Etat.essences = ["leger", "lourd", "rebond", "brulant"]; Etat.equip.arme = lame; Etat.equip.tenue = "veste"; j.heros.habiller(); Etat.vie = Etat.vie_max(); for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	j.camps.vider(); ici(p, lac, tan); j.nilwen.rejoindre(p + Vector3(-2.6, 0, 0.6), false); await im(30)
func pose(g: String, x: float, z: float) -> Ennemi: j.naitre(g, j.heros.global_position + Vector3(x, 0, z)); var e: Ennemi = j.ennemis[-1]; e.pause = 99.0; e.pv = 400.0; e.pv0 = 400.0; return e
func s_c_envol() -> void: await lice(Vector3(2.4, 0.1, 45), 0.5, -0.12); pose("encrier", 0, -1.6); pose("garde", 2.6, -3.5); await im(50); j.heros.e.coup("coup"); await im(8); j.heros.e.coup("lourd"); await im(36)
func s_c_plonge() -> void: await lice(Vector3(2.4, 0.1, 45), 0.3, -0.3); pose("encrier", 0.6, -1.9); pose("gobelin", -1.6, -1.6); pose("encrier", 1.9, 0.6); await im(50); j.heros.e.coup("saut"); j.heros.e.tenir_saut = true; await im(30); j.heros.e.coup("lourd"); await im(24)
func s_c_garde() -> void: await lice(Vector3(2.4, 0.1, 45), 0.35, -0.14); pose("garde", -0.2, -2.6); pose("garde", 1.7, -3.2); pose("archer", -2.4, -5.0); pose("chaman", 0.8, -5.6); await im(70)
func s_c_chaman() -> void: await lice(Vector3(2.4, 0.1, 45), 0.35, -0.14); pose("gobelin", -1.4, -2.8); var c := pose("chaman", 0.8, -4.0); await im(60); c.aller("chant"); c.a.jouer("joie", 1.3, 0.1, true); await im(172)
func s_c_unisson() -> void:
	await lice(Vector3(2.4, 0.1, 45), 0.3, -0.3); for q: Array in [["gobelin", 0, -3], ["garde", 2.6, -2], ["encrier", -2.6, -1.6], ["gros", 0.5, -5]]: pose(q[0], q[1], q[2])
	await im(50); j.heros.unisson = 100.0; j.heros.e.coup("croissant"); await im(74)
func s_c_meteore() -> void: await lice(Vector3(2.4, 0.1, 45), 0.3, -0.25); var e := pose("gobelin", 0, -3.2); pose("encrier", 1.8, -4.2); pose("encrier", -1.8, -4.0); await im(50); e.sceller("leger"); await im(60); e.sceller("lourd"); await im(9)
func s_c_artifice() -> void: await lice(Vector3(2.4, 0.1, 45), 0.3, -0.2); var e := pose("gobelin", 0, -3.6); pose("encrier", 2.0, -4.6); pose("garde", -2.0, -4.6); await im(50); e.sceller("leger"); await im(60); e.sceller("brulant"); await im(12)
func s_c_contre() -> void: await lice(Vector3(2.4, 0.1, 45), 0.5, -0.2); var e := pose("gobelin", 0, -1.7); await im(50); e._armer(); e.prep = 0.7; await im(48)
func faille_(i: int, r: int, d: Vector3, lac: float, t: int) -> void: await lice(Vector3(2.4, 0.1, 45), 0.4, -0.3); var f: Dictionary = j.failles[i]; Etat.rangs[f.id] = r; j._ouvrir_faille(f); ici(f.c + d, lac, -0.32); await im(t); j.hud.toast_t = 0.0; j.hud.ban_t = 0.0
func s_c_horde() -> void: await faille_(0, 1, Vector3(0, 0.1, 4), 0.2, 80)
func s_c_piliers() -> void: await faille_(1, 2, Vector3(0, 0.1, 5), 0.2, 80)
func s_c_lanterne() -> void: await faille_(1, 3, Vector3(0.6, 0.1, 3), 0.2, 110)
func s_c_duel() -> void: await faille_(0, 4, Vector3(0, 0.1, 3.4), 0.3, 90); var e: Ennemi = j.ennemis[-1]; e.geste = 2; e.prep = 1.0; e.aller("elan"); e.geste = 2; e.a.jouer("elan"); await im(50)
func s_c_coups() -> void: await menu("coups", 0); for k: String in ["leger+lourd", "brulant+leger", "leger+rebond"]: Etat.faits["re_" + k] = true
# ---------------------------------------------------------------- 0.6 : le Bazar
func est(L := []) -> void: partie(T + ["porte", "c_canal", "sceau", "sceau2", "pont", "s_orwen", "s_elowen", "s_fin", "m_glace1", "m_glace2", "m_braseval", "m_feu1", "m_feu2", "sceau3", "mamie_libre", "mondes", "m_fin", "m_torvald", "bati_auberge", "bati_forge", "bati_arbre", "pik_vu", "carnet_dit", "b_ardoise", "b_croute_vue", "b_vu"] + L, ["leger", "lourd", "rebond", "brulant"]); Etat.niveau = 12; Etat.vie = 222.0; j.monde.attendre("bazar"); j.monde.attendre("reserve"); await im(4)
func s_b_croute() -> void: await est(); ici(Vector3(23, 0.2, -24.2), -1.45, -0.12); await im(60)
func s_b_porte() -> void: await est(["b_croute"]); Etat.faits.erase("b_ardoise"); Etat.faits["b_ferme"] = true; ici(Vector3(47, 0.2, -21.4), -1.45, -0.12); await im(70)
func s_b_place() -> void: await est(["b_croute", "b_porte", "b_babiole"]); ici(Vector3(113, 3.2, -10.6), -1.5, -0.14); await im(70)
func s_b_mat() -> void: await est(["b_croute", "b_porte", "b_babiole"]); ici(Vector3(128, 3.2, 0.5), 0.2, -0.05); await im(70)
func s_b_halte() -> void: await est(["b_croute", "b_porte", "b_babiole"]); ici(Vector3(79, 1.0, -14.6), -1.2, -0.15); await im(70)
func s_b_mare() -> void: await est(["b_croute", "b_porte", "b_babiole"]); ici(Vector3(94, 0.2, 13), PI - 0.1, -0.28); await im(70)
func s_b_parvis() -> void: await est(["b_croute", "b_porte", "b_babiole"]); ici(Vector3(165, 5.2, -67), 0.0, -0.1); await im(70)
func s_b_reserve() -> void: await est(["b_croute", "b_porte", "b_babiole"]); ici(Vector3(-910, 0.2, 30), 0.0, -0.18); await im(70)
func s_b_marmite() -> void: await est(["b_croute", "b_porte", "b_babiole"]); ici(Vector3(125.0, 3.2, 2.6), 0.9, -0.12); await im(70)
func s_b_enseigne() -> void: await est(["b_croute", "b_porte", "b_babiole", "b_poisse"]); Etat.essences.append("collant"); Etat.choisi = 4; ici(Vector3(118.8, 3.2, -9.0), -1.5, 0.02); j.bazar.C.enseigne.sceller("leger"); await im(260)
func s_b_rail() -> void: await est(["b_croute", "b_porte", "b_babiole", "b_poisse", "b_enseigne", "b_aveu", "colle_dit"]); Etat.essences.append("collant"); Etat.choisi = 4; ici(Vector3(98.0, 0.2, 16.6), PI - 0.15, -0.16); j.bazar.C.caisse.sceller("collant"); await im(8); j.bazar.C.wagon.sceller("leger"); await im(170)
func s_b_coups() -> void:
	await est(["b_croute", "b_porte"]); for k: String in Ennemi.REACTIONS: Etat.faire("re_" + k)
	j.hud.ouvrir("coups"); await im(30)
func res(L := []) -> void: await est(["b_croute", "b_porte", "b_babiole", "b_poisse", "b_enseigne", "b_aveu", "colle_dit", "r_vu", "r_dit0", "r_dit1", "r_dit2", "r_dit3", "r_hall", "r_arche", "r_pik"] + L); Etat.essences.append("collant"); Etat.choisi = 4
func s_r_comptoir() -> void: await res(); ici(Vector3(-908.6, 0.2, 29.0), 0.12, -0.12); j.bazar.reserve.C.caisse.sceller("collant"); await im(5); j.bazar.reserve.C.wagon.sceller("leger"); await im(130)
func s_r_hall() -> void: await res(["r_pont", "r_tag1"]); ici(Vector3(-910, 0.2, 5), 0.0, -0.06); await im(80)
func s_r_pesee() -> void: await res(["r_pont"]); ici(Vector3(-886.5, 0.2, 4.6), -1.25, -0.14); await im(80)
func s_r_manege() -> void: await res(["r_pont"]); ici(Vector3(-929.2, 0.2, 5.4), 1.25, -0.10); j.bazar.reserve.C.tourne.sceller("rebond"); await im(150)
func s_r_cheminee() -> void: await res(["r_pont"]); ici(Vector3(-884.6, 0.2, -23.4), -0.35, 0.12); j.bazar.reserve.C.source.sceller("brulant"); await im(230)
func enc(L := []) -> void: await res(["r_pont", "r_tag1", "r_tag2", "r_tag3", "r_grille", "mondes", "m_fin", "encre", "n_vu", "n_aube_vu", "n_sylv_vu", "n_bras_vu"] + L)
func s_n_trou() -> void: await enc(); ici(Vector3(-909, 0.2, -15.2), 0.0, -0.16); j.avant.mettre(2, "n_res"); await im(30); j.encre.C.trou1.sceller("collant"); await im(60)
func s_n_page() -> void: await enc(); ici(Vector3(-911.5, 0.2, -13.4), 0.5, -0.10); await im(60)
func s_n_aube() -> void: await enc(["r_trou", "r_fin", "aubeclaire"]); ici(Vector3(3.4, 0.2, 9.6), 0.55, -0.12); j.avant.mettre(2, "n_aube"); await im(60)
func s_n_sylv() -> void: await enc(["r_trou", "r_fin", "aubeclaire"]); ici(Vector3(-131.5, j.monde.sol(-131.5, 5.5) + 0.2, 5.5), 0.95, -0.12); j.monde.attendre("sylve"); j.avant.mettre(2, "n_sylv"); await im(60); j.encre.C.sylv1.sceller("collant"); await im(40)
func s_n_bras() -> void: await enc(["r_trou", "r_fin", "aubeclaire"]); ici(Vector3(-571, j.monde.sol(-571, -3.2) + 0.2, -3.2), 0.35, -0.12); j.monde.attendre("mines"); j.avant.mettre(2, "n_bras"); await im(60)
func chef(ph: int, m: String, t: float) -> void:
	await enc(["r_trou", "r_chef"]); ici(Vector3(-910, 0.2, -59), 0.0, -0.04); await im(200); var K: Commissaire = j.bazar.reserve.chef; K.phase = ph; K.global_position = Vector3(-911.5, 0, -67); K.aller(m); K.t = t; j.heros.process_mode = Node.PROCESS_MODE_DISABLED
func s_prix1() -> void: await chef(1, "vise", 0.2); j.bazar.reserve.lots[1].sceller("collant"); await im(60)
func s_prix2() -> void: await chef(2, "jette", 0.3); j.bazar.reserve.C.lot1.sceller("rebond"); await im(70)
func s_prix3() -> void: await chef(3, "double", 0.5); await im(110)
func s_prix4() -> void: await chef(1, "suit", 0.0); j.bazar.reserve.chef.fendre(); await im(50)
func s_fete() -> void: await est(["b_ardoise", "b_croute_vue", "b_croute", "b_porte", "b_enseigne", "r_vu", "r_dit0", "r_tag1", "r_tag2", "r_tag3", "r_pont", "r_hall", "r_arche", "r_grille", "encre", "r_trou", "r_chef", "r_fin", "b_aveu", "b_vu", "b_babiole", "b_poisse", "mamie_libre"]); ici(Vector3(129.6, 3.2, -12.6), 2.6, -0.16); await im(90)
func s_asc() -> void: await est(["r_fin", "b_fin", "c_prairie", "aubeclaire", "faille_dit"]); ici(Vector3(9.0, 0.2, 33.0), PI + 0.15, -0.05); await im(60)
func s_asc2() -> void: await est(["r_fin", "b_fin", "c_prairie", "aubeclaire", "s_elowen", "faille_dit"]); ici(Vector3(-126.0, 2.2, 42.0), PI, -0.05); await im(90)
func s_cape() -> void: await est(["b_ardoise", "b_croute_vue", "b_croute", "b_porte", "b_enseigne", "r_fin", "b_fin", "b_vu", "b_aveu"]); Etat.sac.caravane = 1; Etat.sac.glu = 1; Etat.equiper("caravane"); Etat.equiper("glu"); j.heros.habiller(); ici(Vector3(113, 3.2, -10.6), -1.5, -0.14); await im(20); j.heros.corps.rotation.y = 1.4; await im(50)
func s_quetes16() -> void: await est(["r_fin", "b_fin"]); Quetes.L.keys().map(func(k: String) -> void: Etat.quetes[k] = {"e": 1 if k.length() % 3 else 2, "n": 0}); j.carnet("quetes"); await im(30)
func s_sac6() -> void: await est(["r_fin", "b_fin"]); Butin.ORDRE.map(func(k: String) -> void: Etat.sac[k] = 1); j.carnet("equip"); await im(30)
func lun(L := []) -> void: await est(["b_croute", "b_porte", "b_babiole", "b_poisse", "b_enseigne", "b_aveu", "colle_dit", "r_vu", "r_fin", "b_fin", "l_appel", "l_toile", "l_braise", "l_filin", "l_lanterne", "l_vu"] + L); Etat.essences.append("collant"); Etat.niveau = 15; j._aller_region(320.0); await im(4)
func s_l_vue() -> void: await lun(); ici(Vector3(320, 0.2, 33), -0.7, -0.05); await im(60)
func s_l_ciel() -> void: await lun(); ici(Vector3(322, 0.2, 27), 0.3, 0.2); await im(60)
func s_l_plaine() -> void: await lun(); ici(Vector3(386, 4.2, 5), -1.2, -0.2); await im(60)
func s_l_rive() -> void: await lun(); ici(Vector3(371, 3.2, -30), 0.05, -0.18); await im(60)
func fel(L := []) -> void: await lun(["l_vu", "l_village", "l_virgule", "miroir", "l_rive0", "l_rive", "l_parvis", "l_parvis_c", "f_vu", "f_hall", "f_dit1", "f_dit2", "f_dit3"] + L); j._aller_region(-1070.0); await im(4)
func s_l_bourg() -> void: await lun(["l_village", "l_virgule"]); ici(Vector3(356, 2.2, 19), 0.0, -0.1); await im(60)
func s_l_parvis() -> void: await lun(["l_village", "l_virgule", "miroir", "l_rive"]); ici(Vector3(372, 3.2, -72), 0.0, 0.02); await im(60)
func s_f_entree() -> void: await fel(); ici(Vector3(-1070, 0.2, 34), 0.0, -0.06); await im(60)
func s_f_hall() -> void: await fel(); ici(Vector3(-1070, 0.2, 8), 0.0, -0.06); await im(60)
func s_f_dalles() -> void: await fel(); ici(Vector3(-1044, 6.2, 36), -1.57, -0.3); await im(60)
func s_f_vent() -> void: await fel(); ici(Vector3(-1038, 0.2, 5), 0.0, -0.06); await im(60)
func s_f_colonne() -> void: await fel(); ici(Vector3(-1040, 0.2, -31), -1.4, 0.15); await im(60)
func s_f_lunes() -> void: await fel(); ici(Vector3(-1097, 0.2, 7), 0.5, -0.02); await im(60)
func s_f_lunes1() -> void: await fel(); ici(Vector3(-1097, 0.2, 6), 0.5, -0.04); j.avant.mettre(1, "p_lun"); await im(60)
func s_f_lunes2() -> void: await fel(["f_caisse"]); ici(Vector3(-1103, 4.9, -12.6), 1.57, -0.05); j.avant.mettre(2, "n_lun"); await im(30); j.encre.C.lun0.sceller("leger"); await im(40)
func sn(ph: int, m: String, t: float) -> void:
	await fel(["f_mq1", "f_mq2", "f_mq3", "f_porte", "f_sn"]); ici(Vector3(-1070, 0.2, -59), 0.0, -0.04); await im(200); var K: SansNom = j.lune.felure.chef
	for i in ph - 1: K._tourner()
	K.aller(m); K.t = t; j.heros.process_mode = Node.PROCESS_MODE_DISABLED
func s_sn1() -> void: await sn(1, "vise", 0.2); await im(40)
func s_sn2() -> void: await sn(2, "lances", 0.0); await im(70)
func s_sn3() -> void: await sn(3, "suit", 0.0); await im(130)
func s_sn4() -> void: await sn(3, "suit", 0.0); await im(10); j.lune.felure.chef.rejoint = 2; j.lune.felure.chef._fuir(3); await im(60)
func s_l_bestes() -> void:
	await lun(["l_village", "l_virgule"]); ici(Vector3(386, 4.2, 5), -1.2, -0.12); await im(20); for q: Array in [["rature", 392.0, 6.0], ["astre", 393.0, 2.5], ["reflet", 390.5, 8.5]]: j.naitre(q[0], Vector3(q[1], j.monde.sol(q[1], q[2]), q[2])); j.ennemis[-1].pause = 9.0
	await im(50)
func s_l_retour() -> void: await lun(["l_fin0", "f_fin", "f_page", "aubeclaire"]); j._aller_region(0.0); ici(Vector3(-4, 0.2, 8), 0.0, -0.12); j.lune._retour(); j.hud.lignes.clear(); j.hud.parle = ""; await im(40)
func epi(k: int, t: float) -> void:
	await lun(["f_page"]); j.auto = false; j.lune._epilogue(); await im(5)
	for i in k: j.cine.suivant(); await im(3)
	for i in int(t * 60): await im(1)
	j.hud.noir = 0.0
func s_ep0() -> void: await epi(0, 3.0)
func s_ep1() -> void: await epi(1, 3.5)
func s_ep2() -> void: await epi(2, 3.0)
func s_ep3() -> void: await epi(3, 5.0)
func s_ep4() -> void: await epi(4, 4.0)
func s_l_sac() -> void: await lun(); Butin.ORDRE.map(func(k: String) -> void: Etat.sac[k] = 1); j.carnet("equip"); await im(30)
func s_l_quetes() -> void: await lun(); Quetes.L.keys().map(func(k: String) -> void: Etat.quetes[k] = {"e": 1 if k.length() % 3 else 2, "n": 0}); j.carnet("quetes"); await im(30)
func s_l_carte() -> void:
	await lun(); for i in 40: Etat.faits["vu_%d" % i] = true
	ici(Vector3(356, 2.2, 15), 0.0); j.carnet("carte"); await im(40)
func s_l_tenue() -> void: await lun(["l_village", "l_virgule"]); Etat.sac.lunin = 1; Etat.sac.lune = 1; Etat.equiper("lunin"); Etat.equiper("lune"); j.heros.habiller(); ici(Vector3(358, 2.2, 15), 0.3, -0.2); j._aller_region(358.0); await im(20); j.heros.corps.rotation.y = 1.0; j.heros.porter_mot("leger"); await im(40)
func s_l_plane() -> void:
	await lun(["l_village", "l_virgule", "miroir", "l_rive"]); ici(Vector3(372, 6.0, -53), 0.0, -0.12); j.heros.porter_mot("leger"); await im(50); j.heros.global_position = Vector3(372, 6.4, -55); j.heros.velocity = Vector3(0, 1, -5); await im(24)
func mur(p: Vector3, lac: float) -> void: ici(p, lac, 0.0); await im(60); var c := j.cam.global_position; var h := j.heros.global_position; print("MUR haru ", h, " zone ", j.monde.zone(h.x, h.z).x, " camera ", c, " zone ", j.monde.zone(c.x, c.z).x, " recul ", j.recul_vu, " vu ", j.heros.corps.visible)
func s_mur0() -> void: await fel(); await mur(Vector3(-1040, 0.2, -31), -1.4)
func s_mur1() -> void: await fel(); await mur(Vector3(-1040, 0.2, -31), 0.0)
func s_mur2() -> void: await fel(); await mur(Vector3(-1033, 0.2, -31), 1.4)
func s_mur3() -> void: await fel(); await mur(Vector3(-1070, 0.2, 20), 1.57)
func s_mur4() -> void: await fel(); await mur(Vector3(-1070, 0.2, 20), -1.57)
const W := ["epee", "aubeclaire", "porte", "sceau", "l_fin", "f_fin", "b_fin", "w_appel", "w_vu", "w_port", "w_bouee", "w_greve_c"]
func cot(f: Array, p: Vector3, l: float, h := -0.2) -> void: await partie(W + f, ["leger", "lourd", "rebond", "brulant", "collant", "froid"]); j._aller_region(p.x); j.camps.vider(); Etat.choisi = 5; ici(p, l, h); await im(60)
func s_c_pied() -> void: await cot([], Vector3(502, 1.2, 40), -1.1, -0.15)
func s_c_port() -> void: await cot([], Vector3(517, 1.2, 28), -1.2, -0.2)
func s_c_port2() -> void: await cot(["w_phare"], Vector3(540, 1.2, 22), 1.5, -0.2)
func s_c_greve() -> void: await cot([], Vector3(508, 0.8, 1), 0.7, -0.15)
func s_c_mer() -> void: await cot(["w_phare"], Vector3(551, 0.8, 22), -1.5, -0.2)
func s_c_phare() -> void: await cot(["w_phare"], Vector3(585.5, 3.2, 17), -1.2, 0.05)
func s_c_seuil() -> void: await cot(["w_phare"], Vector3(585, 1.2, -53), 0.05, -0.1)
func s_c_ilot() -> void: await cot(["w_phare"], Vector3(545, 1.0, -31), 0.5, -0.2)
func s_c_monstres() -> void:
	await cot(["w_phare"], Vector3(528, 1.2, 25), 0.0, -0.15); for k in 3: j.naitre(["bernicle", "voilette", "harponneur"][k], Vector3(525.6 + 2.4 * k, 1.2, 21.0)); j.ennemis[-1].pause = 99.0
	await im(60)
func s_c_monstres2() -> void:
	await s_c_monstres()
	for e in j.ennemis: e._armer()
	await im(50)
func gla(p: Vector3, g: bool) -> void:
	var c := j._chose("remous", "ph%d" % j.choses.size(), Vector3(p.x, Monde.EAU, p.z)); await im(3)
	if g: c.sceller("froid")
func s_g_eau() -> void:
	await partie(["epee", "aubeclaire", "porte"], ["leger", "lourd", "rebond", "brulant", "collant", "froid"]); j.camps.vider(); await gla(Vector3(16.5, 0, -64.2), true); await gla(Vector3(15.0, 0, -67.9), false); await gla(Vector3(9.5, 0, -66.0), true); Etat.choisi = 5; ici(Vector3(16.5, 0.6, -64.2), 0.25, -0.35); await im(60)
func s_g_coups() -> void:
	await s_g_eau()
	for k: String in Ennemi.REACTIONS: Etat.faits["re_" + k] = true
	j.hud.ouvrir("coups"); await im(20)
func s_g_gele() -> void:
	await partie(["epee", "aubeclaire", "porte"], ["leger", "lourd", "rebond", "brulant", "collant", "froid"]); j.camps.vider(); Etat.choisi = 5; ici(Vector3(4, 0.2, 38), 0.0, -0.2); for k in 3: j.naitre(["gobelin", "encrier", "astre"][k], Vector3(2 + 2 * k, 0.2, 34.5)); await im(50); j.ennemis[-1].sceller("froid")
	await im(20)
const AB := ["w_phare", "w_parvis0", "w_parvis_c", "w_parvis", "w_dedans", "w_hall", "w_d1", "w_d2", "w_d3"]
func aby(f: Array, p: Vector3, l: float, h := -0.15) -> void: await cot(AB + f, p, l, h)
func s_a_entree() -> void: await aby([], Vector3(-1250, 0.2, 33), 0.0, -0.06)
func s_a_hall() -> void: await aby(["w_cl1"], Vector3(-1250, 0.2, 9), 0.0, -0.08)
func s_a_maree() -> void: await aby([], Vector3(-1223.8, 3.2, 2), -1.57, -0.2)
func s_a_maree2() -> void: await aby([], Vector3(-1223.8, 3.2, 2), -1.57, -0.2); j.cote.abysse.maree_t = 9.0; j.cote.abysse.C.barque.position.x = -1217.6; j.cote.abysse.C.barque.sceller("froid"); await im(60)
func s_a_courant() -> void: await aby([], Vector3(-1276.4, 0.2, 5), 1.57, -0.22); j.cote.abysse.C.pres.sceller("froid"); await im(40)
func s_a_vapeurs() -> void: await aby([], Vector3(-1278, 0.2, -30), 0.4, -0.08); j.cote.abysse.C.gey0.sceller("froid"); await im(50)
func s_a_chef() -> void: await aby(["w_cl1", "w_cl2", "w_cl3", "w_cloches", "w_fond", "w_chef"], Vector3(-1250, 0.2, -64), 0.0, -0.1); await im(200)
func s_a_chef2() -> void:
	await s_a_chef(); var K: Maree = j.cote.abysse.chef; K.phase = 2; K.pv = K.pv0 * 0.66; K.aller("suit"); K.sceller("froid"); await im(40)
func s_a_chef3() -> void:
	await s_a_chef2(); j.cote.abysse.chef._chanter(); await im(20); j.hud.lignes.clear(); j.cote.abysse.chef._melodie(); await im(70)
func s_a_papi() -> void: await cot(["w_phare", "w_maree", "w_fin"], Vector3(0.4, 0.2, 66.0), -0.7, -0.15); await im(20)
func s_o_val() -> void: await cot([], Vector3(22, 0.2, -71.4), -1.2, -0.2)
func s_o_bazar() -> void: await cot([], Vector3(156.4, 2.2, -47.0), 1.2, -0.2)
func s_o_sylve() -> void: await cot([], Vector3(-91.4, 0.2, 45.6), 1.2, -0.05)
func s_o_mines() -> void: await cot([], Vector3(-614.0, 0.2, -21.0), -0.8, -0.05)
func s_a_maree3() -> void: await aby([], Vector3(-1220.4, 3.2, 2), -1.57, -0.32); await im(30)
func s_a_maree4() -> void: await aby([], Vector3(-1220.4, 3.2, 2), -1.2, -0.3); j.cote.abysse.maree_t = 7.4; j.cote.abysse.C.barque.sceller("froid"); await im(110); j.heros.global_position = j.cote.abysse.C.barque.global_position + Vector3.UP * 0.5; await im(50)
func s_a_dos() -> void:
	await s_a_chef2(); var K: Maree = j.cote.abysse.chef; j.heros.global_position = K.global_position + Vector3(0.3, 3.2, 1.5); j.tangage = -0.35; await im(50)
func s_a_cage() -> void: await aby([], Vector3(-1294.6, 0.2, 2.0), -1.7, -0.3); j.cote.abysse.C.pres.sceller("froid"); await im(6); j.heros.global_position = j.cote.abysse.C.pres.global_position + Vector3.UP * 0.6; await im(40)
func s_o_ruisseau() -> void: await cot([], Vector3(-37, 0.2, 5), 1.3, -0.35)
func s_o_ruisseau2() -> void: await cot([], Vector3(-41, 0.2, -10), 3.14, -0.35)
const RO := ["c_canal", "sceau2", "sceau3", "pont", "s_fin", "s_orwen", "s_elowen", "m_fin", "m_torvald", "mondes", "b_vu", "b_porte", "l_appel", "l_vu", "f_page", "carnet_dit", "faille_dit", "mamie_libre", "pik_vu", "nilwen", "pierre_village", "w_appel", "w_vu", "lecon_troupe", "pierre_aube", "epee", "aubeclaire", "porte", "sceau", "l_fin", "f_fin", "b_fin", "l_lanterne", "w_lettre", "r_appel", "r_terre", "r_moitie", "bati_forge", "bati_auberge", "bati_arbre", "pik", "c_gobelins", "r_tilia", "r_pepin", "r_grumo", "r_brume", "r_clapot", "r_orwen", "semis_0", "semis_1", "semis_2", "semis_3", "w_phare", "w_fin"]
func roy(f: Array, n: int, p: Vector3, l: float, h := -0.2) -> void:
	await partie(RO + f, ["leger", "lourd", "rebond", "brulant", "collant", "froid"])
	for b: String in Royaume.L: if n > 0: Etat.royaume[b] = {"n": n, "s": 4.0}
	j.royaume.placer(); j.camps.vider(); ici(p, l, h); await im(60)
func s_k_terrain() -> void: await roy([], 0, Vector3(36.6, 0.2, 12.6), PI)
func s_k_un() -> void: await roy([], 1, Vector3(36.6, 0.2, 12.6), PI)
func s_k_trois() -> void: await roy([], 3, Vector3(36.6, 0.2, 12.6), PI)
func s_k_retour() -> void: await roy([], 3, Vector3(35.4, 0.2, 31), -0.4)
func s_k_est() -> void: await roy([], 3, Vector3(33, 0.2, 22), 1.4)
func s_k_ouest() -> void: await roy([], 3, Vector3(44, 0.2, 24), -1.6)
func s_k_entree() -> void: await roy([], 3, Vector3(29.6, 0.2, 2.6), 0.6)
func s_k_menu() -> void: await roy([], 1, Royaume.devant("potager") + Vector3.UP * 0.2, 2.0); Etat.eclats = 55; Etat.sac["bolet"] = 3; j.royaume.ouvrir("potager"); await im(20)
func s_k_ciel() -> void: await roy([], 3, Vector3(38, 0.2, 20), 0.0); j.joue = false; j.hud.visible = false; j.set_process(false); j.cam.look_at_from_position(Vector3(20, 22, 2), Vector3(38, 0, 24)); await im(30)
func ciel(p: Vector3, f := []) -> void: await roy(f + ["f_page"], 3, p, 0.0); j.joue = false; j.hud.visible = false; j.set_process(false); j.cam.fov = 60; j.cam.look_at_from_position(p + Vector3(0, 26, 12), p); await im(30)
func s_g_clairiere() -> void: await ciel(Vector3(12, 0, -26))
func s_g_echos() -> void: await ciel(Vector3(-128, 2, 40))
func s_g_lac() -> void: await ciel(Vector3(-570, 2.6, -14))
func s_g_puits() -> void: await ciel(Vector3(-620, 0, -16))
func s_g_bazar() -> void: await ciel(Vector3(128, 3, -10))
func s_g_sud() -> void: await ciel(Vector3(96, 0, 22))
func s_g_lune() -> void: await ciel(Vector3(372, 3, -84))
func s_g_lune2() -> void: await ciel(Vector3(396, 4, 2))
func s_g_place() -> void: await ciel(Vector3(-2, 0, 3))
const TOUT7 := ["m_lac", "m_fin", "m_vu", "m_glace1", "m_glace2", "m_feu1", "m_feu2", "m_wagon", "m_tunnel", "m_galerie", "m_braseval", "b_vu", "b_croute", "b_porte", "b_babiole"]
func s_g_porte() -> void: await ciel(Vector3(88, 1, -12), TOUT7)
func s_g_quai() -> void: await ciel(Vector3(160, 2, -40), TOUT7)
func s_g_desert() -> void: await ciel(Vector3(372, 3, -36), TOUT7)
func s_g_lac2() -> void: await ciel(Vector3(-620, 0, -16), TOUT7)
func s_g_hall() -> void: await ciel(Vector3(-546, 0, 28), TOUT7)
func guer(id: String, s: float, l := 0.0, ta := -0.42) -> void:
	await roy(["r_a", "m_fin", "m_glace1", "m_glace2", "m_feu1", "m_wagon", "m_tunnel", "f_page"], 3, Guerre.L[id].c, l, ta); j.royaume.guerre.commencer(id); j.lacet = l; j.tangage = ta
	for i in int(s * 60): await get_tree().physics_frame; if i == int(s * 60) - 50: j.heros.e.coup("coup")
func s_w_un() -> void: await guer("g_clairiere", 2.6)
func s_w_deux() -> void: await guer("g_echos", 3.0, 0.6)
func s_w_trois() -> void: await guer("g_mines", 4.4, 0.9)
func s_w_quatre() -> void: await guer("g_bazar", 3.4, -1.5)
func s_w_cinq() -> void: await guer("g_lune", 3.2)
func s_w_menu() -> void: await roy(["g_clairiere", "g_echos"], 2, Royaume.devant("caserne") + Vector3.UP * 0.2, 2.0); j.royaume.ouvrir("caserne"); j.hud.ouvrir("batailles"); j.hud.choix = 2; await im(20)
func s_y_carte7() -> void: await roy(["y_point", "y_siege", "y_final", "y_fete", "g_clairiere", "g_echos", "g_mines"], 3, Vector3(37, 0.2, 13.5), PI, -0.25); await im(200)
func duel7(s: float, ph := 1) -> void:
	await roy(["y_point", "y_siege", "g_clairiere", "g_echos", "g_mines"], 3, Vector3(-2, 0.2, 6.5), 0.0, -0.3); Etat.niveau = 22; Etat.vie = Etat.vie_max(); j.royaume.siege._duel(); await im(10); var c: PointFinal = j.royaume.siege.chef
	if ph == 2: c.phase = 2; c.pv = 3000.0; c.aller("parenthese")
	if ph == 3: c._trois(); await im(10); j.hud.lignes.clear(); j.hud.parle = ""; c.chute = 20.0
	for i in int(s * 60): Etat.vie = Etat.vie_max(); await get_tree().physics_frame
func s_y_visite() -> void: await roy(["g_clairiere", "g_echos", "g_mines"], 3, Vector3(-2, 0.2, 5.5), 0.0, -0.2); await im(60)
func s_y_siege() -> void: await roy(["y_point", "g_clairiere", "g_echos", "g_mines"], 3, Vector3(-2, 0.2, 5.0), 0.0, -0.42); j.royaume.guerre.commencer("siege"); j.royaume.guerre.vague = 2; j.royaume.guerre.E.clear(); await im(240)
func s_y_un() -> void: await duel7(2.9)
func s_y_deux() -> void: await duel7(1.7, 2)
func s_y_trois() -> void: await duel7(2.0, 3)
func s_y_fete() -> void: await roy(["y_point", "y_siege", "y_final", "g_clairiere", "g_echos", "g_mines"], 3, Vector3(37.2, 0.2, 18.4), PI + 0.1, -0.15); await im(60)
func s_y_fin() -> void: await roy(["y_point", "y_siege", "y_final", "y_fete", "g_clairiere", "g_echos", "g_mines"], 3, Vector3(33.5, 0.2, 19.0), 2.2, -0.2); j.hud.ouvrir("fin7"); await im(20)
func s_c_fil() -> void: # l'Essence LIE : une ile, sa borne, deux coussins
	await roy(["y_point", "y_siege", "y_final", "y_fete", "g_clairiere", "g_echos", "g_mines"], 1, Vector3(38, 0.2, 27.5), 0.0, -0.05); Etat.essences.append("lie"); Etat.choisi = 6; Etat.niveau = 22; Etat.vie = Etat.vie_max(); var L := []
	for q: Array in [["ile", Vector3(41, 3.6, 17)], ["borne", Vector3(35, 0, 22)], ["caisse", Vector3(39.4, 0.67, 24.4)]]:
		var c := Chose.new(); c.jeu = j; c.genre = q[0]; c.id = "p_" + q[0]; c.position = q[1]
		if q[0] == "caisse": c.forme = "caisse_cousue"; c.cousu = true
		j.add_child(c); j.choses.append(c); L.append(c)
	await im(6); L[0].sceller("lie"); L[1].sceller("lie"); j.posees.append(L[0]); j.posees.append(L[1]); await im(40)
# --- chapitre 8 : les iles du ciel
const CI := ["y_point", "y_siege", "y_final", "y_fete", "v_appel", "v_vu"]
func ile(f: Array, p: Vector3, l: float, h := -0.2) -> void:
	await partie(RO + CI + f, ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie"]); j._aller_region(p.x); j.ciel.placer(); j.camps.vider(); ici(p, l, h); await im(70)
func s_v_quai() -> void: await ile([], Vector3(688.6, 8.2, 46.8), -1.2)
func s_v_village() -> void: await ile(["v_port"], Vector3(720.6, 9.2, 36.4), -0.75)
func s_v_betes() -> void:
	await ile(["v_p1", "v_port", "v_bobine", "v_moulin0"], Vector3(727, 12.2, 1.6), PI, -0.1); for k in 4: j.naitre(["ciseau", "bourrasque", "jumeau", "jumeau"][k], Vector3(723.4 + 1.9 * k, 12, -2.6)); j.ennemis[-1].pause = 99.0
	await im(60)
func s_v_gens() -> void: await ile(["v_port", "v_bobine"], Vector3(727.4, 9.2, 31.4), 0.5, -0.12); j.hud.dire([["bobine", "Je recouds. Un point devant, un point derrière. Le secret, c'est de ne pas trop serrer."]]); j.hud.ecrit = 999; await im(40)
func s_v_pages() -> void: await ile(["v_p1", "v_p2", "v_p3", "v_ruban"], Vector3(748.4, 10.2, 20.0), 0.35 - 0.75)
func s_v_moulin() -> void: await ile(["v_moulin"], Vector3(730.0, 12.2, 1.4), 0.5)
func s_v_reliure() -> void: await ile(["v_ruban"], Vector3(770.0, 17.2, -45.6), -0.1, -0.05)
func s_v_nid() -> void: await ile([], Vector3(33.6, 0.2, 19.4), 0.8, 0.05)

func livre(f: Array, p: Vector3, l: float, h := -0.15) -> void: await ile(["v_ruban", "v_porte0", "v_moulin", "v_ouvert", "v_dedans", "v_l1", "v_l2", "v_l3", "v_r_hall"] + f, p, l, h)
func s_l_hall() -> void: await livre([], Vector3(-1410, 0.2, 8.5), 0.0)
func s_l_balances() -> void: await livre([], Vector3(-1379, 0.2, 3), -1.45, 0.05)
func s_l_nacelle() -> void: await livre([], Vector3(-1362.5, 0.6, 1), 1.2, -0.25); var K: Reliure = j.ciel.reliure; j.heros.global_position = K.C.v_nac.position + Vector3.UP * 0.3; await im(10); K.C.v_plo1.sceller("lie"); K.C.v_nac.sceller("lie"); await im(170)
func s_l_jumeaux() -> void: await livre([], Vector3(-1438.4, 0.2, 6.4), 1.45, -0.3); var K: Reliure = j.ciel.reliure; K.C.v_co1.sceller("lie"); K.C.v_co2.sceller("lie"); await im(20)
func s_l_marges() -> void: await livre([], Vector3(-1435.2, 0.2, -27.0), 0.66, -0.30); Etat.niveau = 26; Etat.vie = Etat.vie_max(); await im(200)
func s_l_marges2() -> void: await livre(["v_marges"], Vector3(-1431.4, 0.2, -37.0), 1.55, -0.25); await im(100)
func bout8(f := []) -> GrandCiseau: await livre(["v_f1", "v_f2", "v_f3", "v_jumeaux", "v_marges", "v_fils", "v_r_fond", "v_chef"] + f, Vector3(-1410, 0.2, -68), 0.0, -0.1); await im(130); Etat.niveau = 28; Etat.vie = Etat.vie_max(); j.heros.invincible = 99.0; return j.ciel.reliure.chef
func s_l_chef() -> void: var c := await bout8(); c.aller("vise"); await im(35)
func s_l_plante() -> void: var c := await bout8(); c.global_position = Reliure.SALLE + Vector3(1.5, 0, 0); c.vise = c.global_position; c.aller("plante"); await im(16); c.sceller("collant"); await im(20)
func s_l_lames() -> void: var c := await bout8(); c.ouvert = 5.0; c.recevoir(9000.0, c.global_position, true); await im(110); c.lames[0].sceller("lie"); await im(30)
func s_l_page() -> void:
	var c := await bout8(); c.ouvert = 5.0; c.recevoir(9000.0, c.global_position, true); await im(3); c.ouvert = 5.0; c.recevoir(9000.0, c.global_position, true); await im(5); j.hud.lignes.clear(); j.hud.parle = ""; j.heros.bloque = false; var K: Reliure = j.ciel.reliure; await im(50); K.oeils[1].sceller("lie"); K.oeils[4].sceller("lie"); await im(40); K.oeils[0].sceller("lie"); await im(25)
func s_p_monstres() -> void: await page9(["p_vu", "p_marche", "p_trait", "p_port", "p_gribouille", "p_bois_c", "p_bois"], Vector3(946, 10.8, -9.6), 0.0, -0.1); for k in 4: j.naitre(["gomme", "compas", "copie", "copie"][k], Vector3(942.6 + 2.2 * k, 10.8, -14.6)); j.ennemis[-1].pause = 99.0; if k == 3: j.ennemis[-1].copier("bolet"); await im(50); Etat.vie = 99999.0
func encrier9(f: Array, p: Vector3, l: float, h := -0.15) -> void: await page9(["p_marche", "p_trait", "p_port", "p_gribouille", "p_bois", "p_bois_c", "p_marge", "p_parvis_c", "p_porte0", "p_dedans", "p_e_hall", "p_e1", "p_e2", "p_e3"] + f, p, l, h); Etat.croquis = Echo.ORDRE.duplicate(); Etat.essences = ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie", "encore"]; Etat.choisi = 7; Etat.niveau = 31; Etat.vie = Etat.vie_max(); Etat.magie = Etat.magie_max(); j.heros.invincible = 99.0
func s_p_hall() -> void: await encrier9([], Vector3(-1580, 0.2, 8.5), 0.0)
func s_p_caisses() -> void:
	await encrier9([], Vector3(-1552, 0.2, 4), -1.45, -0.2)
	for q: Vector3 in Plumes.DALLES: trace9("caisse", q, 0.2)
	trace9("bolet", Vector3(-1539.6, 0, 2.6), 0.0); await im(60)
func s_p_vide() -> void: await encrier9([], Vector3(-1605.0, 0.2, -29.6), 0.75, -0.25)
func s_p_noire() -> void: await encrier9([], Vector3(-1605.6, 0.2, 3), 1.45, -0.3); trace9("lanterne", Vector3(-1608.6, 0, 2.0), 0.0); await im(60)
func rature9() -> LaRature: await encrier9(["p_pl1", "p_pl2", "p_pl3", "p_plumes", "p_e_fond", "p_chef"], Vector3(-1580, 0.2, -68), 0.0, -0.1); await im(150); j.heros.invincible = 99.0; return j.blanc.plumes.chef
func s_p_rature() -> void: await rature9(); await im(60)
func s_p_silhouettes() -> void: var c := await rature9(); c.ouvert = 5.0; c.recevoir(9000.0, c.global_position, true); await im(150)
func s_p_redessine() -> void: var c := await rature9(); c.ouvert = 5.0; c.recevoir(9000.0, c.global_position, true); await im(3); c.ouvert = 5.0; c.recevoir(9000.0, c.global_position, true); await im(5); j.hud.lignes.clear(); j.hud.parle = ""; j.heros.bloque = false; await im(40)
func s_p_plume() -> void: await page9(["p_marche", "p_trait", "p_port", "p_gribouille", "p_bois", "p_bois_c", "p_rature", "p_fin"], Vector3(948.6, 7, 12.0), -2.5, -0.1); j.blanc.placer()
func s_l_bobine() -> void: await ile(["v_port", "v_bobine", "v_ciseau", "v_fin"], Vector3(727.6, 9.2, 31.6), 0.2, -0.12); await im(20)
func s_v_fil() -> void: # vu de cote : Haru, l'ile, la borne et le fil
	await ile(["v_port", "v_bobine"], Ciel.rive("village", "p1", -1.6), 0.0, -0.15); Etat.niveau = 25; Etat.vie = Etat.vie_max(); var K: Ciel = j.ciel; var a: Vector3 = K.C.v_p1.position; var b: Vector3 = K.C.v_bo1.position; var h: Vector3 = j.heros.global_position; print("   ", a, b, h)
	j.heros.corps.rotation.y = atan2(a.x - h.x, a.z - h.z); K.C.v_p1.sceller("lie"); K.C.v_bo1.sceller("lie"); await im(45); j.set_process(false); var d := (a - b) * Vector3(1, 0, 1); var n := Vector3(-d.z, 0, d.x).normalized(); var c: Vector3 = (K.C.v_p1.position + b) / 2.0
	if n.z < 0.0: n = -n
	j.cam.fov = 55; j.cam.look_at_from_position(c + n * 13.0 + Vector3.UP * 4.5 - d.normalized() * 2.0, c); await im(20)
# ---------------------------------------------------------------- chapitre 9
const HU := ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie", "encore"]
func trace9(k: String, p: Vector3, a: float) -> Echo: # pose un croquis sans passer par la main
	var c := Echo.new(); c.jeu = j; c.quoi = k; c.id = "echo"; c.position = Vector3(p.x, p.y + Echo.L[k].haut, p.z); c.rotation.y = a; c.process_mode = Node.PROCESS_MODE_PAUSABLE; j.add_child(c); j.choses.append(c); j.croquis.L.append(c); return c
func s_encore() -> void:
	await partie(RO + VI9, HU); j.camps.vider(); Etat.croquis = Echo.ORDRE.duplicate(); Etat.choisi = 7; Etat.trait_ = 1; var K := Vector3(38, 0, 24); ici(K + Vector3(1.6, 0.2, 6), 0.25, -0.25)
	for q: Array in [["caisse", Vector3(-2.2, 0, 1.0), 0.2], ["caisse", Vector3(-2.2, 1.34, 1.0), 0.5], ["bolet", Vector3(-0.2, 0, 0.4), 0.0], ["lanterne", Vector3(3.8, 0, 1.6), 0.0]]: trace9(q[0], K + q[1], q[2])
	await im(60)
const VI9 := ["y_point", "y_siege", "y_final", "y_fete", "g_clairiere", "g_echos", "g_mines"]

func page9(f: Array, p: Vector3, l: float, h := -0.2) -> void:
	await partie(RO + CI + VI9 + ["v_appel", "v_vu", "v_port", "v_bobine", "v_fin", "p_appel", "p_vu"] + f, HU); j._aller_region(p.x); j.blanc.remettre(); j.camps.vider(); ici(p, l, h); await im(260)
func s_p_ligne() -> void: await page9([], Vector3(914.6, 4.2, 55.0), -0.7)
func s_p_couleur() -> void: await page9(["p_marche", "p_trait"], Vector3(921.4, 7, 38.6), 0.5, -0.3)
func s_p_village() -> void: await page9(["p_marche", "p_trait", "p_port", "p_gribouille"], Vector3(944.0, 7, 15.6), -0.25)
func s_p_village0() -> void: await page9(["p_marche", "p_trait", "p_port"], Vector3(936.6, 7, 12.6), -1.3)
func s_p_gens() -> void: await page9(["p_marche", "p_trait", "p_port", "p_gribouille"], Vector3(945.6, 7, 8.2), 0.2, -0.1); j.hud.dire([["gribouille", "Aujourd'hui, je suis plutôt maire. Demain, on verra."]]); j.hud.ecrit = 999; await im(20)
func s_p_ebauche() -> void: await page9(["p_marche", "p_trait", "p_port", "p_gribouille"], Vector3(951.6, 7, 13.8), -1.5, -0.1); Etat.quetes["cheval"] = {"e": 2}; j.blanc.placer(); await im(20)
func s_p_pate() -> void: await page9(["p_marche", "p_trait", "p_port", "p_gribouille"], Vector3(940.0, 7, 12.6), 0.8, -0.1)
func s_p_marge() -> void:
	await page9(["p_marche", "p_trait", "p_port", "p_gribouille", "p_bois", "p_bois_c"], Vector3(955.4, 11, -16.0), -1.4, -0.35); Etat.croquis = Echo.ORDRE.duplicate(); trace9("lanterne", j.monde.au_sol(Vector3(956.2, 0, -16.6)), 0.0); trace9("lanterne", j.blanc.dalles[2].p, 0.0); await im(60)
func s_p_porte() -> void: await page9(["p_marche", "p_trait", "p_port", "p_gribouille", "p_bois", "p_bois_c", "p_marge", "p_parvis_c", "p_porte0"], Vector3(1001.6, 12.2, -28.0), -0.7, -0.15)
# ---------------------------------------------------------------- 0.14 : les Lumignons
func lums(eq: Array, niv := 19) -> void:
	for f: String in ["carnet_dit", "faille_dit", "lumi_dit", "mondes"]: Etat.faits[f] = true
	Etat.niveau = niv; Etat.vie = Etat.vie_max(); for id: String in ["meche", "goutte", "brin", "petale", "caillou", "plumeau", "escarbille", "tison", "gresil", "mousse", "petard"]: Etat.lums[id] = Etat.PAR_NIVEAU[niv - 1]
	for id: String in eq: Etat.lums[id] = Etat.PAR_NIVEAU[niv - 1]
	Etat.equipe = eq; for k: String in Nid.L: j.lumi.nids[k].senti = true
	j.lumi.porte = ["", "", ""]; j.lumi.habiller(); for e in j.esprits: e.visible = true; e.global_position = j.heros.global_position + Vector3.UP
func s_lu_page() -> void: await plein(); lums(["meche", "caillou", "tison"], 12); j.hud.ouvrir("carnet:lumi"); j.hud.choix = Carnet.N + 3 + 6; await im(6)
func s_lu_indice() -> void: await plein(); lums(["escarbille", "goutte", "brin"], 12); Etat.faits["vu_16"] = true; j.hud.ouvrir("carnet:lumi"); j.hud.choix = Carnet.N + 3 + 11; await im(6)
func s_lu_equipe() -> void: await plein(); lums(["escarbille", "goutte", "mousse"], 18); ici(Vector3(-4, 0.1, 9.4), 0.3, -0.05, 0.3); j.recul = 3.0; j.hud.visible = false; await im(70)
func s_lu_caillou() -> void: partie(T, ["leger", "lourd"]); lums(["meche", "goutte", "brin"], 5); ici(Vector3(1.4, 0.1, 48.2), 0.05, -0.02); await im(80); j._interactions()
func s_lu_chanson() -> void: partie(T, ["leger", "lourd"]); lums(["meche", "goutte", "brin"], 5); ici(Vector3(-13.4, 0.1, -1.0), 0.15, -0.3); await im(40); j.lumi.nids.plumeau._chanter(); await im(75)
func s_lu_course() -> void: partie(T + ["b_porte"], ["leger", "lourd", "rebond", "brulant"]); j.monde.attendre("bazar"); lums(["meche", "goutte", "brin"], 12); ici(Vector3(67, 0.1, -18.6), -1.3, -0.15); await im(40); j.lumi.nids.petard._partir(); await im(20)
func s_lu_trouve() -> void: partie(T, ["leger", "lourd"]); lums(["meche", "goutte", "brin"], 5); Etat.lums.erase("plumeau"); ici(Vector3(-13.6, 0.1, -2.2), 0.1, -0.12); await im(40); j.lumi.trouver("plumeau", j.lumi.nids.plumeau.sol); j.hud.ecrit = 999; await im(50)
func s_lu_feu() -> void: partie(T, ["leger", "lourd"]); lums(["escarbille", "tison", "petard"], 18); await bagarre(38)
func s_lu_tempete() -> void: partie(T, ["leger", "lourd"]); lums(["gresil", "plumeau", "murmure"], 18); await bagarre(22)
func s_lu_veillee() -> void: partie(T, ["leger", "lourd"]); lums(["meche", "goutte", "brin"], 18); await bagarre(38)
func bagarre(n: int) -> void:
	ici(Vector3(4, 0.1, 38), 0.1, -0.3); j._lancer_combat({"id": "essai", "c": Vector3(4, 0, 36), "r": 10.0, "niv": 12, "vagues": [["gobelin", "garde", "encrier", "gobelin"]]}); await im(80); for i in j.ennemis.size(): if j.ennemis[i] is Ennemi: j.ennemis[i].global_position = Vector3(4, 0.1, 38) + Vector3([-3.0, 3.0, 0.4, -1.4][i % 4], 0, [-2.0, -2.4, -3.6, -4.2][i % 4])
	j.heros.invincible = 5.0; Etat.vie *= 0.6; j.heros.ronde = 0.0; j.heros.e.coup("lumignons"); await im(n)
func s_mai_page() -> void:
	await plein(); lums(["meche", "goutte", "brin"], 23); Etat.sac.page = 20; for k: String in Butin.ARBRE: if int(Butin.ARBRE[k].l) < 5: Etat.arbre[k] = int(Butin.ARBRE[k].max)
	Etat.arbre.merge({"l6": 2, "e6": 1}); j.hud.carnet.aller("arbre"); j.hud.choix = Carnet.N + 1; await im(5)
func s_mai_un() -> void: await plein(); j.hud.ouvrir("carnet:arbre"); j.hud.choix = Carnet.N + 2; await im(5)
const TE := ["nilwen", "epee", "c_prairie", "aubeclaire", "lumignons", "pont", "porte", "c_gobelins", "sceau", "carnet_dit", "tee_0", "tee_1", "tee_2", "tee_3", "tee_4", "tee_5", "vu_1", "vu_2", "vu_3"]
func temple(i: int, x: float, z: float, lac := 0.0, tan := -0.28, y := 0.1) -> void: partie(TE, ["leger", "lourd", "rebond", "brulant"]); j.temples._ranger(i); j.monde.attendre("temples"); ici(Temples.en(i, x, z, y), lac, tan); await im(70)
func s_temple1() -> void: await temple(0, 0.5, 8.5); j.temples.C.te_p0.position = Temples.en(0, -1.2, 0.0, 0.67); j.temples.C.te_p0.sceller("lourd"); j.heros.global_position = Temples.en(0, 1.0, 1.6, 0.3); await im(50)
func s_temple2() -> void: await temple(1, 0.4, 11.0, 0.05, -0.35); j.temples.C.te_v.position = Temples.en(1, -3.4, 3.5, 0.9); j.temples.C.te_v.sceller("leger"); await im(80)
func s_temple3() -> void: await temple(2, 0.0, 11.5); j.temples.C.te_s1.sceller("rebond"); await im(30)
func s_temple4() -> void: await temple(3, 0.0, 8.0, 0.0, -0.4)
func s_temple5() -> void: await temple(4, 0.5, 9.5, 0.12, -0.45); Etat.faire("te_gel"); j.temples.C.te_gel.renaitre(); j.temples.feu = 9.0; await im(20)
func s_temple6() -> void: await temple(5, 3.0, 8.5, 0.35, -0.2)
func s_porche1() -> void: partie(TE, ["leger"]); ici(Vector3(13.0, 0.1, 31.6), atan2(-7.5, 3.1), -0.15); await im(70)
func s_porche2() -> void: partie(TE, ["leger"]); ici(Vector3(5.0, 0.1, -26.4), atan2(8.0, 2.3), -0.15); await im(70)
func s_porche3() -> void: partie(TE, ["leger"]); j.monde.attendre("sylve"); ici(Vector3(-99.5, 1.6, -6.0), atan2(3.5, -7.6), -0.15); await im(90)
func s_porche4() -> void: partie(TE, ["leger"]); j.monde.attendre("sylve"); ici(Vector3(-79.0, 0.1, 37.2), atan2(-7.5, -2.5), -0.15); await im(90)
func s_porche5() -> void: partie(TE, ["leger"]); j.monde.attendre("mines"); ici(Vector3(-570.6, 2.7, -28.5), atan2(1.0, 8.3), -0.15); await im(90)
func s_porche6() -> void: partie(TE, ["leger"]); j.monde.attendre("mines"); ici(Vector3(-547.0, 0.1, 36.5), atan2(2.5, -7.1), -0.15); await im(90)
func etale(L: Array, e := 1.6, n := 7, rec := 5.0, h := 0.35) -> void: # une planche de modeles poses dans la prairie
	partie(V + ["pierre_x"], []); j.camps.vider(); j.hud.visible = false; j.nilwen.visible = false; var o := Vector3(3, 0, 40)
	for i in L.size(): var m := Modele.creer(L[i]); j.add_child(m); m.global_position = j.monde.au_sol(o + Vector3((i % n - (n - 1) / 2.0) * e, 0, -(i / n) * e * 1.2))
	j.heros.global_position = Vector3(3, 0, 60); j.joue = false; j.set_process(false); await im(30); var c := j.cam; c.fov = 45; c.look_at_from_position(o + Vector3(0, rec * h + 1.0, rec), o + Vector3(0, 0.6, -L.size() / n * e * 0.5)); await im(12)
func fin_etale() -> void: j.set_process(true); j.hud.visible = true
func s_mod1() -> void: await etale(["jarre", "caillou", "citrouille", "ruche", "geode", "tonnelet", "pot_glu", "lampion_sol", "etoile_tombee", "oursin", "ballot", "pot_encre", "boulet", "butte"], 1.2, 7, 7.0, 0.5)
func s_mod2() -> void: await etale(["cornu", "epouvantail", "tambourin", "fouisseur", "cible_paille", "totem", "feu_camp"], 2.0, 7, 11.0, 0.15)
func s_mod3() -> void: await etale(["roi_cornu", "crane_geant", "grand_tambour"], 6.5, 3, 15.0, 0.2)
func s_mod4() -> void: await etale(["yourte", "grande_yourte", "yourte2", "arche_cornes", "arbre_steppe", "etendard"], 8.0, 3, 21.0, 0.3)
func s_porter() -> void: partie(B, ["leger", "brulant"]); ici(Vector3(3, 0.1, 40), 0.35, -0.2, PI - 0.6); await im(20); j.camps.vider(); j.objets.prendre(j.objets.ajouter("jarre", j.heros.global_position)); Etat.choisi = 1; j.objets.charger(); await im(40)
# ---------------------------------------------------------------- 0.18 : la Steppe des Cornes
const ST := ["t_vu", "t_oumra", "t_pierres", "t_chef", "b_porte", "b_vu"]
func step(p: Vector3, c: Vector3, f := [], tan := -0.12, n := 60, cote := 0.0) -> void: # Haru en p, l'objectif tourne vers c
	await partie(RO + ST + f, ["leger", "lourd", "rebond", "brulant", "collant"]); Etat.niveau = 15; Etat.vie = Etat.vie_max(); j._aller_region(p.x); j.monde.attendre("steppe"); j.camps.vider(); for id: String in Camps.L: j.camps.etat[id].repos = 9999.0
	var q: Vector3 = j.monde.au_sol(p) + Vector3.UP * 0.1; ici(q, atan2(q.x - c.x, q.z - c.z) + cote, tan); await im(n)
func s_st_porte() -> void: await step(Vector3(196, 0, -38.4), Vector3(214, 0, -37), [], -0.05)
func s_st_prairie() -> void: await step(Vector3(220, 0, -39), Vector3(240, 0, -27), [], -0.15)
func s_st_camp() -> void: await step(Vector3(250.6, 0, -15.4), Vector3(264, 0, -7), [], -0.18)
func s_st_camp2() -> void: await step(Vector3(262, 0, 4.0), Vector3(265, 0, -14), [], -0.12)
func s_st_champ() -> void: await step(Vector3(230, 0, 9.4), Vector3(217.6, 0, 14.2), [], -0.12)
func s_st_mare() -> void: await step(Vector3(262, 0, 27), Vector3(268, 0, 40), [], -0.2)
func s_st_terriers() -> void: await step(Vector3(223, 0, -71), Vector3(217.6, 0, -85), [], -0.14)
func s_st_pierres() -> void: await step(Vector3(256.6, 0, -47.6), Vector3(268, 0, -56), [], -0.14)
func s_st_cercle() -> void: await step(Vector3(266.4, 0, -73), Vector3(268, 0, -92), ["t_tam1", "t_tam2", "t_tam3", "t_cercle", "poigne", "t_chef0"], -0.08, 1); Etat.faits.erase("t_chef"); await im(60)
func s_st_croute() -> void: await step(Vector3(263.8, 0, -62), Vector3(265, 0, -72), [], -0.1)
func s_st_haut() -> void: await step(Vector3(262, 0, -7), Vector3(262, 0, -60)); var c := j.cam; j.set_process(false); c.fov = 60; c.look_at_from_position(Vector3(205, 62, 50), Vector3(248, 0, -28)); await im(20)
func stc(p: Vector3, c: Vector3, f := [], tan := -0.16) -> void: await step(p, c, f, tan, 40); j.nilwen.rejoindre(j.heros.global_position + Vector3(-2.4, 0, 0.4), false)
func s_st_betes() -> void: await stc(Vector3(231, 0, -28), Vector3(231, 0, -40)); pose("cornu", -2.6, -4.6); pose("epouvantail", 0.6, -6.0); pose("tambourin", 3.0, -4.4); pose("fouisseur", -0.6, -3.0); await im(70)
func s_st_charge() -> void:
	await stc(Vector3(231, 0, -28), Vector3(228, 0, -40)); var e := pose("cornu", -1.8, -5.6); await im(50); e.pause = 0.0; e.fache = true
	for i in 200: await im(1); if e.mode == "coup": break
	await im(9)
func s_st_lance() -> void: await stc(Vector3(231, 0, -28), Vector3(231, 0, -40)); pose("tambourin", 0.4, -5.0); pose("cornu", 3.2, -6.0); await im(50); j.objets.prendre(j.objets.ajouter("jarre", j.heros.global_position)); Etat.choisi = 3; await im(20); j.objets.charger(); await im(20); j.heros.e.coup("coup"); await im(12)
func s_st_poigne() -> void: await stc(Vector3(231, 0, -28), Vector3(231, 0, -40), ["poigne"]); var e := pose("cornu", 0.0, -1.4); pose("tambourin", 2.4, -5.0); await im(50); j.objets.empoigner(e); await im(40)
func s_st_elite() -> void:
	await stc(Vector3(231, 0, -28), Vector3(231, 0, -40))
	for i in 3: var e := Ennemi.new(); e.jeu = j; e.genre = ["cornu", "gobelin", "tambourin"][i]; e.niv = 14; e.elite = ["eclair", "muraille", "petard"][i]; e.camp = {"id": "prairie_or", "c": Vector3(231, 2.4, -34), "r": 6.0}; e.position = j.monde.au_sol(j.heros.global_position + Vector3(-2.8 + 2.8 * i, 0, -5.0)); j.add_child(e); j.ennemis.append(e); e.pause = 99.0
	await im(70)
func chef8(ph: int, md: String, n: int, d := 5.0) -> void:
	await step(Vector3(267.6, 0, -80.5), Vector3(268, 0, -92), ["t_tam1", "t_tam2", "t_tam3", "t_cercle", "poigne"], -0.12, 200); await im(60); var K := j.steppe.chef; K.phase = ph; if ph == 3: K.P.coeur.visible = false
	K.global_position = j.heros.global_position + Vector3(0.6, 0, -d); K.lacet = 0.0; K.aller(md); if md == "nu": K.ouvert = 9.0
	await im(n)
func s_st_chef1() -> void: await chef8(1, "vise", 40, 7.0)
func s_st_chef2() -> void: await chef8(2, "nova", 45, 7.0)
func s_st_chef3() -> void: await chef8(3, "nu", 40, 4.2)
func s_st_sac() -> void: await step(Vector3(262, 0, 4.0), Vector3(265, 0, -14)); Etat.sac.merge({"corne": 7, "tonnerre": 1, "brassard": 1, "baguettes": 1}, true); Etat.eclats = 60; j.hud.ouvrir("etabli:bolo"); await im(8)
func s_st_carnet() -> void: await step(Vector3(262, 0, 4.0), Vector3(265, 0, -14)); Etat.sac.merge({"corne": 7, "tonnerre": 1, "brassard": 1, "baguettes": 1}, true); j.hud.ouvrir("carnet:sac"); await im(8)
func s_st_parle() -> void: await step(Vector3(266.0, 0, -11.4), Vector3(267.4, 0, -13.4), [], -0.05); j.hud.dire([["oumra", "Un tambour muet ne veut pas qu'on le frappe. Il veut qu'on lui LANCE quelque chose."]]); j.hud.ecrit = 999; await im(20)
func s_st_carte() -> void:
	await step(Vector3(262, 0, 4.0), Vector3(265, 0, -14)); for i in Butin.REGIONS.size(): Etat.faits["vu_%d" % i] = true
	for q: String in Butin.PIERRES: Etat.faits["pierre_" + q] = true
	j.hud.ouvrir("carnet:carte"); await im(12)
func belle(n: String) -> void: await call("s_" + n); j.hud.visible = false; await im(3)
func s_18_monstres() -> void: await belle("st_betes")
func s_18_poigne() -> void: await belle("st_poigne")
func s_18_campement() -> void: await belle("st_camp2")
func s_18_champ() -> void: await belle("st_champ")
func s_18_tonnerre() -> void: await belle("st_chef1")
func s_18_lance() -> void: await belle("st_lance")
func s_18_page() -> void: # l'image de la page web : le campement au complet
	await step(Vector3(259.4, 0, 3.4), Vector3(264.4, 0, -12), [], -0.10, 40); for q: String in Quetes.L: Etat.quetes[q] = {"e": 2}
	var P := {"yulka": Vector3(263.7, 0, -2.6), "tarak": Vector3(264.6, 0, -6.0), "bolo": Vector3(257.4, 0, -6.4), "oumra": Vector3(262.7, 0, -10.2)}; j.quetes.marquer(); await im(20)
	for e: String in P: var p: Vector3 = j.monde.au_sol(P[e]); j.pnj[e].global_position = p; j.pnj[e].rotation.y = atan2(260.8 - p.x, -1.0 - p.z)
	j.heros.global_position = j.monde.au_sol(Vector3(260.6, 0, -3.6)); j.heros.corps.rotation.y = 0.7; j.nilwen.global_position = j.monde.au_sol(Vector3(259.2, 0, -4.4)); j.hud.visible = false; await im(8); j.nilwen.process_mode = Node.PROCESS_MODE_DISABLED; j.nilwen.global_position = j.monde.au_sol(Vector3(259.2, 0, -4.4))
	var c := j.cam; j.set_process(false); c.fov = 44; c.look_at_from_position(j.monde.au_sol(Vector3(261.6, 0, 4.2)) + Vector3.UP * 1.7, Vector3(259.3, 4.2, -7.0)); await im(4)
func s_19_paille() -> void: # le terrain d'entrainement
	await step(Vector3(-6.6, 0, 11.2), Vector3(-8.4, 0, 16.0), [], -0.16, 30); await im(20)
func s_19_combat() -> void:
	await step(Vector3(-9.3, 0, 13.4), Vector3(-9.6, 0, 16.0), [], -0.20, 30); j.atelier.commencer(); j.hud.toast_t = 0.0; await im(60); var m: Ennemi = j.atelier.paille[0]; m.sceller("leger"); await im(20); m.sceller("lourd"); j.heros.e.coup("coup"); await im(14)
func s_19_roue() -> void:
	await step(Vector3(250.6, 0, -15.4), Vector3(264, 0, -7), [], -0.18); Etat.essences = ["leger", "lourd", "rebond", "brulant", "collant", "froid", "lie", "encore"]; Etat.croquis = ["caisse", "planche"]; Etat.choisi = 3; j.roue.ouvrir(); j.roue.tenu = 1.0; await im(3)
func s_19_quetes() -> void:
	await plein(); for id: String in Quetes.L: Etat.quetes[id] = {"e": 2, "n": 9}
	j.hud.ouvrir("carnet:quetes"); j.hud.carnet.finies = true; j.hud.choix = 8; await im(5)
func s_19_coups() -> void: await plein(); for k: String in Ennemi.REACTIONS: Etat.faits["re_" + k] = k != "collant+rebond"
func s_19_reac() -> void: await s_19_coups(); j.hud.ouvrir("coups"); await im(5)
func s_19_depart() -> void: await partie(T, []); j.joue = false; j.titre(); j.hud.ouvrir("depart"); j.hud.choix = 0; await im(30)
func s_19_sursis() -> void:
	await partie(T + ["porte"], ["leger", "lourd"]); var c: Chose = j.choses[1]; ici(c.global_position + Vector3(1.0, -0.6, 4.2), 0.1, -0.2); await im(40); var r: Chose = j.choses[0]; r.global_position = c.global_position + Vector3(4.0, 0.9, -2.0); r.sceller("leger"); j.posees.clear(); while j.posees.size() < Etat.sceaux(): j.posees.append(r)
	await im(8)
