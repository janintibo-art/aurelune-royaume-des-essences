# Les vingt-sept Lumignons : un corps commun, un chapeau par famille, des couleurs et un detail a chacun.
# « forme1 » et « forme2 » sont des pieces a part : le jeu les montre quand le Lumignon grandit.
LUMIS = { # nom : (famille, chapeau, bas du chapeau, corps, bas du corps, lueur, regard, detail)
    'meche': ('b', '#ff8a4a', '#ffc257', '#fffbe6', '#ffd67a', '#fff2a0', 'rond', None), 'goutte': ('r', '#5cc4f0', '#a8e8ff', '#f2fbff', '#a9dcf5', '#d8f8ff', 'rond', 'joues'), 'brin': ('e', '#8a5a34', '#b98350', '#f4ffdc', '#b9e08a', '#c8ff7a', 'rond', 'feuille'),
    'petale': ('r', '#ff9ac4', '#ffd0e4', '#fff6fa', '#ffc4dc', '#ffe0f0', 'doux', 'fleur'), 'caillou': ('e', '#8d8698', '#6a6378', '#e8e2da', '#a89e98', '#ffe08a', 'fier', 'mousse'), 'plumeau': ('v', '#d8c8a8', '#f4ead0', '#f7f2ff', '#cfc0ea', '#e8dcff', 'rond', 'plume'),
    'escarbille': ('b', '#e8352c', '#ff9a3a', '#ffe9d0', '#ff9a5a', '#ffd23a', 'fier', 'dents'), 'mousse': ('e', '#4f9a48', '#86c85a', '#eef8d0', '#8fc86a', '#d0ff8a', 'dort', 'trefle'), 'murmure': ('v', '#4a5a9a', '#8a9ad8', '#eef0ff', '#a8b0e0', '#c0d0ff', 'doux', 'echarpe'),
    'tison': ('b', '#5a4a52', '#ff6a2a', '#f4d8c4', '#8a5a4a', '#ff8a2a', 'fier', 'marteau'), 'gresil': ('v', '#a8e4ff', '#e8fbff', '#ffffff', '#b8e4f8', '#d8f8ff', 'rond', 'glacons'), 'quartz': ('e', '#b48ae8', '#e0c8ff', '#f8f0ff', '#c4a8e8', '#e8d0ff', 'dort', 'cristal'),
    'petard': ('b', '#d8309a', '#ffd23a', '#fff4e0', '#ffb8d8', '#fff27a', 'fier', 'etoile'), 'sirop': ('r', '#c8762a', '#ffc24a', '#fff2d8', '#ffc86a', '#ffe49a', 'doux', 'joues'), 'carillon': ('v', '#ffcb52', '#fff0b0', '#fffbea', '#ffe08a', '#fff6c0', 'rond', 'cloches'),
    'comete': ('b', '#3a4ab8', '#8ad0ff', '#f0f6ff', '#9ab8f0', '#ffffff', 'fier', 'etoile'), 'roselune': ('r', '#d88ae0', '#f8c8f4', '#fff6ff', '#e4b4ec', '#ffe0ff', 'doux', 'fleur'), 'eclipse': ('v', '#2b1f4a', '#6a4aa8', '#d8d0ec', '#5a4a80', '#ffd76a', 'fier', 'lune'),
    'embrun': ('r', '#2aa8a0', '#9af0e0', '#f0fffa', '#8adcd0', '#d0fff4', 'rond', 'coquille'), 'bernique': ('e', '#d8a88a', '#fbe0c4', '#fff4e6', '#e0b898', '#ffe8c0', 'dort', 'algue'), 'luciole': ('b', '#f0483a', '#ffffff', '#fffbe0', '#ffe07a', '#ffff9a', 'rond', 'antennes'),
    'nimbe': ('r', '#ffffff', '#c8e0ff', '#ffffff', '#c8dcf8', '#eaf6ff', 'dort', 'nuages'), 'girouette': ('v', '#e8604a', '#ffd76a', '#fff8ea', '#ffc8a0', '#fff0b0', 'rond', 'helice'), 'foudrine': ('b', '#6a5ab8', '#ffe03a', '#f6f0ff', '#b0a0e0', '#ffff6a', 'fier', 'eclair'),
    'gommette': ('e', '#ff6a8a', '#ffd0d8', '#fffaf0', '#ffd8a8', '#fff0a0', 'doux', 'pastilles'), 'encrette': ('v', '#3a2f7a', '#7a6ae0', '#f0ecff', '#7a6ab8', '#b8a8ff', 'fier', 'tache'), 'esquisse': ('r', '#fbf6ea', '#cfc4d8', '#ffffff', '#e4dcec', '#ffe9a8', 'doux', 'crayon')}
FEU, NOIR, ROSE = '#ffb03a', '#3a2348', '#ffa08c'
def lm_chapeau(p, f, a, b, l):
    if f == 'b': # une flamme qui penche
        p.tour((0, .01, .425), [(.12, 0), (.158, .012), (.135, .06), (.10, .10)], a, bas=b, n=18); p.tube([(0, .01, .50), (.0, .02, .60), (.045, .03, .70), (.03, .03, .79)], [.112, .080, .040, .004], a, bas=b, n=14); p.tube([(-.06, .0, .49), (-.10, .01, .57), (-.075, .01, .64)], [.045, .030, .003], b, n=9, sub=3); p.boule((.03, .03, .80), .026, l, m='lueur', sub=2)
    elif f == 'r': # une goutte
        p.tour((0, .012, .415), [(.13, 0), (.156, .02), (.150, .07), (.112, .14), (.066, .20), (.028, .26), (.004, .31)], a, bas=b, n=20); p.boule((-.06, -.105, .50), (.022, .012, .034), '#ffffff', rot=(0, .4, 0), m='lueur', sub=2); p.boule((0, .012, .745), .030, l, m='lueur', sub=2)
    elif f == 'e': # une cupule de gland
        p.tour((0, .01, .415), [(.13, 0), (.172, .008), (.176, .035), (.160, .085), (.115, .135), (.05, .160), (.004, .165)], a, bas=b, n=20, bruit=.010, freq=14)
        for i in range(10): u = i * .628; p.boule((cos(u) * .160, .01 + sin(u) * .160, .455), (.026, .026, .020), b, sub=1)
        p.tube([(0, .01, .56), (.012, .01, .63), (.05, .01, .67)], [.020, .016, .018], a, n=8, sub=3); p.boule((.055, .01, .675), .024, l, m='lueur', sub=2)
    else: # une volute
        p.tour((0, .01, .42), [(.12, 0), (.154, .012), (.140, .06), (.105, .10)], a, bas=b, n=18); p.tube([(0, .01, .50), (0, .05, .60), (0, .15, .665), (0, .245, .62), (0, .235, .53), (0, .165, .535)], [.112, .088, .062, .042, .026, .010], a, bas=b, n=12, haut=(1, 0, 0)); p.boule((0, .165, .54), .026, l, m='lueur', sub=2)
def lm_yeux(p, r):
    for k in (-1, 1):
        if r == 'dort': p.tube([(k * .030, -.121, .368), (k * .052, -.126, .356), (k * .076, -.114, .368)], [.0065] * 3, NOIR, n=6, sub=3)
        else:
            p.boule((k * .052, -.116, .365), (.022, .012, .033) if r != 'fier' else (.024, .012, .026), NOIR, sub=2); p.boule((k * .052 - .006, -.127, .378), (.0075, .004, .0095), '#ffffff', m='lueur', sub=1)
            if r == 'fier': p.tube([(k * .028, -.124, .392), (k * .082, -.106, .408)], [.0075, .0065], NOIR, n=6, sub=1)
            if r == 'doux': p.tube([(k * .070, -.112, .372), (k * .093, -.098, .368)], [.005, .003], NOIR, n=5, sub=1)
        p.boule((k * .090, -.096, .328), (.024, .010, .014), ROSE, sub=1)
    if r == 'fier': p.tube([(-.022, -.127, .322), (.004, -.129, .316), (.026, -.125, .327)], [.0055] * 3, '#a8453a', n=6, sub=2)
    else: p.boule((0, -.126, .322), (.012, .006, .008), '#a8453a', sub=1)
def lm_etoile(p, c, r, col, m='toon'): [p.tube([c, (c[0] + sin(a) * r, c[1] - .004, c[2] + cos(a) * r)], [(r * .42, r * .22), (.002, .002)], col, n=6, sub=1, m=m) for a in (i * 1.2566 for i in range(5))]
def lm_detail(p, d, a, b, l):
    if d == 'joues': [p.boule((k * .100, -.082, .325), (.036, .020, .026), '#ff9aa8', sub=2) for k in (-1, 1)]
    elif d == 'feuille': p.tube([(.04, .01, .62), (.13, -.01, .70), (.22, -.02, .66)], [(.010, .006), (.052, .008), (.003, .003)], '#7ccf4a', bas='#4f9a48', n=8, haut=(0, 1, 0))
    elif d in ('fleur', 'trefle'):
        n, c, cc = (5, '#fff2f8', '#ffd24a') if d == 'fleur' else (3, '#7ccf4a', '#d0ff8a'); o = (.105, -.095, .485)
        for i in range(n): u = i * 6.283 / n; p.boule((o[0] + cos(u) * .034, o[1] - .012, o[2] + sin(u) * .034), (.027, .012, .027), c, sub=2)
        p.boule((o[0], o[1] - .024, o[2]), .015, cc, m='lueur', sub=1)
    elif d == 'mousse': [p.boule((x, y, z), (r, r, r * .5), '#6aa843', sub=2, bruit=.01, freq=20) for x, y, z, r in ((-.07, -.05, .545, .06), (.05, .06, .555, .055), (.09, -.06, .515, .04))]
    elif d == 'plume': p.tube([(.12, 0, .47), (.19, .02, .60), (.24, .06, .72)], [(.012, .006), (.045, .010), (.003, .003)], '#ffffff', bas=b, n=8, haut=(0, 1, 0))
    elif d == 'dents': [p.tube([(k * .016, -.126, .314), (k * .016, -.130, .298)], [.007, .002], '#ffffff', n=5, sub=1) for k in (-1, 1)]
    elif d == 'echarpe': p.tour((0, 0, .245), [(.080, 0), (.112, .012), (.112, .040), (.080, .052)], a, n=18); p.tube([(.06, -.09, .26), (.085, -.115, .19), (.075, -.12, .12)], [(.026, .009), (.028, .009), (.030, .008)], a, bas=b, n=8, haut=(0, 1, 0))
    elif d == 'marteau': p.tube([(-.17, -.05, .10), (-.17, -.05, .30)], [.010, .010], '#8a5638', n=7, sub=1); p.bloc((-.17, -.05, .31), (.12, .065, .065), '#8d98b8', biseau=.012, cuts=2)
    elif d == 'glacons': [p.tube([(cos(u) * .150, .01 + sin(u) * .150, .435), (cos(u) * .162, .01 + sin(u) * .162, .435 - h)], [.018, .002], '#e8fbff', n=6, sub=1, m='lueur') for u, h in ((-2.5, .07), (-2.0, .05), (-1.1, .05), (-.6, .075), (.4, .06), (2.6, .06), (1.5, .07))]
    elif d == 'cristal': [p.tube([(x, y, z), (x * 1.25, y, z + h * .6), (x * 1.32, y, z + h)], [r, r * .9, .002], '#d8b4ff', bas='#8a5ad0', n=5, sub=1, m='lueur') for x, y, z, h, r in ((.03, .02, .54, .18, .035), (-.07, .0, .53, .13, .028), (.10, .03, .51, .11, .024))]
    elif d == 'etoile': lm_etoile(p, (-.075, -.135, .485), .044, '#ffe27a', 'lueur')
    elif d == 'cloches':
        for k in (-1, 1): p.tour((k * .135, -.05, .355), [(.034, 0), (.030, .012), (.022, .036), (.008, .048)], '#ffd23a', bas='#e09a2a', n=12); p.boule((k * .135, -.05, .355), .012, '#a86a1a', sub=1)
    elif d == 'lune': p.tube([(-.105 + .040 * cos(u), -.098, .500 + .040 * sin(u)) for u in (.9, 1.7, 2.6, 3.6, 4.5, 5.3)], [.002, .012, .017, .017, .012, .002], '#ffd76a', n=7, sub=2, m='lueur', haut=(0, 1, 0))
    elif d == 'coquille':
        for i in range(5): u = -.7 + i * .35; p.tube([(.085, -.115, .455), (.085 + sin(u) * .062, -.108, .455 + cos(u) * .062)], [.006, .014], '#fff0e0', bas='#ff9a8a', n=6, sub=1)
    elif d == 'algue': [p.tube([(x, .0, .55), (x * 1.5, .0, .63), (x * 1.2, .02, .71)], [(.020, .006), (.024, .006), (.003, .003)], '#3f9a72', n=7, haut=(0, 1, 0)) for x in (-.05, .06)]
    elif d == 'antennes':
        for k in (-1, 1): p.tube([(k * .06, -.03, .50), (k * .13, -.06, .60), (k * .19, -.09, .64)], [.008, .007, .006], NOIR, n=6, sub=3); p.boule((k * .195, -.092, .645), .024, '#ffff9a', m='lueur', sub=2)
    elif d == 'nuages': [p.boule((cos(u) * .145, .01 + sin(u) * .145, .445), (.056, .056, .046), '#ffffff', bas='#d8e8ff', sub=2) for u in (i * .785 for i in range(8))]
    elif d == 'helice':
        for i in range(4): u = i * 1.571 + .4; p.tube([(0, .165, .545), (cos(u) * .06, .125, .545 + sin(u) * .06), (cos(u + .3) * .12, .12, .545 + sin(u + .3) * .12)], [(.012, .006), (.034, .006), (.020, .004)], '#ffd76a' if i % 2 else '#7fc4ff', n=7, sub=2, haut=(0, 1, 0))
    elif d == 'eclair': p.tube([(-.060, -.135, .540), (-.090, -.142, .495), (-.060, -.146, .493), (-.092, -.146, .440)], [(.004, .006), (.017, .008), (.017, .008), (.002, .002)], '#ffe03a', n=6, sub=1, m='lueur', haut=(0, 1, 0))
    elif d == 'pastilles': [p.boule((sin(u) * r, -cos(u) * r, z), (.026, .026, .026), c, sub=2) for u, r, z, c in ((-.5, .145, .485, '#7fc4ff'), (.45, .15, .475, '#ffd23a'), (1.3, .155, .47, '#7fe08a'), (-1.3, .155, .47, '#ffffff'), (0, .085, .555, '#7fe08a'))]
    elif d == 'tache': p.boule((.075, -.098, .400), (.040, .014, .034), '#3a2f7a', sub=2); p.boule((.112, -.078, .365), (.014, .010, .014), '#3a2f7a', sub=1); p.tube([(-.05, -.02, .11), (-.04, -.10, .115)], [.02, .01], '#3a2f7a', n=6, sub=1)
    elif d == 'crayon':
        for z in (.45, .50, .56): p.tube([(cos(u) * (.158 - (z - .45) * .55), .012 + sin(u) * (.158 - (z - .45) * .55), z + .008 * sin(u * 3)) for u in (i * .524 - 3.0 for i in range(12))], [.0045] * 12, '#8a7aa8', n=5, sub=1)
def lm_forme1(f, a, b, l): # niveau 8 : une collerette, et le signe de sa famille
    p = Piece('forme1'); p.tour((0, 0, .250), [(.07, 0), (.128, .004), (.134, .022), (.108, .038), (.07, .042)], a, bas=b, n=16); p.boule((0, -.128, .262), .022, l, m='lueur', sub=2)
    for k in (-1, 1):
        if f == 'b': p.tube([(k * .05, .09, .20), (k * .14, .15, .26), (k * .17, .16, .37)], [.042, .030, .003], a, bas='#ffd23a', n=9, sub=3)
        elif f == 'r': p.tube([(k * .17, 0, .30), (k * .185, 0, .34), (k * .188, 0, .375)], [.030, .020, .002], l, n=10, sub=3, m='lueur')
        elif f == 'e': p.boule((k * .125, .0, .255), (.060, .058, .034), b, bas=a, sub=2)
        else: p.tube([(k * .05, .08, .22), (k * .17, .13, .30), (k * .27, .12, .36)], [(.012, .008), (.052, .009), (.003, .003)], l, bas=b, n=8, sub=3, haut=(0, 1, 0))
    return p
def lm_forme2(f, a, b, l): # niveau 18 : un cercle de lumiere, et une parure
    p = Piece('forme2'); n = 20; p.tube([(cos(i * 2 * pi / n) * .27, .13, .40 + sin(i * 2 * pi / n) * .27) for i in range(n + 1)], [.011] * (n + 1), '#ffe27a', n=6, sub=1, m='lueur', haut=(0, 1, 0))
    for i in range(7):
        u = i * 2 * pi / 7 + pi / 2; c = (cos(u) * .27, .13, .40 + sin(u) * .27); e = (cos(u) * .37, .13, .40 + sin(u) * .37)
        if f == 'b': p.tube([c, ((c[0] + e[0]) / 2 + .012, .13, (c[2] + e[2]) / 2), e], [.026, .020, .002], '#ff7a2a', bas='#ffd23a', n=8, sub=2)
        elif f == 'r': p.boule(((c[0] + e[0]) / 2, .13, (c[2] + e[2]) / 2), (.028, .020, .028), l, m='lueur', sub=2)
        elif f == 'e': p.tube([c, ((c[0] + e[0]) / 2, .125, (c[2] + e[2]) / 2), e], [(.008, .006), (.034, .009), (.002, .002)], '#7ccf4a', bas='#4f9a48', n=7, sub=2, haut=(0, 1, 0))
        else: p.tube([c, (cos(u + .22) * .33, .13, .40 + sin(u + .22) * .33), (cos(u + .5) * .36, .13, .40 + sin(u + .5) * .36)], [(.018, .010), (.022, .008), (.002, .002)], b, bas=a, n=7, sub=2, haut=(0, 1, 0))
    for k in (-1, 0, 1): p.tube([(k * .07, -.118 + abs(k) * .018, .445), (k * .082, -.128 + abs(k) * .018, .50 + (.025 if k == 0 else 0))], [.018, .002], '#ffcb52', n=6, sub=1)
    p.boule((0, -.137, .452), .014, l, m='lueur', sub=1); return p
def lm_mel(c, d, k): return '#' + ''.join('%02x' % round(int(c[i:i + 2], 16) * (1 - k) + int(d[i:i + 2], 16) * k) for i in (1, 3, 5))
def lm(nom):
    f, a, b, c, c2, l, r, d = LUMIS[nom]; c, c2 = lm_mel(c, c2, .38), lm_mel(c2, a, .28)
    def fait():
        p = Piece(); p.boule((0, 0, .19), (.10, .09, .11), c, bas=c2, sub=3); p.boule((0, 0, .36), (.135, .125, .125), c, sub=3); lm_yeux(p, r)
        for k in (-1, 1): p.tube([(k * .09, 0, .22), (k * .16, -.02, .17)], [.026, .018], c, n=7, sub=2); p.boule((k * .045, -.01, .07), (.04, .055, .035), a, sub=2)
        lm_chapeau(p, f, a, b, l); lm_detail(p, d, a, b, l); return [p, lm_forme1(f, a, b, l), lm_forme2(f, a, b, l)]
    return fait
for _n in LUMIS: M['lumi_' + _n] = lm(_n)
@modele
def nid_lumi(): # un petit nid d'herbes et de pages, avec un lampion eteint
    p = Piece()
    for i in range(26): u = i * 2.39996; r = .36 + .10 * ((i * 7) % 5) / 5; z = .06 + .05 * (i % 4); p.tube([(cos(u) * r, sin(u) * r, z), (cos(u + .5) * (r + .04), sin(u + .5) * (r + .04), z + .05), (cos(u + 1.0) * r, sin(u + 1.0) * r, z + .02)], [.026, .030, .020], ('#c79a5c', '#a87a44', '#8fb85a', '#d9b878')[i % 4], n=6, sub=2)
    p.tour((0, 0, .02), [(.36, 0), (.34, .05), (.10, .06)], '#7a5a3a', n=18)
    for i in range(5): u = i * 1.257 + .3; p.bloc((cos(u) * .40, sin(u) * .40, .16), (.20, .13, .012), '#fbf0d2', bas='#e0cfa4', rot=(.5 * sin(u), -.5 * cos(u), u), biseau=.004, cuts=1)
    for u in (.9, 3.4): p.tube([(cos(u) * .46, sin(u) * .46, 0), (cos(u) * .50, sin(u) * .50, .20)], [.022, .018], '#fff4dc', n=7, sub=1); p.boule((cos(u) * .50, sin(u) * .50, .21), (.075, .075, .05), '#ff8a6a', bas='#ffd0b0', sub=2)
    return [p]
@modele
def lampe_lumi(): # le pied des petites lampes chantantes : la boule de verre est posee par le jeu
    p = Piece(); p.tour((0, 0, 0), [(.20, 0), (.21, .04), (.13, .08), (.06, .12), (.045, .30), (.06, .40), (.13, .45), (.15, .48), (.12, .50)], '#c98a4a', bas='#7a4a2a', n=14); p.tour((0, 0, .42), [(.05, 0), (.17, .04), (.165, .07), (.06, .06)], '#ffcb52', n=14)
    for i in range(4): u = i * 1.571; p.tube([(cos(u) * .15, sin(u) * .15, .46), (cos(u) * .20, sin(u) * .20, .60), (cos(u) * .12, sin(u) * .12, .80), (0, 0, .84)], [.010, .011, .010, .010], '#ffcb52', n=5, sub=3)
    p.boule((0, 0, .86), .030, '#ffe9a0', sub=1); return [p]
