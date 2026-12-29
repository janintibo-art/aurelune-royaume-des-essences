# Aurelune, chapitre 4 : le Bazar des Noms perdus (version 0.6)

*Plan établi en lisant le code, sans rien lancer. Les coordonnées ont été comparées à `regions.gd`, `jeu.gd`, `mines.gd` et `butin.gd`. Les distances fines restent à régler en jeu.*

## 1. L'idée

Chez les gobelins, on ne dit pas « merci » mais « je te dois ». **Une dette est un lien.** L'Encre efface les noms du registre, donc les liens. COLLANT est le mot du chapitre, et le métier de Haru : relier.

**Le secret de Pik.** Il y a trois ans, un client sans visage lui a vendu de beaux masques. Il les a revendus à ses cousins, sans savoir. Il se croit coupable de tout.

## 2. Choix faits entre les trois projets

| Sujet | Décision |
|---|---|
| Donjon | **La Grande Réserve** : les gobelins y gardent les objets perdus, étiquetés |
| Gardien | **Le Commissaire-Priseur** |
| Grimper aux toiles | Retiré : nouveau mouvement, risqué en VR. Les taches d'ambre et l'ascenseur le remplacent |
| Règle de l'Encre | Une seule : *sans mot, une chose n'a pas de corps.* Ni limite de 12 s, ni jauge d'Oubli |
| Terrasse des Voiles, Dépotoir, raccourci | Retirés : la pierre de lune suffit |
| « Trois ennemis attaquent ensemble » | Faux : le code en autorise deux (`jetons < 2`). On garde deux |

## 3. Carte

### Région `bazar`, à l'est (place libre : la vallée s'arrête à x 58)

`x0 58, x1 200, z0 -104, z1 50`. Ces marges évitent de voir le bord du monde.

| Lieu | Cercle [x, z, rayon, y] |
|---|---|
| Défilé des Cordes | [66, -19, 7, 0] |
| Halte des caravanes | [88, -12, 13, 1] |
| Grand Bazar | [128, -10, 19, 3] |
| Mare de glu | [96, 22, 13, 0] |
| Perchoir (coffre) | [107, 14, 3, 2.8] |
| Cimetière des chariots | [160, -40, 13, 2] |
| Parvis de la Réserve | [166, -74, 11, 5] |

**Couloirs :**
- [62, -20, 84, -14, 3.2, 0, 1]
- [99, -12, 111, -11, 3.2, 1, 3]
- [90, 0, 94, 11, 3, 1, 0]
- [141, -23, 151, -31, 3, 3, 2]
- [161, -52, 165, -64, 3.4, 2, 5]

**Glu :** `["z", 25, 3, 84, 108]`.

**Côté vallée :** [20, -24.5, 40, -22, **2.6**, 0, 0] et [40, -22, 62, -20, 3.4, 0, 0]. Le premier est étroit exprès : le bouchon fait 5 m de large, comme dans le tunnel gelé. La corniche du coffre (24.8, -32) reste à 2 m environ : vérifier qu'on n'y monte pas par là.

### Donjon `reserve`, à l'ouest : `x0 -960, x1 -862, z0 -104, z1 56`

Il doit rester sous x -300 : c'est ce seuil qui donne des murs, une caméra et une lumière d'intérieur.

| Salle | Cercle |
|---|---|
| Entrée | [-910, 33, 7, 0] |
| Hall | [-910, 0, 12, 0] |
| La Pesée (est) | [-882, 2, 9, 0] |
| La Cheminée | [-884, -26, 8, 0], corniches [-877, -30, 2.6, 2.8] et [-884, -37.5, 4, 5.6] |
| Le Manège (ouest) | [-938, 2, 10, 0] |
| L'Arche brisée (facultative) | [-936, -26, 9, 0], trésor [-936, -42, 5, 0] |
| Le Commissaire | [-910, -70, 15.5, 0] |

**Couloirs :**
- Comptoir : [-910, 28, -910, 10, 4, 0, 0]
- Pesée : [-899, 1, -890, 2, 2.6, 0, 0]
- Manège : [-921, 1, -929, 2, 2.6, 0, 0]
- Cheminée : [-882, -6, -884, -19, 2.6, 0, 0]
- Arche : [-938, -7, -937, -18, 2.6, 0, 0], puis [-936, -34, -936, -38, 3, 0, 0]
- Trou d'encre : [-910, -10, -910, -50, 6, 0, 0]

**Fosses d'encre :**
- Comptoir : `["x", -910, 4, 20, 20]`
- Manège : `["rond", -938, 2, 5]`
- Trou d'encre : `["x", -910, 6, -38, -26]`
- Arche : à dessiner, 7 m de large

## 4. Étape 0 : le socle, sans rien de visible

1. **`Regions.de`** : `bazar` si x ≥ 58, `reserve` si x < -830.
2. **`Monde.zone` et `Monde.dallage`** : limiter leurs règles spéciales à x < 58. Sinon le Parvis tombe à y 0, et les Chariots sont pavés comme le temple.
3. **`Monde.hauteur`** quitte avant de creuser l'eau quand x < -300 : aucune fosse n'est possible en donjon. Y appliquer `fond()`. Prévoir une matière d'eau noire et une matière miel.
4. **`Monde.voir`** : distance propre au couple vallée et bazar (25 m au lieu de 70). Sinon le Bazar est dessiné depuis Aubeclaire.
5. **`m.ponts`** : `sylve.gd` remplace la liste entière. Ajouter nos ponts sans qu'elle les efface.
6. **Trois mondes** : 0 Aurelune, 1 l'Avant, 2 l'Encre. Environ 35 tests à relire dans `avant`, `jeu`, `hud`, `chose`, `camps`, `mines` et `sylve`. Chaque page reçoit un champ `w`. On passe toujours par Aurelune. `retour` et `cercle()` servent dès que `monde != 0`.
7. **Aiguillages** : `_histoire`, `objectif`, `but`, `_air` et `defaite` n'envoient que vers l'ouest. Ajouter l'est.
8. **Listes** : `Flore.NUS`, `Flore.semer`, `Ambiance.P`, `Butin.REGIONS`, `PIERRES`, `COFFRES`, `Hud.QUI`, portraits, petites tailles dans `marquer()`, et cartes de `carnet.gd` (rectangle et `feuille`). Nouveaux objets **à la fin** de `ORDRE`.
9. **Coups en l'air** : enchaîner des coups freine la chute de Haru (1,5 m/s), sans fin. Toutes les fosses risquent d'être franchies. Garder ce frein seulement si un ennemi est à portée.

**Robot `socle` :** toutes les anciennes parties passent. Il marche jusqu'à x 190 et contrôle la hauteur de chaque cercle.

## 5. COLLANT

**« La chose qui porte COLLANT s'attache à ce qui la touche, et le suit. »**

1. Contact à 0,35 m au plus : une chose prévue, ou une **tache d'ambre**. Jamais un mur ordinaire.
2. Un lien par sceau. Le meneur est fixe, ou bouge seul (rail, vapeur, manège, LÉGER). L'autre garde son décalage.
3. Le mot du meneur ne passe pas dans l'autre, mais les poids s'ajoutent : LÉGER 0, normal 1, LOURD 3.
4. Effacer COLLANT détache. Au-dessus d'une fosse, la chose revient à son départ en 2 s.
5. LOURD sur un membre : le bloc ne se pousse plus.
6. BRÛLANT sur un membre : la glu fond.
7. Haru ne colle jamais.

**Code :** `hote`, `decalage`, `prises` dans `chose.gd`. La position collée passe **avant** le `match genre`, sinon la caisse retombe sur `monde.sol`. `prises` est vide par défaut : les anciens donjons ne changent pas. `mettre()` et `_remettre()` vident `hote`.

**Refus :**
- Source, chaudière, tuyère, brasero, lampe : « Trop chaud, la glu coule. »
- Glace : « Ça glisse. »

**L'ascenseur.** Un rocher LÉGER monte de 4 m. Une caisse collée à lui monte avec Haru dessus.

**En combat.** Pieds collés 5 s : l'ennemi frappe et tire, mais n'avance plus et ne pivote plus. Inscrire la durée dans `ess_t`, sinon l'effet ne finit jamais.

| Clé | Nom | Effet |
|---|---|---|
| `collant+leger` | Grappe | attire 3 ennemis à moins de 5 m, tous sonnés ; force × 1 |
| `collant+lourd` | Ancre | sonné 4 s, bouclier brisé ; force × 1,2 |
| `collant+rebond` | Élastique | lui et son voisin se percutent ; force × 1,8 |
| `brulant+collant` | Caramel | flaque de 3 m, 5 s : lent et brûlé |

Piliers et capitaines : dégâts seuls. L'état « sonné » dure 1,6 s dans le code : lui donner une durée réglable. La page Commandes passe à deux colonnes, car dix réactions débordent.

## 6. L'Encre

**C'est l'Aurelune où Haru n'est jamais venu.** Rien n'est en ruine. Tout est gris, immobile, sans un nom écrit.

- **Règle :** une chose y est un fantôme qu'on traverse. N'importe quel mot lui donne un corps. COLLANT en donne aussi un à ce qui la touche directement, pas plus loin.
- **Histoire :** l'Avant garde ce qu'on y fait ; de l'Encre, on **rapporte** ce qui a été perdu.
- Pas de camps ni de voyage. Tomber ramène au bord.
- Un fantôme a un contour en pointillé, pas seulement une autre couleur.

| Page noire | Cercle [x, z, rayon] | Page posée en |
|---|---|---|
| Réserve | [-910, -32, 24] | passage forcé la première fois |
| Aubeclaire | [1, 6, 10] | 8, 2 |
| Sylverine | [-134, -1, 10] | -130.5, -8 |
| Braseval | [-570, -14, 11] | -575, -20.5 |

Les trois dernières s'ouvrent après le gardien. Chacune cache deux noms perdus : un visible, un derrière une petite énigme de fantômes.

## 7. Étapes jouables

### Étape 1 : la route et le Bazar

**L'étal vide.** Après `m_fin`, Pik a disparu. Une ardoise : « Servez-vous. Je vous fais confiance. » Elle ouvre sa boutique. Ses quêtes en cours attendent son retour.

**La croûte d'encre** en (30, -23.2) : BRÛLANT l'ouvre.

**La porte** en (64, -19.5). Grumo laisse passer Haru, pas Pik, caché derrière un tonneau. Haru se porte garant : première dette au registre.

**Le Bazar :** mât central et registre en (128, -10), pierre de lune en (122, -2). Il a trois états : éteint, à moitié rallumé, en fête.

- **Mère Babiole**, doyenne, tient le registre. Elle a oublié le nom de son mari.
- **Grumo**, ancien capitaine masqué, énorme et très poli.
- **Poisse** fait de la colle. Il y a toujours quelque chose de collé sur elle.
- **Ourlet**, tailleur myope : « Je n'habille pas les gens, je les révèle. »
- **Zita**, 8 ans, garde l'étal de Pik depuis trois ans et vend des cailloux « en attendant ».

**Robot `bazar` :** ardoise, croûte, porte, cinq dialogues, voyage, défaite à la Halte.

### Étape 2 : COLLANT et l'aveu

1. Haru lit COLLANT dans la marmite de Poisse et recolle la grande enseigne au mât.
2. **Mare de glu :** la caisse attend contre un wagonnet, sur l'autre rive. COLLANT sur la caisse, LÉGER sur le wagonnet : elle arrive. On la détache, on la pousse, et on monte au Perchoir.
3. Pik avoue devant tous, puis descend seul dans la Réserve. Le Parvis s'ouvre.

**Robots `collant`, `mare`, `glu` (les quatre réactions, dans les deux sens).**

### Étape 3 : les combats, niveaux 11 à 15

- **Gluau** (11) : laisse des flaques lentes. COLLANT ne lui fait rien ; BRÛLANT le durcit, puis il se brise.
- **Faux-coffre** (12) : il respire. Il mord, puis s'essouffle.
- **Chapardeur** (12) : vole 3 éclats et fuit. Le coller rend tout, avec un bonus. S'il s'échappe, les éclats reviennent à la prochaine rencontre.

| Camp | Centre | Groupe |
|---|---|---|
| Halte | 88, -12 | gobelin, garde, archer (11) |
| Mare | 96, 17 | 2 gluaux, chapardeur (12) |
| Chariots | 160, -40 | 2 faux-coffres, chaman, archer (14) |
| Parvis | 166, -72 | capitaine, garde, chaman (15) |

Faille d'encre à la Halte, niveau 12.

**Robot `caravane` :** chaque camp gagné, éclats rendus, aucun ennemi dans la glu.

### Étape 4 : la Réserve, première moitié

Trois étiquettes ouvrent la grille du fond, en (-910, -13). Une cloche « Remettre en place » dans chaque salle.

**Le Comptoir.** Une fosse, un rail, un wagonnet, une caisse, une dalle derrière une grille. *Solution :* COLLANT sur la caisse, LÉGER sur le wagonnet, puis effacer COLLANT au bout. La caisse tombe sur la dalle, le pont sort.

**La Pesée (LOURD).** Il faut un poids de 4. Le plateau ne reçoit qu'une caisse, et il y en a deux. *Solution :* accoler A et B, COLLANT sur B, pousser jusqu'à ce que A soit sur le plateau, puis LOURD sur A. *Piège juste :* LOURD trop tôt bloque tout.

**Le Manège (REBOND).** Des étagères tournent au-dessus de la fosse. Une bouche crache des graines, un gong se cache derrière un pilier. *Solution :* COLLANT sur l'étagère, REBOND sur la caisse. Au bon angle, elle renvoie la graine. `_renvoyer` vérifie déjà la vue vers le gong.

**La Cheminée (BRÛLANT).** Une marche fixe de 1,4 m mène à la corniche basse. *Solution :* BRÛLANT sur la source encagée lève la caisse, COLLANT la fixe à l'ambre. Son dessus est à 4,2 m : on saute à 5,6 m. *À coder :* une vapeur qui lève la caisse, mais pas Haru.

**L'Arche brisée (facultative, l'Avant).** Dans l'Avant, elle vient de casser. COLLANT sur le socle, puis LÉGER sur le morceau : le vent le pousse, un axe à la fois. Au contact, elle est réparée pour toujours. *À coder :* la « vieille caisse » est unique dans le code. En faire un genre réutilisable.

**Robots `comptoir`, `pesee`, `manege`, `cheminee`, `arche`,** et **`fraude`** pour la section 9.

### Étape 5 : le Trou d'encre et le Commissaire

**Le Trou d'encre.** Haru bascule malgré lui. Trois dalles fantômes A, B, C, de 6,6 m, en z -25.2, -32 et -38.8. Près de l'entrée, une caisse fantôme sur une plaque tient la porte du fond ouverte. *Solution :* un mot sur la caisse, COLLANT sur B : tout existe ensemble. De l'autre côté, Haru revient en Aurelune, et un pont reste pour toujours.

**Le Commissaire-Priseur :** colosse de masques, environ 2 200 points de vie, à régler.

1. **« Une fois ! »** Son marteau vise un cercle. COLLANT sur la dalle : il reste pris, son coffre s'ouvre 7 s.
2. **« Deux fois ! »** Il lance des caisses. Une caisse REBOND les renvoie ; trois touches brisent l'armure.
3. **« Adjugé ! »** La salle devient grise (lumière seule, sans changer `monde`) et il se dédouble en trois. Le vrai porte le nom de Zita, écrit et lisible. COLLANT le cloue, et Pik mise tout pour racheter ce nom : la garde tombe.

Les caisses reviennent toujours. Une aide apparaît après deux défaites.

**Robots `trou`, `commissaire` (victoire, défaite, reprise).**

### Étape 6 : l'Encre choisie, la fête, les retours

- Trois pages noires, six noms, scènes du Pik d'encre et du Sans-Nom.
- Fête des dettes : Dagna et Mamie Ambrine y marchandent avec Babiole. Aucune ne cède : « Enfin quelqu'un. »
- Deux corniches dans les anciennes régions, atteintes par l'ascenseur : Prairie [16.5, 41.5, 3.2, 4] et Champ des Échos [-119, 51.5, 3.2, 7]. Un coffre chacune.
- **Récompenses :** Lame de glu (force 30, le troisième coup pose COLLANT), Cape de caravanier (+60 vie, 18 % de garde), charme de Zita.
- Lune : fente à 0,35 après la fête.

**Robots `noms`, `dettes`, `retours`, `fete`.**

## 8. Dialogues clés

**La glu**
- POISSE : Touche pas, ça col... Trop tard.
- HARU : Chez mon grand-père, ça sentait pareil. Il disait : la colle, ce n'est pas pour empêcher de partir.
- NILWEN : C'est pour quoi, alors ?
- HARU : Pour que ça tienne quand on tourne la page.

**L'aveu**
- PIK : C'est moi. Les masques. Je les ai vendus. Trois sous pièce, un prix d'ami.
- BABIOLE : Et tu es parti sans rien dire.
- PIK : Je ne savais pas quoi écrire dans le registre. Ça ne tenait pas sur la ligne.
- ZITA : Moi, j'ai gardé ta place. Tu me dois trois ans.

**L'enchère**
- LE COMMISSAIRE : Un nom d'enfant, peu servi ! Qui dit mieux ?
- PIK : Moi. Ma boutique, mon grelot, mes deux chaussettes. Tout.

**Le Pik d'encre**, seul devant un étal vide
- PIK D'ENCRE : Rien à vendre. Je garde la place.
- HARU : Pour qui ?
- PIK D'ENCRE : Pour quand on m'invitera.
- HARU : Viens à Aubeclaire, Pik. Il y a de la place. *(la phrase exacte du chapitre 1)*

**Le Sans-Nom**, assis, à la taille de Haru
- ??? : Ici, j'ai gagné. Plus rien ne se perd.
- HARU : Et vous êtes content ?
- ??? : Je ne sais plus à qui le dire.

**La fête**
- BABIOLE : Efface pas ta dette, Pik. Paie un peu. Reviens demain.

**L'accroche.** Dans le registre recollé : « Client : (effacé). Pris : cent masques. Doit : un nom. Adresse : la lune. » Dessous, le tampon de l'atelier du grand-père.
- ??? : Demande-lui, à lui, qui a arraché ma page.

### Quêtes (types existants ; une seule condition chacune)

| Quête | Type | Contenu | Prix |
|---|---|---|---|
| Pardon, signé Grumo | livrer | des excuses à Orwen : « Il écrit mieux que Pik. » | broche de Grumo |
| Sur mesure | apporter | 4 éclats de masque à Ourlet, pour des boutons | Cape de caravanier |
| Les enseignes muettes | compter `ens_` | les 6 noms ; le dernier est celui du mari de Babiole | page, 20 éclats |
| Le club des petits | livrer | un caillou de Zita pour Fenn | charme de Zita |
| La nuit des chamans | tuer | 5 chamans | matières |

Vérifier que la page Quêtes du carnet défile : elle a déjà débordé.

## 9. Tricheries à essayer

| Tricherie | Réponse |
|---|---|
| Poser un mot à travers un mur (`chercher_cible` ne vérifie pas la vue) | `actif` seulement dans la salle de Haru |
| Franchir une fosse en frappant en l'air | étape 0, point 9 |
| Sauter plus haut (1,85 m ; 2,43 m avec le trèfle ; 5,35 m sur REBOND) | corniches à 2,8 m d'écart ; aucune caisse libre à la Cheminée |
| Renvoyer la graine à l'épée | trajectoire hors d'atteinte, au-dessus de la fosse |
| Troisième sceau | accepté : c'est une récompense |
| Caisse brûlée ou coincée | retour en 5 s (déjà fait), et la cloche |

## 10. À fabriquer

**Modèles :**
- *Personnes :* Babiole, Grumo, Poisse, Ourlet, Zita, gobelin léger
- *Monstres :* gluau, faux-coffre, Commissaire et son marteau
- *Bazar :* mât et registre, 3 étals, toile, enseigne, chariot, marmite, croûte d'encre, porte
- *Donjon :* étagère, manège, étiquette, tache d'ambre, plateau, arche en deux morceaux, dalle, page noire
- *Objets :* lame, cape

**Musiques :** `m_bazar`, `m_reserve`, `m_encre`.

**Bruits :** coller, décoller, glu, foule, marteau, « adjugé », manège, coffre qui mord, fantôme qui prend corps.

## 11. Risques

1. **Trop de gobelins sur Quest 2.** Un gobelin fait 32 700 triangles, Pik 30 900. Habitants nommés : 15 000 au plus. Figurants : 5 000 au plus, sans contour. Six figurants visibles au maximum. Cible : **400 000 au pire point**, mesurés place du Bazar et au Parvis.
2. **Le troisième monde casse l'Avant.** Rejouer toutes les parties de l'Avant avant d'ajouter du contenu.
3. **Objets collés qui tremblent.** Calculer le meneur d'abord, et essayer aussi à 60 images par seconde.
4. **VR.** Bascule en fondu, sans mouvement de vue. Haru ne monte jamais sur le manège. L'ascenseur monte lentement.
5. **Vieilles parties.** Une partie de la 0.5 déjà après `m_fin` doit recevoir l'étal vide sans perdre de quête.

**À couper en premier :** l'Arche, le faux-coffre, la Nuit des chamans. **À ne pas couper :** l'aveu, la Pesée, le Trou d'encre, le Pik d'encre.