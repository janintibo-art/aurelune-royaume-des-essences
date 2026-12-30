# Les petites troupes des escarmouches. Execute par decor.py. Prefixe TR_. Hautes de 0,9 m, facade vers -Y, moins de 900 triangles, sans squelette : le jeu les fait sautiller.
def tr_corps(p, peau, habit, habit2, encre):
    p.tour((0, 0, .02), [(.02, 0), (.17, .01), (.22, .10), (.20, .26), (.13, .38), (.02, .41)], habit, bas=habit2, n=11)
    for k in (-1, 1): p.tour((k * .09, -.03, -.01), [(.02, 0), (.085, .01), (.08, .08), (.02, .10)], '#160d26' if encre else '#6a4030', n=7, ech=(1, 1.35))
    p.tour((0, 0, .36), [(.02, 0), (.17, .05), (.235, .17), (.225, .29), (.13, .39), (.02, .42)], peau, n=13)
    for k in (-1, 1): p.boule((k * .088, -.214, .53), (.036, .022, .052), '#ff4f7b' if encre else '#2a1838', sub=1, m='lueur' if encre else 'toon')
def tr_main(p, x, y, z, c): p.boule((x, y, z), .062, c, sub=1)
def tr_elfe(e):
    p = Piece(); a, b = ('#33265a', '#1d1238') if e else ('#4fae6e', '#2f7a58'); peau = '#241640' if e else '#ffdcc0'; bo = '#6a55a0' if e else '#c98d4e'; tr_corps(p, peau, a, b, e)
    p.tour((0, .035, .50), [(.262, 0), (.262, .10), (.215, .22), (.11, .33), (.03, .44), (.005, .50)], a, bas=b, n=12, rot=(-.22, 0, 0)) # la capuche pointue
    for k in (-1, 1): p.tube([(k * .20, -.03, .55), (k * .40, .03, .66)], [(.05, .025), (.006, .004)], peau, n=5, sub=1)
    p.tube([(-.30, -.12, .02), (-.30, -.30, .16), (-.30, -.36, .34), (-.30, -.30, .52), (-.30, -.12, .66)], [.012, .028, .034, .028, .012], bo, n=6, sub=1); p.tube([(-.30, -.12, .03), (-.30, -.12, .65)], [.007, .007], '#ff4f7b' if e else '#fffbe0', n=4, sub=1, m='lueur')
    p.tube([(-.30, -.02, .34), (-.30, -.50, .34)], [.013, .013], '#fff0c8' if not e else '#a78cff', n=4, sub=1); tr_main(p, -.30, -.33, .34, peau); tr_main(p, -.27, -.10, .33, peau); p.tube([(.12, .20, .16), (.17, .22, .50)], [.055, .065], bo, n=7, sub=1); return [p]
def tr_nain(e):
    p = Piece(); a, b = ('#3a2a63', '#1d1238') if e else ('#4f78b8', '#34508a'); peau = '#241640' if e else '#ffcfa8'; ba = '#5a448c' if e else '#f08a3c'; fe = '#5b4f86' if e else '#c3ccd8'; tr_corps(p, peau, a, b, e)
    p.tour((0, -.02, .16), [(.01, 0), (.10, .06), (.19, .20), (.225, .31), (.17, .36)], ba, bas='#33204f' if e else '#c85f2a', n=9, ech=(1, 1.06)); p.boule((0, -.255, .485), (.05, .045, .04), peau, sub=1) # barbe et nez
    p.tour((0, 0, .57), [(.265, 0), (.27, .06), (.23, .17), (.13, .25), (.01, .28)], fe, n=12); p.tour((0, 0, .57), [(.285, 0), (.29, .055), (.262, .06)], '#7a66b0' if e else '#ffcb52', n=12)
    p.tube([(.30, .04, .10), (.30, -.18, .74)], [.028, .028], '#4a3270' if e else '#8f5a3c', n=6, sub=1); p.bloc((.30, -.20, .80), (.20, .36, .21), fe, rot=(-.34, 0, 0), biseau=.035, cuts=1); tr_main(p, .30, -.06, .38, peau); return [p]
def tr_gobelin(e):
    p = Piece(); a, b = ('#4a2f78', '#1d1238') if e else ('#8a5ad0', '#5a3aa0'); peau = '#2b1d45' if e else '#8fd05a'; tr_corps(p, peau, a, b, e)
    for k in (-1, 1): p.tube([(k * .17, 0, .56), (k * .36, .02, .64), (k * .52, .06, .60)], [(.085, .035), (.075, .025), (.006, .004)], peau, n=6, sub=1)
    p.tour((0, 0, .33), [(.17, 0), (.215, .03), (.205, .09), (.14, .11)], '#ff4f7b' if e else '#ffb02e', n=11); p.tube([(.05, .18, .38), (.10, .34, .28)], [(.07, .025), (.05, .015)], '#c23a62' if e else '#e88a1a', n=5, sub=1); [p.tube([(k * .05, .02, .76), (k * .10, .04, .90)], [.045, .006], '#1d1238' if e else '#4a3270', n=5, sub=1) for k in (-1, 0, 1)]
    p.tube([(.29, .34, .26), (.29, -.52, .40)], [.020, .020], '#4a3270' if e else '#a9713f', n=6, sub=1); p.tube([(.29, -.48, .394), (.29, -.60, .413), (.29, -.80, .446)], [(.02, .014), (.075, .024), (.004, .003)], '#ff4f7b' if e else '#eaf6ff', n=6, sub=1, m='lueur' if e else 'toon'); tr_main(p, .29, -.08, .335, peau); return [p]
@modele
def mini_arc(): return tr_elfe(False)
@modele
def mini_marteau(): return tr_nain(False)
@modele
def mini_lance(): return tr_gobelin(False)
@modele
def encre_arc(): return tr_elfe(True)
@modele
def encre_marteau(): return tr_nain(True)
@modele
def encre_lance(): return tr_gobelin(True)
@modele
def encre_tour(): # la tourelle : un gros encrier renverse sur trois pattes, qui crache en cloche
    p = Piece(); [p.tube([(cos(a) * .45, sin(a) * .45, .9), (cos(a) * 1.05, sin(a) * 1.05, .55), (cos(a) * 1.15, sin(a) * 1.15, 0)], [.13, .11, .16], '#4a3270', bas='#1d1238', n=8, sub=2) for a in (pi / 2, pi * 7 / 6, pi * 11 / 6)]
    p.tour((0, 0, .7), [(.05, 0), (.62, .08), (.80, .35), (.74, .80), (.42, 1.05), (.36, 1.30), (.46, 1.42), (.40, 1.50), (.30, 1.46), (.28, 1.20), (.01, 1.15)], '#5a3aa8', bas='#24134e', n=20); p.tour((0, 0, 1.0), [(.80, 0), (.84, .04), (.83, .12), (.78, .15)], '#ff4f7b', n=20, m='lueur')
    for k in (-1, 1): p.boule((k * .27, -.70, 1.36), (.13, .06, .15), '#ff4f7b', m='lueur', sub=2); p.tube([(k * .10, -.76, 1.52), (k * .42, -.68, 1.62)], [.045, .03], '#1d1238', n=6, sub=1)
    return [p]
@modele
def encre_general(): # le grand general, cape et plumet, bien trop fier
    p = Piece(); p.tour((0, 0, 0), [(.55, 0), (.72, .15), (.62, .9), (.44, 1.5), (.30, 1.75), (.05, 1.8)], '#3a2a63', bas='#160d26', n=18); p.tour((0, .06, .05), [(.86, 0), (.78, .5), (.60, 1.2), (.40, 1.72)], '#c23a62', bas='#5a1a44', n=16, ech=(1.05, .92)); p.tour((0, -.10, 0), [(.60, .02), (.64, .4), (.58, 1.1), (.42, 1.6), (.2, 1.72)], '#4a3582', bas='#1d1238', n=16)
    p.boule((0, -.04, 2.05), (.46, .44, .42), '#2b1d45', sub=2); [p.boule((k * .17, -.45, 2.08), (.075, .04, .10), '#ff4f7b', m='lueur', sub=1) for k in (-1, 1)]; p.tube([(-.30, -.36, 1.92), (-.12, -.50, 1.86), (0, -.50, 1.90), (.12, -.50, 1.86), (.30, -.36, 1.92)], [.02, .055, .03, .055, .02], '#a78cff', n=6, sub=2)
    p.tour((0, 0, 2.22), [(.50, 0), (.56, .05), (.46, .10), (.42, .34), (.18, .50), (.01, .52)], '#5b4f86', n=16); p.tube([(0, .05, 2.70), (.05, .16, 3.10), (0, .55, 3.25), (-.05, .85, 2.95)], [(.05, .05), (.16, .10), (.20, .12), (.02, .02)], '#ff4f7b', n=8, sub=3)
    for k in (-1, 1): p.tour((k * .56, -.02, 1.50), [(.02, .16), (.24, .10), (.30, 0), (.26, -.05)], '#5b4f86', n=12); [p.tube([(k * .56 + cos(a) * .27, -.02 + sin(a) * .27, 1.50), (k * .56 + cos(a) * .30, -.02 + sin(a) * .30, 1.32)], [.03, .015], '#ffcb52', n=4, sub=1) for a in (0, 1.05, 2.1, 3.14, 4.2, 5.25)]; p.boule((k * .74, -.24, 1.0), .15, '#2b1d45', sub=2)
    p.tube([(.74, -.10, 1.0), (.74, -1.3, 1.35)], [.035, .035], '#a78cff', n=6, sub=1); p.tube([(.74, -1.2, 1.32), (.74, -1.45, 1.40), (.74, -1.85, 1.52)], [(.04, .03), (.16, .04), (.005, .004)], '#ff4f7b', n=8, sub=2, m='lueur'); return [p]
