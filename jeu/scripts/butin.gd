class_name Butin extends RefCounted
# Tout ce qu'on possede, fabrique ou apprend : objets, recettes, pages d'evolution, pierres de lune
const ORDRE := ["rosee", "encre_claire", "tourte", "encre", "masque", "fleur", "minerai", "coeur", "relieur", "aube", "sentinelle", "veste", "manteau", "plastron", "grelot", "anneau", "plume", "page", "bolet", "resine", "sirop", "seve", "trefle", "broche", "cerf_volant", "colis", "marteau", "piment", "potee", "braise", "loupiote", "montre", "lettre", "glu", "caravane", "caillou_zita", "politesse", "excuses", "caillou", "pain", "craie", "lune", "lunin", "lunettes", "graine_craie", "aiguille", "miche", "souvenir", "perle", "maree", "marin", "bouee_rouge", "sifflet", "journal", "sac_sel", "bouteille"]   # ordre des dessins dans objets.svg
const GENRES := {"soin": "À utiliser", "matiere": "Matière", "arme": "Arme", "tenue": "Tenue", "charme": "Charme", "cle": "Objet rare"}
const OBJETS := {
	"rosee": {"nom": "Rosée de lune", "genre": "soin", "desc": "Fraîche et un peu sucrée.", "effet": "Rend 40 % de ta vie."},
	"encre_claire": {"nom": "Encre claire", "genre": "soin", "desc": "De l'encre qui a retrouvé son calme.", "effet": "Rend toute ta magie."},
	"tourte": {"nom": "Tourte d'Aubeclaire", "genre": "soin", "desc": "La recette de Dagna. Ne demande pas ce qu'il y a dedans.", "effet": "Rend toute ta vie, et +20 % de force pendant 90 secondes."},
	"encre": {"nom": "Goutte d'encre", "genre": "matiere", "desc": "Tombée d'un encrier. Elle frémit encore.", "effet": "Sert à la forge et à l'auberge."},
	"masque": {"nom": "Éclat de masque", "genre": "matiere", "desc": "Un morceau de masque gobelin. Il ne chuchote plus.", "effet": "Sert à la forge. Pik en rachète."},
	"fleur": {"nom": "Fleur de lune", "genre": "matiere", "desc": "Elle pousse là où la lune a pleuré.", "effet": "Sert à cuisiner à l'auberge."},
	"minerai": {"nom": "Minerai étoilé", "genre": "matiere", "desc": "Les nains disent qu'il chante quand on le chauffe.", "effet": "Sert à la forge."},
	"coeur": {"nom": "Cœur de pierre", "genre": "matiere", "desc": "Il bat encore, très lentement.", "effet": "Sert à forger les plus belles pièces."},
	"sirop": {"nom": "Sirop de sève", "genre": "soin", "desc": "La spécialité de Tilia. Ça colle aux dents.", "effet": "Rend 70 % de ta vie et toute ta magie."},
	"bolet": {"nom": "Bolet-luciole", "genre": "matiere", "desc": "Il brille dans la main, et un peu dans le ventre.", "effet": "Sert à Tilia, à Sylverine."},
	"resine": {"nom": "Ambre de Sylve", "genre": "matiere", "desc": "Les larmes dorées des grands arbres. Il chante au feu.", "effet": "Sert à Tilia et à la forge."},
	"cerf_volant": {"nom": "Cerf-volant de Fenn", "genre": "cle", "desc": "Un oiseau de papier, un peu mâchonné.", "effet": "À rendre à Fenn, à Sylverine."},
	"colis": {"nom": "Colis de Pik", "genre": "cle", "desc": "« Pour Orwen. Pas une bombe. »", "effet": "À porter à Orwen, à Sylverine."},
	"seve": {"nom": "Lame de sève", "genre": "arme", "desc": "Bois vivant et ambre. Elle plie, et ne casse jamais.", "effet": "Chaque ennemi touché rend deux fois plus de magie. Le troisième coup attire les ennemis proches.", "force": 18},
	"trefle": {"nom": "Trèfle de Fenn", "genre": "charme", "desc": "Quatre feuilles et beaucoup de foi.", "effet": "Tu sautes plus haut."},
	"broche": {"nom": "Broche du guetteur", "genre": "charme", "desc": "Elle a gardé le père de Nilwen et d'Orwen.", "effet": "Tu reçois 10 % de dégâts en moins."},
	"relieur": {"nom": "Épée du Relieur", "genre": "arme", "desc": "Offerte par Nilwen. Légère, honnête.", "effet": "Varier ses coups remplit l'unisson plus vite.", "force": 0},
	"aube": {"nom": "Lame d'aube", "genre": "arme", "desc": "Forgée par Dagna dans un matin entier.", "effet": "Le Croissant d'aube coûte moins de magie. Le troisième coup lance un petit croissant.", "force": 6},
	"sentinelle": {"nom": "Lame de la Sentinelle", "genre": "arme", "desc": "Taillée dans le bras du gardien.", "effet": "Le coup lourd frappe 30 % plus fort. Coup lourd et plongeon portent plus loin.", "force": 13},
	"veste": {"nom": "Veste d'atelier", "genre": "tenue", "desc": "Elle sent la colle et le vieux papier.", "effet": "Celle de ton monde.", "vie": 0, "garde": 0.0},
	"manteau": {"nom": "Manteau de Sylve", "genre": "tenue", "desc": "Tissé par les elfes, vendu par un gobelin.", "effet": "Tu reçois 8 % de dégâts en moins.", "vie": 20, "garde": 0.08},
	"plastron": {"nom": "Plastron de pierre", "genre": "tenue", "desc": "Pierre claire et runes. Étonnamment confortable.", "effet": "Tu reçois 16 % de dégâts en moins.", "vie": 45, "garde": 0.16},
	"grelot": {"nom": "Grelot gobelin", "genre": "charme", "desc": "Il tinte quand la fortune approche.", "effet": "Un éclat de lune de plus par ennemi."},
	"anneau": {"nom": "Anneau de lune", "genre": "charme", "desc": "Trouvé au fond d'un vieux coffre.", "effet": "+10 en magie, qui revient plus vite."},
	"plume": {"nom": "Plume d'elfe", "genre": "charme", "desc": "Ne pèse rien. Vraiment rien.", "effet": "Esquive plus longue, course plus rapide."},
	"marteau": {"nom": "Marteau de Dagna", "genre": "cle", "desc": "Le manche est usé juste à la taille de sa main.", "effet": "À porter à Dagna, à Aubeclaire."},
	"piment": {"nom": "Piment-braise", "genre": "matiere", "desc": "Le givre fond tout autour. Ne pas se frotter les yeux.", "effet": "Sert à Mirza, à Braseval, et à la forge."},
	"potee": {"nom": "Potée de Mirza", "genre": "soin", "desc": "Elle fume encore. Elle fumera demain.", "effet": "Rend toute ta vie et toute ta magie."},
	"braise": {"nom": "Lame de braise", "genre": "arme", "desc": "L'acier d'Ambrine, le marteau de Dagna.", "effet": "Frappe 35 % plus fort les créatures de givre. Le troisième coup pose BRÛLANT.", "force": 24},
	"loupiote": {"nom": "Loupiote de Pépin", "genre": "charme", "desc": "Elle n'a explosé que deux fois.", "effet": "BRÛLANT brûle bien plus fort les ennemis."},
	"montre": {"nom": "Montre d'Ambrine", "genre": "charme", "desc": "Elle retarde de cinquante ans, et n'en a pas honte.", "effet": "La Ronde des Lumignons revient 35 % plus vite."},
	"lettre": {"nom": "Lettre d'Ambrine", "genre": "cle", "desc": "« À moi. À n'ouvrir qu'une fois. »", "effet": "À porter à Ambrine, dans l'Avant."},
	"glu": {"nom": "Lame de glu", "genre": "arme", "desc": "Une règle de relieur, trempée dans la marmite de Poisse.", "effet": "Le troisième coup pose COLLANT.", "force": 30},
	"caravane": {"nom": "Cape de caravanier", "genre": "tenue", "desc": "Ourlet a cousu les boutons au bon endroit. Presque tous.", "effet": "Tu reçois 18 % de dégâts en moins.", "vie": 60, "garde": 0.18},
	"caillou_zita": {"nom": "Caillou de Zita", "genre": "charme", "desc": "Le plus beau de l'étal. Elle ne voulait pas le vendre.", "effet": "COLLANT tient les ennemis trois secondes de plus."},
	"politesse": {"nom": "Broche de Grumo", "genre": "charme", "desc": "« Je vous en prie, après vous. »", "effet": "Tu gagnes 15 % d'expérience en plus."},
	"excuses": {"nom": "Excuses de Grumo", "genre": "cle", "desc": "Onze pages, très bien écrites.", "effet": "À porter à Orwen, à Sylverine."},
	"caillou": {"nom": "Caillou choisi", "genre": "cle", "desc": "Zita l'a lavé deux fois.", "effet": "À porter à Fenn, à Sylverine."},
	"pain": {"nom": "Pain de lune", "genre": "soin", "desc": "Il est creux. C'est le trou qui a du goût.", "effet": "Rend 60 % de ta vie et la moitié de ta magie."},
	"craie": {"nom": "Fleur de craie", "genre": "matiere", "desc": "Elle laisse un trait blanc sur les doigts, et sur les souvenirs.", "effet": "Sert à la forge, à Pomme et à Brume."},
	"lune": {"nom": "Lame de lune", "genre": "arme", "desc": "Dagna l'a trempée dans une nuit sans fêlure.", "effet": "Le troisième coup fait tomber une étoile sur l'ennemi le plus proche.", "force": 38},
	"lunin": {"nom": "Habit de recopieur", "genre": "tenue", "desc": "Tic a cousu le devant, Toc le derrière.", "effet": "Tu reçois 20 % de dégâts en moins.", "vie": 80, "garde": 0.20},
	"lunettes": {"nom": "Lunettes de Virgule", "genre": "charme", "desc": "On y voit surtout ce qu'on avait oublié.", "effet": "Un mot sur toi dure dix secondes de plus."},
	"perle": {"nom": "Éclat de nacre", "genre": "matiere", "desc": "Un petit morceau de mer qui a oublié d'être mouillé.", "effet": "Nacre l'échange, Dagna la forge."},
	"maree": {"nom": "Lame des marées", "genre": "arme", "desc": "Elle a la forme de l'eau quand l'eau ne bouge plus.", "effet": "Le troisième coup pose FROID.", "force": 45},
	"marin": {"nom": "Vareuse de Port-Brume", "genre": "tenue", "desc": "Nacre jure qu'elle est à toi. Entièrement.", "effet": "Tu reçois 22 % de dégâts en moins.", "vie": 100, "garde": 0.22},
	"bouee_rouge": {"nom": "Bouée de Clapot", "genre": "charme", "desc": "Il n'en a plus besoin. Presque plus.", "effet": "Tomber à l'eau ne fait plus mal, et te rend de la magie."},
	"sifflet": {"nom": "Sifflet du capitaine", "genre": "charme", "desc": "Cinquante ans au fond de l'eau, et il sonne encore juste.", "effet": "Tes ennemis restent gelés bien plus longtemps."},
	"journal": {"nom": "Journal du phare", "genre": "cle", "desc": "Cinquante ans de brume, au jour le jour.", "effet": "À porter à Maître Virgule, sur la lune."},
	"sac_sel": {"nom": "Sac de sel", "genre": "cle", "desc": "La moitié d'un sac de sel, exactement.", "effet": "À porter à Dagna, à Aubeclaire."},
	"bouteille": {"nom": "Bouteille à la mer", "genre": "cle", "desc": "« Maman, je rentre bientôt. J'ai un ami. » L'écriture fait des taches.", "effet": "À lire avec Papi, ce soir."},
	"graine_craie": {"nom": "Graine de Brume", "genre": "charme", "desc": "Elle parle. Très bas.", "effet": "Hors des combats, ta vie revient doucement."},
	"aiguille": {"nom": "Aiguille du grand-père", "genre": "charme", "desc": "Le fil rouge n'a jamais cassé.", "effet": "Chaque combat commence avec l'unisson à moitié plein."},
	"miche": {"nom": "Miche pour Tilia", "genre": "cle", "desc": "Emballée dans une berceuse.", "effet": "À porter à Tilia, à Sylverine."},
	"souvenir": {"nom": "Carnet bleu", "genre": "cle", "desc": "Deux écritures de garçons. La seconde fait des taches.", "effet": "À porter à Mamie Ambrine, à Braseval."},
	"page": {"nom": "Page arrachée", "genre": "cle", "desc": "Une page du grand livre, encore blanche.", "effet": "Donne une page à écrire dans l'Évolution."}}
const PRISES := ["arme", "tenue", "charme"]
# recettes : lieu, ce qu'on donne (« eclats » : la monnaie), ce qu'on recoit
const RECETTES := {
	"forge": [{"id": "affuter"}, {"donne": "aube", "prix": {"minerai": 3, "encre": 4, "eclats": 5}, "unique": true}, {"donne": "sentinelle", "prix": {"coeur": 1, "minerai": 4, "masque": 3}, "unique": true}, {"donne": "plastron", "prix": {"coeur": 1, "minerai": 5, "masque": 4}, "unique": true}, {"donne": "seve", "prix": {"resine": 4, "minerai": 5, "coeur": 1}, "unique": true, "si": "recette_seve"}, {"donne": "glu", "prix": {"masque": 6, "minerai": 6, "coeur": 1, "eclats": 12}, "unique": true, "si": "b_fin"}, {"donne": "lune", "prix": {"craie": 5, "minerai": 8, "coeur": 2}, "unique": true, "si": "recette_lune"}, {"donne": "maree", "prix": {"perle": 6, "minerai": 10, "coeur": 2}, "unique": true, "si": "recette_maree"}, {"donne": "braise", "prix": {"minerai": 7, "piment": 3, "coeur": 1}, "unique": true, "si": "recette_braise"}],
	"nacre": [{"donne": "potee", "prix": {"perle": 1, "eclats": 2}}, {"donne": "encre_claire", "prix": {"perle": 1}}, {"donne": "coeur", "prix": {"perle": 4, "eclats": 8}}, {"donne": "minerai", "n": 2, "prix": {"perle": 2}}, {"donne": "eclats", "n": 3, "prix": {"perle": 1}}],
	"pomme": [{"donne": "pain", "prix": {"craie": 1}}, {"donne": "pain", "prix": {"eclats": 4}}, {"donne": "encre_claire", "prix": {"eclats": 3}}, {"donne": "coeur", "prix": {"craie": 4, "eclats": 8}}, {"donne": "eclats", "n": 2, "prix": {"craie": 1}}],
	"mirza": [{"donne": "potee", "prix": {"piment": 2, "eclats": 2}}, {"donne": "rosee", "prix": {"eclats": 3}}, {"donne": "encre_claire", "prix": {"eclats": 3}}, {"donne": "piment", "prix": {"eclats": 3}}, {"donne": "coeur", "prix": {"minerai": 6, "eclats": 8}}, {"donne": "eclats", "n": 2, "prix": {"minerai": 1}}],
	"tilia": [{"donne": "sirop", "prix": {"bolet": 2, "resine": 1}}, {"donne": "rosee", "prix": {"bolet": 1, "fleur": 1}}, {"donne": "encre_claire", "prix": {"bolet": 1, "encre": 1}}, {"donne": "resine", "prix": {"eclats": 5}}, {"donne": "eclats", "n": 2, "prix": {"bolet": 2}}],
	"auberge": [{"donne": "rosee", "prix": {"fleur": 2}}, {"donne": "encre_claire", "prix": {"fleur": 1, "encre": 2}}, {"donne": "tourte", "prix": {"fleur": 3, "eclats": 2}}],
	"pik": [{"donne": "rosee", "prix": {"eclats": 3}}, {"donne": "encre_claire", "prix": {"eclats": 4}}, {"donne": "minerai", "prix": {"eclats": 4}}, {"donne": "manteau", "prix": {"eclats": 12}, "unique": true}, {"donne": "grelot", "prix": {"eclats": 10}, "unique": true}, {"donne": "eclats", "n": 1, "prix": {"encre": 3}}, {"donne": "eclats", "n": 2, "prix": {"masque": 1}}]}
const LIEUX := {"nacre": ["LES TROUVAILLES DE NACRE", "Échanger"], "pomme": ["LE FOUR DE POMME", "Échanger"], "forge": ["LA FORGE DE DAGNA", "Fabriquer"], "auberge": ["LA CUISINE DE L'AUBERGE", "Cuisiner"], "pik": ["CHEZ PIK", "Échanger"], "mirza": ["LA MARMITE DE MIRZA", "Échanger"], "tilia": ["L'ÉCHOPPE DE TILIA", "Échanger"]}
# evolution : quatre chapitres de cinq pages. Une page demande la precedente.
const BRANCHES := [["LAME", "#ff6b4a"], ["ESSENCE", "#3fc4ff"], ["CŒUR", "#ffb52e"], ["LIENS", "#4fc98a"]]
const ARBRE := {
	"l1": {"b": 0, "l": 0, "nom": "Tranchant", "max": 3, "desc": "+6 % de force par rang."},
	"l2": {"b": 0, "l": 1, "nom": "Quatrième coup", "max": 1, "desc": "Un quatrième coup, tournant, au bout de l'enchaînement."},
	"l3": {"b": 0, "l": 2, "nom": "Riposte", "max": 1, "desc": "Après une esquive parfaite, ton prochain coup frappe deux fois plus fort."},
	"l4": {"b": 0, "l": 3, "nom": "Poids du bras", "max": 2, "desc": "Le coup lourd frappe 20 % plus fort par rang."},
	"l5": {"b": 0, "l": 4, "nom": "Soif d'encre", "max": 1, "desc": "Chaque ennemi vaincu te rend 6 points de vie."},
	"e1": {"b": 1, "l": 0, "nom": "Encrier profond", "max": 3, "desc": "+5 en magie par rang."},
	"e2": {"b": 1, "l": 1, "nom": "Résonance", "max": 1, "desc": "Les ennemis qui portent une Essence reçoivent 25 % de dégâts en plus, et la portent plus longtemps."},
	"e3": {"b": 1, "l": 2, "nom": "Double croissant", "max": 1, "desc": "Le Croissant d'aube se dédouble."},
	"e4": {"b": 1, "l": 3, "nom": "Souffle de lune", "max": 2, "desc": "Ta magie revient 60 % plus vite par rang."},
	"e5": {"b": 1, "l": 4, "nom": "Troisième sceau", "max": 1, "desc": "Tu tiens trois Essences posées à la fois, au lieu de deux."},
	"c1": {"b": 2, "l": 0, "nom": "Cœur vaillant", "max": 3, "desc": "+10 points de vie par rang."},
	"c2": {"b": 2, "l": 1, "nom": "Grande ronde", "max": 1, "desc": "La Ronde des Lumignons soigne moitié plus."},
	"c3": {"b": 2, "l": 2, "nom": "Ronde rapide", "max": 1, "desc": "Les Lumignons sont prêts en 15 secondes au lieu de 22."},
	"c4": {"b": 2, "l": 3, "nom": "Étincelles", "max": 2, "desc": "En combat, les Lumignons lancent des étincelles. Plus fortes au second rang."},
	"c5": {"b": 2, "l": 4, "nom": "Dernière lueur", "max": 1, "desc": "Un coup fatal te laisse debout avec 30 % de ta vie. Une fois toutes les deux minutes."},
	"n1": {"b": 3, "l": 0, "nom": "Flèches vives", "max": 3, "desc": "Les flèches de Nilwen frappent 20 % plus fort par rang."},
	"n2": {"b": 3, "l": 1, "nom": "Flèche-source", "max": 1, "desc": "Chaque flèche de Nilwen qui touche te rend 1 point de magie."},
	"n3": {"b": 3, "l": 2, "nom": "Tir jumeau", "max": 1, "desc": "Nilwen tire deux flèches à la suite."},
	"n4": {"b": 3, "l": 3, "nom": "Œil de Pik", "max": 1, "desc": "Les ennemis laissent plus souvent des matières."},
	"n5": {"b": 3, "l": 4, "nom": "Entraide", "max": 1, "desc": "Quand ta vie passe sous un quart, Nilwen t'en rend 30 %. Une fois toutes les 45 secondes."}}
# pierres de lune : nom, place, arrivee, et le fait qui les reveille dans une vieille partie
const PIERRES := {
	"seuil": {"nom": "Ruines du Seuil", "p": Vector3(-4.6, 0, 57.2), "a": Vector3(-4.6, 0, 53.8), "vieux": "c_prairie", "t": 0.7}, "prairie": {"nom": "Prairie des Encriers", "p": Vector3(11.2, 0, 35.0), "a": Vector3(8.9, 0, 35.4), "vieux": "c_prairie", "t": -1.3},
	"village": {"nom": "Aubeclaire", "p": Vector3(-6, 0, 3), "a": Vector3(-6, 0, 5.4), "vieux": "aubeclaire", "t": 0.0}, "clairiere": {"nom": "Clairière des gobelins", "p": Vector3(4.6, 0, -23.0), "a": Vector3(6.8, 0, -23.6), "vieux": "c_gobelins", "t": 1.2},
	"temple": {"nom": "Temple des Poids", "p": Vector3(7.0, 0, -43.8), "a": Vector3(9.4, 0, -44.2), "vieux": "porte", "t": 0.8}, "rive": {"nom": "Rive de la balance", "p": Vector3(4.6, 0, -76.6), "a": Vector3(6.8, 0, -76.8), "vieux": "c_canal", "t": 1.2}, "terrasse": {"nom": "Terrasse du gardien", "p": Vector3(16.6, 4, -95.4), "a": Vector3(14.4, 4, -95.0), "vieux": "sceau", "t": -1.0},
	"oree": {"nom": "Orée de Sylve", "p": Vector3(-62.0, 0, -0.6), "a": Vector3(-63.4, 0, 1.6), "vieux": "s_oree", "t": 0.2}, "sylverine": {"nom": "Sylverine", "p": Vector3(-136, 0, -7.0), "a": Vector3(-136, 0, -4.4), "vieux": "s_orwen", "t": 0.0}, "etang": {"nom": "Étang aux Lucioles", "p": Vector3(-79.5, 0, 30.5), "a": Vector3(-81.8, 0, 31.4), "vieux": "s_fin", "t": -1.0},
	"champ": {"nom": "Champ des Échos", "p": Vector3(-120.0, 0, 33.6), "a": Vector3(-121.2, 0, 35.8), "vieux": "s_fin", "t": 0.4}, "falaise": {"nom": "Falaise des nains", "p": Vector3(-99.5, 0, -50.0), "a": Vector3(-97.2, 0, -50.6), "vieux": "s_fin", "t": 1.2}, "arbre": {"nom": "Parvis de l'Arbre-Mère", "p": Vector3(-131.5, 0, -71.0), "a": Vector3(-133.6, 0, -70.2), "vieux": "s_fin", "t": -0.8},
	"braseval": {"nom": "Braseval", "p": Vector3(-567.5, 2.6, -4.5), "a": Vector3(-565.4, 2.6, -3.0), "vieux": "m_braseval", "t": 0.5},
	"lac": {"nom": "Lac de cristal", "p": Vector3(-608.5, 0, -20.5), "a": Vector3(-610.6, 0, -19.0), "vieux": "m_lac", "t": 1.0},
	"fourneau": {"nom": "Grand Fourneau", "p": Vector3(-757.6, 0, -6.0), "a": Vector3(-755.8, 0, -4.4), "vieux": "f_mamie", "t": 0.8},
	"bazar": {"nom": "Grand Bazar", "p": Vector3(116.4, 3, -4.6), "a": Vector3(118.4, 3, -6.0), "vieux": "b_vu", "t": 1.2}, "chariots": {"nom": "Cimetière des chariots", "p": Vector3(150.6, 2, -36.0), "a": Vector3(152.6, 2, -36.8), "vieux": "r_vu", "t": 0.9},
	"reserve": {"nom": "Grande Réserve", "p": Vector3(-902.4, 0, 5.4), "a": Vector3(-904.6, 0, 4.4), "vieux": "r_hall", "t": -0.9},
	"falaise_mer": {"nom": "Pied de la falaise", "p": Vector3(505.6, 1, 42.6), "a": Vector3(503.6, 1, 41.4), "vieux": "w_fin", "t": -1.2}, "port": {"nom": "Port-Brume", "p": Vector3(534.0, 1, 18.0), "a": Vector3(531.8, 1, 19.4), "vieux": "w_fin", "t": -1.0}, "ilots": {"nom": "Îlots des remous", "p": Vector3(550.0, 0.8, -35.6), "a": Vector3(547.8, 0.8, -34.6), "vieux": "w_fin", "t": -1.0}, "phare": {"nom": "Phare de Sel", "p": Vector3(595.6, 3, 17.6), "a": Vector3(593.6, 3, 18.4), "vieux": "w_fin", "t": -1.2}, "seuil_mer": {"nom": "Seuil englouti", "p": Vector3(577.6, 1, -56.4), "a": Vector3(579.8, 1, -56.0), "vieux": "w_fin", "t": 1.2},
	"mer": {"nom": "Mer du Silence", "p": Vector3(325.6, 0, 27.0), "a": Vector3(323.4, 0, 28.0), "vieux": "l_fin", "t": -1.2}, "croissant": {"nom": "Croissant", "p": Vector3(351.6, 2, 5.4), "a": Vector3(353.4, 2, 6.8), "vieux": "l_fin", "t": 0.6}, "rive_lune": {"nom": "Rive de la Fêlure", "p": Vector3(379.4, 3, -33.6), "a": Vector3(377.0, 3, -34.0), "vieux": "l_fin", "t": -1.2}, "parvis_lune": {"nom": "Parvis de la Bibliothèque", "p": Vector3(380.4, 3, -79.4), "a": Vector3(378.0, 3, -80.0), "vieux": "l_fin", "t": -1.0}}
# coffres : place, sens, eclats, contenu
const COFFRES := {"coffre31": [523.6, -18.4, 0.4, 20, [["perle", 3]]], "coffre32": [570.6, -10.6, -0.4, 25, [["page", 1], ["perle", 2]]], "coffre33": [607.8, -27.6, -2.2, 30, [["coeur", 2], ["page", 1]]], "coffre34": [497.0, 1.6, 1.2, 15, [["minerai", 5]]], "coffre1": [6.5, 62.5, 2.4, 3, [["rosee", 2]]], "coffre2": [20.5, -28.0, -1.4, 4, [["plume", 1]]], "coffre3": [5.2, -80.0, 1.4, 5, [["anneau", 1], ["page", 1]]],
	"coffre4": [-9.6, 39.2, 1.2, 8, [["minerai", 3]]], "coffre5": [-81.4, 52.6, 3.6, 8, [["sirop", 2]]], "coffre6": [-151.5, -6.5, 1.5, 5, [["resine", 1], ["rosee", 1]]], "coffre7": [-89.4, -69.0, -1.0, 12, [["coeur", 1], ["page", 1]]], "coffre8": [-411.8, 7.0, -2.4, 6, [["sirop", 1]]], "coffre9": [-398.6, -40.6, 0.8, 10, [["page", 1]]], "coffre10": [-147.4, -40.0, 1.6, 6, [["minerai", 2], ["resine", 1]]], "coffre11": [-566.0, -30.0, -0.24, 8, [["sirop", 2]]], "coffre12": [-618.0, -37.7, 0.0, 12, [["page", 1]]], "coffre13": [-555.0, 32.0, 2.0, 6, [["minerai", 3]]], "coffre14": [-779.8, -20.8, -2.2, 12, [["page", 1]]], "coffre15": [-727.6, 7.6, 2.4, 8, [["sirop", 2]]],
	"coffre16": [9.2, 70.4, -2.5, 15, [["page", 1], ["fleur", 4]]], "coffre17": [-79.4, -29.6, -0.7, 20, [["page", 1], ["resine", 4], ["coeur", 1]]], "coffre18": [-620.0, 3.2, PI, 25, [["page", 1], ["minerai", 5]]], "coffre19": [108.2, 14.4, -1.8, 20, [["page", 1], ["sirop", 2]]], "coffre20": [169.4, -40.6, -1.6, 14, [["resine", 3], ["masque", 2]]], "coffre22": [16.8, 41.9, -1.57, 25, [["page", 1], ["minerai", 6]]], "coffre23": [-126.5, 55.4, PI, 30, [["page", 1], ["coeur", 1], ["resine", 4]]], "coffre24": [405.0, -11.4, 0.4, 30, [["page", 1], ["pain", 2]]], "coffre25": [411.8, 9.6, -2.0, 25, [["coeur", 1], ["minerai", 6]]], "coffre26": [337.5, 35.0, 2.6, 15, [["craie", 3], ["pain", 1]]], "coffre27": [-1042.0, -29.0, 0.9, 25, [["page", 1], ["encre_claire", 2]]], "coffre28": [-1081.2, 4.2, 1.9, 20, [["pain", 2], ["masque", 4]]],
	"coffre21": [-936.0, -44.0, 0.0, 30, [["coeur", 1], ["page", 1]]]}
const FLEURS := [Vector2(-0.6, 67.2), Vector2(-3.4, 40.5), Vector2(6.0, 44.0), Vector2(-17.0, 14.5), Vector2(-20.0, -7.0), Vector2(6.0, 5.5), Vector2(2.6, -14.5), Vector2(20.5, -23.0), Vector2(4.4, -32.0), Vector2(-74.5, 11.0), Vector2(-105.5, -6.5), Vector2(-150.0, 6.5), Vector2(-134.0, 31.0), Vector2(-145.0, -72.0), Vector2(70.0, -15.0), Vector2(84.5, -3.0), Vector2(104.0, 20.6), Vector2(142.0, -18.0), Vector2(171.0, -49.0), Vector2(27.0, 3.4), Vector2(326.5, 36.0), Vector2(344.0, 6.0), Vector2(388.0, -4.0), Vector2(505.0, 45.6), Vector2(520.6, 25.6), Vector2(598.4, 9.0)]
const MINERAIS := [Vector2(-8.6, 63.5), Vector2(-3.6, 31.0), Vector2(-20.5, 1.5), Vector2(20.4, -32.6), Vector2(20.0, -75.0), Vector2(1.0, -106.0), Vector2(23.0, -116.0), Vector2(-100.5, -58.0), Vector2(-84.0, -51.5), Vector2(-133.0, -49.0), Vector2(-134.0, 45.0), Vector2(-151.0, -80.0), Vector2(-505.4, 38.0), Vector2(-583.0, -3.6), Vector2(-626.0, -2.2), Vector2(-608.5, -26.0), Vector2(97.0, -3.4), Vector2(86.6, 13.6), Vector2(149.6, -47.0), Vector2(174.6, -70.0), Vector2(313.4, 24.6), Vector2(405.0, 8.0), Vector2(380.4, -39.0), Vector2(336.6, -27.6), Vector2(494.0, 38.0), Vector2(497.6, -1.0), Vector2(549.4, -30.6), Vector2(594.6, -58.0)]
# regions de la carte : nom, x et z de depart, x et z de fin
const REGIONS := [["Ruines du Seuil", -29.0, 46.0, 58.0, 84.0], ["Prairie des Encriers", -29.0, 21.0, 58.0, 46.0], ["Aubeclaire", -29.0, -12.0, 58.0, 21.0], ["Clairière des gobelins", -29.0, -41.0, 58.0, -12.0], ["Temple des Poids", -29.0, -91.0, 58.0, -41.0], ["Terrasse du gardien", -29.0, -142.0, 58.0, -91.0],
	["Pont de Sylve", -57.0, -18.0, -29.0, 30.0], ["Orée de Sylve", -84.0, -28.0, -57.0, 19.0], ["Sous-bois", -113.0, -31.0, -84.0, 14.0], ["Sylverine", -162.0, -27.0, -113.0, 19.0], ["Étang aux Lucioles", -108.0, 14.0, -66.0, 64.0], ["Champ des Échos", -152.0, 19.0, -108.0, 64.0], ["Allée des Géants", -162.0, -61.0, -118.0, -27.0], ["L'Arbre-Mère", -162.0, -108.0, -115.0, -61.0], ["Falaise des nains", -115.0, -84.0, -70.0, -31.0], ["Cœur de l'Arbre-Mère", -468.0, -66.0, -372.0, 42.0],
	["Tunnel gelé", -532.0, 22.0, -496.0, 56.0], ["Galerie des wagonnets", -566.0, 8.0, -532.0, 48.0], ["Braseval", -596.0, -40.0, -544.0, 8.0], ["Lac de cristal", -660.0, -50.0, -596.0, 8.0], ["Grand Fourneau", -802.0, -66.0, -706.0, 42.0],
	["Défilé des Cordes", 58.0, -34.0, 76.0, -6.0], ["Halte des caravanes", 76.0, -28.0, 107.0, 6.0], ["Grand Bazar", 107.0, -32.0, 150.0, 12.0], ["Mare de glu", 80.0, 6.0, 114.0, 40.0], ["Cimetière des chariots", 145.0, -58.0, 178.0, -22.0], ["Parvis de la Réserve", 150.0, -92.0, 182.0, -58.0], ["Grande Réserve", -960.0, -104.0, -862.0, 56.0],
	["Pied de la falaise", 480.0, 30.0, 514.0, 64.0], ["Port-Brume", 512.0, 6.0, 554.0, 64.0], ["Grève aux épaves", 480.0, -20.0, 514.0, 14.0], ["Îlots des remous", 514.0, -52.0, 562.0, -2.0], ["Phare de Sel", 562.0, -4.0, 640.0, 64.0], ["Lande aux méduses", 594.0, -46.0, 640.0, -10.0], ["Seuil englouti", 562.0, -110.0, 606.0, -44.0], ["Temple des Marées", -1330.0, -110.0, -1160.0, 64.0],
	["Mer du Silence", 300.0, 8.0, 341.0, 60.0], ["Croissant", 341.0, -14.0, 378.0, 60.0], ["Plaine des Miroirs", 378.0, -30.0, 440.0, 60.0], ["Jardin de craie", 300.0, -50.0, 350.0, 8.0], ["Rive de la Fêlure", 350.0, -56.0, 440.0, -14.0], ["Parvis de la Bibliothèque", 340.0, -110.0, 410.0, -66.0], ["Bibliothèque de la lune", -1130.0, -104.0, -1010.0, 56.0]]
static func nom(id: String, n := 1) -> String: return ("éclat de lune" if n < 2 else "éclats de lune") if id == "eclats" else OBJETS[id].nom
static func region(p: Vector3) -> int: # la plus proche si on est entre deux
	var m := 1e9; var b := 0
	for i in REGIONS.size(): var r: Array = REGIONS[i]; var d := maxf(maxf(r[1] - p.x, p.x - r[3]), maxf(r[2] - p.z, p.z - r[4])); if d < m: m = d; b = i
	return b
