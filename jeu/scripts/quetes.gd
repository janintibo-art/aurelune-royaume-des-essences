class_name Quetes extends Node
# Les demandes des habitants. Une quete se prend en parlant a quelqu'un, se suit dans le carnet, et se rend a la bonne personne.
const L := {
	"colis": {"titre": "Le colis de Pik", "de": "pik", "a": "orwen", "si": "sceau", "type": "livrer", "quoi": "colis", "n": 1, "xp": 50, "prix": [["eclats", 8]], "ou": Vector3(-121.5, 3, -4.5),
		"texte": "Pik veut envoyer un colis à Orwen, le guetteur de Sylverine. Un gobelin qui offre un cadeau à un elfe : ça ne s'est jamais vu.", "but": "Porter le colis à Orwen, à l'entrée de Sylverine",
		"dire": [["pik", "Dis, tu vas chez les elfes ? J'ai un colis pour leur guetteur, Orwen. Un cadeau."], ["haru", "Il t'aime bien ?"], ["pik", "Il m'a couru après avec un arc. Deux fois. Justement. Il faut bien que quelqu'un commence."]],
		"fin": [["orwen", "Un colis... d'un gobelin ? Reculez, ça va exploser."], ["orwen", "Une écharpe. Il a tricoté une écharpe. Avec mon nom, mal écrit."], ["haru", "Il dit que quelqu'un doit bien commencer."], ["orwen", "...Dis-lui que j'ai eu froid tout l'hiver. Il comprendra."]]},
	"ambre": {"titre": "L'ambre qui chante", "de": "dagna", "a": "dagna", "si": "sceau", "type": "apporter", "quoi": "resine", "n": 3, "xp": 60, "prix": [["minerai", 3]], "ou": Vector3(-99, 1.5, -13), "fait": "recette_seve",
		"texte": "Dagna rêve de forger une lame qui plie sans casser. Il lui faut de l'ambre de Sylve, qui pousse au pied des grands arbres. Les souchards en laissent aussi.", "but": "Rapporter 3 ambres de Sylve à Dagna",
		"dire": [["dagna", "Ma grand-mère parlait d'une lame qui plie et ne casse jamais. Elle disait : il y faut de l'ambre d'elfe."], ["dagna", "Trois ambres de Sylve, petit. Et si la forêt demande, tu ne me connais pas."]],
		"fin": [["dagna", "Écoute ça... Il chante quand on le chauffe ! Mamie, tu avais raison."], ["dagna", "Je peux te forger la Lame de sève, maintenant. Reviens avec de quoi faire."]]},
	"cerf_volant": {"titre": "Le cerf-volant de Fenn", "de": "fenn", "a": "fenn", "si": "s_elowen", "type": "apporter", "quoi": "cerf_volant", "n": 1, "xp": 80, "prix": [["trefle", 1]], "ou": Vector3(-139.5, 6, 47),
		"texte": "Le cerf-volant de Fenn s'est posé sur un rocher trop haut, au champ des Échos. Il y a une vieille souche juste à côté...", "but": "Retrouver le cerf-volant, au champ des Échos",
		"dire": [["fenn", "Tu viens de l'autre côté de la lune ? C'est VRAI ? Tu as déjà vu un train ?"], ["fenn", "Moi j'ai un cerf-volant. Enfin, j'avais. Il s'est posé tout en haut d'un rocher, au champ des Échos, au sud."], ["haru", "Je vais voir ce que je peux faire."], ["fenn", "Promis ? Les grands disent toujours ça."]],
		"fin": [["fenn", "MON CERF-VOLANT ! Tu l'as eu ! Tu as VOLÉ ?"], ["haru", "Rebondi, plutôt."], ["fenn", "Tiens. C'est mon trèfle porte-bonheur. Il fait sauter plus haut, je te jure. Toi, tu tiens tes promesses."]]},
	"soupe": {"titre": "La soupe aux lucioles", "de": "tilia", "a": "tilia", "si": "s_elowen", "type": "apporter", "quoi": "bolet", "n": 4, "xp": 60, "prix": [["sirop", 2], ["eclats", 6]], "ou": Vector3(-88, 0, 34),
		"texte": "Tilia prépare la soupe qui aide les enfants de Sylverine à dormir sans lumière. Il lui manque des bolets-lucioles : il en pousse près de l'étang et dans les sous-bois.", "but": "Rapporter 4 bolets-lucioles à Tilia",
		"dire": [["tilia", "Depuis que l'Arbre-Mère s'endort, les petits ont peur du noir. Alors je fais une soupe qui brille dans le ventre."], ["tilia", "Il m'en faut quatre, des bolets-lucioles. Près de l'étang, ça pousse comme des ragots."]],
		"fin": [["tilia", "Oh, les beaux ! Attends... goûte."], ["haru", "...Mes doigts brillent."], ["tilia", "Ça passe en une heure. Ou deux. Tiens, prends mon sirop de sève, tu l'as mérité."]]},
	"patrouille": {"titre": "La ronde du guetteur", "de": "orwen", "a": "orwen", "si": "s_elowen", "type": "tuer", "quoi": "bogue", "n": 6, "xp": 90, "prix": [["broche", 1]], "ou": Vector3(-99, 1.5, -13),
		"texte": "Orwen garde l'entrée de Sylverine seul, jour et nuit. S'il y avait moins de bogues sur la route, il pourrait dormir. Un peu.", "but": "Vaincre 6 bogues dans la forêt",
		"dire": [["orwen", "Tu te bats, paraît-il. Bien. Les bogues d'encre roulent jusqu'à la porte, la nuit."], ["orwen", "Six de moins, et je dormirai peut-être. Évite leur charge : après, elles restent sur le dos."]],
		"fin": [["orwen", "Six. J'ai compté depuis la branche."], ["haru", "Tu nous regardais ? Tu aurais pu aider !"], ["orwen", "Je regardais ma sœur. Elle rit, avec toi. Elle ne riait plus. Prends cette broche, elle a gardé notre père."]]},
	"marteau": {"titre": "Le marteau de Dagna", "de": "torvald", "a": "dagna", "si": "m_torvald", "type": "livrer", "quoi": "marteau", "n": 1, "xp": 110, "prix": [["minerai", 3], ["eclats", 10]], "ou": Vector3(-11.5, 0, -1.5), "fait": "recette_braise",
		"texte": "Torvald garde depuis vingt ans le marteau que Dagna a laissé en partant. Il dit qu'il l'encombre. Il l'a pourtant ciré chaque dimanche.", "but": "Rapporter son marteau à Dagna, à Aubeclaire",
		"dire": [["torvald", "Tu viens de la part de Dagna, hein. Je reconnais son feu dans ta main."], ["torvald", "Elle est partie sans se retourner. Et sans son marteau. Vingt ans qu'il m'encombre."], ["nilwen", "Il est bien brillant, pour un encombrement."], ["torvald", "...Porte-le-lui. Et ne dis pas que je l'ai ciré."]],
		"fin": [["dagna", "Ça... Où as-tu trouvé ça ?"], ["haru", "Torvald te le rend. Il ne l'a pas du tout ciré."], ["dagna", "Il l'a ciré. Le vieil imbécile."], ["dagna", "Je croyais qu'ils m'en voulaient tous. Donne. Avec celui-là, je peux forger la lame de Mamie. La vraie."]]},
	"potee": {"titre": "La dernière soupe chaude", "de": "mirza", "a": "mirza", "si": "m_torvald", "type": "apporter", "quoi": "piment", "n": 4, "xp": 100, "prix": [["potee", 2], ["eclats", 8]], "ou": Vector3(-620, 0, -16),
		"texte": "La marmite de Mirza est le dernier plat chaud de Braseval. Sans piments-braises, elle gèlera avant demain. Il en pousse là où la roche est restée tiède.", "but": "Rapporter 4 piments-braises à Mirza",
		"dire": [["mirza", "Entrez, entrez ! Fermez bien derr... ah, c'est vrai. Il n'y a plus de porte. On l'a brûlée mardi."], ["mirza", "Ma marmite, c'est la dernière chose chaude du village. Tout le monde vient y tremper son pain. Ou ses doigts."], ["mirza", "Quatre piments-braises, et elle tient la semaine. Il en pousse dans la galerie, et autour du lac."]],
		"fin": [["mirza", "Oh, les beaux piquants ! Reculez-vous un peu."], ["haru", "La marmite vient de... rugir ?"], ["mirza", "C'est qu'elle est contente. Tenez, deux portions. Une pour le voyage, une pour le courage."]]},
	"lampes": {"titre": "Les lampes de Pépin", "de": "pepin", "a": "pepin", "si": "m_braseval", "type": "compter", "quoi": "lampe_", "n": 5, "xp": 120, "prix": [["loupiote", 1]], "ou": Vector3(-556, 2.6, 7),
		"texte": "Pépin a peur du noir. Alors il a planté cinq lampes de son invention dans les mines. Elles se sont toutes éteintes, sauf une, qui a explosé.", "but": "Rallumer les 5 lampes de Pépin, dans les mines",
		"dire": [["pepin", "Chut. Tu n'as rien vu. Je n'ai pas peur du noir, je le SURVEILLE."], ["haru", "Moi, à ton âge, je dormais avec une veilleuse en forme de lapin."], ["pepin", "...C'est quoi, un lapin ? Ça éclaire bien ?"], ["pepin", "J'ai mis cinq lampes dans les mines, pour que personne ne se perde. Elles sont éteintes. Tu veux bien ?"]],
		"fin": [["pepin", "Toutes les cinq ! On voit jusqu'au tunnel ! On voit même les coins !"], ["haru", "Et dans les coins, il y a quoi ?"], ["pepin", "Rien ! Il n'y avait rien du tout ! Tiens, c'est ma plus belle. Ne la secoue pas."]]},
	"wagons": {"titre": "Les six wagonnets perdus", "de": "torvald", "a": "torvald", "si": "recette_braise", "type": "compter", "quoi": "wag_", "n": 6, "xp": 170, "prix": [["page", 1], ["eclats", 20]], "ou": Vector3(-620, 0, -16),
		"texte": "La nuit du grand gel, six wagonnets roulaient encore. Torvald connaît chacun par son nom. L'un d'eux est sorti jusque dans la forêt.", "but": "Dégeler les 6 wagonnets perdus",
		"dire": [["torvald", "Elle a gardé le marteau ? ...Bien. Bien."], ["torvald", "Il me manque six wagonnets, depuis cette nuit-là. Mireille, Tonton, la Grosse, Petit-Pois, Gérard, et l'autre."], ["haru", "L'autre ?"], ["torvald", "On ne parle pas de l'autre. Il est parti jusque dans la forêt. Dégèle-les-moi."]],
		"fin": [["torvald", "Six. Même l'autre."], ["torvald", "Je les ai poussés toute ma vie, tu sais. On finit par s'attacher à ce qu'on pousse."], ["nilwen", "Vous pleurez ?"], ["torvald", "C'est le dégel. Prends cette page, elle était coincée sous Gérard."]]},
	"lettre": {"titre": "Une lettre pour hier", "de": "mamie", "a": "ambrine", "si": "m_fin", "type": "livrer", "quoi": "lettre", "n": 1, "xp": 200, "prix": [["montre", 1], ["page", 1]], "ou": Vector3(-750, 0, 0),
		"texte": "Mamie Ambrine a écrit une lettre à celle qu'elle était à dix-neuf ans. Il n'y a qu'un facteur au monde pour ça.", "but": "Porter la lettre à la jeune Ambrine, dans l'Avant du Grand Fourneau",
		"dire": [["mamie", "Tu retournes là-bas, des fois ? Dans mon avant ?"], ["haru", "Ça m'arrive."], ["mamie", "Alors porte-lui ça. C'est une lettre pour moi. Je n'ai jamais su recevoir un conseil, sauf quand il venait de moi."], ["nilwen", "Qu'est-ce qu'il y a dedans ?"], ["mamie", "La recette de la soupe. Et deux ou trois choses que j'aurais voulu dire plus tôt."]],
		"fin": [["ambrine", "Une lettre ? C'est mon écriture. En plus tremblé."], ["ambrine", "« Dis à la petite que tu es fière d'elle. Dis-le-lui tôt. Dis-le souvent. Et mets moins de sel. »"], ["haru", "..."], ["ambrine", "Je n'ai pas encore de petite. Mais je vais m'entraîner. Haru, tu tiens très bien ton épée. Voilà."], ["ambrine", "Prends ma montre. Elle avance. Avec toi, elle saura peut-être où aller."]]},
	"lumignons": {"titre": "Les Lumignons perdus", "de": "elowen", "a": "elowen", "si": "s_elowen", "type": "compter", "quoi": "lum_", "n": 6, "xp": 150, "prix": [["page", 1], ["eclats", 15]], "ou": Vector3(-136, 3, -4),
		"texte": "Six Lumignons se sont perdus quand la lune s'est fêlée. On les entend tinter, dans la forêt comme dans la vallée d'Aubeclaire. Certains se sont réfugiés très haut.", "but": "Retrouver les 6 Lumignons perdus, en Sylve et à Aubeclaire",
		"dire": [["elowen", "Tes trois Lumignons sont inquiets. Ils avaient six frères."], ["elowen", "La nuit de la fêlure, ils se sont enfuis. Trois ici, trois dans ta vallée. Tends l'oreille : ils tintent."]],
		"fin": [["elowen", "Tous les neuf... Je n'espérais plus entendre ce bruit."], ["elowen", "Une page blanche, Relieur. Elle attendait que quelqu'un prenne le temps."]]},
	"pardon": {"titre": "Pardon, signé Grumo", "de": "grumo", "a": "orwen", "si": "b_enseigne", "type": "livrer", "quoi": "excuses", "n": 1, "xp": 160, "prix": [["politesse", 1]], "ou": Vector3(-121.5, 3, -4.5),
		"texte": "Du temps de son masque, Grumo a mené trois raids contre Sylverine. Il a écrit des excuses. Onze pages. Il n'ose pas les porter lui-même.", "but": "Porter les excuses de Grumo à Orwen, à Sylverine",
		"dire": [["grumo", "Pardonnez-moi de vous déranger. J'aimerais demander pardon, justement."], ["grumo", "Au guetteur des elfes. Je lui ai crié dessus, trois fois. Il paraît que j'avais une hache."], ["haru", "Tu veux que je lui dise quoi ?"], ["grumo", "Tout est écrit. J'ai fait un brouillon. Et un brouillon du brouillon."]],
		"fin": [["orwen", "Un gobelin m'écrit. Encore un."], ["orwen", "« ...et je regrette infiniment la fenêtre. » Il écrit mieux que Pik."], ["haru", "Tu lui réponds ?"], ["orwen", "Dis-lui que la fenêtre fermait mal. Et rends-lui ceci, il l'avait perdu chez nous. Non, garde-le. Il dira que c'est trop."]]},
	"mesure": {"titre": "Sur mesure", "de": "ourlet", "a": "ourlet", "si": "b_enseigne", "type": "apporter", "quoi": "masque", "n": 4, "xp": 160, "prix": [["caravane", 1]], "ou": Vector3(160, 2, -40),
		"texte": "Ourlet veut couper une cape de caravanier pour Haru. Il lui manque des boutons, et il a une idée : les éclats de masque brillent bien, une fois polis.", "but": "Rapporter 4 éclats de masque à Ourlet",
		"dire": [["ourlet", "Ne bougez plus ! Épaules de voyageur, bras de relieur, et... vous avez trois jambes ?"], ["haru", "C'est mon épée."], ["ourlet", "Elle vous va très bien. Je vais vous révéler une cape. Il me faut quatre éclats de masque, pour les boutons."], ["nilwen", "Des masques d'encre, en boutons ?"], ["ourlet", "On ne jette pas ce qui a fait du mal, mademoiselle. On le recoud à l'endroit."]],
		"fin": [["ourlet", "Voilà ! Tournez-vous. De l'autre côté. Ah, vous étiez déjà tourné."], ["haru", "Elle est magnifique."], ["ourlet", "Je sais. Je ne la vois pas, mais je l'entends tomber. Un beau vêtement, ça tombe juste."]]},
	"enseignes": {"titre": "Les enseignes muettes", "de": "babiole", "a": "babiole", "si": "b_fin", "type": "compter", "quoi": "ens_", "n": 6, "xp": 320, "prix": [["page", 1], ["eclats", 30]], "ou": Vector3(8, 0, 2),
		"texte": "Six noms ne sont pas rentrés : ils sont restés dans l'Encre. On y passe près des pages noires, à Aubeclaire, à Sylverine et à Braseval.", "but": "Relever les 6 noms perdus, dans l'Encre",
		"dire": [["babiole", "Les noms sont revenus. Presque tous. Il reste six enseignes muettes, au Bazar."], ["babiole", "L'une d'elles est à moi. Enfin, à lui. Quarante ans de mariage, et je l'appelle « dis donc »."], ["nilwen", "Des pages noires sont sorties de terre. À Aubeclaire, chez nous, et chez les nains."], ["haru", "On ira. On vous les ramènera tous."]],
		"fin": [["babiole", "Fripon le ferblantier. Ronflard. Câline, Bigorneau, Moustique... Et celui-là ?"], ["haru", "Il sentait la violette."], ["babiole", "...Anselme."], ["babiole", "Anselme. Il mettait de la violette dans ses poches, pour que je le retrouve dans la foule."], ["babiole", "Tu m'as rendu quarante ans, petit. Je ne sais pas comment ça s'écrit, une dette pareille."]]},
	"club": {"titre": "Le club des petits", "de": "zita", "a": "fenn", "si": "b_fin", "type": "livrer", "quoi": "caillou", "n": 1, "xp": 180, "prix": [["caillou_zita", 1]], "ou": Vector3(-136, 3, 2),
		"texte": "Zita a huit ans et n'a jamais quitté le Bazar. Elle a entendu parler d'un petit elfe qui fait voler des oiseaux de papier. Elle lui envoie un caillou.", "but": "Porter le caillou de Zita à Fenn, à Sylverine",
		"dire": [["zita", "Pik dit qu'il y a un elfe de mon âge. Il a quel âge, mon âge, chez les elfes ?"], ["nilwen", "Fenn ? Cent douze ans."], ["zita", "Ah oui. Comme moi, quoi. Tu lui donnes ça ? C'est mon deuxième plus beau."]],
		"fin": [["fenn", "C'est un caillou."], ["fenn", "C'est un caillou QUI VIENT DE CHEZ LES GOBELINS ! Il a une fossette ! Elle s'appelle comment ?"], ["haru", "Zita."], ["fenn", "Dis-lui qu'on fait un club. Elle est présidente. Moi aussi. Tiens, elle avait caché l'autre dans ta sacoche : il est pour toi."]]},
	"chamans": {"titre": "La nuit des chamans", "de": "poisse", "a": "poisse", "si": "b_enseigne", "type": "tuer", "quoi": "chaman", "n": 5, "xp": 200, "prix": [["coeur", 1], ["minerai", 5]], "ou": Vector3(160, 2, -40),
		"texte": "La nuit, des chamans masqués viennent voler la colle de Poisse pour rafistoler leurs masques. Elle en a assez de dormir sur sa marmite.", "but": "Vaincre 5 chamans masqués",
		"dire": [["poisse", "Ils viennent la nuit. Les chamans. Ils me prennent ma colle pour réparer leurs masques !"], ["poisse", "J'ai essayé de dormir sur la marmite. J'y suis restée deux jours."], ["haru", "Pour la garder ?"], ["poisse", "Non. Collée."]],
		"fin": [["poisse", "Cinq ! Je vais pouvoir dormir dans un lit. Avec des draps qui se décollent."], ["poisse", "Tiens, c'était au fond de la marmite. Gratte un peu, c'est du bon."]]},
	"pain": {"titre": "La miche et la berceuse", "de": "pomme", "a": "tilia", "si": "l_village", "type": "livrer", "quoi": "miche", "n": 1, "xp": 260, "prix": [["pain", 3], ["eclats", 25]], "ou": Vector3(-136, 3, 2),
		"texte": "Pomme cuit chaque nuit quatre cents pains pour un village de cinq personnes. Elle aimerait que quelqu'un d'en bas y goûte, une fois.", "but": "Porter la miche de Pomme à Tilia, à Sylverine",
		"dire": [["pomme", "En bas, les gens dorment, non ? Moi je cuis, eux ils dorment, c'est une équipe, mais ils ne le savent pas !"], ["nilwen", "Tilia fait une soupe pour aider les petits à dormir."], ["pomme", "Une COLLÈGUE ! Portez-lui ça ! C'est encore chaud ! Enfin, ça le sera encore demain, c'est de la lune !"]],
		"fin": [["tilia", "Du pain. Qui vient d'où ?"], ["haru", "De là-haut."], ["tilia", "...Il est creux."], ["haru", "Il paraît que c'est le trou qui a du goût."], ["tilia", "Ma mère me chantait une boulangère qui cuit la lune. Je croyais que c'était pour me faire taire. Tiens. Et dis-lui que je lui garde un bol."]]},
	"craies": {"titre": "Les fleurs qui écrivent", "de": "brume", "a": "brume", "si": "l_village", "type": "apporter", "quoi": "craie", "n": 5, "xp": 260, "prix": [["graine_craie", 1]], "ou": Vector3(328, 1, -22), "fait": "q_brume",
		"texte": "Brume ne parle qu'à ses fleurs de craie. Les Ratures en ont arraché la moitié. Elle ne demande rien. Les fleurs, si.", "but": "Rapporter 5 fleurs de craie à Brume",
		"dire": [["brume", "...Elles disent que tu marches doucement."], ["haru", "Je ne pèse pas grand-chose, ici."], ["brume", "Elles disent que des traits noirs sont venus. Que leurs sœurs sont tombées un peu partout. Elles disent : cinq."], ["nilwen", "Et toi, tu dis quoi ?"], ["brume", "...S'il te plaît."]],
		"fin": [["brume", "Elles sont toutes là. Elles se racontent la route."], ["haru", "Qu'est-ce qu'elles disent de moi ?"], ["brume", "Que tu as les mains froides, et que ce n'est pas grave."], ["brume", "Garde celle-ci. Le soir, elle te parlera. Tu n'es pas obligé de répondre. Moi, je le fais."]]},
	"ratures": {"titre": "Ce qui commence et ce qui finit", "de": "tic", "a": "toc", "si": "miroir", "type": "tuer", "quoi": "rature", "n": 6, "xp": 320, "prix": [["lunin", 1]], "ou": Vector3(328, 1, -22), "fait": "recette_lune",
		"texte": "Tic écrit le début des mots, Toc la fin. Depuis que les Ratures rôdent, quelqu'un barre le milieu.", "but": "Vaincre 6 Ratures sur la lune",
		"dire": [["tic", "On a un problème de..."], ["toc", "...ratures."], ["tic", "Elles arrivent la nuit, elles barrent tout, et..."], ["toc", "...il faut recommencer. Sept fois."], ["haru", "Combien il y en a ?"], ["tic", "Si..."], ["toc", "...x."]],
		"fin": [["toc", "...et voilà !"], ["tic", "Tu as commencé par la fin."], ["toc", "C'est parce que c'est fini."], ["haru", "Six Ratures. Elles ne barreront plus rien."], ["tic", "On t'a cousu un..."], ["toc", "...habit. Et on a noté ça pour ta forgeronne : de la craie, de l'acier, une nuit entière."]]},
	"livres": {"titre": "Les livres en retard", "de": "virgule", "a": "virgule", "si": "l_virgule", "type": "compter", "quoi": "ret_", "n": 6, "xp": 420, "prix": [["lunettes", 1], ["page", 1]], "ou": Vector3(0, 0, 0),
		"texte": "Six livres de la Bibliothèque ont été empruntés il y a cinquante ans. Maître Virgule n'est pas fâché. Il a seulement calculé l'amende : elle dépasse le prix d'Aurelune.", "but": "Retrouver les 6 livres en retard : le Seuil, Aubeclaire, Sylverine, Braseval, le Bazar, et tout en haut du Jardin de craie",
		"dire": [["virgule", "Six livres. Empruntés un mardi. En bas. Je ne suis pas fâché."], ["haru", "Il y a longtemps ?"], ["virgule", "Cinquante ans. L'amende s'élève à... voyons... un royaume et demi."], ["nilwen", "Qui les a pris ?"], ["virgule", "Les deux garçons. Ils voulaient en laisser un peu partout, pour que les gens lèvent la tête. ...Tiens. Je me souviens de ça."]],
		"fin": [["virgule", "Un, deux... six. Et celui-ci a une tache de confiture."], ["haru", "Pour l'amende..."], ["virgule", "Quelle amende ? Ils sont revenus. On ne met pas à l'amende ce qui revient."], ["virgule", "Prenez mes lunettes. Je vois très bien ce que je voulais voir."]]},
	"souvenir": {"titre": "Le garçon à l'aiguille", "de": "sorel", "a": "mamie", "si": "l_fin", "type": "livrer", "quoi": "souvenir", "n": 1, "xp": 600, "prix": [["aiguille", 1], ["page", 1]], "ou": Vector3(-570, 2, -14),
		"texte": "Il y a cinquante ans, deux garçons sont descendus à Braseval recoudre le grand soufflet du Fourneau. Sorel a gardé leur carnet. Il se demande si quelqu'un s'en souvient.", "but": "Porter le carnet bleu à Mamie Ambrine",
		"dire": [["sorel", "On est descendus, une fois. Chez les nains. Leur grand soufflet était déchiré, et lui, il savait coudre."], ["haru", "Mon grand-père a recousu un soufflet de forge ?"], ["sorel", "Il y avait une fille, là-bas. Elle criait tout le temps. Je crois qu'il l'aimait bien. Tu lui donnerais notre carnet ?"], ["nilwen", "Une fille qui crie, à Braseval, il y a cinquante ans..."], ["haru", "Oh non."]],
		"fin": [["mamie", "Ce carnet. Cette tache. C'est ma confiture."], ["mamie", "Deux gamins. Un tout blanc, un tout maladroit. Il m'a recousu le soufflet avec du fil rouge. Du ROUGE."], ["haru", "Il a tenu ?"], ["mamie", "Cinquante ans. Il a oublié son aiguille en partant. Je l'ai gardée, pour la lui jeter à la figure."], ["mamie", "...Donne-la-lui doucement. Enfin non. Garde-la, toi. Tu couds mieux ta vie que lui la sienne."]]},
	"casiers": {"titre": "Cinq casiers et deux pieds", "de": "clapot", "a": "clapot", "si": "w_bouee", "type": "compter", "quoi": "cas_", "n": 5, "xp": 420, "prix": [["bouee_rouge", 1]], "ou": Vector3(568, 0.6, 20), "fait": "q_clapot",
		"texte": "Les casiers de Clapot ont dérivé jusqu'aux îlots. Il irait bien les chercher lui-même. Il a juste besoin de quelqu'un qui y aille à sa place.", "but": "Retrouver les 5 casiers de Clapot, sur la grève et les îlots",
		"dire": [["clapot", "J'ai perdu mes casiers. Cinq. Ils sont partis tout seuls, sur l'eau."], ["haru", "Tu ne vas pas les chercher ?"], ["clapot", "Si si. J'y vais. Demain. C'est que... l'eau, elle est haute jusqu'à là."], ["nilwen", "Ça, c'est ton menton, Clapot."], ["clapot", "Oui ben, j'y tiens."]],
		"fin": [["clapot", "Un, deux... cinq ! Tu as marché sur l'eau pour de vrai ?"], ["haru", "Sur de la glace. J'avais un peu peur."], ["clapot", "Toi ? Avec une épée ?"], ["haru", "L'épée ne sait pas nager non plus."], ["clapot", "...Alors on peut avoir peur, et y aller quand même ?"], ["nilwen", "Je crois même que c'est dans cet ordre-là."], ["clapot", "Tiens. Ma bouée. Je vais essayer sans. Un pied. Tu regardes, hein ?"]]},
	"nacres": {"titre": "La moitié de tout", "de": "nacre", "a": "nacre", "si": "w_port", "type": "apporter", "quoi": "perle", "n": 6, "xp": 420, "prix": [["marin", 1]], "ou": Vector3(524, 1, 12),
		"texte": "Nacre veut décorer le ponton pour le retour des bateaux. Il lui faut de la nacre. Beaucoup. Et elle promet de n'en garder que la moitié.", "but": "Rapporter 6 éclats de nacre à Nacre",
		"dire": [["nacre", "Six éclats de nacre. Je les colle sur le ponton, ça brille la nuit, et les bateaux retrouvent la maison."], ["haru", "Quels bateaux ?"], ["nacre", "Ceux qui vont revenir. On ne prépare pas la table quand les gens sont déjà assis."]],
		"fin": [["nacre", "Six. Normalement, j'en rends trois."], ["haru", "Garde tout."], ["nacre", "Tout ? On ne m'a jamais dit ça. Je ne sais pas quelle tête faire."], ["nacre", "Attends. J'ai une vareuse. Elle était dans un coffre, au fond, avec une étiquette : « pour celui qui ne comptera pas ». Je croyais que c'était une erreur."]]},
	"sel_dagna": {"titre": "Une pincée de mer", "de": "nacre", "a": "dagna", "si": "w_bouee", "type": "livrer", "quoi": "sac_sel", "n": 1, "xp": 320, "prix": [["potee", 2], ["minerai", 5]], "ou": Vector3(-11.5, 0, -1.5),
		"texte": "Dagna voulait du sel de mer. Nacre en a. Elle en envoie même la moitié d'un sac, ce qui, chez elle, est une déclaration.", "but": "Porter le sac de sel à Dagna, à Aubeclaire",
		"dire": [["haru", "Tu n'aurais pas du sel ? C'est pour une forgeronne."], ["nacre", "Du sel, pour une forge ?"], ["haru", "Pour la soupe, je crois."], ["nacre", "La moitié d'un sac. Et dites-lui que je veux la recette. En entier, la recette."]],
		"fin": [["dagna", "Du sel de mer. Du vrai."], ["dagna", "Mon père en gardait une pincée dans un dé à coudre. Il disait : quand la mer reviendra, on salera la soupe comme avant."], ["haru", "Elle est revenue."], ["dagna", "...J'ai une poussière dans l'œil. C'est la forge. Assieds-toi, petit, tu vas goûter ce que c'est, une soupe."]]},
	"harpons": {"titre": "Ceux qui tirent dans la brume", "de": "sel", "a": "sel", "si": "w_phare", "type": "tuer", "quoi": "harponneur", "n": 6, "xp": 520, "prix": [["eclats", 40], ["coeur", 1]], "ou": Vector3(506, 0.6, -4), "fait": "recette_maree",
		"texte": "Des gobelins se sont noyés dans l'encre, au large. Ils harponnent tout ce qui a une lanterne. Sel aimerait que les bateaux rentrent entiers.", "but": "Vaincre 6 Harponneurs",
		"dire": [["sel", "Visibilité : bonne. Trop bonne. Je vois les Harponneurs, maintenant."], ["sel", "Ils visent les lanternes. Le premier bateau qui rentre, il rentre avec un trou."], ["haru", "Combien ?"], ["sel", "J'en ai noté six. Quand ils lancent, roulez de côté : ils tombent sur le nez. J'ai observé. J'ai eu le temps."]],
		"fin": [["sel", "Harponneurs : zéro. Je l'ai écrit en grand."], ["sel", "Un plongeur m'a laissé ça, avant la brume. Un dessin de lame. « La forme de l'eau quand elle s'arrête. » Votre forgeronne saura lire."]]},
	"journal": {"titre": "Cinquante ans de brume", "de": "sel", "a": "virgule", "si": "w_fin", "type": "livrer", "quoi": "journal", "n": 1, "xp": 640, "prix": [["page", 1], ["eclats", 30]], "ou": Vector3(356, 2, 8),
		"texte": "Sel a noté le temps de chaque jour pendant cinquante ans. Maître Virgule, là-haut, a oublié ces cinquante ans-là. L'un a ce qui manque à l'autre.", "but": "Porter le journal du phare à Maître Virgule, sur la lune",
		"dire": [["sel", "Dix-huit mille deux cent soixante jours. « Brume. » J'ai écrit « brume » dix-huit mille deux cent soixante fois."], ["nilwen", "Il y a un vieux savant, sur la lune. Il a perdu ses souvenirs de ces années-là."], ["sel", "Je peux lui dire le temps qu'il faisait. Ce n'est pas grand-chose."], ["haru", "Je crois que ça lui plaira beaucoup."]],
		"fin": [["virgule", "« Brume. Brume. Brume, avec un peu de vent. »"], ["haru", "Ce n'est pas très varié."], ["virgule", "Jeune homme, il me manquait dix-huit mille jours. Je croyais qu'ils étaient vides. Et quelqu'un était là, à chacun. Quelqu'un regardait."], ["virgule", "« Ce matin, j'ai cru voir la lune. » ...Moi aussi, mon ami. Moi aussi, j'ai cru te voir."]]}}
static func finie_ou(id: String) -> int: return int(Etat.quetes.get(id, {}).get("e", 0))
var jeu; var suivie := ""; var marques := {}
func etat(id: String) -> int: return int(Etat.quetes.get(id, {}).get("e", 0))   # 0 : pas prise, 1 : en cours, 2 : finie
func nombre(id: String) -> int:
	var q: Dictionary = L[id]; if q.type == "tuer": return mini(q.n, int(Etat.quetes.get(id, {}).get("n", 0)))
	return mini(q.n, Etat.a(q.quoi)) if q.type != "compter" else mini(q.n, _compte(q.quoi))
func _compte(d: String) -> int:
	var n := 0
	for k: String in Etat.faits: if k.begins_with(d): n += 1
	return n
func prete(id: String) -> bool: return etat(id) == 1 and nombre(id) >= int(L[id].n)
func offerte(id: String) -> bool: return etat(id) == 0 and Etat.fait(L[id].si) and (L[id].de != "pik" or Etat.fait("pik_vu"))
func remettre() -> void: suivie = str(Etat.quetes.get("suivie", "")); if suivie != "" and etat(suivie) != 1: suivie = ""
func suivre(id: String) -> void: suivie = "" if suivie == id else id; Etat.quetes["suivie"] = suivie
func ou() -> String: var q: Dictionary = L[suivie]; return ("%s : reviens voir %s" % [q.titre, Hud.QUI[q.a][0]]) if prete(suivie) and q.type != "livrer" else ("%s (%d sur %d)" % [q.but, nombre(suivie), q.n] if q.n > 1 else q.but)
func but() -> Vector3:
	if suivie == "enseignes" and not prete(suivie): return jeu.encre.page_suivante()
	if suivie == "casiers" and not prete(suivie): return jeu.cote.casier_suivant()
	if suivie == "nacres" and not prete(suivie): return jeu.cote.nacre_suivante()
	if suivie == "livres" and not prete(suivie): return jeu.lune.livre_suivant()
	var q: Dictionary = L[suivie]; return jeu.pnj[q.a].global_position if prete(suivie) or q.type == "livrer" else q.ou
func tue(genre: String) -> void:
	for id: String in L:
		if etat(id) == 1 and L[id].type == "tuer" and L[id].quoi == genre and nombre(id) < int(L[id].n): Etat.quetes[id].n = nombre(id) + 1; if prete(id): jeu.hud.toast("%s : c'est fait ! Retourne voir %s." % [L[id].titre, Hud.QUI[L[id].a][0]])
func parler(p: String) -> bool: # vrai si une quete a pris la parole
	for id: String in L:
		if L[id].a == p and prete(id): jeu.hud.dire(L[id].fin, _finir.bind(id)); return true
	for id: String in L:
		if L[id].de == p and offerte(id): jeu.hud.dire(L[id].dire, _prendre.bind(id)); return true
	return false
func _prendre(id: String) -> void:
	Etat.quetes[id] = {"e": 1, "n": 0}; if L[id].type == "livrer": Etat.ajouter(L[id].quoi, 1)
	suivie = id; Etat.quetes["suivie"] = id; Sons.jouer("quete", jeu.heros.global_position); jeu.hud.banniere("NOUVELLE QUÊTE"); jeu.hud.toast(L[id].titre + ". À retrouver dans ton carnet, page Quêtes."); jeu.garder()
func _finir(id: String) -> void:
	var q: Dictionary = L[id]; Etat.quetes[id].e = 2; if q.type in ["livrer", "apporter"]: Etat.ajouter(q.quoi, -int(q.n), false)
	if q.has("fait"): Etat.faire(q.fait)
	if suivie == id: suivie = ""; Etat.quetes["suivie"] = ""
	Sons.jouer("niveau", jeu.heros.global_position); Fx.onde(jeu, jeu.heros.global_position, 3.0, Color("#ffe08a"), 0.8); jeu.hud.banniere("QUÊTE ACCOMPLIE"); jeu.hud.toast(q.titre); for b: Array in q.prix: Etat.ajouter(b[0], b[1])
	jeu._xp(q.xp); jeu.pnj[q.a].jouer("joie"); get_tree().create_timer(2.2, false).timeout.connect(func() -> void: if is_instance_valid(jeu.pnj[q.a]): jeu.pnj[q.a].jouer("repos")); jeu.garder()
func marquer() -> void: # « ! » : on a quelque chose a te demander ; « ? » : on t'attend
	for p: String in jeu.pnj:
		var s := ""
		for id: String in L:
			if L[id].a == p and prete(id): s = "?"; break
			if L[id].de == p and offerte(id): s = "!"
		if s == "" and not marques.has(p): continue
		if not marques.has(p): var l := Label3D.new(); l.font_size = 150; l.pixel_size = 0.005; l.outline_size = 40; l.outline_modulate = Color(0.12, 0.07, 0.24); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; jeu.pnj[p].add_child(l); marques[p] = l
		marques[p].text = s; marques[p].modulate = Color("#ffd23a") if s == "!" else Color("#8ff6ff"); marques[p].position.y = (1.95 if not p in ["pik", "dagna", "fenn", "torvald", "mirza", "pepin", "mamie", "ambrine", "zita", "babiole", "poisse", "ourlet", "pomme", "virgule", "tic", "toc", "brume", "bouee", "nacre", "clapot", "sel"] else (1.65 if not p in ["virgule", "tic", "toc", "clapot"] else 1.42)) + 0.07 * sin(jeu.t * 3.0)
