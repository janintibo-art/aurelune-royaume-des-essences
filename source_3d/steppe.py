# La Steppe des Grands Vents, et tout ce que Haru peut ramasser et lancer. Execute par decor.py (memes outils).
TC, TC2, PA, PA2, CU, CU2, OS_, FE, IN, IN2 = '#d07a48', '#8a4430', '#ecc05a', '#b07a2e', '#a8623a', '#5e3428', '#f3e6c8', '#c8402e', '#5a3aa8', '#24134e'
# ---------------------------------------------------------------- les objets a lancer (posees au sol, 0,6 a 1 m)
@modele
def jarre():
    p = Piece(); p.tour((0, 0, 0), [(.17, 0), (.21, .02), (.33, .22), (.35, .36), (.27, .54), (.17, .63), (.17, .68), (.24, .74), (.20, .74), (.13, .66), (.02, .62)], TC, bas=TC2, n=18); p.tour((0, 0, .30), [(.345, 0), (.362, .02), (.362, .09), (.345, .11)], OS_, n=18)
    [p.boule((cos(a) * .355, sin(a) * .355, .355), (.03, .03, .03), FE, sub=1) for a in (k * pi / 4 for k in range(8))]; [p.tube([(k * .17, 0, .66), (k * .32, 0, .62), (k * .30, 0, .47)], [.03, .034, .03], TC2, n=6, sub=2) for k in (-1, 1)]; return [p]
@modele
def caillou(): p = Piece(); p.boule((0, 0, .21), (.30, .27, .22), '#9aa0ae', bas='#5e6278', sub=3, bruit=.05, freq=3.0); p.boule((.05, -.03, .37), (.15, .13, .06), '#7fae52', sub=2, bruit=.02); return [p]
@modele
def citrouille():
    p = Piece(); [p.boule((cos(a) * .17, sin(a) * .17, .27), (.21, .15, .26), ('#f08a2c', '#e8762a')[k % 2], bas='#a8441e', rot=(0, 0, a), sub=2) for k, a in enumerate(i * pi / 4 for i in range(8))]; p.tube([(0, 0, .46), (.02, 0, .58), (.09, 0, .65)], [.06, .04, .045], '#6a8a3a', n=7); p.tube([(.02, 0, .52), (-.20, -.10, .58), (-.30, -.16, .46)], [(.02, .01), (.09, .012), (.01, .006)], '#7fae3e', n=7); return [p]
@modele
def ruche():
    p = Piece(); p.tour((0, 0, 0), [(.20, 0), (.30, .05), (.34, .16), (.29, .20), (.34, .26), (.35, .36), (.29, .41), (.31, .46), (.27, .56), (.20, .60), (.20, .64), (.10, .74), (.02, .76)], '#f0b83a', bas='#a86a1e', n=18); p.boule((0, -.33, .30), (.09, .04, .08), '#4a2c18', sub=2)
    [p.boule((cos(a) * .44, sin(a) * .44, z), (.045, .035, .035), c, m=m, sub=1) for a, z, c, m in ((-1.2, .45, '#ffe27a', 'lueur'), (.4, .62, '#ffe27a', 'lueur'), (2.4, .35, '#ffe27a', 'lueur'))]; return [p]
@modele
def geode():
    p = Piece(); p.boule((0, .02, .20), (.32, .30, .20), '#7a88a8', bas='#46506e', sub=3, bruit=.04, freq=3.0)
    for i, (x, y, h, r) in enumerate(((0, 0, .42, .11), (.15, .05, .30, .08), (-.15, .04, .32, .08), (.05, -.15, .28, .07), (-.08, .16, .26, .07))): p.tour((x, y, .22), [(r, 0), (r * 1.05, h * .6), (.005, h)], '#bfefff', bas='#5ab4e8', rot=(-y * 1.8, x * 1.8, 0), n=6, m='lueur' if i % 2 == 0 else 'toon')
    return [p]
@modele
def tonnelet(): # la poudre d'encre des nains : il explose
    p = Piece(); p.tour((0, 0, 0), [(.24, 0), (.31, .18), (.33, .32), (.31, .46), (.24, .64), (.02, .64)], '#b8432e', bas='#6e2420', n=16); [p.tour((0, 0, z), [(.29, 0), (.325, .015), (.325, .06), (.29, .075)], '#3a3648', n=16) for z in (.10, .46)]
    p.bloc((0, -.325, .32), (.24, .03, .20), OS_, biseau=.02); p.boule((0, -.345, .34), (.055, .02, .06), '#2b1d45', sub=2); p.tube([(0, 0, .63), (.04, 0, .74), (-.02, .02, .82)], [.022, .018, .016], '#efe2c0', n=6); p.boule((-.02, .02, .84), .045, '#ffb02e', m='lueur', sub=2); return [p]
@modele
def pot_glu(): p = Piece(); p.tour((0, 0, 0), [(.20, 0), (.29, .10), (.31, .28), (.25, .46), (.28, .52), (.24, .52), (.22, .47), (.02, .47)], '#35a89a', bas='#1f6a68', n=16); p.tour((0, 0, .45), [(.23, 0), (.22, .06), (.02, .10)], '#ffb02e', m='lueur', n=14); [p.tube([(cos(a) * .24, sin(a) * .24, .50), (cos(a) * .32, sin(a) * .32, .38), (cos(a) * .32, sin(a) * .32, z)], [.05, .045, .055], '#ffb02e', bas='#d8701a', n=7) for a, z in ((-1.4, .20), (.6, .28), (2.6, .15))]; return [p]
@modele
def lampion_sol(): p = Piece(); p.tour((0, 0, 0), [(.16, 0), (.20, .03), (.20, .08), (.12, .09)], CU2, n=14); p.tour((0, 0, .08), [(.10, 0), (.24, .08), (.28, .22), (.24, .36), (.10, .44)], '#ff7a3a', bas='#e0402a', m='lueur', n=14); [p.tour((0, 0, z), [(.255, 0), (.272, .008), (.255, .016)], '#8a2c22', n=14) for z in (.18, .28, .38)]; p.tour((0, 0, .50), [(.12, 0), (.15, .02), (.10, .08)], CU2, n=12); p.tube([(-.10, 0, .56), (0, 0, .70), (.10, 0, .56)], [.014] * 3, '#ffc53d', n=5); return [p]
@modele
def etoile_tombee():
    p = Piece(); p.boule((0, 0, .32), (.17, .13, .17), '#fff3b0', m='lueur', sub=2)
    for i in range(5): a = pi / 2 + i * 2 * pi / 5; p.tube([(cos(a) * .10, 0, .32 + sin(a) * .10), (cos(a) * .36, 0, .32 + sin(a) * .36)], [(.12, .10), (.01, .01)], '#ffe27a', bas='#c9a2ff', haut=(0, 1, 0), n=6, m='lueur')
    [p.boule((x, y, .05), .06, '#cfc6ff', sub=1, m='lueur') for x, y in ((.30, .10), (-.28, -.12))]; return [p]
@modele
def oursin():
    p = Piece(); p.boule((0, 0, .28), (.25, .25, .23), '#7a3a8a', bas='#3e1c56', sub=3); g = random.Random(2)
    for i in range(38): z = 1 - 2 * (i + .5) / 38; a = i * 2.4; r = math.sqrt(1 - z * z); d = (r * cos(a), r * sin(a), z); p.tube([(d[0] * .20, d[1] * .20, .28 + d[2] * .19), (d[0] * .42, d[1] * .42, max(.02, .28 + d[2] * .40))], [.028, .003], ('#c05ac0', '#9a48b0')[i % 2], n=5, sub=1)
    return [p]
@modele
def ballot(): # un sac de plumes de Hautpenne
    p = Piece(); p.boule((0, 0, .30), (.33, .30, .29), '#fff6e4', bas='#cdbfe0', sub=3, bruit=.03, freq=3.0); [p.tube([(x, -.31, .05), (x * 1.1, -.36, .30), (x, -.31, .55), (x, 0, .62)], [.022] * 4, '#7f9adf', n=6) for x in (0,)]; p.tube([(-.35, 0, .30), (0, -.34, .32), (.35, 0, .30), (0, .34, .32), (-.35, 0, .30)], [.022] * 5, '#7f9adf', n=6)
    [p.tube([(x, y, .55), (x * 1.6, y * 1.6, .78)], [(.05, .012), (.005, .003)], '#ffffff', n=6, sub=2) for x, y in ((.10, .05), (-.12, .02), (.02, -.12))]; return [p]
@modele
def pot_encre(): p = Piece(); p.tour((0, 0, 0), [(.28, 0), (.31, .04), (.30, .26), (.16, .36), (.14, .44), (.19, .47), (.19, .53), (.02, .53)], '#e8e6f4', bas='#9a94c0', n=8, carre=0); p.tour((0, 0, .05), [(.305, 0), (.322, .02), (.318, .16), (.300, .18)], IN, bas=IN2, n=8); p.boule((0, 0, .55), (.13, .13, .07), '#2b1d45', sub=2); p.tube([(.05, 0, .55), (.16, .04, .80), (.30, .08, 1.0)], [(.012, .012), (.06, .012), (.004, .004)], '#ffffff', n=6); return [p]
@modele
def boulet(): # le gros rocher rond des orcs : il faut la Poigne
    p = Piece(); p.boule((0, 0, .52), (.56, .55, .53), '#b0a08c', bas='#6a5a58', sub=4, bruit=.05, freq=2.2); p.tour((0, 0, .44), [(.555, 0), (.585, .03), (.585, .13), (.555, .16)], FE, bas='#7e2420', n=22); [p.tube([(cos(a) * .59, sin(a) * .59, .46), (cos(a + .12) * .60, sin(a + .12) * .60, .52), (cos(a + .24) * .59, sin(a + .24) * .59, .46)], [.018] * 3, OS_, n=5) for a in (k * pi / 4 for k in range(8))]; return [p]
# ---------------------------------------------------------------- le decor
@modele
def yourte(c=FE, r=2.3): # porte vers -Y
    p = Piece(); p.tour((0, 0, 0), [(r * 1.02, 0), (r, .10), (r, 1.65), (r * 1.10, 1.70), (r * .96, 1.95), (r * .30, 3.05), (r * .28, 3.10)], '#f6ead0', bas='#c8a87e', n=28); p.tour((0, 0, 3.05), [(r * .29, 0), (r * .33, .04), (r * .30, .14), (r * .14, .16)], CU, bas=CU2, n=20)
    for z in (.40, 1.25): p.tour((0, 0, z), [(r * 1.004, 0), (r * 1.018, .02), (r * 1.018, .13), (r * 1.004, .15)], c, n=28)
    for i in range(16): a = i * pi / 8 + .196; p.boule((cos(a) * r * 1.02, sin(a) * r * 1.02, .98), (.10, .10, .10), (PA, '#35a89a')[i % 2], sub=1)
    for i in range(10): a = i * pi / 5; p.tube([(cos(a) * r * 1.0, sin(a) * r * 1.0, 1.90), (cos(a) * r * .64, sin(a) * r * .64, 2.55), (cos(a) * r * .30, sin(a) * r * .30, 3.10)], [.035] * 3, CU, n=5)
    p.bloc((0, -r * .985, .78), (1.05, .20, 1.56), CU, bas=CU2, biseau=.06); p.tube([(0, -r * 1.05, 1.50), (0, -r * 1.07, .80), (0, -r * 1.05, .08)], [(.42, .02)] * 3, c, bas='#7e2420', haut=(0, -1, 0), n=8); p.boule((0, -r * 1.08, .90), (.18, .03, .18), PA, sub=2)
    [p.tube([(k * .62, -r * 1.03, 1.62), (k * .82, -r * 1.10, 1.95), (k * .74, -r * 1.12, 2.30)], [.10, .07, .01], OS_, bas='#c8b088', n=8) for k in (-1, 1)]; p.tube([(.3, .2, 3.1), (.32, .2, 3.6)], [.09, .10], '#4a4250', n=8); return [p]
@modele
def yourte2(): return yourte('#35a89a', 1.9)
@modele
def grande_yourte(): # celle d'Oumra : un crane au-dessus de la porte
    p = yourte('#e0902a', 3.4)[0]; z = 2.15; y = -3.75; p.boule((0, y, z), (.36, .28, .30), OS_, bas='#c8b088', sub=3); p.boule((0, y - .20, z - .26), (.20, .22, .18), OS_, bas='#c8b088', sub=2); [p.boule((k * .16, y - .24, z + .02), (.08, .05, .09), '#3a2438', sub=2) for k in (-1, 1)]; [p.tube([(k * .30, y, z + .12), (k * .85, y - .05, z + .25), (k * 1.25, y - .10, z + .75), (k * 1.15, y - .12, z + 1.15)], [.13, .11, .07, .01], OS_, bas='#a88a60', n=9) for k in (-1, 1)]; return [p]
@modele
def arche_cornes(): # la porte de la steppe, 7 m
    p = Piece()
    for k in (-1, 1):
        p.tour((k * 3.2, 0, -.2), [(.95, 0), (.85, .5), (.55, .9), (.45, 1.0)], '#b0a08c', bas='#6a5a58', n=9); p.tube([(k * 3.2, 0, .5), (k * 3.7, 0, 2.4), (k * 3.0, 0, 4.4), (k * 1.3, 0, 5.6), (k * .15, 0, 5.8)], [.42, .40, .32, .20, .05], OS_, bas='#b89868', n=12); [p.tour((k * x, 0, z), [(r, 0), (r * 1.08, .05), (r * 1.08, .16), (r, .20)], FE, rot=(0, k * t, 0), n=14) for x, z, r, t in ((3.48, 1.3, .40, .22), (3.52, 3.0, .37, -.25))]
        p.tube([(k * 2.55, 0, 4.7), (k * 2.5, -.02, 3.9), (k * 2.6, 0, 3.1)], [(.20, .02), (.24, .02), (.02, .01)], ('#35a89a', PA)[(k + 1) // 2], haut=(0, 1, 0), n=7)
    p.tube([(-2.6, 0, 4.75), (0, 0, 4.2), (2.6, 0, 4.75)], [.03] * 3, CU2, n=5); [p.tube([(-1.8 + i * .9, 0, 4.42 - .12 * (2 - abs(i - 2))), (-1.75 + i * .9, .03, 3.85 - .12 * (2 - abs(i - 2)))], [(.20, .02), (.01, .01)], (FE, PA, '#35a89a', OS_, '#8a4fc0')[i], haut=(0, 1, 0), n=6) for i in range(5)]; return [p]
@modele
def totem(): # trois masques, 3,6 m
    p = Piece(); p.tube([(0, 0, 0), (0, 0, 3.4)], [.30, .24], CU, bas=CU2, n=12, sub=1)
    for i, c in enumerate((FE, '#35a89a', PA)):
        z = .75 + i * 1.0; p.boule((0, -.12, z), (.44, .30, .42), c, bas=CU2, sub=3); [p.boule((k * .16, -.38, z + .08), (.10, .05, .08), OS_, sub=2) for k in (-1, 1)]; [p.boule((k * .16, -.425, z + .08), (.04, .02, .05), '#2b1d30', sub=1) for k in (-1, 1)]; p.tube([(-.18, -.36, z - .16), (0, -.42, z - .20), (.18, -.36, z - .16)], [.035] * 3, OS_, n=6); [p.tube([(k * .38, -.08, z + .14), (k * .66, -.08, z + .22), (k * .74, -.08, z + .46)], [.09, .06, .01], OS_, bas='#b89868', n=7) for k in (-1, 1)]
    p.tube([(0, 0, 3.3), (0, 0, 3.9)], [.10, .01], OS_, n=8); return [p]
@modele
def grand_tambour(): # un des trois tambours de la steppe, sur son pied ; la peau vers -Y
    p = Piece(); [p.tube([(k * 1.25, .55, 0), (k * .75, 0, 1.5), (k * .9, 0, 3.1)], [.13, .12, .10], CU, bas=CU2, n=8) for k in (-1, 1)]; [p.tube([(k * 1.25, -.55, 0), (k * .75, 0, 1.5)], [.13, .11], CU, bas=CU2, n=8) for k in (-1, 1)]
    p.tour((0, 0, 1.7), [(.98, -.42), (1.16, -.38), (1.22, 0), (1.16, .38), (.98, .42)], FE, bas='#7e2420', rot=(pi / 2, 0, 0), n=26); [p.tour((0, s * .44, 1.7), [(1.02, -.03), (1.05, 0), (.98, .03), (.02, .03)], OS_, bas='#d8bc8c', rot=(pi / 2 * -s, 0, 0), n=26) for s in (-1, 1)]; [p.boule((cos(a) * 1.10, -.36, 1.7 + sin(a) * 1.10), .06, PA, sub=1) for a in (k * pi / 8 for k in range(16))]
    p.tour((0, -.50, 1.7), [(.42, -.005), (.50, 0), (.42, .01)], IN, rot=(pi / 2, 0, 0), n=20); p.boule((0, -.49, 1.7), (.16, .02, .16), IN, sub=2); return [p]
@modele
def cible_paille(): # une cible tressee sur trois pieds
    p = Piece(); [p.tube([(x, y, 0), (x * .25, .06, 1.75)], [.06, .05], CU, bas=CU2, n=7, sub=1) for x, y in ((-.65, 0), (.65, 0), (0, .85))]
    for r, c, y in ((.72, PA, 0), (.52, OS_, -.03), (.33, FE, -.06), (.14, PA, -.09)): p.tour((0, y, 1.25), [(r * .96, -.05), (r, 0), (r * .96, .05), (.01, .06)], c, bas=PA2 if c == PA else None, rot=(pi / 2, 0, 0), n=24)
    return [p]
@modele
def crane_geant(): # reste d'un ancetre, 2,6 m
    p = Piece(); p.boule((0, 0, .75), (.85, .95, .75), OS_, bas='#b89868', sub=3, bruit=.03); p.boule((0, -.95, .40), (.48, .62, .40), OS_, bas='#b89868', sub=3, bruit=.03); [p.boule((k * .38, -.70, .85), (.22, .20, .24), '#4a3040', sub=2) for k in (-1, 1)]; [p.boule((k * .14, -1.50, .48), (.07, .08, .09), '#4a3040', sub=1) for k in (-1, 1)]; [p.tube([(k * .65, 0, 1.0), (k * 1.7, .1, 1.15), (k * 2.3, -.2, 1.9), (k * 2.0, -.5, 2.6)], [.28, .24, .15, .02], OS_, bas='#a88a60', n=10, bruit=.02) for k in (-1, 1)]; return [p]
@modele
def feu_camp(): p = Piece(); [p.boule((cos(a) * .72, sin(a) * .72, .10), (.20, .16, .15), '#8a8490', bas='#4e4858', sub=2, bruit=.03) for a in (k * pi / 4 for k in range(8))]; [p.tube([(cos(a) * .48, sin(a) * .48, .05), (-cos(a) * .10, -sin(a) * .10, .42)], [.08, .06], CU2, n=7, sub=1) for a in (.3, 2.4, 4.5)]; [p.tube([(x, y, .12), (x * .8, y, .12 + h * .5), (x * .2, y * .2, .12 + h)], [r, r * .8, .01], c, m='lueur', n=8) for x, y, h, r, c in ((0, 0, .95, .20, '#ffb02e'), (.14, .05, .65, .14, '#ff7a2a'), (-.13, -.04, .72, .14, '#ff7a2a'), (0, -.10, .5, .10, '#ffe27a'))]; return [p]
@modele
def etendard(): # 4,2 m, ruban au vent
    p = Piece(); p.tube([(0, 0, 0), (0, 0, 4.2)], [.07, .05], CU, bas=CU2, n=8, sub=1); p.boule((0, 0, 4.25), .12, PA, sub=2); [p.tube([(0, 0, 4.0 - i * .42), (.7, .10, 3.9 - i * .44), (1.4, -.06, 4.0 - i * .46), (2.0 - i * .25, .04, 3.86 - i * .48)], [(.02, .18), (.02, .19), (.02, .15), (.01, .02)], c, haut=(0, 1, 0), n=6) for i, c in enumerate((FE, PA, '#35a89a'))]; return [p]
@modele
def barriere_steppe(): p = Piece(); [p.tube([(x, 0, 0), (x + d, 0, 1.15)], [.07, .05], CU, bas=CU2, n=7, sub=1) for x, d in ((-1.0, .04), (0, -.05), (1.0, .03))]; [p.tube([(-1.3, -.05, z), (0, -.09, z + .05), (1.3, -.05, z - .02)], [.045] * 3, CU, n=6) for z in (.48, .88)]; [p.tour((x, -.02, .82), [(.08, 0), (.095, .01), (.095, .12), (.08, .13)], FE, n=8) for x in (-1.0, 0, 1.0)]; return [p]
@modele
def pierre_dressee(): p = Piece(); vs = p.boule((0, 0, 1.15), (.62, .42, 1.45), '#b8a48c', bas='#6e5c5c', sub=4, bruit=.10, freq=1.6); [p.tube([(-.20, -.44, z), (0, -.50, z + .10), (.20, -.44, z)], [.028] * 3, FE, n=5) for z in (1.0, 1.35, 1.7)]; p.boule((0, -.47, .72), (.10, .04, .10), FE, sub=2); return [p]
@modele
def buisson_sec():
    p = Piece(); g = random.Random(4)
    for i in range(16): a = i * 2.4; h = g.uniform(.45, .95); r = g.uniform(.25, .6); p.tube([(cos(a) * .06, sin(a) * .06, 0), (cos(a) * r * .5, sin(a) * r * .5, h * .7), (cos(a) * r, sin(a) * r, h)], [.030, .020, .004], ('#c89a4a', '#a8743a', '#d8b060')[i % 3], bas=CU2, n=5)
    [p.boule((cos(a) * .42, sin(a) * .42, .62 + .1 * (i % 3)), (.055,) * 3, FE, sub=1) for i, a in enumerate(k * 1.3 for k in range(5))]; return [p]
@modele
def arbre_steppe(): # tronc tordu, parasol dore
    p = Piece(); p.tube([(0, 0, -.1), (.25, .05, 1.2), (-.05, 0, 2.5), (.35, 0, 3.7)], [.34, .24, .20, .13], '#8a5a3c', bas='#4a2c28', n=10, bruit=.03); p.tube([(0, 0, 2.3), (-.8, .1, 3.0), (-1.5, .1, 3.5)], [.14, .10, .06], '#8a5a3c', n=8)
    for c, r, n in (((.45, 0, 4.0), (2.0, 1.8, .55), 120), ((-1.5, .1, 3.75), (1.15, 1.1, .40), 60)): p.cartes(c, r, n, .55, '#f0b840', bas='#b8702a', gr=3)
    return [p]
# ---------------------------------------------------------------- les creatures
@modele
def cornu(): # une boule de laine et deux cornes : il fonce
    p = Piece(); p.boule((0, .08, .62), (.50, .60, .46), '#6a4ab8', bas=IN2, sub=3, bruit=.05, freq=4.0)
    for i in range(26): a = i * 2.4; z = .1 + .85 * i / 26; r = math.sqrt(max(0, 1 - (z * 1.6 - .8) ** 2)); p.boule((cos(a) * .44 * r, .08 + sin(a) * .54 * r, .34 + z * .66), (.15, .15, .13), ('#7a58c8', '#5a3aa8')[i % 2], bas=IN2, sub=1, bruit=.02)
    p.boule((0, -.56, .58), (.30, .26, .30), '#3b2378', bas='#1d1238', sub=3); p.boule((0, -.76, .47), (.19, .12, .15), '#c9b2e8', bas='#8a70b8', sub=2); [p.boule((k * .07, -.87, .50), (.028, .02, .035), '#2a1240', sub=1) for k in (-1, 1)]
    for k in (-1, 1): p.boule((k * .16, -.76, .68), (.075, .04, .085), '#fffdf4', sub=2); p.boule((k * .15, -.795, .675), (.036, .02, .05), '#ff4f5b', m='lueur', sub=1); p.tube([(k * .06, -.79, .79), (k * .25, -.74, .74)], [.024, .018], '#1d1238', n=6, sub=1); p.tube([(k * .20, -.50, .82), (k * .50, -.46, .92), (k * .66, -.62, .74), (k * .56, -.86, .60), (k * .42, -.96, .68)], [.115, .10, .085, .06, .01], '#f3d9a0', bas='#b87a3a', n=9)
    L = [p]
    for n, x, y in (('brasG', .24, -.26), ('brasD', -.24, -.26), ('piedG', .24, .40), ('piedD', -.24, .40)): q = Piece(n, (x, y, .32)); q.tube([(x, y, .36), (x, y, .10)], [.10, .085], '#3b2378', n=8, sub=1); q.cyl((x, y - .01, 0), .11, .10, .10, '#f3d9a0', n=10, b=.02); L.append(q)
    return L
@modele
def epouvantail(): # on le croit plante la depuis toujours
    p = Piece(); p.tube([(0, 0, 0), (.03, 0, .9), (0, 0, 1.75)], [.055, .05, .045], CU, bas=CU2, n=8); p.tour((0, 0, .62), [(.34, 0), (.30, .10), (.22, .45), (.24, .72), (.12, .88)], '#8a4a7a', bas='#4a2450', n=14, ech=(1, .72)); [p.tube([(cos(a) * .28, sin(a) * .20, .66), (cos(a) * .36, sin(a) * .28, .42)], [.030, .006], PA, bas=PA2, n=5, sub=1) for a in (k * pi / 7 for k in range(14))]; p.bloc((.10, -.20, .92), (.16, .03, .16), '#35a89a', rot=(0, .2, 0), biseau=.01, cuts=1)
    L = [p]
    for n, k in (('brasG', 1), ('brasD', -1)): q = Piece(n, (k * .18, 0, 1.36)); q.tube([(k * .14, 0, 1.36), (k * .52, 0, 1.40), (k * .82, 0, 1.34)], [.10, .095, .10], '#8a4a7a', bas='#4a2450', n=9); [q.tube([(k * .80, 0, 1.34), (k * 1.04, y, 1.34 + z)], [.028, .005], PA, bas=PA2, n=5, sub=1) for y, z in ((0, .12), (.10, 0), (-.10, 0), (0, -.13))]; L.append(q)
    c = Piece('corps', (0, 0, 1.52)); [c.boule((cos(a) * .15, sin(a) * .15, 1.80), (.19, .14, .24), ('#f08a2c', '#e8762a')[i % 2], bas='#a8441e', rot=(0, 0, a), sub=2) for i, a in enumerate(j * pi / 4 for j in range(8))]
    for k in (-1, 1): c.tube([(k * .05, -.325, 1.82), (k * .17, -.29, 1.90), (k * .16, -.30, 1.80)], [(.02, .02), (.045, .02), (.01, .01)], '#ffe27a', m='lueur', n=6)
    c.tube([(-.17, -.285, 1.70), (-.08, -.325, 1.64), (0, -.33, 1.69), (.08, -.325, 1.64), (.17, -.285, 1.70)], [.022] * 5, '#ffe27a', m='lueur', n=6, sub=2); c.tour((0, .02, 1.98), [(.44, 0), (.46, .02), (.22, .07), (.17, .28), (.05, .40), (.01, .41)], '#c8a04a', bas='#7a5426', rot=(-.12, 0, 0), n=16); c.tour((0, .01, 2.05), [(.215, 0), (.225, .01), (.205, .06)], FE, rot=(-.12, 0, 0), n=16); L.append(c); return L
@modele
def tambourin(): # un tambour sur pattes ; il bat le rythme des autres
    p = Piece(); p.tour((0, 0, .34), [(.36, 0), (.48, .04), (.53, .26), (.48, .50), (.36, .54)], IN, bas=IN2, n=20); p.tour((0, 0, .86), [(.44, 0), (.47, .02), (.42, .05), (.02, .06)], '#f3e6c8', bas='#c8b088', n=20); p.tour((0, 0, .82), [(.46, 0), (.50, .02), (.50, .07), (.46, .08)], FE, n=20)
    for i in range(8): a = i * pi / 4 + .2; p.tube([(cos(a) * .50, sin(a) * .50, .84), (cos(a + .39) * .51, sin(a + .39) * .51, .40)], [.016, .016], PA, n=5, sub=1)
    for k in (-1, 1): p.boule((k * .17, -.49, .64), (.10, .05, .12), '#fffdf4', sub=2); p.boule((k * .16, -.535, .635), (.05, .02, .07), '#2a1240', sub=2)
    p.boule((0, -.52, .46), (.10, .04, .06), '#ff6f9a', sub=2); L = [p]
    for n, k in (('brasG', 1), ('brasD', -1)): q = Piece(n, (k * .50, 0, .70)); q.tube([(k * .48, 0, .70), (k * .74, -.05, .82), (k * .66, -.10, 1.10)], [.07, .06, .055], IN, bas=IN2, n=8); q.tube([(k * .66, -.10, 1.08), (k * .40, -.14, 1.30)], [.028, .028], CU, n=6, sub=1); q.boule((k * .38, -.14, 1.32), .10, FE, sub=2); L.append(q)
    for n, k in (('piedG', 1), ('piedD', -1)): q = Piece(n, (k * .20, 0, .34)); q.tube([(k * .20, 0, .38), (k * .22, 0, .08)], [.09, .08], IN2, n=8, sub=1); q.boule((k * .22, -.06, .07), (.12, .17, .07), IN, bas=IN2, sub=2); L.append(q)
    return L
@modele
def fouisseur(): # une taupe d'encre, tout en griffes
    p = Piece(); p.boule((0, .06, .42), (.42, .50, .40), '#4a3a88', bas='#1d1238', sub=3, bruit=.03, freq=4.0); p.tube([(0, -.32, .42), (0, -.56, .38), (0, -.72, .40)], [.24, .13, .06], '#6a58a8', bas='#3b2378', n=10); p.boule((0, -.76, .42), (.085, .07, .075), '#ff7aa8', sub=2)
    for k in (-1, 1): p.tube([(k * .06, -.62, .46), (k * .10, -.66, .58), (k * .20, -.62, .62)], [.010] * 3, '#e8e0ff', n=4); p.tour((k * .13, -.42, .60), [(.075, -.03), (.10, 0), (.075, .03)], PA, rot=(pi / 2 - .3, 0, 0), n=12); p.boule((k * .13, -.45, .61), (.07, .03, .07), '#ff4f5b', m='lueur', sub=2); p.boule((k * .30, .02, .74), (.09, .05, .09), '#6a58a8', sub=2)
    p.boule((0, .10, .78), (.30, .26, .12), PA, bas=PA2, sub=2); L = [p]
    for n, k in (('brasG', 1), ('brasD', -1)): q = Piece(n, (k * .36, -.16, .36)); q.tube([(k * .34, -.12, .38), (k * .54, -.28, .26)], [.12, .13], '#4a3a88', n=8, sub=2); [q.tube([(k * (.50 + d * .09), -.34, .26), (k * (.52 + d * .12), -.52, .20), (k * (.52 + d * .12), -.64, .08)], [.045, .035, .004], OS_, bas='#b89868', n=6) for d in (-1, 0, 1)]; L.append(q)
    return L
@modele
def butte(): p = Piece(); g = random.Random(6); p.tour((0, 0, -.05), [(.62, 0), (.50, .16), (.22, .32), (.05, .36)], '#a8743a', bas='#6e4a2c', n=14, bruit=.04); [p.boule((cos(a) * g.uniform(.3, .62), sin(a) * g.uniform(.3, .62), .08), (.11, .10, .09), '#8a5c34', sub=1, bruit=.02) for a in (k * .8 for k in range(8))]; return [p]
@modele
def roi_cornu(): # l'Aieul : 4 m au garrot, un tambour d'encre plante dans le dos
    p = Piece(); p.boule((0, .55, 2.05), (1.35, 1.75, 1.25), '#d8a850', bas='#7a4a34', sub=4, bruit=.08, freq=1.6)
    for i in range(46): a = i * 2.4; z = i / 46; r = math.sqrt(max(0, 1 - (z * 1.7 - .85) ** 2)); p.boule((cos(a) * 1.22 * r, .55 + sin(a) * 1.60 * r, 1.15 + z * 2.05), (.42, .42, .34), ('#e8bc62', '#c89040', '#d8a850')[i % 3], bas='#8a5a34', sub=2, bruit=.05)
    c = Piece('corps', (0, -.85, 2.25)); c.boule((0, -1.35, 2.15), (.72, .72, .74), '#a86a3a', bas='#5e3428', sub=3); c.boule((0, -1.95, 1.82), (.50, .40, .42), '#e8c89a', bas='#a88058', sub=3); [c.boule((k * .19, -2.30, 1.92), (.08, .06, .10), '#3a2438', sub=2) for k in (-1, 1)]; c.tube([(-.26, -2.22, 1.62), (0, -2.33, 1.56), (.26, -2.22, 1.62)], [.03] * 3, '#5e3428', n=6)
    for k in (-1, 1):
        c.boule((k * .40, -1.88, 2.38), (.17, .10, .19), '#fffdf4', sub=2); c.boule((k * .38, -1.97, 2.37), (.08, .04, .12), '#ff4f5b', m='lueur', sub=2); c.tube([(k * .14, -1.98, 2.66), (k * .60, -1.86, 2.54)], [.07, .05], '#5e3428', n=6, sub=1); c.tube([(k * .70, -1.10, 2.30), (k * 1.05, -1.05, 2.12)], [(.16, .06), (.05, .02)], '#a86a3a', n=7)
        c.tube([(k * .45, -1.20, 2.75), (k * 1.30, -1.05, 3.00), (k * 1.85, -1.45, 2.50), (k * 1.65, -2.15, 2.05), (k * 1.20, -2.55, 2.30)], [.36, .32, .27, .18, .02], OS_, bas='#a88a60', n=12, bruit=.02); [c.tour((k * x, y, z), [(r, 0), (r * 1.08, .04), (r * 1.08, .12), (r, .16)], IN, rot=(rx, k * ry, 0), n=14) for x, y, z, r, rx, ry in ((1.02, -1.07, 2.86, .32, 0, 1.3),)]
    [c.boule((x, -1.45 + .1 * i, 2.85), (.30, .30, .22), '#f0c870', sub=2, bruit=.04) for i, x in enumerate((-.25, .25, 0))]
    o = Piece('coeur', (0, .9, 3.2)); o.tour((0, .9, 3.15), [(.60, 0), (.74, .08), (.80, .34), (.74, .58), (.60, .64)], IN, bas=IN2, rot=(.15, 0, 0), n=20); o.tour((0, .80, 3.79), [(.66, 0), (.68, .02), (.60, .05), (.02, .06)], '#c04fff', rot=(.15, 0, 0), n=20, m='lueur'); [o.tube([(cos(a) * .66, .9 + sin(a) * .66, 3.25), (cos(a) * 1.05, .9 + sin(a) * 1.15, 2.75), (cos(a) * 1.22, .8 + sin(a) * 1.45, 2.1)], [.09, .07, .015], IN, bas=IN2, n=7) for a in (k * 1.05 for k in range(6))]
    L = [p, c, o]
    for n, x, y in (('brasG', .72, -.45), ('brasD', -.72, -.45), ('piedG', .72, 1.55), ('piedD', -.72, 1.55)): q = Piece(n, (x, y, 1.3)); q.tube([(x, y, 1.45), (x, y, .75), (x, y, .25)], [.40, .30, .27], '#a86a3a', bas='#5e3428', n=12); q.cyl((x, y - .03, 0), .36, .32, .32, OS_, n=14, b=.05); L.append(q)
    return L
@modele
def epee_corne(): # la Corne de Vieux-Tonnerre : une lame courbe, cerclee de cuir rouge
    p = Piece(); p.tube([(0, .14, 0), (0, -.05, 0)], [.022, .026], '#8a4a2a', bas='#4a2c28', n=10); p.boule((0, .16, 0), .040, FE, sub=2); p.tour((0, -.05, 0), [(.034, 0), (.080, .008), (.080, .026), (.034, .034)], PA, bas=PA2, rot=(pi / 2, 0, 0), n=16)
    p.tube([(0, -.08, 0), (.02, -.40, 0), (.00, -.74, 0), (-.09, -1.06, 0)], [(.060, .030), (.072, .032), (.052, .024), (.003, .003)], '#f6e6c0', bas='#b88a50', haut=(1, 0, 0), n=10, sub=4)
    [p.tour((x, -y, 0), [(.060, 0), (.078, .008), (.078, .026), (.060, .034)], c, rot=(pi / 2, 0, 0), ech=(1, .5), n=14) for x, y, c in ((.005, .17, FE), (.012, .25, PA))]; p.tube([(.05, -.08, 0), (.12, -.16, .02), (.10, -.28, 0)], [(.03, .008), (.03, .008), (.004, .004)], FE, n=6); return [p]
# ---------------------------------------------------------------- le terrain d'entrainement d'Aubeclaire
def _mannequin(boxe): # un sac de paille sur son piquet ; celui qui boxe a un ressort et un gant
    b = Piece(); [b.tube([(cos(a) * .52, sin(a) * .52, .05), (0, 0, .16)], [.055, .06], CU, bas=CU2, n=7, sub=1) for a in (pi / 4 + k * pi / 2 for k in range(4))]; L = [b]
    if boxe: b.tube([(cos(i * .7) * .13, sin(i * .7) * .13, .16 + i * .0125) for i in range(37)], [.026] * 37, '#8f98ae', bas='#5e6680', n=6, sub=1)
    else: b.tube([(0, 0, .08), (0, 0, .66)], [.065, .06], CU, bas=CU2, n=8, sub=1)
    c = Piece('corps', (0, 0, .30)); c.tour((0, 0, .56), [(.05, 0), (.25, .03), (.31, .20), (.33, .42), (.27, .66), (.12, .76), (.02, .78)], PA, bas=PA2, n=18)
    [c.tour((0, 0, z), [(r, 0), (r + .025, .02), (r + .025, .06), (r, .08)], FE if boxe else '#7a4a35', n=18) for z, r in ((.72, .305), (1.10, .295))]
    [c.tube([(cos(a) * .24, sin(a) * .24, .60), (cos(a) * .36, sin(a) * .36, .42)], [.034, .006], PA, bas=PA2, n=5, sub=1) for a in (k * pi / 8 for k in range(16))]
    c.tour((0, -.30, .94), [(.17, 0), (.17, .03), (.01, .03)], '#fff3d8', rot=(pi / 2, 0, 0), n=18); c.tour((0, -.325, .94), [(.10, 0), (.10, .02), (.01, .02)], FE, rot=(pi / 2, 0, 0), n=16); c.boule((0, -.35, .94), (.035, .015, .035), '#fff3d8', sub=2)
    c.boule((0, 0, 1.56), (.25, .235, .26), '#ecd2a0', bas='#b98f58', sub=3, bruit=.015); c.tour((0, 0, 1.28), [(.13, 0), (.17, .03), (.13, .07)], '#7a4a35', n=14)
    for k in (-1, 1): c.boule((k * .095, -.222, 1.60), (.036, .016, .048), '#3a2438', sub=2); c.boule((k * .15, -.195, 1.51), (.036, .014, .022), '#f0917a', sub=2)
    c.tube([(-.07, -.235, 1.475), (0, -.246, 1.45), (.07, -.235, 1.475)], [.013] * 3, '#7a4a35', n=5, sub=2)
    if boxe: c.tour((0, 0, 1.66), [(.250, 0), (.262, .02), (.250, .10), (.238, .11)], FE, n=18); [c.tube([(.02, .24, 1.70), (k * .16, .36, 1.58 - .05 * k)], [.035, .012], FE, n=5, sub=1) for k in (-1, 1)]
    else: c.tour((0, .02, 1.70), [(.36, 0), (.37, .02), (.24, .05), (.20, .20), (.06, .28), (.01, .285)], '#c8a04a', bas='#7a5426', n=16, rot=(-.10, 0, 0))
    L.append(c)
    for n, k in (('brasG', 1), ('brasD', -1)):
        q = Piece(n, (k * .24, 0, 1.20)); q.tube([(k * .20, 0, 1.20), (k * .74, 0, 1.17)], [.055, .05], CU, bas=CU2, n=8, sub=1); q.tube([(k * .30, 0, 1.196), (k * .58, 0, 1.18)], [.10, .09], PA, bas=PA2, n=9, sub=1)
        if boxe: q.boule((k * .84, -.02, 1.17), (.17, .15, .15), FE, bas='#8a2424', sub=3); q.tour((k * .66, 0, 1.175), [(.10, -.04), (.115, 0), (.10, .04)], '#fff3d8', rot=(0, pi / 2, 0), n=12)
        else: [q.tube([(k * .74, 0, 1.17), (k * .92, y, 1.17 + z)], [.03, .005], PA, bas=PA2, n=5, sub=1) for y, z in ((0, .10), (.09, 0), (-.09, 0), (0, -.10))]
        L.append(q)
    return L
@modele
def mannequin(): return _mannequin(False)
@modele
def mannequin_r(): return _mannequin(True)
