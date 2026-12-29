# Aurelune, chapitre 6 : la Côte des Brumes (version 0.8)

## 1. L'idée

L'histoire est finie, la porte reste ouverte dans les deux sens : place à l'exploration. Une fois la lune refermée (`l_fin`), les marées reviennent. La mer remonte au pied de la falaise, au sud des Ruines du Seuil, et rapporte ce qu'elle avait gardé.

**Ce que dit le chapitre.** La mer ne vole rien, elle garde. Reste à oser redemander.

## 2. FROID, la sixième Essence

| Où | Effet |
|---|---|
| Un remous (tache claire qui tourne sur l'eau) | un glaçon pousse : on marche dessus, il fond quand le mot s'en va |
| Un remous emporté par le courant | le glaçon avance avec lui et transporte Haru |
| Une cascade | elle se fige : un mur de prises, ou un passage derrière |
| Un ennemi | gelé sur place, puis le premier coup lourd le brise (gros dégâts) |
| Une chose brûlante (source, brasero) | elle s'éteint |

Haru n'a que deux ou trois sceaux : traverser, c'est geler devant soi pendant que la glace fond derrière. BRÛLANT fait fondre un glaçon.

**Réactions.** FROID + BRÛLANT : Choc thermique (l'armure éclate). FROID + LOURD : Bris. FROID + LÉGER : Grêle. FROID + REBOND : Palet (il glisse et percute les autres). FROID + COLLANT : Banquise (les voisins gèlent aussi).

**Limites.** L'encre, la glu et la sève ne gèlent pas. FROID n'arrive qu'après l'histoire : les énigmes des chapitres 1 à 5 ne sont pas contournées.

## 3. La région `cote` : x 480 à 640, z -100 à 60

Comme chaque région a sa bande de x, on y descend par l'échelle de la falaise, avec un fondu. Elle a sa propre feuille de carte.

| Lieu | Cercle [x, z, rayon, y] |
|---|---|
| Le Pied de la falaise (arrivée) | [500, 40, 10, 1] |
| Port-Brume, village sur pilotis | [530, 22, 15, 1] |
| La Grève aux épaves (camp) | [506, -4, 11, 0.6] |
| Les îlots (à atteindre avec FROID) | trois cercles de 4 à 6 |
| Le Phare éteint | [592, 14, 9, 4] |
| Le Seuil englouti (entrée du temple) | [586, -60, 11, 1] |

**Les habitants, les Loutrins** : petit peuple de loutres, pêcheurs et plongeurs.
- **Capitaine Bouée**, vieille loutre qui n'a plus pris la mer depuis cinquante ans.
- **Nacre**, plongeuse, rapporte des trésors et en rend la moitié.
- **Clapot**, enfant qui a peur de l'eau et n'ose pas le dire.
- **Sel**, gardien du phare, note le temps qu'il fait, jamais celui qu'il a fait.

## 4. Monstres, niveaux 19 à 24

- **Bernicle** : coquille fermée, ne s'ouvre que pour frapper. LÉGER la retourne.
- **Voilette** : méduse qui flotte et électrise l'eau autour d'elle. FROID la fait tomber.
- **Harponneur** : gobelin noyé, tire Haru vers lui. Esquiver au bon moment lui arrache son harpon.

## 5. Le temple englouti `abysse` : une bande de x sous -1160

Trois cloches à faire sonner ouvrent la salle du fond. L'eau du temple monte et descend.
1. **La salle des Marées** : une vanne change le niveau. Les glaçons gèlent à la hauteur de l'eau : geler haut, vider, et la passerelle reste en l'air.
2. **La salle du Courant** : des remous emportés sur un circuit, à geler au bon moment.
3. **La salle des Vapeurs** : BRÛLANT et FROID ouvrent et ferment des jets, avec COLLANT pour fixer un glaçon.

**Le gardien, la Vieille Marée** : une tortue géante couverte de berniques. Elle n'est pas méchante, elle garde. Trois phases : figer les vagues, monter sur son dos, rendre les cloches.

## 6. Quêtes et retours

Cinq quêtes au village, et un passage FROID dans chaque ancienne région : la cascade de la vallée, l'étang de Sylve, le lac de cristal, le canal du Bazar.

## 7. À vérifier

Tomber à l'eau pendant qu'un glaçon fond ; quitter sur un îlot ; geler une chose déjà tenue par COLLANT ; niveau d'eau changé avec Haru dessous ; triangles sur Quest 2 (400 000 au pire).
