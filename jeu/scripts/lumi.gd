class_name Lumi extends Node
# Les Lumignons : vingt-sept petits esprits nes d'un mot oublie. Trois accompagnent Haru, se battent avec lui et grandissent.
# fam : b Braise (attaque), r Rosee (soin), e Ecorce (protection), v Brise (gene). Les trois premiers viennent de Dagna, les autres se trouvent (nid.gd).
const FAMILLES := {"b": ["Braise", "#ff7a3c", "attaque"], "r": ["Rosée", "#3fb4e8", "soigne"], "e": ["Écorce", "#6fae3f", "protège"], "v": ["Brise", "#9a7be8", "gêne l'ennemi"]}
const REGIONS := [["depart", "Départ"], ["val", "Vallée"], ["sylve", "Sylve"], ["mines", "Mines"], ["bazar", "Bazar"], ["lune", "Lune"], ["cote", "Côte"], ["ciel", "Ciel"], ["blanc", "Pages"]]
const L := {
	"meche": {"nom": "Mèche", "fam": "b", "reg": "depart", "fait": "tir", "cd": 4.0, "don": "Lance une étincelle sur l'ennemi le plus proche.", "desc": "Né du mot « bougie ». Il parle vite, de peur de s'éteindre."},
	"goutte": {"nom": "Goutte", "fam": "r", "reg": "depart", "fait": "soin", "cd": 7.0, "x": 0.07, "si": 0.8, "don": "Te soigne un peu quand tu es blessé.", "desc": "Née du mot « larme ». Elle pleure surtout de rire."},
	"brin": {"nom": "Brin", "fam": "e", "reg": "depart", "fait": "bouclier", "cd": 13.0, "x": 1, "don": "Tresse une bulle d'herbe qui arrête un coup.", "desc": "Né du mot « herbe ». On lui marche dessus, il se relève."},
	"petale": {"nom": "Pétale", "fam": "r", "reg": "val", "fait": "magie", "cd": 7.0, "x": 8.0, "don": "Te rend de la magie pendant le combat.", "desc": "Née du mot « bouquet ». Elle sent toujours un peu le printemps.", "ou": "Au bout du chemin de l'ouest, juste avant le pont de Sylve. On dit qu'elle adore les fleurs de lune.", "dit": "Des fleurs ! Pour moi ? Alors je viens. Et je te préviens : je ronfle en couleurs."},
	"caillou": {"nom": "Caillou", "fam": "e", "reg": "val", "fait": "garde", "cd": 9.0, "x": 0.30, "t": 4.0, "don": "Durcit ta peau : les coups font moins mal pendant quelques secondes.", "desc": "Né du mot « solide ». Il est têtu, et il le prend pour un compliment.", "ou": "Dans la prairie des Encriers, un nid flotte au-dessus de l'herbe. Il lui manque quelque chose.", "dit": "Ouf. Le sol. Mon vieil ami le sol. Toi, tu sais parler aux cailloux."},
	"plumeau": {"nom": "Plumeau", "fam": "v", "reg": "val", "fait": "ralenti", "cd": 6.0, "x": 2, "don": "Ralentit deux ennemis.", "desc": "Né du mot « poussière ». Il fait éternuer les encriers.", "ou": "Derrière les maisons d'Aubeclaire, quatre petites lampes connaissent une chanson.", "dit": "Tu as l'oreille ! Personne n'avait écouté ma chanson jusqu'au bout."},
	"escarbille": {"nom": "Escarbille", "fam": "b", "reg": "sylve", "fait": "rafale", "cd": 5.0, "don": "Tire trois étincelles d'un coup.", "desc": "Née du mot « brasier ». Petite, mais elle a de grands projets.", "ou": "Au Champ des Échos, quelqu'un éternue dans un nid trempé.", "dit": "OUI ! Ça, c'est du feu ! On brûle quoi en premier ? ... Je plaisante. Presque."},
	"mousse": {"nom": "Mousse", "fam": "e", "reg": "sylve", "fait": "epines", "cd": 13.0, "x": 1, "don": "Arrête un coup, et le rend à celui qui l'a donné.", "desc": "Née du mot « sieste ». Il ne faut pas la réveiller en sursaut.", "ou": "Au bord de l'Étang aux Lucioles. Elle a peur de tout ce qui bouge.", "dit": "Tu sais rester tranquille, toi. C'est rare. Je peux dormir sur ton épaule ?"},
	"murmure": {"nom": "Murmure", "fam": "v", "reg": "sylve", "fait": "etourdi", "cd": 9.0, "x": 1.4, "don": "Souffle un secret à l'ennemi : il en reste étourdi.", "desc": "Né du mot « secret ». Il en connaît neuf cents. Il n'en dira aucun.", "ou": "Dans le sous-bois de Sylve, mais pas aujourd'hui : il y a cinquante ans.", "dit": "Chut. Tu viens de l'autre côté de la page ? Alors j'ai quelque chose à te raconter."},
	"tison": {"nom": "Tison", "fam": "b", "reg": "mines", "fait": "bombe", "cd": 6.5, "don": "Jette une braise qui éclate au milieu des ennemis.", "desc": "Né du mot « forge ». Il tape sur tout ce qui sonne.", "ou": "Dans la grande galerie, avant Braseval. Il a oublié comment on saute.", "dit": "Boing ! Ha ! Boing ! Tu as vu la hauteur ? Je te suis, mais en sautant."},
	"gresil": {"nom": "Grésil", "fam": "v", "reg": "mines", "fait": "givre", "cd": 9.0, "x": 5.0, "don": "Refroidit l'air : tous les ennemis proches ralentissent.", "desc": "Né du mot « frisson ». Il glisse au lieu de marcher.", "ou": "Près du Lac de Cristal. Il croit que tu veux jouer à chat.", "dit": "Pfff... Pfff... D'accord, c'est toi le chat. La prochaine fois, c'est moi !"},
	"quartz": {"nom": "Quartz", "fam": "e", "reg": "mines", "fait": "bouclier", "cd": 19.0, "x": 2, "don": "Dresse deux facettes de cristal : elles arrêtent deux coups.", "desc": "Né du mot « patience ». Il a mis mille ans à dire bonjour.", "ou": "Sur la place de Braseval, du côté où tout n'est plus qu'un trait d'encre.", "dit": "Bon... jour. Tu vois ? Je m'améliore."},
	"petard": {"nom": "Pétard", "fam": "b", "reg": "bazar", "fait": "chaine", "cd": 5.5, "x": 3, "don": "Son étincelle rebondit sur trois ennemis.", "desc": "Né du mot « fête ». Il arrive toujours trop tôt.", "ou": "À l'entrée du Bazar, il lance un défi à tous ceux qui passent.", "dit": "Quoi ? Déjà là ? Personne ne me bat à la course ! Bon. Toi, oui."},
	"sirop": {"nom": "Sirop", "fam": "r", "reg": "bazar", "fait": "soin", "cd": 14.0, "x": 0.18, "si": 0.55, "don": "Un grand soin, quand ta vie est vraiment basse.", "desc": "Né du mot « goûter ». Il est collant, dans tous les sens du mot.", "ou": "Du côté des vieux chariots. Il a un rhume, et réclame des piments-braise.", "dit": "Ça pique ! Ça brûle ! Ça va mieux ! À mon tour de te soigner."},
	"carillon": {"nom": "Carillon", "fam": "v", "reg": "bazar", "fait": "attire", "cd": 9.0, "x": 7.0, "don": "Tinte si joliment que les ennemis accourent vers toi, sans pouvoir frapper.", "desc": "Né du mot « fanfare ». Il s'entend de loin.", "ou": "Quelque part au marché du Bazar. On l'entend, mais on ne le voit pas.", "dit": "Ding ! Tu m'as entendu dans tout ce vacarme ? Quelle oreille !"},
	"comete": {"nom": "Comète", "fam": "b", "reg": "lune", "fait": "percant", "cd": 8.0, "don": "Tombe du ciel sur l'ennemi le plus solide. Très fort, mais rare.", "desc": "Née du mot « vœu ». Elle en exauce un par siècle, environ.", "ou": "Près des miroirs de la lune. Elle ne parle qu'à ceux qui courent vite.", "dit": "Essoufflé ? Moi aussi. C'était le plus beau tour de lune depuis cent ans."},
	"roselune": {"nom": "Roselune", "fam": "r", "reg": "lune", "fait": "unisson", "cd": 6.0, "x": 8.0, "don": "Remplit peu à peu la jauge d'Unisson.", "desc": "Née du mot « amitié ». Elle retient tous les anniversaires.", "ou": "Au fond du vallon de craie, au sud du pont. Elle est très timide.", "dit": "Tu as attendu... pour moi ? Je m'en souviendrai toujours."},
	"eclipse": {"nom": "Éclipse", "fam": "v", "reg": "lune", "fait": "fend", "cd": 9.0, "x": 4.0, "don": "Trouve le point faible d'un ennemi : il subit plus de dégâts.", "desc": "Née du mot « ombre ». Elle est toujours juste derrière toi.", "ou": "Là où la lanterne se pose, sur la lune. Sa coquille est fendue en deux.", "dit": "En un seul morceau. Enfin. L'ombre te remercie, Relieur."},
	"embrun": {"nom": "Embrun", "fam": "r", "reg": "cote", "fait": "regen", "cd": 10.0, "x": 0.02, "t": 5.0, "don": "Une bruine douce te soigne pendant cinq secondes.", "desc": "Né du mot « vacances ». Il refuse de porter des chaussures.", "ou": "Sur la première plage. Il fait bien trop chaud pour lui.", "dit": "Aaaah... De la fraîcheur. Tu viens de sauver mes vacances."},
	"bernique": {"nom": "Bernique", "fam": "e", "reg": "cote", "fait": "garde", "cd": 13.0, "x": 0.45, "t": 5.0, "don": "S'accroche à toi : les coups font presque moitié moins mal.", "desc": "Née du mot « tenir bon ». Elle ne lâche jamais une idée.", "ou": "Sur l'îlot de l'épave. Elle ne sort que si plus rien ne bouge.", "dit": "Tu n'as pas bougé d'un poil. Toi, tu ferais une bonne bernique."},
	"luciole": {"nom": "Luciole", "fam": "b", "reg": "cote", "fait": "zone", "cd": 4.5, "x": 3.4, "don": "Tourne autour de toi en brûlant tout ce qui s'approche.", "desc": "Née du mot « phare ». Elle guide les bateaux, et parfois les perd.", "ou": "Sur l'île du nord, devant les cloches. Attrape-la, si tu peux.", "dit": "Attrapée ! D'accord, d'accord. Je vais éclairer ton chemin."},
	"nimbe": {"nom": "Nimbe", "fam": "r", "reg": "ciel", "fait": "double", "cd": 8.0, "x": 0.05, "don": "Te rend un peu de vie et un peu de magie.", "desc": "Né du mot « coton ». Il s'endort sur tous les coussins.", "ou": "Sur la première île du ciel. Le vent l'emporte, il faudrait le retenir.", "dit": "Un fil ! Je ne m'envolerai plus. Tu tiens l'autre bout, d'accord ?"},
	"girouette": {"nom": "Girouette", "fam": "v", "reg": "ciel", "fait": "souffle", "cd": 7.0, "x": 4.2, "don": "Repousse les ennemis qui te serrent de trop près.", "desc": "Née du mot « peut-être ». Elle change d'avis avec le vent.", "ou": "Au village du ciel. Elle fait le tour des maisons sans s'arrêter.", "dit": "Tu tournes aussi vite que moi ! Je reste. Ou je pars. Non : je reste."},
	"foudrine": {"nom": "Foudrine", "fam": "b", "reg": "ciel", "fait": "chaine", "cd": 6.5, "x": 5, "don": "Un éclair qui saute sur cinq ennemis.", "desc": "Née du mot « colère ». Elle s'est calmée. Un peu.", "ou": "Sur l'île au bout du ruban. Ses lampes jouent un air d'orage.", "dit": "Pas une fausse note ! D'habitude, à la première erreur, je foudroie."},
	"gommette": {"nom": "Gommette", "fam": "e", "reg": "blanc", "fait": "pansement", "cd": 13.0, "x": 1, "don": "Te colle un pansement : il soigne un peu et arrête un coup.", "desc": "Née du mot « bravo ». Elle en colle partout.", "ou": "Au bord des Pages Blanches. Elle collectionne les boutons.", "dit": "Trois boutons ! Bravo ! Tiens, une gommette. Et en voilà une autre : moi !"},
	"encrette": {"nom": "Encrette", "fam": "v", "reg": "blanc", "fait": "tache", "cd": 6.0, "don": "Éclabousse un ennemi : il est blessé et ralenti.", "desc": "Née du mot « bêtise ». Ce n'est jamais elle, la tache.", "ou": "Dans le bois de crayons. On l'entend rire, mais on ne la voit pas.", "dit": "Hi hi hi ! Trouvée ! Tu as une tache dans le dos, au fait. Ce n'est pas moi."},
	"esquisse": {"nom": "Esquisse", "fam": "r", "reg": "blanc", "fait": "hate", "cd": 5.0, "x": 1.6, "don": "Fait revenir plus vite le grand geste des Lumignons.", "desc": "Née du mot « bientôt ». Elle n'est pas encore finie, et ça lui va.", "ou": "Au village des Pages Blanches. Elle a perdu ses ailes, tout lui pèse.", "dit": "Je vole ! Je ne suis qu'un brouillon, et je vole ! On va où ?"}}
const GESTES := {"bbb": "Feu de joie", "rrr": "Pluie de lune", "eee": "Le Grand Chêne", "vvv": "Tempête de pages", "bbr": "Feu de camp", "bbe": "Forge vive", "bbv": "Tornade de feu", "brr": "Source chaude", "rre": "Jardin secret", "rrv": "Brume du matin", "bee": "Rempart de braise", "ree": "Vieille racine", "eev": "Grand bois", "bvv": "Orage sec", "rvv": "Giboulée", "evv": "Nid d'ouragan", "bre": "La Veillée", "brv": "Arc-en-ciel", "bev": "Volcan endormi", "rev": "Printemps"}
const EFFETS := {"b": ["des flammes brûlent les ennemis", "un brasier les renverse", "un feu immense balaie tout"], "r": ["un soin plus fort", "un grand soin et de la magie", "un soin énorme, de la magie et de l'Unisson"], "e": ["un coup arrêté", "deux coups arrêtés, peau dure", "plus rien ne te touche pendant 4 secondes"], "v": ["les ennemis ralentissent", "ils sont étourdis", "ils sont aspirés, étourdis et fragiles"]}
const PALIERS := [8, 18] # le niveau ou l'allure change
var jeu; var att := [1.0, 2.2, 3.4]; var gestes := [{}, {}, {}]; var bulles := 0; var bulle_f := 0.0; var dur := 0.0; var dur_t := 0.0; var regen := 0.0; var regen_t := 0.0; var porte := ["", "", ""]; var nids := {}; var parle := "meche"; var t := 0.0; var bulle: MeshInstance3D; var place := 0; var sage := false # sage : ils regardent sans agir (pour les essais qui mesurent un coup)
static func forme_de(n: int) -> int: return 2 if n >= PALIERS[1] else (1 if n >= PALIERS[0] else 0)
static func niv(id: String) -> int:
	var x := int(Etat.lums.get(id, 0)); var n := 1
	while n < Etat.PAR_NIVEAU.size() and x >= Etat.PAR_NIVEAU[n]: n += 1
	return n
static func forme(id: String) -> int: return forme_de(niv(id))
static func cle(e: Array) -> String: # les familles reunies, toujours dans le meme ordre
	var s := ""
	for f: String in "brev": for id: String in e: if L[id].fam == f: s += f
	return s
static func trouves() -> int: return Etat.lums.keys().filter(func(k: String) -> bool: return L[k].reg != "depart").size()
static func nombre(f: String) -> int: return Etat.equipe.filter(func(id: String) -> bool: return L[id].fam == f).size()
static func depart() -> int: return Etat.PAR_NIVEAU[clampi(roundi(Etat.niveau * 0.7), 1, Etat.PAR_NIVEAU.size()) - 1] # un nouveau venu n'est jamais trop loin derriere Haru
static func assurer() -> void: # les trois premiers, aussi pour les parties commencees avant eux
	if not Etat.fait("lumignons"): return
	for id: String in ["meche", "goutte", "brin"]: if not Etat.lums.has(id): Etat.lums[id] = depart()
	if Etat.equipe.size() != 3: Etat.equipe = ["meche", "goutte", "brin"]
func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE
	for id: String in Nid.L: var n := Nid.new(); n.jeu = jeu; n.id = id; add_child(n); nids[id] = n
	var s := SphereMesh.new(); s.radius = 0.95; s.height = 1.9; s.radial_segments = 20; s.rings = 10; bulle = MeshInstance3D.new(); bulle.mesh = s; bulle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = load("res://shaders/bulle.gdshader"); bulle.material_override = m; bulle.visible = false; add_child(bulle)
func remettre() -> void:
	bulles = 0; dur_t = 0.0; regen_t = 0.0; att = [1.0, 2.2, 3.4]; gestes = [{}, {}, {}]; porte = ["", "", ""]; assurer(); habiller()
	for id: String in nids: nids[id].remettre()
func habiller() -> void: # les trois modeles qui volent autour de Haru
	assurer(); if Etat.equipe.size() != 3: return
	for i in 3:
		var id: String = Etat.equipe[i]; var c := id + str(forme(id)); if porte[i] == c: continue
		var av: Node3D = jeu.esprits[i]; var n := modele(id, forme(id)); n.visible = av.visible; n.position = av.position; jeu.add_child(n); jeu.esprits[i] = n; av.queue_free(); porte[i] = c
static func modele(id: String, f: int) -> Node3D:
	var n := Modele.creer("lumi_" + id)
	for k: int in [1, 2]: for q in n.find_children("forme%d*" % k, "", true, false): (q as Node3D).visible = f >= k
	for w in Modele.maillages(n): w.visibility_range_end = 60.0
	return n
# ------------------------------------------------------------------ grandir
func apprendre(n: int) -> void: # l'equipe retient tout, les autres la moitie
	if not Etat.fait("lumignons"): return
	assurer(); var chg := false
	for id: String in Etat.lums:
		var f := forme(id); Etat.lums[id] = int(Etat.lums[id]) + (n if id in Etat.equipe else n / 2)
		if forme(id) > f and id in Etat.equipe: chg = true; jeu.hud.toast("%s a grandi : regarde sa nouvelle allure !" % L[id].nom)
	if chg: habiller(); Sons.jouer("niveau", jeu.heros.global_position, 0.7); for e: Node3D in jeu.esprits: Fx.gerbe(jeu, e.global_position, Color("#ffe08a"), 14, 3.0, 0.06, 0.9, 1.0)
func choisir(id: String) -> String: # la phrase a montrer
	if not Etat.lums.has(id): return ""
	if id in Etat.equipe: return "%s est déjà dans ton équipe." % L[id].nom
	var av: String = Etat.equipe[place]; Etat.equipe[place] = id; place = (place + 1) % 3; habiller(); bulles = 0; Etat.change.emit(); jeu.garder(); return "%s remplace %s." % [L[id].nom, L[av].nom]
func trouver(id: String, p: Vector3) -> void:
	if Etat.lums.has(id): return
	Etat.lums[id] = depart(); parle = id; var q: Dictionary = L[id]; Sons.jouer("apprendre", p); Fx.gerbe(jeu, p + Vector3.UP * 0.8, Color(FAMILLES[q.fam][1]), 34, 5.0, 0.09, 1.1, 1.0); Fx.onde(jeu, p + Vector3.UP * 0.2, 3.4, Color("#ffe08a"), 0.8)
	var m := modele(id, forme(id)); jeu.add_child(m); m.global_position = p + Vector3.UP * 0.5; var h: Vector3 = jeu.heros.global_position; m.rotation.y = atan2(h.x - p.x, h.z - p.z); m.scale = Vector3.ONE * 0.3; var w := m.create_tween(); w.tween_property(m, "scale", Vector3.ONE * 1.25, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.parallel().tween_property(m, "position:y", p.y + 0.9, 0.45)
	var n := trouves(); jeu.hud.banniere("%s TE REJOINT" % q.nom.to_upper()); jeu._xp(20 + 2 * Etat.niveau); var s0: int = jeu.seance
	jeu.hud.dire([["lumi", q.dit]], func() -> void:
		if is_instance_valid(m): var v := m.create_tween(); v.tween_property(m, "scale", Vector3.ONE * 0.05, 0.4); v.tween_callback(m.queue_free)
		if s0 != jeu.seance: return
		if n in [8, 16]: Etat.ajouter("page"); Etat.ajouter("coeur"); jeu.hud.toast("%d Lumignons trouvés ! Une page de plus pour ton carnet." % n)
		elif n == 24: Etat.ajouter("page", 3); Etat.ajouter("coeur", 2); jeu.hud.banniere("TOUS LES LUMIGNONS !"); jeu.hud.toast("Plus aucun mot n'est perdu. Trois pages de plus pour ton carnet.")
		else: jeu.hud.toast("%s : choisis ton équipe dans le carnet, page Lumignons. %d sur 24." % [FAMILLES[q.fam][0], n])
		jeu.garder())
	jeu.garder()
# ------------------------------------------------------------------ autour de Haru
func _physics_process(dt: float) -> void:
	t += dt; dur_t = maxf(0.0, dur_t - dt); var h: Heros = jeu.heros
	if not jeu.joue or not Etat.fait("lumignons") or h.mode == "ko": bulle.visible = false; return
	if Etat.equipe.size() != 3 or porte[0] == "": habiller()
	if regen_t > 0.0: regen_t -= dt; Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * regen * dt)
	bulle.visible = (bulles > 0 or dur_t > 0.0) and not (jeu.vr != null and jeu.vr.peau); if bulle.visible: bulle.global_position = h.global_position + Vector3.UP * 0.8; bulle.scale = Vector3.ONE * (1.0 + 0.03 * sin(t * 4.0)); bulle.set_instance_shader_parameter("couleur", Color("#b9ec6a", 0.75) if bulles > 0 else Color("#e8c890", 0.55))
	_accueil()
	if sage or not jeu.en_combat() or h.bloque or not jeu.hud.lignes.is_empty(): return
	for i in 3:
		att[i] -= dt; if att[i] > 0.0: continue
		var id: String = Etat.equipe[i]; att[i] = 0.6; if agir(id, i): att[i] = L[id].cd * randf_range(0.9, 1.1) / (1.0 + 0.15 * Etat.rang("c9"))
func bouger(dt: float) -> void:
	var h: Heros = jeu.heros
	for i in 3:
		var l: Node3D = jeu.esprits[i]; if not l.visible: continue
		var vif := h.ronde_t > 0.0; var a := t * (1.1 if not vif else 4.5) + i * TAU / 3; var r := 0.95 if not vif else 1.6; var q := h.global_position + Vector3(cos(a) * r, 1.1 + 0.18 * sin(t * 2.3 + i * 2), sin(a) * r) - (h.devant() * 0.5 if not vif else Vector3.ZERO); var k := 4.0; var g: Dictionary = gestes[i]
		if not g.is_empty(): g.t += dt; q = q.lerp(g.p, sin(PI * minf(1.0, g.t / 0.5)) * 0.75); k = 16.0; if g.t > 0.5: gestes[i] = {}
		l.global_position = l.global_position.lerp(q, 1 - exp(-k * dt)); l.scale = Vector3.ONE * 0.62; var v: Vector3 = (g.p if not g.is_empty() else h.global_position + Vector3.UP + h.devant() * 3.0) - l.global_position; if absf(v.x) + absf(v.z) > 0.05: l.look_at(l.global_position + v * Vector3(1, 0.4, 1), Vector3.UP, true)
		if vif and randf() < dt * 6: Fx.gerbe(jeu, l.global_position, Color("#ffe08a"), 3, 1.0, 0.05, 0.5, 1.0)
func _accueil() -> void: # la premiere fois, on fait les presentations
	if jeu.auto or Etat.fait("lumi_dit") or not Etat.fait("aubeclaire") or jeu.libre_t < 4.0 or not jeu.arene.is_empty() or jeu.en_combat() or jeu.voyage or jeu.heros.bloque or not jeu.hud.lignes.is_empty() or jeu.hud.ecran != "" or not jeu.heros.is_on_floor(): return
	presenter()
func presenter() -> void:
	Etat.faire("lumi_dit"); parle = "meche"; jeu.hud.dire([["lumi", "Hé ! En bas ! On a des noms, tu sais. Moi c'est Mèche. Elle, c'est Goutte. Et lui, Brin."], ["haru", "Vous... parlez ?"], ["nilwen", "Un Lumignon naît d'un mot qu'on a oublié. Quand on l'appelle par son nom, il grandit."], ["lumi", "Nous sommes des dizaines, cachés un peu partout ! Quand on frétille, c'est qu'il y en a un tout près. Ton carnet a une page rien que pour nous."]], func() -> void: jeu.hud.aide("carnet"); jeu.garder())
# ------------------------------------------------------------------ en combat
func force(id: String) -> float: return Etat.force() * (0.55 + 0.45 * clampf(float(niv(id)) / Etat.niveau, 0.0, 1.0)) * [1.0, 1.12, 1.25][forme(id)]
func _pres(p: Vector3, r: float) -> Array: # les ennemis a portee, du plus proche au plus loin
	var a: Array = jeu.vivants().filter(func(e: Node3D) -> bool: return not (e is Ennemi and (e.cache or e.mode in ["couche", "naitre"])) and e.mode != "reveil" and Vector2(e.global_position.x - p.x, e.global_position.z - p.z).length() < r + e.large)
	a.sort_custom(func(x: Node3D, y: Node3D) -> bool: return x.global_position.distance_squared_to(p) < y.global_position.distance_squared_to(p)); return a
func _dire(s: String, c: String) -> void: Fx.chiffre(jeu, jeu.heros.global_position + Vector3.UP * 1.9, s, Color(c), 0.75)
func _soigner(x: float) -> void: var v := roundi(Etat.vie_max() * x); Etat.vie = minf(Etat.vie_max(), Etat.vie + v); _dire("+%d" % v, "#8fe6a0"); Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP * 0.8, Color("#a8f0ff"), 10, 2.0, 0.06, 0.7, 1.5); Sons.jouer("eclat", jeu.heros.global_position, 0.6)
func ou(i: int) -> Vector3: return jeu.esprits[i].global_position if jeu.vr == null or not jeu.vr.peau else jeu.heros.global_position + Vector3.UP * 1.4
func agir(id: String, i: int) -> bool: # vrai si le Lumignon a trouve quelque chose a faire
	var q: Dictionary = L[id]; var h: Vector3 = jeu.heros.global_position; var x: float = q.get("x", 0.0); var gros := 1.0 + 0.15 * forme(id); var E := _pres(h, 10.0); var o := ou(i); var c := Color(FAMILLES[q.fam][1]); if E.is_empty(): return false
	var m: Node3D = E[0]; var manque := Etat.vie_max() - Etat.vie; var cible := h + Vector3.UP
	match str(q.fait):
		"tir": jeu.fleche(o, m, force(id) * 0.8, "lumi"); cible = m.centre()
		"rafale": for k in 3: jeu.fleche(o + Vector3(0, 0.15 * k, 0), E[k % E.size()], force(id) * 0.36, "lumi")
		"bombe": _bombe(o, m, force(id) * 0.85, 2.6); cible = m.centre()
		"percant":
			for e: Node3D in E: if e.pv > m.pv: m = e
			jeu.fleche(m.centre() + Vector3(0.4, 7.0, 0.3), m, force(id) * 1.9, "lumi"); cible = m.centre()
		"chaine": _chaine(o, E, force(id) * 0.6, int(x)); cible = m.centre()
		"zone":
			var Z := _pres(h, x); if Z.is_empty(): return false
			Fx.onde(jeu, h + Vector3.UP * 0.2, x, c, 0.45); for e: Node3D in Z: e.recevoir(force(id) * 0.5, h, false)
		"soin":
			if Etat.vie > Etat.vie_max() * float(q.si): return false
			_soigner(x * gros)
		"regen":
			if manque < Etat.vie_max() * 0.12: return false
			regen = x * gros; regen_t = q.t; Fx.onde(jeu, h + Vector3.UP * 0.2, 2.0, c, 0.6); Sons.jouer("eclat", h, 0.6)
		"magie", "double":
			var d := x * gros if q.fait == "magie" else 5.0 * gros; if Etat.magie > Etat.magie_max() - 1.0 and (q.fait == "magie" or manque < 2.0): return false
			Etat.magie = minf(Etat.magie_max(), Etat.magie + d); if q.fait == "double": _soigner(x * gros)
			else: _dire("+%d magie" % roundi(d), "#7fd4ff"); Sons.jouer("eclat", h, 0.6)
		"unisson":
			if jeu.heros.unisson >= 100.0: return false
			jeu.heros.gagner_unisson(x * gros)
		"hate":
			if jeu.heros.ronde <= 0.0: return false
			jeu.heros.ronde = maxf(0.0, jeu.heros.ronde - x * gros)
		"bouclier", "epines", "pansement":
			if bulles > 0: return false
			bulles = int(x); bulle_f = force(id) if q.fait == "epines" else 0.0; if q.fait == "pansement" and manque > 1.0: _soigner(0.04 * gros)
			Sons.jouer("sceau", h, 0.6); Fx.onde(jeu, h + Vector3.UP * 0.2, 1.6, c, 0.4)
		"garde":
			if dur_t > 0.0 and dur >= x: return false
			dur = minf(0.6, x * gros); dur_t = q.t; Sons.jouer("sceau", h, 0.5); Fx.onde(jeu, h + Vector3.UP * 0.2, 1.6, c, 0.4)
		_:
			if not _gener(q, id, h, o, E, x, gros): return false
			cible = m.centre()
	gestes[i] = {"p": cible, "t": 0.0}; return true
func _gener(q: Dictionary, id: String, h: Vector3, o: Vector3, E: Array, x: float, gros: float) -> bool: # la famille Brise : elle ne parle qu'aux creatures ordinaires
	var c := Color(FAMILLES.v[1]); var B := E.filter(func(e: Node3D) -> bool: return e is Ennemi and e.genre != "pilier")
	if B.is_empty(): # un gardien n'ecoute pas la Brise : elle le pique un peu
		jeu.fleche(o, E[0], force(id) * 0.35, "lumi"); return true
	match str(q.fait):
		"ralenti": for k in mini(int(x), B.size()): B[k].englue = maxf(B[k].englue, 3.5 * gros); Fx.gerbe(jeu, B[k].centre(), c, 10, 2.5, 0.07)
		"givre": Fx.onde(jeu, h + Vector3.UP * 0.2, x, Color("#bff0ff"), 0.5); for e: Ennemi in B: if e.global_position.distance_to(h) < x + e.large: e.englue = maxf(e.englue, 3.0 * gros)
		"tache": B[0].englue = maxf(B[0].englue, 3.0 * gros); jeu.fleche(o, B[0], force(id) * 0.45, "lumi")
		"etourdi": B[0].etourdir(x * gros); Fx.chiffre(jeu, B[0].centre() + Vector3.UP * 0.8, "Hein ?", c, 0.8)
		"fend": B[0].fendu = maxf(B[0].fendu, x * gros); Fx.chiffre(jeu, B[0].centre() + Vector3.UP * 0.8, "Point faible !", c, 0.8)
		"attire":
			var A := B.filter(func(e: Ennemi) -> bool: return e.global_position.distance_to(h) > 2.6 and e.global_position.distance_to(h) < x); if A.is_empty(): return false
			Sons.jouer("tinte", o); Fx.onde(jeu, h + Vector3.UP * 0.2, x, c, 0.5); for e: Ennemi in A: e.attirer(h + jeu.heros.devant() * 1.4)
		"souffle":
			var A := B.filter(func(e: Ennemi) -> bool: return e.global_position.distance_to(h) < x and not e.mode in ["vole", "ricoche", "sonne"]); if A.is_empty(): return false
			Sons.jouer("souffle", h, 0.6); Fx.onde(jeu, h + Vector3.UP * 0.2, x, c, 0.4); for e: Ennemi in A: e.attirer(e.global_position * 2.0 - h)
	return true
func _bombe(o: Vector3, m: Node3D, f: float, r: float) -> void:
	var p: Vector3 = m.global_position; var b := Modele.creer("eclat", false); jeu.add_child(b); b.global_position = o; var w := b.create_tween()
	w.tween_method(func(k: float) -> void: b.global_position = o.lerp(p, k) + Vector3.UP * sin(PI * k) * 2.0, 0.0, 1.0, 0.45)
	w.tween_callback(func() -> void: b.queue_free(); Fx.gerbe(jeu, p + Vector3.UP * 0.4, Color("#ff8a3c"), 26, 5.0, 0.11); Fx.onde(jeu, p + Vector3.UP * 0.15, r, Color("#ff7a3c"), 0.35); Sons.jouer("boum", p, 0.6); for e: Node3D in _pres(p, r): e.recevoir(f, p, false))
func _chaine(o: Vector3, E: Array, f: float, n: int) -> void: # d'un ennemi au suivant
	var av := o; var s0: int = jeu.seance
	for k in mini(n, E.size()):
		var id: int = E[k].get_instance_id(); var de := av; av = E[k].centre()
		get_tree().create_timer(0.02 + 0.13 * k, false).timeout.connect(func() -> void: var e: Node3D = instance_from_id(id); if s0 == jeu.seance and e and e.vivant: jeu.fleche(de, e, f, "lumi"))
# ------------------------------------------------------------------ les coups que Haru recoit
func parer(p: Vector3) -> bool: # une bulle eclate a la place de Haru
	if bulles < 1: return false
	bulles -= 1; var h: Vector3 = jeu.heros.global_position; Fx.gerbe(jeu, h + Vector3.UP * 0.8, Color("#cdf58a"), 22, 4.0, 0.08); Fx.chiffre(jeu, h + Vector3.UP * 1.7, "Protégé !", Color("#cdf58a"), 0.85); Sons.jouer("clang", h, 0.6); jeu.choc(0.03, 0.12)
	if bulle_f > 0.0: for e: Node3D in _pres(p, 1.2).slice(0, 1): e.recevoir(bulle_f, h, true)
	return true
func adoucir(d: float) -> float: return d * (1.0 - dur) if dur_t > 0.0 else d
func soin() -> float: return (2.0 + nombre("r")) / 3.0 # la part de Ronde que l'equipe rend
func grand_geste() -> void: # la touche de la Ronde : tout depend des familles reunies
	assurer(); var h: Vector3 = jeu.heros.global_position; var k := cle(Etat.equipe); var b := nombre("b"); var r := nombre("r"); var e := nombre("e"); var v := nombre("v"); var f := 0.0; for id: String in Etat.equipe: f += force(id) / 3.0
	Fx.chiffre(jeu, h + Vector3.UP * 2.1, GESTES[k] + " !", Color("#ffe08a"), 1.2); var s0: int = jeu.seance
	if r > 1: Etat.magie = minf(Etat.magie_max(), Etat.magie + 8.0 * r)
	if r > 2: jeu.heros.gagner_unisson(40.0)
	if r > 0: Fx.gerbe(jeu, h + Vector3.UP * 2.6, Color("#a8e8ff"), 14 * r, 3.0, 0.08, 1.2, -3.0)
	if e > 0: bulles = maxi(bulles, mini(e, 2)); bulle_f = 0.0; Fx.onde(jeu, h + Vector3.UP * 0.2, 2.4, Color("#9ad860"), 0.5)
	if e > 1: dur = 0.35; dur_t = 6.0
	if e > 2: jeu.heros.invincible = maxf(jeu.heros.invincible, 4.0)
	if v > 0:
		var R := 7.0 + v; Fx.onde(jeu, h + Vector3.UP * 0.25, R, Color("#c8b4ff"), 0.6); Sons.jouer("souffle", h, 0.8)
		for x: Node3D in _pres(h, R):
			if not x is Ennemi or x.genre == "pilier": continue
			x.englue = maxf(x.englue, 3.0 + v); if v == 2: x.etourdir(2.2)
			if v < 3: continue
			x.fendu = maxf(x.fendu, 5.0); if x.sorte == "souchard" or x.genre == "brute" or x.mode in ["ricoche", "sonne"]: x.etourdir(2.5)
			else: x._happer(h + (x.global_position - h).normalized() * 2.0)
	if b > 0: get_tree().create_timer(0.45, false).timeout.connect(func() -> void:
		if s0 != jeu.seance: return
		var o: Vector3 = jeu.heros.global_position; var R := 3.6 + b; Fx.onde(jeu, o + Vector3.UP * 0.2, R, Color("#ff7a3c"), 0.5); Sons.jouer("boum", o, 0.7); jeu.secouer(0.12 * b)
		for a in 5 + 3 * b: var u := Vector3(cos(a * 2.4), 0, sin(a * 2.4)) * R * (0.35 + 0.6 * fmod(a * 0.37, 1.0)); Fx.gerbe(jeu, o + u + Vector3.UP * 0.3, Color("#ff9a3c") if a % 2 else Color("#ffd23a"), 8, 4.5, 0.12, 0.6, 2.0)
		for x: Node3D in _pres(o, R): x.recevoir(f * [0.0, 1.3, 2.7, 4.6][b], o, b > 1))
