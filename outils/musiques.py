# Les musiques d'Aurelune, ecrites pour l'orchestre de orchestre.py. Python de Blender : musiques.py <dossier> [morceau ...] [court]
# Les accords vont une case par mesure ; les melodies s'ecrivent note/duree (en temps), la duree reste jusqu'a la suivante.
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from orchestre import *
AIRS = {}
def air(bpm, mesure=4, salle=1.0, t60=2.3):
    def d(f): AIRS[f.__name__] = (f, bpm, mesure, salle, t60); return f
    return d
# ---- le theme de Haru : il revient partout, deguise
HARU = "a4/1 d5/1.5 e/.5 f#/1 | a5/1.5 f#/.5 d/2 | b4/1 d/1 g/1.5 f#/.5 | e/3 a4/1 | a5/1.5 g/.5 f#/1 d/1 | b5/1.5 a/.5 g/1 b4/1 | e5/1 f#/.5 g/.5 c#/1 e/1 | d/3 -/1"
HARU_ACC = "D | D/F# | G | A7sus4 A7 | D | G | Em7 A7 | D"
HARU_B = "b5/1.5 a/.5 g/1 d/1 | c#6/1.5 b/.5 a/1 e/1 | c#6/1 a/1 e/1 f#/.5 a/.5 | d6/2 b5/2 | b5/1.5 a/.5 g/1 d/1 | bb5/1.5 a/.5 g/1 e/1 | a5/2 f#/1 d/1 | e/3 a4/1"
HARU_B_ACC = "G | A/G | F#m7 | Bm7 | G | Gm6 | D/A | A7"
# ================================================================ la vallee
@air(108)
def prairie(S): # le depart : harpe et flute, puis tout l'orchestre prend la route
    marche = [arpege('harpe', 50, 78, '0 2 1 3 2 4 3 1', .5, .42), basse('basses_pz', '0 . 5 .', 1, .55)]
    section(S, "D | G/D | D | A7sus4", *marche, nappe('altos celli', 50, 67, .28), chant('clarinette', "f#4/2 a/2 | g/2 b/2 | a/2 f#/2 | e/3 -/1", .42), dyn=(.7, .85))
    section(S, HARU_ACC, *marche, chant('flute', HARU, .62), nappe('altos celli', 50, 67, .30), frappe('secoue', '..x...x.', .5, .4), dyn=(.8, .95))
    section(S, HARU_ACC, *marche, chant('violons+hautbois', HARU, .60), chant('clarinette', "f#4/4 | a/4 | g/2 b/2 | a/2 g/2 | f#/4 | d/2 g/2 | g/2 e/2 | f#/3 -/1", .45), nappe('altos celli', 48, 66, .38), frappe('secoue', '..x...x.', .5, .4), frappe('caisse', 'x...o...', .5, .35), frappe('triangle', 'x...............', .5, .4), dyn=(.9, 1.0))
    section(S, HARU_B_ACC, arpege('altos_pz', 50, 74, '0 2 1 2 0 2 1 3', .5, .42), basse('celli+basses', '0 . 5 .', 1, .5), chant('violons', HARU_B, .68), chant('cors', "d4/4 | e/4 | c#/4 | d/2 f#/2 | g/4 | g/2 e/2 | f#/4 | e/3 -/1", .42), nappe('altos altos celli', 50, 67, .36), frappe('caisse', 'x...o...', .5, .4), effet('cresc_c', -2, .4), dyn=(.9, 1.1))
    section(S, "Bm | F#m/A | G | D/F# | Em7 | D/F# | G | A7sus4 A7", arpege('harpe', 47, 76, '0 1 2 3 4 3 2 1', .5, .44), chant('hautbois', "d5/2 c#/1 b/1 | a/2 c#5/2 | b4/1.5 a/.5 g/1 b/1 | a/3 f#4/1 | g/1 a/1 b/1 g/1 | a/1.5 b/.5 d5/2 | b4/1 d5/1 g5/1.5 e/.5 | e/2 c#/2", .55), nappe('altos celli celli', 45, 64, .30), basse('basses_pz', '0 . . .', 1, .5), effet('triangle', 0, .35), dyn=(.75, .9))
    section(S, "G | A | F#m7 | Bm7 | Em7 | D/F# | G | A7sus4", arpege('harpe', 47, 76, '0 1 2 3 4 3 2 1', .5, .42), chant('violon', "b5/3 a/1 | c#6/2 a5/2 | a/1.5 g/.5 f#/1 e/1 | d/3 e/1 | g/1.5 a/.5 b/1 g/1 | a/2 f#/2 | d/1 e/1 g/1 b/1 | a/4", .55), chant('celli', "g3/4 | e/4 | c#/2 e/2 | d/4 | b2/2 d3/2 | f#/4 | g/2 b/2 | a/4", .5), nappe('altos', 55, 69, .28, 2), effet('timb_r', 28, .35, 45, 4), effet('cresc', -3, .5), dyn=(.85, 1.1))
    section(S, HARU_ACC, plaque('altos_sp violons_sp', 57, 76, 'x.xox.xo', .5, .45, 4, .3), basse('celli+basses', '0 5 0 5', 1, .6), chant('violons', HARU, .74, 0, 1), chant('trompette', "d5/4 | f#/2 a/2 | g/4 | e/2 g/2 | f#/4 | g/2 b/2 | g/2 e/2 | f#/3 -/1", .42), chant('cors', "a3/2 d4/2 | f#/4 | d/2 g/2 | e/2 c#/2 | d/4 | d/2 g/2 | e/2 a3/2 | d4/3 -/1", .55), nappe('trombones trombones', 45, 60, .3), frappe('caisse', 'x...x...', .5, .5), frappe('cc_doux', 'x.ox.oxo', .5, .4), effet('cymbale', 0, .5), timbale('0 . 5 .', 1, .45), dyn=(1.05, 1.1))
    section(S, "G | D/F# | Em7 | A7 | G | Gm6 | D | A7sus4", *marche, chant('flute', "b5/1 a/1 g/1 d/1 | f#/2 a/2 | g/1 f#/1 e/1 b4/1 | e5/3 -/1 | d/1 g/1 b/1 a/1 | bb/2 g/2 | f#/4 | e/3 -/1", .5), nappe('altos celli', 50, 67, .34), dyn=(.9, .65))
@air(92, 3)
def aubeclaire(S): # le village au matin, une valse
    v = [basse('basses_pz', '0 . .', 1, .5), plaque('altos_pz', 55, 72, '.xx', 1, .38, 3)]
    t1 = "c5/2 f/1 | a/1.5 g/.5 f/1 | d/2 f/1 | e/1 d/1 c/1 | a4/1 c5/1 f/1 | g/1.5 a/.5 bb/1 | a/1 g/1 e/1 | f/3"; a1 = "F | F/A | Bb | C7 | F | Gm7 | C7 | F"
    t2 = "a5/2 c6/1 | bb5/1 a/1 g/1 | a/1.5 g/.5 f/1 | d/3 | g/2 bb/1 | a/1 g/1 f/1 | g/1 d/1 e/1 | c/3"; a2 = "F | C/E | Dm | Bb | Gm7 | F/A | G7 | C7sus4"
    section(S, "F | Bb/F | F | C7", *v, arpege('harpe', 60, 81, '0 1 2 3 2 1', .5, .32), dyn=(.7, .8))
    section(S, a1, *v, chant('clarinette', t1, .55, -12), arpege('harpe', 60, 81, '0 1 2 3 2 1', .5, .30))
    section(S, a1, *v, chant('flute', t1, .55), chant('clarinette', "a4/3 | c5/3 | bb4/3 | bb/2 g/1 | a/3 | bb/2 d5/1 | c/2 bb4/1 | a/3", .42), nappe('celli celli', 45, 62, .28), dyn=(.85, .95))
    section(S, a2, *v, chant('violons', t2, .52), chant('basson', "f3/3 | e/3 | d/2 f/1 | bb2/3 | g/2 bb/1 | a/3 | b/2 d3/1 | c/3", .45), nappe('altos altos', 55, 70, .30), effet('triangle', 0, .3), dyn=(.9, 1.05))
    section(S, a1, *v, chant('violons', t1, .6), chant('flute', "f5/1 a/1 c6/1 | c/2 a5/1 | bb/1 a/1 f/1 | g/3 | f/1 a/1 c6/1 | bb5/2 d6/1 | c/1 bb5/1 g/1 | a/3", .42), nappe('altos celli celli', 48, 65, .36), chant('cors', "f3/3 | a/3 | bb/3 | c4/3 | a3/3 | g/2 bb/1 | c4/2 bb3/1 | a/3", .38), frappe('tamb', 'x..o..', .5, .3), dyn=(1, 1.05))
    section(S, "Dm | Am/C | Bb | F/A | Gm | Dm/F | Em7b5 | A7", arpege('harpe', 50, 77, '0 1 2 3 4 2', .5, .4), basse('celli', '0 . .', 1, .42), chant('hautbois', "a4/2 d5/1 | c/1 e/1 c/1 | d/1.5 c/.5 bb4/1 | c5/3 | bb4/2 d5/1 | a4/2 f/1 | g/1 bb/1 d5/1 | c#/3", .5), nappe('altos altos', 53, 68, .26), dyn=(.75, .85))
    section(S, "Dm | Am/C | Bb | F/A | Gm7 | F | Gm7 | C7", arpege('harpe', 50, 77, '0 1 2 3 4 2', .5, .4), basse('celli', '0 . .', 1, .42), chant('violon', "f5/2 a/1 | g/1 e/1 c/1 | f/1.5 g/.5 bb/1 | a/3 | bb/1 a/1 g/1 | a/1 f/1 c/1 | d/1 f/1 g/1 | e/3", .5), chant('clarinette', "a4/3 | g/3 | f/3 | c/3 | d/2 f/1 | f/3 | bb/2 a/1 | g/3", .4), nappe('altos altos', 53, 68, .28), dyn=(.85, 1))
    section(S, a1, *v, chant('glock', t1, .5, 12), chant('flute+clarinette', t1, .46), chant('celli', "f3/1 a/1 c4/1 | f/3 | d/2 bb3/1 | c4/2 bb3/1 | a/3 | d4/2 bb3/1 | c4/1 bb3/1 g/1 | a/3", .42), nappe('altos altos', 55, 70, .30), dyn=(.95, .8))
def _guerre(S, basses, v=.6): return [basse(basses, '0 0 8 0 0 0 8 5', .5, v, 33, .5), frappe('caisse', 'X..x..x.', .5, .75), frappe('tumba', 'x..x..x.x..x.xx.', .25, .5), frappe('cc_doux', 'x.xxx.xxx.xxx.xx', .25, .42), frappe('cc', '....x.......x...', .25, .6)]
@air(144)
def combat(S): # la vallee : vif, clair, un peu bravache
    f = _guerre(S, 'celli_sp+basses_sp'); o = plaque('altos_sp violons_sp violons_sp', 57, 79, 'X..x..x.', .5, .5, 4, .3)
    t = "a4/.75 c5/.75 e/1 d/.5 c/.5 b4/.5 | a/1.5 e/.5 g/1 e/1 | f/.75 a/.75 c5/1 b4/.5 a/.5 g/.5 | b/1 d5/1 g/2 | a/1.5 g/.5 e/1 c/1 | d/1 f/1 a/1.5 f/.5 | e/1 c/.5 d/.5 b4/1 e/1 | a/3 -/1"
    a = "Am | C/G | F | G | Am | Dm | E7sus4 E7 | Am"
    section(S, "Am | F | Dm | E7", *f, o, effet('cymbale', 0, .7), chant('cors', "a3/3 e4/1 | c/4 | d/3 f/1 | e/4", .6), effet('cresc_c', -2, .6))
    section(S, a, *f, o, chant('cors+trompette', t, .72), effet('cymbale', 0, .6))
    section(S, a, *f, o, chant('violons', t, .72, 12), chant('trombones', "a3/2 e/2 | g/4 | f/2 a/2 | g/2 b/2 | a/4 | f/2 d/2 | e/2 g#/2 | a/3 -/1", .55), nappe('altos celli', 52, 67, .4), dyn=(1, 1.08))
    section(S, "F | G | Em | Am | F | G | C | E7", basse('celli_sp+basses_sp', '0 0 8 0 0 0 8 5', .5, .6, 33, .5), chant('violons+flute', "c6/2 a5/1 f/1 | b5/2 g/1 d/1 | b5/1.5 a/.5 g/1 e/1 | a/2 e/2 | c6/2 a5/1 f/1 | b5/1.5 c6/.5 d/1 b5/1 | c6/2 g5/2 | g#/2 b/2", .72), nappe('cors cors trombones', 50, 67, .5), arpege('altos_sp', 57, 76, '0 1 2 1', .25, .4), frappe('caisse', 'X...x...', .5, .7), frappe('cc_doux', 'x.xxx.xxx.xxx.xx', .25, .4), timbale('0 . 5 0', 1, .55), effet('cymbale', 0, .7), effet('cresc_c', -2, .7), dyn=(1, 1.12))
    section(S, "Dm | Dm | Am | Am | Bb | Bb | E7 | E7", basse('basses_sp+tuba', '0 . . 0 . . 0 .', .5, .6, 33, .6), frappe('caisse', 'X..x..x.', .5, .7), frappe('tumba', 'x.xxx.xxx.xxx.xx', .25, .5), frappe('conga', '..x...x...x..xx.', .25, .5), chant('basson+celli', "d3/.5 f/.5 a/1 g/.5 f/.5 e/1 | f/1 d/1 a2/2 | c3/.5 e/.5 a/1 g/.5 e/.5 c/1 | a2/4 | bb/.5 d3/.5 f/1 bb/.5 a/.5 f/1 | d/1 f/1 bb/2 | b2/.5 e3/.5 g#/1 b/.5 g#/.5 e/1 | g#/1 b/1 e4/2", .7), plaque('violons_tr altos_tr', 60, 76, 'x.......', .5, .4, 3, 4), effet('timb_r', 28, .6, 40, 4), effet('cresc', -4, .7), dyn=(.8, 1.1))
    section(S, a, *f, o, chant('trompette', t, .75), chant('violons+flute', t, .6, 12), chant('violons', "e5/2 a/2 | g/4 | a/2 c6/2 | b5/2 d6/2 | c/4 | a5/2 d6/2 | b5/2 g#/2 | a/3 -/1", .6), chant('cors', "c4/4 | e/4 | c/4 | d/4 | c/4 | d/2 f/2 | e/2 d/2 | c/3 -/1", .6), effet('cymbale', 0, .8), effet('cymbale', 16, .7), timbale('0 . . 5', 1, .55), dyn=(1.1, 1.15))
@air(152)
def gardien(S): # la Sentinelle : de la pierre qui marche, mi phrygien
    ost = basse('celli_sp+basses_sp+tuba', '0 . 0 0 . 0 0 .', .5, .62, 28, .5); t = [frappe('caisse', 'X.....x.X...x...', .25, .85), frappe('log_b', 'x..x..x...x..x..', .25, .6), frappe('enclume', '............x...', .25, .35)]
    m = "e4/2 f/1 g/1 | f/3 d/1 | e/2 b4/2 | a/1.5 g/.5 f/2 | e/2 g/1 b/1 | c5/3 a4/1 | b/2 f#/1 a/1 | g/2 f/2"; a = "Em | F | Em | F | Em | Am | B7 | Em F"
    section(S, "Em | F | Em | F", ost, *t, plaque('violons_tr altos_tr', 59, 77, 'x.......', .5, .45, 3, 4), effet('gong', 0, .7), dyn=(.8, 1))
    section(S, a, ost, *t, chant('trombones', m, .75, -12), chant('cors', m, .7), effet('cymbale', 0, .6), dyn=(.95, 1.05))
    section(S, a, ost, *t, chant('violons+trompette', m, .72, 12), chant('trombones', "e3/4 | f/4 | g/2 e/2 | f/2 a/2 | g/2 e/2 | a/4 | b/2 d#/2 | e/2 f/2", .6), arpege('altos_sp', 55, 74, '0 1 2 3 2 1 2 1', .25, .4), nappe('choeur choeur choeur', 55, 72, .4), effet('cymbale', 0, .7), dyn=(1.05, 1.1))
    section(S, "C | D | Bm | Em | C | D | B7sus4 | B7", basse('celli+basses', '0 . 0 .', 1, .6, 28), chant('violons', "e5/1.5 d/.5 c/1 g/1 | f#5/1.5 e/.5 d/1 a/1 | b4/2 d5/1 f#/1 | g/3 b/1 | c6/1.5 b5/.5 g/1 e/1 | d6/1.5 c/.5 a5/1 f#/1 | e/2 a/1 b/1 | d#/4", .75), nappe('cors cors trombones', 48, 66, .55), nappe('choeur choeur', 60, 74, .4), frappe('caisse', 'X...x...', .5, .75), timbale('0 0 5 0', 1, .55), effet('cresc', -4, .8), effet('cymbale', 0, .8), dyn=(1, 1.15))
    section(S, "Em | Em | F | F | Em | Em | F | B7", basse('basses_sp', '0 . . . 0 . 5 .', .5, .55, 28, .5), frappe('log_b', 'x..x..x.', .5, .6), frappe('log_h', '..x..x.x', .5, .45), chant('basson+celli', "b3/1 e4/1 g/1 f#/1 | e/3 -/1 | a3/1 c4/1 f/1 e/1 | c/3 -/1 | b3/1 e4/1 b/1 g/1 | e/2 g/2 | a/1 f/1 c/1 a3/1 | b/4", .6), plaque('violons_tr altos_tr', 59, 76, 'x.......', .5, .35, 3, 4), effet('timb_r', 24, .6, 40, 8), effet('cresc_l', -6, .7), dyn=(.7, 1.05))
    section(S, a, ost, *t, chant('trompette+violons', m, .8, 12), chant('cors', "b3/2 a/1 b/1 | c4/4 | b3/2 e4/2 | c/2 f/2 | b3/2 e4/2 | e/4 | d#/2 f#/2 | e/2 c/2", .65), chant('trombones', "e3/4 | f/4 | g/2 e/2 | f/2 a/2 | g/2 e/2 | a/4 | b/2 d#/2 | e/2 f/2", .65), nappe('choeur choeur choeur', 57, 76, .5), effet('cymbale', 0, .9), effet('cymbale', 16, .7), timbale('0 . 0 5', 1, .6), dyn=(1.12, 1.15))
@air(76, 4, 1.35, 3.4)
def temple(S): # le temple sous la colline : des gouttes, des piliers, le theme de Haru en mineur
    g = arpege('marimba', 57, 81, '0 . 2 3 . 1 . 2', .5, .34); h = "a4/1 d5/1.5 e/.5 f/1 | a5/1.5 f/.5 d/2 | bb4/1 d/1 g/1.5 f/.5 | e/3 a4/1 | a5/1.5 g/.5 f/1 d/1 | bb5/1.5 a/.5 g/1 bb4/1 | e5/1 f/.5 g/.5 c#/1 e/1 | d/3 -/1"; a = "Dm | Dm/F | Gm | A7sus4 A | Dm | Gm | Em7b5 A7 | Dm"
    section(S, "Dm | Bb/D | Gm/D | A7/D", g, basse('basses', '0 . . .', 1, .45), effet('carillon', 0, .35), effet('celesta', 6, .5, 81), effet('celesta', 14, .5, 85), dyn=(.7, .8))
    section(S, a, g, chant('clarinette', h, .5), nappe('altos celli celli', 45, 65, .30), basse('basses', '0 . . .', 1, .4), dyn=(.75, .9))
    section(S, "Bb | F/A | Gm | Dm | Eb | Bb/D | Em7b5 | A7", nappe('choeur choeur choeur', 53, 72, .42), arpege('harpe', 50, 77, '0 1 2 3 4 3 2 1', .5, .36), basse('celli+basses', '0 . . .', 1, .42), chant('hautbois', "d5/3 f/1 | c/3 a4/1 | bb/2 d5/1 g/1 | f/3 e/1 | g/3 eb/1 | d/2 f/2 | e/1.5 d/.5 bb4/2 | c#5/4", .48), effet('triangle_d', 0, .3), dyn=(.8, 1))
    section(S, a, g, chant('violon', h, .52), chant('celli', "d3/4 | f/4 | g/2 bb/2 | a/4 | d4/2 a3/2 | g/4 | bb/2 a/2 | d/4", .45), nappe('altos altos', 55, 70, .3), effet('gong', 0, .3), dyn=(.9, 1))
    section(S, "Dm | C/D | Bb/D | A/D | Dm | Gm/D | Eb/D | A7/D", basse('basses', '0 . . .', 1, .45), effet('celesta', 1, .5, 86), effet('celesta', 5, .5, 84), effet('celesta', 9, .5, 82), effet('celesta', 13.5, .5, 81), chant('flute', "-/4 | -/4 | -/4 | -/2 e5/1 f/1 | a/3 f/1 | g/2 d/2 | bb/2.5 a/.5 g/1 | e/4", .45), nappe('violons_tr altos_tr altos_tr', 57, 74, .25), effet('log_b', 0, .4), effet('log_b', 8, .4), effet('log_b', 16, .4), dyn=(.65, .8))
    section(S, a, g, nappe('choeur choeur choeur choeur', 50, 74, .45), chant('cors', h, .5, -12), basse('celli+basses', '0 . . .', 1, .45), arpege('harpe', 62, 86, '0 1 2 3 4 3 2 1', .5, .3), effet('timb_r', 24, .4, 45, 4), dyn=(.95, .8))
# ================================================================ Haru : l'ecran-titre, le monde d'avant, la chute
@air(72, 4, 1.2, 2.8)
def titre(S): # le theme de Haru au piano, puis les cordes l'emportent
    p = arpege('piano', 45, 74, '0 1 2 3 4 3 2 1', .5, .36)
    section(S, "D | G/D | D | A7sus4", p, effet('glock', 6, .4, 86), effet('glock', 14, .4, 93), dyn=(.7, .8))
    section(S, HARU_ACC, p, chant('piano', HARU, .55), nappe('celli celli', 45, 60, .25), dyn=(.8, .95))
    section(S, HARU_B_ACC, p, chant('violon', HARU_B, .52), chant('celli', "g3/4 | e/4 | c#/4 | d/2 f#/2 | g/4 | g/2 e/2 | f#/4 | e/4", .42), nappe('altos altos', 55, 69, .28), effet('cresc', -3, .4), dyn=(.85, 1.1))
    section(S, HARU_ACC, arpege('harpe', 45, 78, '0 1 2 3 4 3 2 1', .5, .4), chant('violons', HARU, .66), chant('cors', "a3/2 d4/2 | f#/4 | d/2 g/2 | e/2 c#/2 | d/4 | d/2 g/2 | e/2 a3/2 | d4/3 -/1", .5), nappe('altos altos celli', 50, 67, .42), basse('basses', '0 . 5 .', 1, .45), nappe('choeur choeur choeur', 57, 74, .35), effet('cymbale', 0, .35), dyn=(1.1, 1.1))
    section(S, "Bm | F#m/A | G | A7sus4 A7", p, chant('flute', "d5/3 f#/1 | c#/3 a4/1 | b/2 d5/2 | d/2 c#/2", .45), nappe('altos celli', 50, 66, .28), dyn=(.85, .7))
@air(66, 4, .9)
def atelier(S): # la boutique de Papi, sous la pluie
    p = arpege('piano', 48, 72, '0 2 1 3 2 1', .5, .32); h = "e5/1 g/1 c6/1.5 b5/.5 | a/2 e/2 | f/1 a/1 g/1.5 f/.5 | e/3 -/1"
    section(S, "Am | F | Dm7 | E7sus4 E7", p, effet('celesta', 4, .5, 88), effet('celesta', 9, .5, 84), effet('vent', 0, .5, 60, 9), effet('vent', 7, .5, 62, 8), dyn=(.8, .9))
    section(S, "C | F | Dm7 | C", p, chant('celesta', h, .55), nappe('altos celli', 48, 65, .25), effet('vent', 0, .5, 60, 9), effet('vent', 7, .5, 64, 8))
    section(S, "Am | F | Dm7 G7 | C", p, chant('clarinette', "e5/2 c/2 | a4/1 c5/1 f/2 | e/1 d/1 b4/2 | c5/4", .45), chant('celesta', "-/2 e6/2 | -/2 c6/2 | -/4 | -/2 g5/2", .4), nappe('altos celli', 48, 65, .3), effet('vent', 2, .5, 60, 9))
    section(S, "Am | F | Dm7 | E7sus4 E7", p, chant('violon', "e5/3 a/1 | g/2 f/2 | a/1.5 g/.5 f/1 d/1 | e/4", .42), nappe('altos celli', 48, 65, .3), effet('vent', 1, .5, 60, 9), dyn=(.95, .8))
@air(96, 4, 1.4, 3.6)
def chute(S): # entre les deux mondes : le choeur, la harpe et une lune trop grande
    h = arpege('harpe', 50, 90, '0 1 2 3 4 5 6 7', .5, .45); c = nappe('choeur choeur choeur choeur', 50, 76, .55)
    section(S, "Dadd9 | G/D | A/D | Dadd9", h, c, basse('basses', '0 . . .', 1, .55), effet('timb_r', 0, .5, 38, 6), effet('cresc_l', 4, .6), effet('vent', 0, .8, 60, 14), dyn=(.7, 1))
    section(S, "Bm | G | D/F# | A7sus4 | G | Gm6 | D/A | A7", h, c, chant('violons', "f#5/2 b/2 | b/1 a/1 g/2 | a/2 d6/2 | e/3 d/1 | b5/2 d6/2 | bb5/3 a/1 | a/2 f#/2 | e/4", .68), chant('cors', "d4/4 | b3/4 | a/4 | d4/4 | b3/2 d4/2 | d/2 e/2 | f#/4 | e/4", .55), basse('celli+basses', '0 . 5 .', 1, .55), effet('cymbale', 0, .5), effet('vent', 8, .8, 62, 14), effet('cresc', -4, .6), dyn=(1, 1.15))
    section(S, "D | D/F# | G | Gm6", h, nappe('choeur choeur', 57, 74, .45), chant('flute', "a5/2 d6/2 | a5/4 | b/2 d6/2 | bb5/4", .5), effet('carillon', 0, .4), nappe('altos_tr altos_tr', 55, 70, .25), effet('vent', 0, .7, 60, 14), dyn=(.9, .65))
# ================================================================ la foret de Sylve
@air(90, 4, 1.1, 2.6)
def sylve(S): # la dorien : la harpe marche, la foret regarde
    m = [arpege('harpe', 45, 76, '0 2 1 3 4 3 2 1', .5, .44), basse('basses_pz', '0 . . 5', 1, .45), frappe('conga_t', 'x..x..x.', .5, .4)]
    t = "e5/1.5 f#/.5 g/1 e/1 | d/2 b4/1 d5/1 | f#/1.5 e/.5 d/1 a4/1 | c5/1 b4/.5 c5/.5 a4/2 | a5/1.5 g/.5 f#/1 e/1 | g/1 f#/.5 d/.5 b4/2 | d5/1 e/.5 f#/.5 a/1 f#/1 | e/3 -/1"; a = "Am | G | D/F# | Am | Am | G | D | Am"
    section(S, "Am | D/A | Am | D/A", *m, effet('kalimba', 2.5, .5, 88), effet('kalimba', 7, .5, 90), effet('kalimba', 11.5, .5, 93), dyn=(.7, .8))
    section(S, a, *m, chant('flute', t, .55), nappe('altos celli', 50, 66, .26), dyn=(.8, .95))
    section(S, "F | C/E | Dm | Am | F | C | G | E7sus4 E7", *m, chant('violons', "a5/2 c6/1 a5/1 | g/3 e/1 | f/1.5 e/.5 d/1 f/1 | e/3 c/1 | f/2 a/2 | g/1 e/1 c/2 | d/1 g/1 b/1 d6/1 | a5/2 g#/2", .5), chant('clarinette', "c5/4 | c/4 | a4/4 | c5/4 | a4/4 | g/2 e/2 | b/4 | b/4", .38), nappe('altos celli celli', 48, 66, .32), frappe('secoue', '..x...x.', .5, .35), dyn=(.85, 1.05))
    section(S, a, *m, chant('hautbois', t, .52), chant('violon', "-/2 c6/2 | b5/4 | a/4 | e/4 | -/2 e/2 | d/4 | f#/2 a/2 | c6/3 -/1", .4), nappe('altos altos celli', 48, 67, .3), frappe('log_h', 'x..o..x.', .5, .3), dyn=(.95, 1))
    section(S, "Fmaj7 | Em7 | Fmaj7 | Em7 | Dm7 | Em7 | Fmaj7 | E7sus4", arpege('kalimba', 60, 84, '0 2 . 3 1 . 4 2', .5, .42), nappe('choeur choeur choeur', 55, 72, .38), basse('celli', '0 . . .', 1, .35), chant('flute', "-/4 | b5/3 a/1 | g/1 a/1 e/2 | -/4 | f/1.5 g/.5 a/2 | g/2 b/2 | c6/1.5 b5/.5 a/2 | a/4", .42), dyn=(.7, .85))
    section(S, a, *m, chant('violons+flute', t, .6), chant('cors', "a3/4 | b/4 | a/4 | e4/2 c/2 | a3/4 | g/2 b/2 | a/2 d4/2 | c/3 -/1", .42), chant('celli', "a2/2 e3/2 | g/4 | f#/4 | e/4 | c/4 | b2/4 | d3/2 f#/2 | e/3 -/1", .42), nappe('altos altos', 55, 69, .34), frappe('secoue', '..x...x.', .5, .4), frappe('caisse', 'x.......', .5, .35), dyn=(1.05, .8))
@air(70, 4, 1.3, 3.0)
def sylverine(S): # le village dans les arbres : une berceuse
    h = arpege('harpe', 48, 79, '0 1 2 3 4 3 2 1', .5, .38); t = "g5/2 e/1 d/1 | c/2 e/2 | a/1.5 g/.5 f/1 e/1 | d/3 e/1 | g/1 c6/2 b5/1 | a/2 e/2 | f/1 e/1 d/1 b4/1 | c5/3 -/1"; a = "C | Am7 | Fmaj7 | G | C/E | Am7 | Dm7 G7 | C"
    section(S, "C | F/C | C | G7sus4", h, effet('glock', 4, .35, 91), effet('glock', 12, .35, 86), dyn=(.7, .8))
    section(S, a, h, chant('clarinette', t, .48, -12), nappe('altos altos celli', 48, 66, .24), dyn=(.8, .9))
    section(S, a, h, chant('violon', t, .48), nappe('choeur choeur choeur', 52, 70, .36), basse('celli', '0 . 5 .', 1, .32), dyn=(.9, 1))
    section(S, "F | Em7 | Dm7 | C | Fm6/Ab | C/G | Dm7 | G7sus4 G7", h, chant('flute', "c6/2 a5/1 f/1 | g/2 b/2 | a/1.5 g/.5 f/1 d/1 | e/3 g/1 | ab/2 f/1 d/1 | e/2 g/2 | f/1 a/1 c6/1 a5/1 | c6/2 b5/2", .48), chant('celli', "f3/4 | e/4 | d/2 f/2 | e/4 | f/4 | g/4 | f/2 a/2 | g/4", .4), nappe('altos altos', 55, 69, .3), dyn=(.85, 1.05))
    section(S, a, h, chant('glock', t, .4, 12), chant('violons', t, .42), chant('clarinette', "e4/4 | g/4 | a/2 c5/2 | b4/4 | c5/4 | c/4 | a4/2 g/2 | e/3 -/1", .4), nappe('choeur choeur choeur', 52, 72, .36), basse('celli+basses', '0 . 5 .', 1, .35), dyn=(1, .75))
@air(80, 4, 1.35, 3.2)
def racines(S): # l'Arbre-Mere : du bois creux, des gouttes, une voix
    g = arpege('marimba', 52, 79, '0 . 2 . 1 3 . 2', .5, .38); r = [frappe('log_b', 'x.....x...x.....', .25, .5), frappe('log_h', '...x....x..x..x.', .25, .3)]; a = "Em | D | C | Bsus4 B7"; t = "b4/1 e5/2 f#/1 | f#/1 d/1 a4/2 | c5/1 e/2 g/1 | f#/2 d#/2 | e/1 g/2 a/1 | a/1.5 f#/.5 d/2 | e/1 g/1 c6/2 | b5/2 a/1 f#/1"
    section(S, a, g, r[0], effet('celesta', 7, .4, 83), effet('celesta', 14.5, .4, 90), basse('basses', '0 . . .', 1, .4), dyn=(.65, .8))
    section(S, a + " | " + a, g, *r, chant('clarinette', t, .5), nappe('celli celli', 45, 60, .3), basse('basses', '0 . . .', 1, .4), dyn=(.8, .95))
    section(S, "Am | Em | C | G/B | Am | Em | F#m7b5 | B7", nappe('choeur choeur choeur choeur', 50, 74, .45), arpege('harpe', 45, 76, '0 1 2 3 4 3 2 1', .5, .36), chant('violons', "e5/3 c/1 | b4/3 e5/1 | g/2 e/2 | d/3 b4/1 | c5/1 e/1 a/2 | g/2 e/2 | c/2 e/1 a/1 | f#/2 d#/2", .48), basse('celli+basses', '0 . . .', 1, .42), r[0], dyn=(.85, 1.1))
    section(S, a, frappe('log_b', 'x..x..x.x..x..x.', .25, .5), frappe('log_h', '..x..x....x..x.x', .25, .4), frappe('quinto', '......x.......x.', .25, .35), frappe('conga_t', 'x.xxx.xxx.xxx.xx', .25, .25), chant('basson', "e3/1.5 g/.5 b/2 | a/1 f#/1 d/2 | c/1.5 e/.5 g/2 | f#/1 a/1 b/2", .5), g, dyn=(.8, .95))
    section(S, a + " | " + a, g, *r, chant('flute+violon', t, .5, 12), chant('cors', "g3/4 | a/4 | g/4 | f#/4 | b/4 | a/4 | g/2 e/2 | f#/4", .42), nappe('altos celli celli', 48, 67, .34), nappe('choeur choeur', 55, 71, .32), basse('basses', '0 . . .', 1, .45), dyn=(1, .75))
@air(290, 6)
def combat_foret(S): # six croches qui galopent entre les troncs, re mineur
    f = [basse('celli_sp+basses_sp', '0 . 0 5 . 8', 1, .6, 33, .5), frappe('caisse', 'X....x', 1, .65), frappe('tumba', 'x.xx.x', 1, .5), frappe('log_h', '.x..xx', 1, .4), frappe('tamb', '...X..', 1, .5)]; o = plaque('altos_sp violons_sp violons_sp', 57, 79, 'x.xx.x', 1, .45, 4, .6)
    t = "a4/2 d5/1 f/2 e/1 | d/2 a4/1 f/3 | g/2 bb/1 d5/2 c/1 | a4/6 | a/2 d5/1 f/2 g/1 | a/2 f/1 d/3 | e/2 c#/1 a4/2 e5/1 | d/5 -/1"; a = "Dm | Dm/F | Gm | A7 | Dm | Bb | A7 | Dm"
    section(S, "Dm | C | Bb | A7", *f, o, effet('cymbale', 0, .7), effet('cresc_c', -4, .6), dyn=(.95, 1))
    section(S, a, *f, o, chant('hautbois+clarinette', t, .75), chant('cors', "d4/6 | a3/6 | bb/6 | c#4/6 | d/6 | d/3 bb3/3 | a/6 | a/5 -/1", .45))
    section(S, a, *f, o, chant('violons', t, .78, 12), chant('cors', "f4/6 | d/6 | d/3 bb3/3 | e4/6 | f/6 | f/3 d/3 | e/3 c#/3 | d/5 -/1", .62), effet('cymbale', 0, .6), dyn=(1.02, 1.1))
    section(S, "Bb | C | Am | Dm | Bb | C | A | A7", f[1], f[4], frappe('conga_t', 'xxxxxx', 1, .35), basse('celli+basses', '0 . . 5 . .', 1, .55, 33), arpege('altos_sp', 57, 77, '0 1 2 3 2 1', 1, .45), chant('flute+violons', "f5/3 bb/3 | g/3 c6/3 | e/2 d/1 c/3 | d/3 a5/3 | bb/2 a/1 g/2 f/1 | g/2 a/1 bb/2 g/1 | a/6 | a/3 g/3", .7), nappe('cors cors trombones', 50, 67, .48), effet('cymbale', 0, .7), effet('cresc', -9, .7), dyn=(1, 1.15))
    section(S, "Gm | Gm | Dm | Dm | Eb | Eb | A7 | A7", frappe('log_b', 'x..x.x', 1, .6), frappe('log_h', '.xx.x.', 1, .5), frappe('caisse', 'X.....', 1, .6), basse('basses_pz', '0 . . 5 . .', 1, .6), chant('basson+clarinette', "g3/2 bb/1 d4/3 | c/2 bb3/1 g/3 | f/2 a/1 d4/3 | c/2 a3/1 f/3 | g/2 bb/1 eb4/3 | d/2 bb3/1 g/3 | a/3 c#4/3 | e/6", .65), plaque('violons_tr altos_tr', 58, 75, 'x.....', 1, .38, 3, 6), effet('timb_r', 36, .6, 45, 12), effet('cresc', -9, .7), dyn=(.75, 1.05))
    section(S, a, *f, o, chant('trompette', t, .7), chant('violons+flute', t, .75, 12), chant('trombones', "d3/6 | f/6 | g/3 d/3 | e/6 | f/6 | f/3 d/3 | e/3 c#/3 | d/5 -/1", .6), chant('cors', "f4/6 | d/6 | d/3 bb3/3 | e4/6 | f/6 | f/3 d/3 | e/3 c#/3 | d/5 -/1", .6), effet('cymbale', 0, .85), effet('cymbale', 24, .7), timbale('0 . . 5 . .', 1, .5), dyn=(1.12, 1.15))
@air(310, 7)
def gardien_ronce(S): # la Ronce boite : sept croches, jamais ou on l'attend, sol mineur
    f = [basse('celli_sp+basses_sp', '0 . 8 . 0 0 5', 1, .62, 31, .5), frappe('caisse', 'X...X..', 1, .75), frappe('log_b', 'x.x.xx.', 1, .55), frappe('conga', '..x...x', 1, .5), frappe('guiro', '....x..', 1, .4)]; o = plaque('altos_sp violons_sp violons_sp', 55, 77, 'x.x.xx.', 1, .48, 4, .6)
    t = "g4/2 bb/2 d5/3 | eb/2 d/2 bb4/3 | c5/2 eb/2 g/3 | f#/4 d/3 | g/2 f/2 d/3 | eb/2 c/2 g4/3 | a/2 c5/2 f#4/3 | g/7"; a = "Gm | Eb | Cm | D7 | Gm | Cm | D7 | Gm"
    section(S, "Gm | Ab | Gm | Ab", *f, plaque('violons_tr altos_tr', 56, 75, 'x......', 1, .45, 3, 7), effet('gong', 0, .6), effet('cresc_c', -5, .6), dyn=(.8, 1))
    section(S, a, *f, o, chant('basson+celli', t, .75, -12), chant('clarinette', t, .55))
    section(S, a, *f, o, chant('violons+hautbois', t, .75, 12), chant('trombones', "g3/7 | g/7 | eb/7 | f#/4 d/3 | g/7 | eb/7 | f#/7 | g/7", .6), effet('cymbale', 0, .7), dyn=(1.02, 1.1))
    section(S, "Eb | Bb/D | Cm | Gm | Ab | Eb/G | D7sus4 | D7", basse('celli+basses', '0 . . . 5 . .', 1, .55, 31), frappe('caisse', 'X...x..', 1, .65), arpege('harpe', 50, 80, '0 1 2 3 4 3 2', 1, .5), chant('violons', "bb5/4 g/3 | f/4 bb/3 | c6/4 g5/3 | bb/7 | c6/4 ab5/3 | bb/4 g/3 | a/4 g/3 | f#/7", .72), nappe('choeur choeur choeur', 55, 74, .45), nappe('cors cors trombones', 48, 65, .5), effet('cresc', -10, .7), effet('cymbale', 0, .6), dyn=(1, 1.12))
    section(S, "Gm | Gm | Ab | Ab | Gm | Gm | D7 | D7", *f[1:], basse('basses_pz', '0 . 5 . 0 . .', 1, .6), arpege('xylo', 67, 91, '0 . 2 . 1 . 3', 1, .4), chant('basson_st', "g3/1 -/1 bb/1 -/1 d4/1 d/1 -/1 | c/1 -/1 bb3/1 -/1 g/3 | ab/1 -/1 c4/1 -/1 eb/1 eb/1 -/1 | c/1 -/1 ab3/1 -/1 eb/3 | g/1 -/1 bb/1 -/1 d4/1 d/1 -/1 | d/1 -/1 bb3/1 -/1 g/3 | f#/1 -/1 a/1 -/1 c4/1 c/1 -/1 | a3/2 c4/2 d/3", .65), effet('timb_r', 42, .6, 38, 14), effet('cresc', -10, .7), dyn=(.75, 1))
    section(S, a, *f, o, chant('trompette', t, .75), chant('violons+flute', t, .7, 12), chant('cors', "d4/7 | bb3/7 | c4/7 | c/7 | d/7 | c/7 | a3/7 | d4/7", .65), chant('trombones+tuba', "g2/7 | eb3/7 | c/7 | d/7 | g2/7 | c3/7 | d/7 | g2/7", .62), nappe('choeur choeur', 58, 74, .45), effet('cymbale', 0, .9), effet('cymbale', 28, .7), timbale('0 . . . 5 . .', 1, .55), dyn=(1.12, 1.15))
# ================================================================ les nains : cuivres, enclume, choeur grave
@air(84, 4, 1.3, 3.2)
def mines(S): # les galeries : une lampe, un echo, l'enclume tres loin
    m = arpege('marimba', 47, 74, '0 . . 2 . 1 . 3', .5, .4); e = frappe('enclume', '............x.o.', .5, .35); a = "Bm | G | Em | F#7sus4 F#7"; t = "f#4/1.5 b/.5 c#5/1 d/1 | b4/3 a/1 | g/1.5 b/.5 e5/1 d/1 | c#/2 a#4/2 | b/1 d5/1 f#/1.5 e/.5 | d/2 b4/2 | e5/1 d/.5 b4/.5 g/2 | f#/4"
    section(S, a, m, e, basse('basses', '0 . . .', 1, .42), effet('vent', 0, .6, 60, 14), dyn=(.7, .8))
    section(S, a + " | " + a, m, e, chant('cors', t, .5), nappe('altos celli celli', 45, 62, .3), basse('basses_pz', '0 . . 5', 1, .5), dyn=(.8, .95))
    section(S, "D | A/C# | Em | Bm | G | D/F# | Em7 | F#7sus4 F#7", arpege('harpe', 47, 78, '0 1 2 3 4 3 2 1', .5, .4), chant('violon', "f#5/2 a/1 f#/1 | e/3 c#/1 | b4/1 e5/1 g/1.5 f#/.5 | d/4 | b/1 d/1 g/2 | f#/1 e/.5 d/.5 a4/2 | b/1 d5/1 e/1 g/1 | f#/2 e/2", .5), chant('celli', "d3/4 | c#/4 | e/2 g/2 | f#/4 | g/2 b2/2 | a/2 d3/2 | e/4 | f#/4", .42), nappe('altos altos', 54, 69, .3), basse('basses', '0 . . .', 1, .4), dyn=(.85, 1.05))
    section(S, a + " | " + a, m, e, nappe('choeur choeur choeur choeur', 45, 69, .46), chant('clarinette', "-/2 f#5/2 | d/4 | -/2 b4/2 | b/2 a#/2 | -/2 b/2 | g/4 | -/2 e/2 | f#/4", .45), basse('celli+basses', '0 . . .', 1, .42), frappe('log_b', 'x.......', .5, .4), dyn=(.95, 1))
    section(S, a, m, basse('basses_pz', '0 . . .', 1, .5), chant('basson', "b2/2 d3/1 f#/1 | g/3 f#/1 | e/2 g/1 b/1 | a#/2 f#/2", .48), effet('vent', 0, .7, 58, 14), e, dyn=(.85, .7))
@air(104)
def braseval(S): # la chanson des forgerons
    b = [basse('tuba+basses_pz', '0 . 5 .', 1, .6), frappe('enclume', '..x...x.', .5, .45), frappe('caisse', 'x...x...', .5, .5), frappe('tamb', '..x...xx', .5, .35)]
    t = "d4/1 f#/.5 g/.5 a/1.5 f#/.5 | b/1 a/.5 f#/.5 d/2 | e/1 g/.5 a/.5 b/1 a/1 | a/3 -/1 | d5/1 a4/.5 b/.5 a/1 f#/1 | g/1 b/.5 a/.5 g/2 | f#/1 a/1 e/1 c#/1 | d/3 -/1"; a = "D | Bm | Em7 | A | D | G | A7 | D"
    section(S, "D | D | G | A7", *b, plaque('cors_st', 54, 69, '..x...x.', .5, .45, 3, .4), dyn=(.8, .9))
    section(S, a, *b, chant('cors', t, .62), plaque('altos_pz', 55, 71, '..x...x.', .5, .42, 3), dyn=(.9, 1))
    section(S, a, *b, chant('violons+clarinette', t, .58, 12), chant('trombones', "d3/2 a/2 | f#/4 | g/2 e/2 | a/2 c#/2 | d/2 f#/2 | g/2 d/2 | e/2 a/2 | d/3 -/1", .5), plaque('altos_sp', 55, 71, '..x...x.', .5, .4, 3), nappe('choeur choeur choeur', 45, 64, .32), dyn=(1, 1.05))
    section(S, "G | D/F# | Em | A | G | D/F# | E7 | A7", arpege('harpe', 50, 76, '0 2 1 3 2 4 3 2', .5, .42), basse('celli+basses', '0 . 5 .', 1, .45), chant('trompette', "b4/2 d5/1 b4/1 | a/3 f#/1 | g/1 a/.5 b/.5 e/2 | a/3 -/1 | b/2 d5/1 g/1 | f#/2 d/2 | e/1 d/.5 b4/.5 g#/2 | a/4", .5), chant('celli', "g3/4 | f#/4 | e/4 | c#/2 e/2 | g/4 | a/2 f#/2 | g#/4 | g/4", .45), nappe('altos altos', 55, 69, .34), frappe('triangle', '..x...x.', .5, .35), dyn=(.85, 1.05))
    section(S, a, *b, nappe('choeur choeur choeur choeur', 45, 69, .4), chant('cors+trombones', t, .68, -12), chant('violons', "f#5/2 a/2 | d6/4 | b5/2 g/2 | e/4 | f#/2 a/2 | b/2 d6/2 | c#/2 a5/2 | f#/3 -/1", .5), frappe('cc_doux', 'x.xxx.xx', .5, .4), dyn=(1.08, 1.1))
    section(S, "G | A | D | D", *b, chant('flute', "b5/1 a/1 g/1 b/1 | a/3 -/1 | f#/1 g/1 a/1 d/1 | a/3 -/1", .45), plaque('altos_pz', 55, 71, '..x...x.', .5, .4, 3), dyn=(.9, .75))
@air(88, 4, 1.25, 2.8)
def fourneau(S): # le grand soufflet respire, une mesure sur deux
    f = [effet('vent', 0, .8, 55, 6), effet('vent', 8, .8, 55, 6), effet('vent', 16, .8, 55, 6), effet('vent', 24, .8, 55, 6)]; r = [frappe('caisse', 'x.....x.', .5, .55), frappe('enclume', '..x..x....x..xx.', .25, .28), frappe('frein', '........x.......', .25, .35)]
    o = basse('celli+basses', '0 . . 0 . . 5 .', .5, .5, 28); a = "Em | C | Am | B7sus4 B7"; t = "b4/1.5 c5/.5 b4/1 g/1 | e/3 g/1 | a/1.5 b/.5 c5/1 a/1 | f#/2 d#/2 | e/1 g/1 b/1.5 a/.5 | g/2 c5/2 | e/1.5 d/.5 c/1 a4/1 | b/4"
    section(S, a, *r, o, *f[:2], dyn=(.75, .9))
    section(S, a + " | " + a, *r, o, *f, chant('trombones', t, .56, -12), plaque('altos_sp', 52, 67, 'x.xx.xx.', .5, .35, 3), dyn=(.9, 1))
    section(S, "C | D | Em | Em | C | D | B7sus4 | B7", o, frappe('caisse', 'x...x...', .5, .5), nappe('cors cors trombones', 48, 65, .45), chant('violons', "g5/2 e/2 | a/2 f#/2 | b/3 a/1 | g/4 | c6/2 g5/2 | d6/2 a5/2 | b/2 a/2 | f#/2 d#/2", .58), nappe('choeur choeur', 55, 69, .4), effet('cymbale', 0, .4), effet('cresc', -3, .5), dyn=(.95, 1.12))
    section(S, a, frappe('enclume', 'x..x..x...x.x...', .25, .3), frappe('log_b', 'x..x..x.x..x..x.', .25, .5), frappe('cliquet', '............x...', .25, .5), arpege('marimba', 47, 74, '0 1 2 1', .5, .42), basse('basses_pz', '0 . . 5', 1, .5), chant('basson', "e3/2 g/1 b/1 | c4/2 g3/2 | a/2 c4/1 e/1 | d#/2 b3/2", .52), dyn=(.8, .95))
    section(S, a + " | " + a, *r, o, *f, chant('cors+violons', t, .6), nappe('choeur choeur choeur', 45, 67, .42), chant('tuba', "e2/4 | c3/4 | a2/4 | b/4 | e/4 | c3/4 | a2/4 | b/4", .5), timbale('0 . . 5', 1, .45), dyn=(1.05, .85))
@air(126)
def combat_mines(S): # la bagarre a la forge : lourd, joyeux, on tape sur tout
    f = [basse('celli_sp+basses_sp+tuba', '0 . 0 0 . 0 8 .', .5, .6, 28, .5), frappe('caisse', 'X...X.x.', .5, .75), frappe('enclume', '..x...x..x..x.x.', .25, .42), frappe('frein', '....X.......X...', .25, .42), frappe('tom', 'x.xxx.xxx.xxx.xx', .25, .4)]; o = plaque('trombones_st trombones_st cors_st cors_st', 47, 66, '..x..x..', .5, .5, 4, .4)
    t = "e4/1 g/.5 a/.5 b/1 e5/1 | d/1.5 b4/.5 a/2 | g/1 b/.5 a/.5 g/1 e/1 | f#/3 d/1 | e/1 g/.5 a/.5 b/1 e5/1 | g/1.5 f#/.5 d/2 | e/1 c/.5 a4/.5 b/1 d#/1 | e/3 -/1"; a = "Em | D | C | D | Em | G | Am B7 | Em"
    section(S, "Em | Em | C | D", *f, o, effet('cymbale', 0, .7), dyn=(.95, 1))
    section(S, a, *f, o, chant('cors+trompette', t, .74))
    section(S, a, *f, o, chant('violons', t, .75, 12), nappe('choeur choeur choeur', 47, 66, .5), chant('trombones', "e3/4 | f#/4 | g/2 e/2 | a/4 | g/2 e/2 | b/4 | a/2 b/2 | e/3 -/1", .58), effet('cymbale', 0, .7), dyn=(1.03, 1.1))
    section(S, "Am | Em | F#m7b5 | B7 | Am | Em | F#7 | B7", basse('celli_sp+basses_sp', '0 8 0 8 0 8 5 8', .5, .58, 28, .5), frappe('caisse', 'X...X...', .5, .7), frappe('enclume', '..x...x.', .5, .4), frappe('cc_doux', 'x.xxx.xx', .5, .45), chant('violons+clarinette', "c6/1 b5/.5 a/.5 e/2 | g/1 f#/.5 e/.5 b4/2 | c5/1 e/1 a/1.5 g/.5 | f#/2 d#/2 | c6/1 b5/.5 a/.5 e6/2 | b5/1 g/1 e/2 | f#/1 a#/1 c#6/2 | b5/4", .7), nappe('cors cors trombones', 48, 66, .5), effet('cresc_c', -2, .7), timbale('0 . 5 .', 1, .5), dyn=(.95, 1.12))
    section(S, "Em | Em | C | B7", frappe('enclume', 'x.xxx.x.x.xxx.xx', .25, .4), frappe('tom', 'X..x..x.X..x..x.', .25, .6), frappe('log_b', 'x...x...', .5, .6), frappe('caisse', 'X...X...', .5, .7), nappe('choeur choeur', 40 + 3, 59, .55), basse('basses_sp+tuba', '0 . . . 0 . . .', .5, .6, 28, .6), effet('timb_r', 12, .6, 47, 4), effet('cresc_c', -2, .8), dyn=(.8, 1.05))
    section(S, a, *f, o, chant('trompette+cors', t, .78), chant('violons+piccolo', t, .7, 12), chant('trombones', "e3/4 | f#/4 | g/2 e/2 | a/4 | g/2 e/2 | b/4 | a/2 b/2 | e/3 -/1", .64), effet('cymbale', 0, .9), effet('cymbale', 16, .7), timbale('0 . 0 5', 1, .55), dyn=(1.12, 1.15))
@air(132, 3)
def gardien_roi(S): # le Roi du Fourneau : une valse d'un geant de braise, do mineur
    f = [basse('tuba+basses_sp+celli_sp', '0 . .', 1, .68, 29, .6), frappe('caisse', 'X.....', .5, .85), frappe('frein', '..x.x.', .5, .4), frappe('cc_doux', '..x.xx', .5, .45)]; o = plaque('trombones_st trombones_st cors_st', 48, 66, '.xx', 1, .55, 3, .5)
    t = "g4/2 c5/1 | eb/2 d/1 | c/1.5 bb4/.5 ab/1 | g/3 | ab/2 c5/1 | f/2 eb/1 | d/1 b4/1 g/1 | d5/3 | g4/2 c5/1 | eb/2 g/1 | ab/1.5 g/.5 f/1 | eb/3 | f/1 eb/1 d/1 | eb/1 c/1 ab4/1 | g/1 b/1 d5/1 | c/3"; a = "Cm | Cm | Ab | Eb/G | Fm | Fm | G7 | G7 | Cm | Cm/Eb | Fm | Ab | Bb | Ab | G7 | Cm"
    section(S, "Cm | Db | Cm | Db | Cm | Db | G7 | G7", *f, o, effet('gong', 0, .7), effet('cymbale', 0, .7), effet('vent', 0, 1, 55, 10), dyn=(.85, 1))
    section(S, a, *f, o, chant('trombones+basson', t, .74, -12), chant('altos_tr', "g4/6 | ab/6 | ab/6 | b/6 | c5/6 | c/6 | bb4/3 c5/3 | b4/3 g/3", .45))
    section(S, a, *f, o, chant('violons+trompette', t, .75), chant('cors', "eb4/3 | g3/3 | c4/3 | bb3/3 | c4/3 | ab3/3 | b/3 | f4/3 | eb/3 | c/3 | c/3 | c/3 | d/3 | c/3 | b3/3 | c4/3", .6), nappe('choeur choeur choeur', 48, 68, .48), effet('cymbale', 0, .75), dyn=(1.03, 1.1))
    section(S, "Ab | Eb/G | Fm | Cm | Db | Ab/C | D7 | G7", basse('celli+basses', '0 . 5', 1, .55), frappe('caisse', 'X.....', .5, .7), arpege('harpe', 48, 79, '0 1 2 3 4 3', .5, .5), chant('violons+flute', "c6/2 ab5/1 | bb/2 g/1 | ab/1 f/1 c/1 | eb/3 | f/2 ab/1 | c6/2 ab5/1 | a/1 c6/1 d/1 | b5/3", .72), nappe('cors cors trombones', 50, 68, .52), effet('cymbale', 0, .6), effet('cresc', -4, .8), dyn=(1, 1.15))
    section(S, "Cm | Cm | Db | Db | Cm | Cm | G7 | G7", frappe('caisse', 'X.....', .5, .8), frappe('enclume', '..x.xx', .5, .4), frappe('frein', 'x.....', .5, .4), basse('basses_sp+tuba', '0 . .', 1, .65, 29, .6), nappe('choeur choeur', 43, 62, .55), effet('timb_r', 18, .7, 43, 6), effet('cresc', -4, .8), effet('vent', 0, 1, 55, 10), dyn=(.75, 1.05))
    section(S, a, *f, o, chant('trompette+cors', t, .8), chant('violons+piccolo', t, .7, 12), nappe('choeur choeur choeur', 48, 70, .55), effet('cymbale', 0, .9), effet('cymbale', 24, .75), timbale('0 . 5', 1, .55), dyn=(1.12, 1.15))
# ================================================================ les gobelins : violon de foire, clarinette, pompe
@air(116)
def bazar(S): # une danse de foire qui boite, en re, avec le sol diese des gobelins
    p = [basse('tuba+basses_pz', '0 . 5 .', 1, .55), plaque('altos_pz violons_pz violons_pz', 57, 76, '..x...x.', .5, .5, 3), frappe('tamb', '..x...xx', .5, .4), frappe('quinto', 'x..x..x.x.x.x.x.', .25, .35)]
    t = "d5/.5 e/.5 f/.5 g#/.5 a/1 f/1 | g#/.5 f/.5 e/.5 d/.5 f/1 d/1 | e/.5 f/.5 g/.5 bb/.5 a/1 g/1 | a/2 -/2 | d6/1 c/.5 a5/.5 c6/1 a5/1 | g/.5 a/.5 bb/.5 g/.5 a/1 f/1 | e/.5 g/.5 f/.5 e/.5 c#/1 e/1 | d/2 -/2"; a = "Dm | Dm | Gm | A7 | D7 | Gm Dm | A7 | Dm"
    section(S, "Dm | Dm | Gm | A7", *p, frappe('guiro', 'x..x..x.', .5, .4), dyn=(.8, .9))
    section(S, a, *p, chant('clarinette', t, .6))
    section(S, a, *p, chant('violon', t, .62), chant('clarinette', "f4/2 a/2 | f/2 d/2 | g/2 bb/2 | a/2 c#/2 | f#/2 a/2 | bb/2 a/2 | g/2 e/2 | f/2 -/2", .42), frappe('cloche_v', 'x...x.x.', .5, .3), dyn=(.95, 1.05))
    section(S, "F | C/E | Gm | Dm | Bb | F/A | Em7b5 | A7", basse('basses_pz', '0 . 5 .', 1, .5), arpege('marimba', 57, 81, '0 2 1 3 2 1 3 2', .5, .42), chant('flute', "a5/1 c6/1 a5/1 f/1 | g/2 e/1 c/1 | d/1 g/.5 a/.5 bb/1 g/1 | a/3 -/1 | bb/1 d6/1 bb5/1 f/1 | a/2 f/1 c/1 | g5/1 bb/1 e/1 g/1 | c#6/2 a5/2", .5), chant('basson', "f3/4 | e/4 | g/2 d/2 | f/2 a/2 | bb/2 f/2 | a/4 | g/2 e/2 | a/4", .45), nappe('altos altos', 55, 69, .3), frappe('triangle', 'x...x...', .5, .35), dyn=(.85, 1))
    section(S, a, *p, chant('trompette', t, .52), chant('xylo', t, .4, 12), plaque('trombones_st', 48, 64, '......x.', .5, .4, 3, .3), frappe('cc_doux', 'x.xxx.xx', .5, .4), dyn=(1, 1.05))
    section(S, a, *p, chant('violon+piccolo', t, .6, 12), chant('clarinette', "a4/.5 a/.5 -/1 a/.5 a/.5 -/1 | a/.5 a/.5 -/1 f/1 -/1 | bb/.5 bb/.5 -/1 g/1 -/1 | a/1 g/1 e/1 c#/1 | f#/.5 f#/.5 -/1 a/1 -/1 | bb/1 -/1 a/1 -/1 | g/.5 g/.5 -/1 e/1 g/1 | f/2 -/2", .45), chant('celli', "d3/4 | a/4 | bb/2 g/2 | a/4 | f#/2 d/2 | g/2 a/2 | e/2 a2/2 | d3/2 -/2", .45), frappe('caisse', 'x...x...', .5, .45), dyn=(1.08, .9))
@air(80, 4, 1.15, 2.6)
def reserve(S): # la Grande Reserve : des tiroirs, une horloge, quelqu'un qui compte
    h = [frappe('bois', 'x...o...', .5, .4), frappe('log_h', '..o...x.', .5, .25), basse('basses_pz', '0 . 5 .', 1, .5)]; m = arpege('altos_pz', 50, 74, '. 0 . 2 . 1 . 3', .5, .42); a = "Dm | Bb | Gm | A7"; t = "f4/1 a/.5 f/.5 d/1 a4/1 | bb/1.5 a/.5 f/2 | g/1 bb/.5 g/.5 d/1 bb4/1 | a/1.5 g/.5 e/2 | f/1 a/1 d5/1.5 c/.5 | bb4/1 d5/1 f/2 | e/1 d/.5 bb4/.5 g/1 bb/1 | a/4"
    section(S, a, *h, m, dyn=(.75, .85))
    section(S, a + " | " + a, *h, m, chant('basson', t, .55, -12), effet('glock', 14, .35, 81), effet('glock', 30, .35, 85))
    section(S, "Gm | Dm/F | Eb | Bb/D | Gm | Dm | Em7b5 | A7", *h[:2], basse('celli', '0 . . .', 1, .4), arpege('harpe', 50, 77, '0 1 2 3 2 1 2 3', .5, .36), chant('clarinette', "d5/2 bb4/1 d5/1 | a4/3 f/1 | g/1 bb/1 eb5/1.5 d/.5 | d/4 | g/2 f/1 d/1 | f/1.5 e/.5 d/2 | bb4/1 d5/1 e/1 g/1 | c#/4", .5), nappe('altos altos', 55, 70, .28), effet('guiro', 12, .4), effet('cliquet', 28, .5), dyn=(.85, 1))
    section(S, a + " | " + a, *h, m, chant('hautbois+basson', t, .5), nappe('celli celli', 45, 60, .28), frappe('triangle_d', '....x...', .5, .3), dyn=(.95, 1))
    section(S, a, frappe('bois', 'x.o.x.o.', .5, .35), frappe('conga_t', 'x..xx.x.', .5, .3), basse('basses_pz', '0 5 0 5', 1, .5), chant('xylo', "d5/.5 -/.5 f/.5 -/.5 a/.5 -/1.5 | bb/.5 -/.5 f/.5 -/.5 d/.5 -/1.5 | g/.5 -/.5 bb/.5 -/.5 d6/.5 -/1.5 | c#/.5 -/.5 a5/.5 -/.5 e/.5 -/1.5", .45, 0), nappe('violons_tr altos_tr altos_tr', 55, 72, .28), dyn=(.8, .7))
@air(152)
def combat_bazar(S): # la polka des bousculades
    f = [basse('tuba+basses_sp', '0 . 5 .', 1, .62), plaque('altos_sp violons_sp violons_sp', 57, 77, '..x...x.', .5, .55, 3, .3), frappe('caisse', 'X...X...', .5, .65), frappe('cc_doux', '..x...xx', .5, .5), frappe('tamb', '..x...x.', .5, .5), frappe('conga', 'x..x..x.x.x.x.x.', .25, .45)]
    t = "a5/.5 g#/.5 a/.5 bb/.5 a/1 f/1 | e/.5 f/.5 e/.5 d/.5 a4/1 d5/1 | g/.5 f/.5 g/.5 a/.5 bb/1 g/1 | a/1 e/1 c#/1 a4/1 | d5/.5 e/.5 f/.5 g/.5 a/1 d6/1 | c/.5 bb5/.5 a/.5 g/.5 bb/1 g/1 | a/.5 g/.5 f/.5 e/.5 g/.5 f/.5 e/.5 c#/.5 | d/2 -/2"; a = "Dm | Dm | Gm | A7 | Dm | Gm | A7 | Dm"
    section(S, "Dm | Dm | Gm | A7", *f, effet('cymbale', 0, .6), frappe('guiro', 'x..x..x.', .5, .5), dyn=(.95, 1))
    section(S, a, *f, chant('clarinette+xylo', t, .7), dyn=(1, 1.02))
    section(S, a, *f, chant('violons', t, .75), chant('trombones', "d3/2 f/2 | a/2 f/2 | g/2 d/2 | e/2 a/2 | f/2 d/2 | g/2 bb/2 | a/2 e/2 | d/2 -/2", .6), effet('cymbale', 0, .7), dyn=(1.02, 1.08))
    section(S, "Bb | F | C | Dm | Bb | F | E7 | A7", basse('celli+basses', '0 . 5 .', 1, .55), frappe('caisse', 'X...x...', .5, .6), frappe('cc_doux', 'x.xxx.xx', .5, .45), arpege('altos_sp', 57, 77, '0 1 2 1', .5, .45), chant('trompette', "d5/2 f/1 d/1 | c/2 a4/2 | e5/2 g/1 e/1 | d/3 -/1 | bb4/1 d5/1 f/1 bb/1 | a/2 f/2 | g#/1 e/1 b4/1 d5/1 | c#/4", .65), nappe('cors cors cors', 52, 69, .45), effet('cresc_c', -2, .6), dyn=(.95, 1.1))
    section(S, "Gm | Dm | Gm | Dm | Gm | Dm | A7 | A7", frappe('log_h', 'x..x..x.x..x..x.', .25, .45), frappe('log_b', 'x...x...', .5, .55), frappe('cloche_v', 'x.x.x.xx', .5, .35), basse('basses_pz', '0 . 5 .', 1, .6), chant('basson_st', "g3/.5 bb/.5 d4/.5 bb3/.5 g/1 d/1 | f/.5 a/.5 d4/.5 a3/.5 f/1 d/1 | g/.5 bb/.5 d4/.5 bb3/.5 g/1 d/1 | f/.5 a/.5 d4/.5 a3/.5 f/1 d/1 | g/1 bb/1 d4/1 f/1 | a3/1 d4/1 f/1 a/1 | g/1 e/1 c#/1 a3/1 | e4/2 c#/2", .7), effet('timb_r', 24, .6, 45, 8), effet('cresc', -4, .7), dyn=(.8, 1.05))
    section(S, a, *f, chant('violons+piccolo', t, .75, 12), chant('trompette', t, .65), chant('trombones', "d3/2 f/2 | a/2 f/2 | g/2 d/2 | e/2 a/2 | f/2 d/2 | g/2 bb/2 | a/2 e/2 | d/2 -/2", .65), effet('cymbale', 0, .85), effet('cymbale', 16, .7), timbale('0 . 5 .', 1, .5), dyn=(1.1, 1.15))
@air(132)
def gardien_commissaire(S): # « une fois, deux fois » : un tango qui adjuge, sol mineur
    f = [basse('celli_sp+basses_sp', '0 . . 0 0 . 5 .', .5, .66, 31, .5), frappe('caisse', 'X..xX.x.', .5, .7), frappe('cc_doux', 'x.xxx.xxx.xxxxxx', .25, .4), frappe('bois', 'x.......x...x...', .25, .5)]; o = plaque('altos_sp violons_sp violons_sp', 55, 76, 'x..xx.x.', .5, .5, 4, .3)
    t = "g5/1.5 f#/.5 g/1 d/1 | bb4/1 d5/1 g/2 | ab/1.5 g/.5 f/1 c/1 | eb/3 d/1 | c/1.5 d/.5 eb/1 g/1 | bb/1.5 a/.5 g/1 d/1 | f#/1 a/1 c6/1 a5/1 | g/2 -/2"; a = "Gm | Gm/Bb | Fm/Ab | Cm | Cm | Gm/Bb | D7 | Gm"
    section(S, "Gm | Eb | Cm | D7", *f, o, effet('bois', 0, 1), effet('bois', 2, 1), effet('gong', 0, .5), effet('cymbale', 0, .7), dyn=(.9, 1))
    section(S, a, *f, o, chant('violon+clarinette', t, .78))
    section(S, a, *f, o, chant('violons', t, .78), chant('trombones', "g3/4 | d/2 g/2 | ab/4 | g/4 | eb/2 g/2 | d/4 | f#/2 a/2 | g/2 -/2", .62), chant('cors', "bb3/4 | d4/4 | c/4 | c/4 | g3/2 c4/2 | d/4 | d/2 f#/2 | d/2 -/2", .55), effet('cymbale', 0, .7), dyn=(1.02, 1.1))
    section(S, "Eb | Bb/D | Cm | Gm | Ab | Eb/G | A7 | D7", basse('celli+basses', '0 . . 5 0 . 5 .', .5, .55, 31), frappe('caisse', 'X...x...', .5, .6), frappe('tamb', '..x...x.', .5, .45), arpege('piano', 50, 79, '0 1 2 3 4 3 2 1', .5, .5), chant('violons', "bb5/2 g/2 | f/1 bb/1 d6/2 | c/1.5 bb5/.5 g/1 eb/1 | d/4 | c6/2 ab5/2 | bb/1 g/1 eb/2 | e/1 g/1 a/1 c#6/1 | c/2 a5/2", .7), nappe('cors cors trombones', 50, 67, .5), effet('cresc_c', -2, .7), dyn=(.98, 1.12))
    section(S, "Gm | Gm | Ab | Ab | Gm | Gm | D7 | D7", basse('basses_pz', '0 . . . 0 . . .', .5, .65), frappe('bois', 'x...x...', .5, .7), frappe('cliquet', '......x.', .5, .5), chant('basson', "g3/1 bb/1 d4/1 bb3/1 | g/2 d/2 | ab3/1 c4/1 eb/1 c/1 | ab3/2 eb/2 | g/1 bb/1 d4/1 g/1 | f/1 d/1 bb3/2 | a/1 c4/1 d/1 f#/1 | d/4", .65), plaque('violons_tr altos_tr altos_tr', 55, 74, 'x.......', .5, .35, 3, 4), effet('caisse', 16, .7), effet('caisse', 20, .85), effet('caisse', 28, 1), effet('timb_r', 24, .7, 38, 8), effet('cresc', -4, .8), dyn=(.75, 1.05))
    section(S, a, *f, o, chant('trompette+violons', t, .78), chant('piccolo', t, .5, 12), chant('trombones+tuba', "g2/4 | bb/4 | ab/4 | c3/4 | c/4 | bb2/4 | d3/4 | g2/2 -/2", .65), nappe('choeur choeur choeur', 55, 74, .42), effet('cymbale', 0, .9), effet('cymbale', 16, .75), timbale('0 . 0 5', 1, .55), dyn=(1.12, 1.15))
# ================================================================ les deux mondes d'a cote
@air(100, 3, 1.25, 3.0)
def avant(S): # l'Avant : une boite a musique que l'orchestre reconnait, sol lydien
    b = arpege('celesta', 67, 91, '0 1 2 3 2 1', .5, .42); t = "d6/1 c#/.5 b5/.5 f#/1 | a/2 e/1 | g/1 b/1 d6/1 | c#/1.5 b5/.5 a/1 | b/1 d6/1 g/1 | f#/1.5 c#/.5 a5/1 | b/1 g/.5 f#/.5 e/1 | f#/3"; a = "Gmaj7 | A | Em7 | A/C# | G | A | Em7 | D"
    section(S, "G | A/G | G | A/G", b, basse('harpe', '0 . .', 1, .45, 43), dyn=(.75, .85))
    section(S, a, b, chant('glock', t, .45, 0), basse('harpe', '0 . .', 1, .45, 43), plaque('altos_pz', 55, 72, '.xx', 1, .32, 3))
    section(S, a, chant('flute', t, .5), chant('clarinette', "b4/3 | c#5/3 | b4/3 | a/3 | b/2 d5/1 | c#/3 | b4/2 g/1 | f#/3", .4), plaque('altos_pz', 55, 72, '.xx', 1, .36, 3), basse('basses_pz', '0 . .', 1, .45), nappe('altos celli', 50, 66, .28), dyn=(.9, 1))
    section(S, "Bm | F#m | G | D | Em7 | Bm/D | A7sus4 | A7", arpege('harpe', 47, 78, '0 1 2 3 4 3', .5, .4), chant('violons', "f#5/2 b/1 | a/1 c#6/1 a5/1 | b/1.5 a/.5 g/1 | f#/3 | g/1 b/1 d6/1 | b5/2 f#/1 | e/1 a/1 d6/1 | c#/3", .5), nappe('choeur choeur choeur', 54, 72, .36), basse('celli', '0 . .', 1, .38), effet('carillon', 0, .3), dyn=(.85, 1.05))
    section(S, a, b, chant('violons+flute', t, .5), chant('celli', "g3/3 | a/3 | b/2 g/1 | e/3 | d/2 g/1 | a/3 | g/2 e/1 | d/3", .45), nappe('altos altos', 57, 71, .3), basse('basses_pz', '0 . .', 1, .48), frappe('triangle', 'x.....', .5, .35), dyn=(1, .8))
@air(58, 4, 1.6, 4.5)
def encre(S): # le monde sans nom : un piano qui cherche la note d'apres
    n = nappe('celli_tr altos_tr altos_tr', 45, 66, .22); a = "Am | Fmaj7 | Dm | E7sus4 E7"
    section(S, a, n, chant('piano', "e5/4 | -/1 c/3 | d/2 -/1 f/1 | e/4", .4), basse('basses', '0 . . .', 1, .35), effet('vent', 0, .8, 60, 10), effet('gong', 0, .2), dyn=(.8, .85))
    section(S, a, n, chant('piano', "e5/2 a/2 | -/1 g/1 c/2 | f/3 a/1 | a/2 g#/2", .42), arpege('piano', 40, 60, '0 . 2 . 1 . . .', .5, .28), chant('clarinette', "-/4 | -/4 | a3/4 | b/4", .32), effet('vent', 6, .8, 57, 10), dyn=(.85, .95))
    section(S, "F | C/E | Dm7 | Am | Bb | F/A | Bm7b5 | E7", nappe('choeur choeur choeur', 50, 69, .38), basse('basses', '0 . . .', 1, .36), chant('violon', "c5/3 a4/1 | g/4 | -/1 d5/1 f/2 | e/4 | -/1 f/1 bb/2 | a/3 c/1 | d/2 f/2 | e/2 d/2", .36), arpege('piano', 45, 72, '0 . 2 . 3 . 1 .', .5, .28), effet('celesta', 15, .4, 84), effet('vent', 16, .8, 60, 12), dyn=(.8, 1.05))
    section(S, a, n, chant('piano', "a4/1 d5/1.5 e/.5 f/1 | -/1 e/1 c/2 | a4/1 d5/1.5 e/.5 f/1 | -/2 g#/2", .4), basse('basses', '0 . . .', 1, .35), effet('celesta', 7, .4, 88), effet('vent', 2, .8, 62, 12), dyn=(.9, .7))
# ================================================================ la lune felee
@air(80, 4, 1.45, 3.8)
def lune(S): # fa lydien, on flotte
    c = arpege('celesta', 64, 91, '0 2 4 1 3 5 2 4', .5, .36); t = "e5/1.5 g/.5 c6/2 | b5/1 g/1 d/2 | b4/1.5 d5/.5 g/2 | e/3 c/1 | a5/1.5 g/.5 e/2 | f#/1 a/1 d6/2 | b5/1.5 a/.5 g/1 e/1 | c/4"; a = "Fmaj7 | G | Em7 | Am7 | Fmaj7 | D/F# | G | C"
    section(S, "Fmaj7 | G/F | Fmaj7 | G/F", c, basse('basses', '0 . . .', 1, .36), effet('carillon', 0, .3), dyn=(.7, .85))
    section(S, a, c, chant('flute', t, .46), basse('celli+basses', '0 . . .', 1, .34), nappe('altos altos', 55, 71, .24), dyn=(.8, .95))
    section(S, "Am | Em/G | F | C/E | Dm7 | Am/C | Bb | G7sus4", arpege('harpe', 45, 81, '0 1 2 3 4 5 4 3', .5, .4), chant('violons', "c6/3 a5/1 | b/2 g/2 | a/1 c6/1 f/2 | e/3 c/1 | d/1.5 c/.5 a5/2 | c6/2 e/2 | d/1.5 c/.5 bb5/1 f/1 | g/4", .46), nappe('choeur choeur choeur', 55, 74, .4), basse('celli+basses', '0 . . .', 1, .36), effet('triangle_d', 0, .3), dyn=(.88, 1.05))
    section(S, a, c, chant('violon', t, .46), chant('cors', "a3/4 | b/4 | g/4 | c4/4 | a3/4 | a/2 d4/2 | b3/4 | g/4", .36), nappe('altos altos celli', 48, 68, .3), basse('basses', '0 . . .', 1, .36), dyn=(.98, 1))
    section(S, "Fmaj7 | Em7 | Fmaj7 | G", nappe('violons violons altos', 64, 84, .26), chant('piano', "-/1 a5/1 c6/1 e/1 | -/1 g5/1 b/1 d6/1 | -/1 a5/1 c6/1 e/1 | d/4", .38), effet('gong', 0, .22), dyn=(.8, .65))
@air(76, 4, 1.5, 4.0)
def bibliotheque(S): # la Bibliotheque felee : un piano entre les rayons, la lune en mineur
    p = arpege('piano', 50, 77, '0 2 1 3 2 4 3 1', .5, .34); t = "c5/1.5 d/.5 f/2 | e/1 d/1 bb4/2 | bb/1.5 c5/.5 d/2 | c#/3 a4/1 | f5/1.5 e/.5 d/2 | g/1 f/1 d/2 | bb4/1 d5/1 e/1 g/1 | f/1 e/1 c#/2"; a = "Dm7 | Bb | Gm | A7 | Dm | Gm | Em7b5 | A7"
    section(S, "Dm | Bb/D | Gm/D | A7/D", p, effet('log_h', 0, .25), effet('log_h', 6, .25), effet('log_h', 8, .25), dyn=(.7, .8))
    section(S, a, p, chant('clarinette', t, .46), basse('celli', '0 . . .', 1, .35), dyn=(.8, .92))
    section(S, a, p, chant('violon', t, .46), chant('celli', "f3/4 | d/4 | g/4 | e/4 | a/4 | bb/4 | g/4 | a/4", .4), nappe('altos altos', 53, 69, .26), frappe('bois', '....o...........', .5, .25), dyn=(.9, 1))
    section(S, "Bb | F/A | Gm | Dm | Eb | Bb/D | C#dim7 | A7", nappe('choeur choeur choeur choeur', 50, 72, .42), arpege('harpe', 50, 79, '0 1 2 3 4 3 2 1', .5, .36), chant('flute', "d5/2 f/1 bb/1 | a/3 c/1 | bb/1.5 a/.5 g/2 | f/4 | g/2 bb/2 | f/1 d/1 bb4/2 | c#5/1 e/1 g/1 bb/1 | a/4", .44), basse('basses', '0 . . .', 1, .38), dyn=(.85, 1.05))
    section(S, a, chant('celesta', t, .5, 12), p, nappe('violons_tr altos_tr altos_tr', 55, 74, .24), basse('basses_pz', '0 . . .', 1, .42), dyn=(.9, .7))
@air(172, 5)
def combat_lune(S): # cinq temps, comme quand on saute trop haut
    f = [basse('celli_sp+basses_sp', '0 . . 0 . . 8 . 5 .', .5, .58, 33, .5), frappe('caisse', 'X..x..x...', .5, .65), frappe('cc_doux', 'x.xxx.xxxx', .5, .4), frappe('charley', 'x...x.x.x.', .5, .5)]; o = plaque('altos_sp violons_sp violons_sp', 57, 79, 'x..x..x.x.', .5, .45, 4, .3); c = arpege('celesta', 69, 93, '0 1 2 3 4 3 2 1 3 2', .5, .4)
    t = "e5/1.5 a/1.5 g/1 e/1 | f/1.5 c/1.5 a4/2 | d5/1.5 f/1.5 e/1 d/1 | e/3 b4/2 | c5/1.5 e/1.5 a/2 | c6/1.5 b5/1.5 a/1 f/1 | e/1.5 g#/1.5 b/2 | a/4 -/1"; a = "Am | F | Dm | Em | Am | F | E7 | Am"
    section(S, "Am | F | Am | F", *f, c, effet('cymbale', 0, .6), dyn=(.9, 1))
    section(S, a, *f, c, chant('flute+violons', t, .72))
    section(S, a, *f, o, chant('violons', t, .78), chant('cors', "a3/3 e4/2 | c/5 | a3/3 d4/2 | b3/5 | c4/3 e/2 | f/5 | e/3 g#3/2 | a/4 -/1", .6), effet('cymbale', 0, .7), dyn=(1.02, 1.1))
    section(S, "F | G | Em | Am | F | G | E7sus4 | E7", basse('celli+basses', '0 . . 5 .', 1, .55), frappe('caisse', 'X.....x...', .5, .55), arpege('harpe', 53, 84, '0 1 2 3 4 5 4 3 2 1', .5, .48), chant('violons', "a5/3 c6/2 | b5/3 d/2 | g/3 b/2 | c6/5 | a5/3 c6/2 | d/3 b5/2 | a/3 b/2 | g#/5", .72), nappe('choeur choeur choeur', 57, 76, .45), nappe('cors cors trombones', 50, 67, .42), effet('cresc', -4, .7), dyn=(.98, 1.12))
    section(S, "Dm | Am | Bb | F | Dm | Am | E7 | E7", *f[1:3], basse('basses_pz', '0 . . 5 .', 1, .58), chant('piano', "a4/1.5 d5/1.5 f/2 | e/1.5 c/1.5 a4/2 | bb/1.5 d5/1.5 f/2 | c/5 | a4/1.5 d5/1.5 f/2 | e/1.5 a/1.5 c6/2 | b5/1.5 g#/1.5 e/2 | d/5", .62), plaque('violons_tr altos_tr altos_tr', 57, 76, 'x.........', .5, .36, 3, 5), effet('timb_r', 30, .6, 40, 10), effet('cresc', -4, .7), dyn=(.78, 1.05))
    section(S, a, *f, o, c, chant('trompette', t, .68), chant('violons', t, .74, 12), chant('trombones', "a3/5 | f/5 | d/5 | e/5 | a/5 | f/5 | e/5 | a/4 -/1", .6), effet('cymbale', 0, .85), effet('cymbale', 20, .7), timbale('0 . . 5 .', 1, .5), dyn=(1.12, 1.15))
@air(138, 4, 1.25, 2.8)
def gardien_sorel(S): # Sorel, le Sans-Nom : un piano furieux, et une page qui manque, do mineur
    f = [arpege('piano', 36, 60, '0 2 1 2 3 2 1 2', .5, .62), basse('celli_sp+basses_sp', '0 . 0 . 0 . 5 .', .5, .6, 31, .5), frappe('caisse', 'X..x..x.', .5, .7), frappe('tom', 'x.xxx.xxx.xxx.xx', .25, .38)]
    t = "c5/1.5 d/.5 eb/1 g/1 | f/1.5 eb/.5 d/2 | c/1.5 d/.5 eb/1 ab/1 | g/3 b4/1 | c5/1.5 eb/.5 g/1 c6/1 | bb5/1.5 ab/.5 g/1 f/1 | d/1 eb/.5 d/.5 b4/1 d5/1 | c/3 -/1"; a = "Cm | G/B | Ab | G7 | Cm | Fm | G7 | Cm"
    section(S, "Cm | Ab | Fm | G7", *f, nappe('violons_tr altos_tr altos_tr', 55, 75, .4), effet('gong', 0, .6), effet('cresc_c', -2, .6), dyn=(.85, 1))
    section(S, a, *f, chant('clarinette+altos', t, .72), effet('cymbale', 0, .6))
    section(S, a, *f, plaque('altos_sp violons_sp', 55, 74, 'x.xx.xx.', .5, .45, 4, .3), chant('violons', t, .78, 12), chant('cors', "eb4/4 | d/4 | c/4 | b3/4 | c4/4 | ab3/2 c4/2 | b3/2 g/2 | g/3 -/1", .6), chant('trombones', "c3/4 | g/4 | ab/4 | g/2 f/2 | eb/4 | f/4 | g/4 | c/3 -/1", .6), effet('cymbale', 0, .7), dyn=(1.02, 1.1))
    section(S, "Ab | Bb | Gm | Cm | Ab | Bb | G7sus4 | G7", arpege('harpe', 48, 82, '0 1 2 3 4 5 4 3', .5, .5), basse('celli+basses', '0 . 5 .', 1, .55), frappe('caisse', 'X.......', .5, .6), chant('violons', "eb5/1.5 g/.5 c6/2 | d/1 bb5/1 f/2 | g/1.5 bb/.5 d6/2 | c/3 g5/1 | c6/2 eb/2 | d/1.5 c/.5 bb5/2 | c6/2 d/2 | b5/4", .72), nappe('choeur choeur choeur choeur', 51, 75, .52), nappe('cors cors trombones', 48, 67, .45), effet('cymbale', 0, .6), effet('cresc', -4, .8), dyn=(1, 1.15))
    section(S, "Cm | Ab | Fm | G7", nappe('choeur choeur', 55, 72, .4), chant('piano', "g5/2 eb/1 c/1 | eb/3 c/1 | ab4/1 c5/1 f/2 | d/4", .5), basse('basses', '0 . . .', 1, .45), effet('timb_r', 8, .6, 43, 8), effet('cresc', -4, .8), dyn=(.65, .95))
    section(S, a, *f, plaque('altos_sp violons_sp', 55, 74, 'x.xx.xx.', .5, .5, 4, .3), chant('trompette', t, .72), chant('violons', t, .78, 12), nappe('choeur choeur choeur choeur', 51, 74, .52), chant('trombones+tuba', "c3/4 | b2/4 | ab/4 | g/4 | c3/4 | f2/2 ab/2 | g/4 | c3/3 -/1", .65), effet('cymbale', 0, .9), effet('cymbale', 16, .75), timbale('0 . . 5', 1, .55), dyn=(1.12, 1.15))
# ================================================================ la cote : la mer en six croches
@air(200, 6)
def cote(S): # un air de port, sol majeur
    v = [basse('basses_pz', '0 . . 5 . .', 1, .55), plaque('altos_pz', 55, 72, '..x..x', 1, .42, 3), frappe('tamb', 'x..x.x', 1, .35)]; m = [effet('mer', k * 24, .7, 60, 17) for k in range(2)]
    t = "d5/2 g/1 b/2 a/1 | g/2 e/1 d/3 | e/2 g/1 c6/2 b5/1 | a/5 -/1 | b/2 a/1 g/2 b/1 | c6/2 b5/1 g/3 | a/2 g/1 e/2 f#/1 | g/5 -/1"; a = "G | Em G | C | D | G | C | D7 | G"
    section(S, "G | C/G | G | D7", *v, *m[:1], arpege('harpe', 50, 79, '0 1 2 3 2 1', 1, .4), dyn=(.75, .88))
    section(S, a, *v, *m, chant('violon', t, .56), dyn=(.88, .98))
    section(S, a, *v, chant('flute', t, .55), chant('clarinette', "b4/6 | g/3 b/3 | c5/6 | a4/6 | d5/6 | e/3 c/3 | c/3 a4/3 | b/5 -/1", .42), nappe('altos celli', 50, 66, .3), frappe('conga_t', 'x.xx.x', 1, .35), dyn=(.95, 1.02))
    section(S, "Em | Bm | C | G/B | Am7 | G/B | C | D7", basse('celli', '0 . . 5 . .', 1, .45), arpege('harpe', 47, 79, '0 1 2 3 4 3', 1, .4), chant('violons', "g5/3 b/3 | f#/2 e/1 d/3 | e/2 g/1 c6/3 | b5/5 -/1 | c6/2 b5/1 a/3 | b/2 a/1 g/3 | e/2 g/1 c6/2 e/1 | d/6", .52), nappe('cors cors', 50, 66, .36), *m, frappe('triangle', 'x.....', 1, .35), dyn=(.88, 1.08))
    section(S, a, *v, chant('violons+flute', t, .62), chant('cors', "g3/3 b/3 | b/3 d4/3 | e/6 | d/6 | b3/3 d4/3 | e/6 | c/3 a3/3 | b/5 -/1", .48), chant('trombones', "g3/6 | e/6 | c/6 | d/6 | g/6 | e/6 | d/6 | g/5 -/1", .4), nappe('altos altos', 55, 70, .34), frappe('caisse', 'x..x..', 1, .45), frappe('cc_doux', 'x.xx.x', 1, .35), effet('cymbale', 0, .35), dyn=(1.08, 1.1))
    section(S, "C | G/B | Am | D7sus4", *v, m[0], chant('hautbois', "e5/2 g/1 e/3 | d/2 g/1 b/3 | c6/2 b5/1 a/3 | g/3 a/3", .45), dyn=(.92, .78))
@air(66, 4, 1.7, 5.0)
def abysse(S): # la ville sous l'eau : tout vient de loin, si mineur
    h = arpege('harpe', 47, 83, '0 1 2 3 4 5 4 3', .5, .4); w = [effet('mer', k * 12, .6, 60, 11) for k in range(2)]; t = "f#5/3 e/1 | d/2 b4/2 | e5/1.5 f#/.5 g/2 | f#/4 | b/3 a/1 | g/2 d/2 | e/1 g/1 b/1.5 a/.5 | a#/4"; a = "Bm | G | Em7 | D | Bm | G | Em | F#7"
    section(S, "Bm | G/B | Em/B | F#/B", h, *w, basse('basses', '0 . . .', 1, .4), effet('gong', 0, .3), dyn=(.7, .85))
    section(S, a, h, *w, chant('cors', t, .44, -12), nappe('altos celli celli', 45, 64, .28), basse('basses', '0 . . .', 1, .38), dyn=(.8, .95))
    section(S, "G | D/F# | Em7 | Bm | Cmaj7 | G/B | C#m7b5 | F#7", nappe('choeur choeur choeur choeur', 50, 74, .48), arpege('kalimba', 62, 86, '0 . 2 3 . 1 . 4', .5, .4), chant('violons', "b5/3 d/1 | a/2 f#/2 | g/1.5 f#/.5 e/1 b4/1 | d5/4 | e/2 g/2 | b/3 g/1 | b/2 g/1 e/1 | f#/4", .42), basse('celli+basses', '0 . . .', 1, .4), effet('carillon', 0, .3), w[1], dyn=(.85, 1.1))
    section(S, a, h, *w, chant('violon', t, .45), chant('celli', "b2/4 | d3/4 | g/4 | a/4 | f#/4 | b/4 | g/4 | f#/4", .42), nappe('choeur choeur', 57, 73, .36), basse('basses', '0 . . .', 1, .38), dyn=(1, .75))
@air(330, 6)
def combat_cote(S): # l'abordage : la gigue
    f = [basse('celli_sp+basses_sp', '0 . 8 5 . 8', 1, .6, 31, .5), frappe('caisse', 'X..x..', 1, .65), frappe('cc_doux', 'x.xx.x', 1, .5), frappe('tamb', '...X.x', 1, .45), frappe('conga', 'x.xx.x', 1, .4)]; o = plaque('altos_sp violons_sp violons_sp', 55, 76, 'x.xx.x', 1, .45, 4, .6)
    t = "g5/1 a/1 bb/1 a/2 g/1 | f/1 d/1 f/1 g/3 | bb/1 a/1 g/1 d6/2 bb5/1 | a/3 f/3 | g/1 a/1 bb/1 c6/2 bb5/1 | a/1 f/1 d/1 eb/3 | d/1 f#/1 a/1 c6/2 a5/1 | g/5 -/1"; a = "Gm | Bb | Gm | F | Gm | Cm | D7 | Gm"
    section(S, "Gm | F | Eb | D7", *f, o, effet('cymbale', 0, .7), effet('mer', 0, 1, 60, 20), effet('cresc_c', -4, .6), dyn=(.95, 1))
    section(S, a, *f, o, chant('violon+flute', t, .75))
    section(S, a, *f, o, chant('violons+clarinette', t, .75), chant('cors', "d4/6 | d/3 bb3/3 | d4/6 | c/6 | bb3/6 | c4/6 | c/3 a3/3 | bb/5 -/1", .62), chant('trombones', "g3/6 | bb/6 | g/6 | f/6 | g/6 | eb/6 | f#/6 | g/5 -/1", .55), effet('cymbale', 0, .7), dyn=(1.02, 1.1))
    section(S, "Eb | F | Dm | Gm | Eb | F | D | D7", basse('celli+basses', '0 . . 5 . .', 1, .55, 31), *f[1:3], arpege('altos_sp', 55, 76, '0 1 2 3 2 1', 1, .45), chant('trompette', "g4/3 bb/3 | a/2 c5/1 f/3 | f/2 e/1 d/3 | d/6 | eb/2 d/1 bb4/3 | c5/2 d/1 f/3 | f#/3 a/3 | a/3 f#/3", .7), nappe('cors cors cors', 53, 70, .48), effet('cymbale', 0, .65), effet('cresc', -9, .7), dyn=(.98, 1.14))
    section(S, "Cm | Cm | Gm | Gm | Ab | Ab | D7 | D7", frappe('log_b', 'x..x.x', 1, .6), frappe('tumba', 'x.xx.x', 1, .5), frappe('caisse', 'X.....', 1, .65), basse('basses_pz', '0 . . 5 . .', 1, .6), chant('basson+clarinette', "c4/2 eb/1 g/3 | f/2 eb/1 c/3 | bb3/2 d4/1 g/3 | f/2 d/1 bb3/3 | c4/2 eb/1 ab/3 | g/2 eb/1 c/3 | d/3 f#/3 | a/6", .68), effet('mer', 0, 1, 60, 24), effet('mer', 22, 1, 62, 24), effet('timb_r', 36, .65, 38, 12), effet('cresc', -9, .7), dyn=(.78, 1.05))
    section(S, a, *f, o, chant('violons+trompette', t, .75), chant('piccolo', t, .55, 12), chant('trombones+tuba', "g2/6 | bb/6 | g/6 | f/6 | g/6 | c3/6 | d/6 | g2/5 -/1", .65), chant('cors', "d4/6 | d/3 bb3/3 | d4/6 | c/6 | bb3/6 | c4/6 | c/3 a3/3 | bb/5 -/1", .65), effet('cymbale', 0, .85), effet('cymbale', 24, .7), timbale('0 . . 5 . .', 1, .5), dyn=(1.12, 1.15))
@air(104, 4, 1.35, 3.2)
def gardien_maree(S): # la Vieille Maree : lente, enorme, elle revient toujours, fa mineur
    f = [basse('celli+basses+tuba', '0 . . . . . 5 .', .5, .62, 29), frappe('caisse', 'X.....X.', .5, .85), frappe('tumba', 'x..x..x.x..x..xx', .25, .5), arpege('altos_sp', 53, 77, '0 1 2 3 4 3 2 1', .25, .42)]; w = [effet('mer', k * 8, 1, 60, 9) for k in range(4)]
    t = "c5/2 f/2 | ab/3 g/1 | f/1.5 eb/.5 db/2 | c/4 | db/2 f/2 | bb/2 ab/1 f/1 | g/1 e/1 c/1 g/1 | f/4"; a = "Fm | Db | Bbm | C7 | Db | Bbm | C7 | Fm"
    section(S, "Fm | Gb/F | Fm | Gb/F", *f[:3], *w[:2], effet('gong', 0, .8), nappe('choeur choeur choeur', 48, 68, .5), dyn=(.8, 1))
    section(S, a, *f, *w, chant('cors+trombones', t, .74, -12), effet('cymbale', 0, .6))
    section(S, a, *f, *w, chant('violons', t, .78, 0), chant('violon', t, .7, 12), chant('trompette', "ab4/4 | f/4 | db5/4 | e/4 | f/4 | db/4 | bb4/4 | c5/4", .55), nappe('choeur choeur choeur choeur', 48, 72, .52), effet('cymbale', 0, .8), dyn=(1.03, 1.12))
    section(S, "Ab | Eb/G | Fm | Cm | Db | Ab/C | Bbm | C7", arpege('harpe', 48, 84, '0 1 2 3 4 5 4 3', .5, .52), basse('celli+basses', '0 . . .', 1, .55), chant('violons+flute', "c6/2 ab5/1 c6/1 | bb5/3 g/1 | ab/1.5 g/.5 f/1 c/1 | eb/4 | f/1 ab/1 db6/2 | c/2 ab5/2 | bb/1 db6/1 f/2 | e/2 c/2", .7), nappe('cors cors trombones', 50, 68, .52), frappe('caisse', 'X.......', .5, .6), effet('cresc_l', -6, .8), w[0], w[2], dyn=(.95, 1.15))
    section(S, "Fm | Fm | Gb | C7", *w[:2], nappe('choeur choeur', 48, 65, .5), chant('basson+celli', "f3/2 ab/1 c4/1 | bb3/2 ab/2 | bb/2 db4/2 | c/2 g3/2", .6), frappe('caisse', 'X.....X.', .5, .8), effet('timb_r', 8, .75, 41, 8), effet('cresc', -4, .9), dyn=(.7, 1))
    section(S, a, *f, *w, chant('trompette+cors', t, .78), chant('violons', t, .75, 12), nappe('choeur choeur choeur choeur', 48, 73, .58), effet('cymbale', 0, .95), effet('cymbale', 16, .8), timbale('0 . . 5', 1, .6), dyn=(1.12, 1.15))
# ================================================================ le ciel et le livre
@air(120)
def ciel(S): # les Iles Decousues : tout l'orchestre a le vertige, mi bemol lydien
    v = [arpege('harpe', 51, 82, '0 1 2 3 4 3 2 1', .5, .42), arpege('altos_pz', 55, 77, '0 . 2 . 1 . 3 .', .5, .36)]; t = "g4/1 bb/1 eb5/2 | f/1.5 eb/.5 c/2 | d/1 f/1 bb/1.5 a/.5 | g/4 | bb/1.5 ab/.5 g/1 eb/1 | f/1 g/1 c6/2 | bb5/1 g/1 f/1 d/1 | eb/3 -/1"; a = "Eb | F/Eb | Bb/D | Eb | Cm | Ab | Bb7 | Eb"
    section(S, "Eb | F/Eb | Eb | F/Eb", *v, effet('vent', 0, .7, 62, 14), effet('carillon', 0, .3), dyn=(.72, .88))
    section(S, a, *v, chant('flute', t, .55, 12), basse('celli', '0 . . 5', 1, .4), nappe('altos altos', 55, 70, .25), effet('vent', 10, .6, 64, 14), dyn=(.85, .98))
    section(S, a, *v, chant('violons', t, .6, 12), chant('cors', "eb4/4 | c/4 | bb3/2 d4/2 | bb3/4 | g/2 c4/2 | c/2 eb/2 | d/2 f/2 | eb/3 -/1", .46), basse('celli+basses', '0 . . 5', 1, .46), nappe('altos altos', 55, 70, .34), frappe('secoue', '..x...x.', .5, .38), effet('cymbale', 0, .3), dyn=(.98, 1.08))
    section(S, "Ab | Bb/Ab | Gm7 | Cm7 | Ab | Abm6 | Eb/Bb | Bb7", *v[:1], chant('violons+hautbois', "c6/2 eb/2 | d/1.5 c/.5 bb5/2 | bb/1 d6/1 f/1.5 d/.5 | eb/3 c/1 | c/2 ab5/1 c6/1 | b5/2 ab/2 | g/1 bb/1 eb6/2 | d/4", .6), nappe('choeur choeur choeur', 56, 75, .4), nappe('cors cors trombones', 51, 67, .4), basse('celli+basses', '0 . 5 .', 1, .48), frappe('caisse', 'x.......', .5, .4), effet('cresc', -3, .55), dyn=(.95, 1.14))
    section(S, a, *v, chant('clarinette', t, .5), chant('glock', "-/2 g5/1 bb/1 | -/4 | -/2 f/1 bb/1 | -/4 | -/2 g/1 eb/1 | -/4 | -/2 bb/1 f/1 | -/4", .35, 12), basse('basses_pz', '0 . . 5', 1, .48), effet('vent', 0, .7, 60, 14), effet('vent', 16, .7, 64, 14), dyn=(.85, .92))
    section(S, a, plaque('altos_sp violons_sp violons_sp', 58, 77, 'x.xox.xo', .5, .42, 4, .3), v[0], chant('violons', t, .7, 12), chant('trompette', t, .48), chant('trombones', "eb3/4 | f/4 | f/2 d/2 | eb/4 | g/4 | ab/4 | bb/2 f/2 | eb/3 -/1", .46), basse('celli+basses', '0 . 5 .', 1, .55), frappe('cc_doux', 'x.xxx.xx', .5, .38), frappe('caisse', 'x...x...', .5, .48), effet('cymbale', 0, .5), timbale('0 . . 5', 1, .4), dyn=(1.1, 1.12))
    section(S, "Ab | Eb/G | Fm7 | Bb7sus4", *v, chant('hautbois', "c5/2 eb/2 | g/3 eb/1 | f/1 ab/1 c6/1 ab5/1 | bb/4", .45), effet('vent', 0, .6, 60, 14), dyn=(.92, .76))
@air(88, 4, 1.35, 3.2)
def livre(S): # dans le livre : les pages tournent, l'histoire se raconte elle-meme
    p = arpege('piano', 50, 78, '0 2 3 1 2 4 3 2', .5, .36); g = frappe('secoue', '......x.', .5, .22); h = "e4/1 a/1.5 b/.5 c5/1 | e/1.5 c/.5 a4/2 | f/1 a/1 d5/1.5 c/.5 | b4/3 e/1 | e5/1.5 d/.5 c/1 a4/1 | f5/1.5 e/.5 d/1 f4/1 | b4/1 c5/.5 d/.5 g#4/1 b/1 | a/3 -/1"; a = "Am | Am/C | Dm | E7sus4 E7 | Am | Dm | E7 | Am"
    section(S, "Am | F/A | Dm/A | E7/A", p, g, effet('celesta', 3, .4, 88), effet('celesta', 11, .4, 89), dyn=(.72, .85))
    section(S, a, p, g, chant('hautbois', h, .5), basse('celli', '0 . . .', 1, .36), dyn=(.82, .95))
    section(S, "F | G | Em | Am | F | C/E | Bm7b5 | E7", arpege('harpe', 45, 79, '0 1 2 3 4 3 2 1', .5, .4), chant('violon', "c6/2 a5/1 f/1 | b/2 g/2 | g/1 b/1 e/2 | c6/3 b5/1 | a/1.5 g/.5 f/1 a/1 | g/2 c/2 | d/1 f/1 a/1 b/1 | g#/4", .5), nappe('altos altos celli', 50, 68, .32), basse('basses', '0 . 5 .', 1, .38), dyn=(.88, 1.08))
    section(S, a, p, g, chant('violons', h, .54, 12), chant('basson', "a3/4 | e/4 | f/2 a/2 | a/2 g#/2 | a/2 c4/2 | a3/4 | g#/2 b/2 | a/3 -/1", .42), nappe('choeur choeur choeur', 52, 72, .38), basse('basses_pz', '0 . 5 .', 1, .46), dyn=(1, 1.05))
    section(S, "Dm7 | G7 | Cmaj7 | Fmaj7 | Bm7b5 | E7 | Am | E7sus4", basse('basses_pz', '0 . 5 .', 1, .46), plaque('altos_pz violons_pz', 57, 74, '..x...x.', .5, .36, 4), chant('clarinette', "f4/1 a/1 c5/1 e/1 | d/3 b4/1 | e/1 g/1 b/1 d5/1 | c/3 a4/1 | d/1 f/1 a/1 c5/1 | b4/2 g#/2 | a/1 c5/1 e/1.5 d/.5 | b4/4", .48), frappe('triangle_d', 'x.......', .5, .3), g, dyn=(.9, .75))
@air(164)
def combat_ciel(S): # l'escadrille : du vent dans les cordes, re mineur qui bascule vers le grand jour
    f = [basse('celli_sp+basses_sp', '0 . 0 0 . 0 0 5', .5, .6, 33, .5), frappe('caisse', 'X..x..x.', .5, .65), frappe('cc_doux', 'x.xxx.xxx.xxx.xx', .25, .4), frappe('cc', '....x.......x...', .25, .5)]; o = arpege('violons_sp', 62, 86, '0 1 2 3 2 1 2 1', .25, .4)
    t = "d5/2 a4/1 d5/1 | f/3 e/1 | d/1 c/1 bb4/1 f5/1 | e/4 | d/2 a/2 | g/1.5 f/.5 e/1 c/1 | d/1 f/1 e/1 c#/1 | d/3 -/1"; a = "Dm | Bb | Bb | C | Dm | C | Bb A7 | Dm"
    section(S, "Dm | Bb | C | A7", *f, o, effet('cymbale', 0, .7), effet('vent', 0, 1, 62, 14), dyn=(.95, 1))
    section(S, a, *f, o, chant('cors+trompette', t, .74))
    section(S, a, *f, o, chant('violons', t, .75, 12), chant('trombones', "d3/4 | f/4 | bb/2 f/2 | g/4 | a/2 f/2 | g/2 e/2 | f/2 a/2 | d/3 -/1", .6), nappe('cors cors', 53, 69, .45), effet('cymbale', 0, .7), dyn=(1.02, 1.1))
    section(S, "Bb | C | F/A | Dm | Gm | C | Asus4 | A", arpege('harpe', 50, 84, '0 1 2 3 4 5 4 3', .5, .5), basse('celli+basses', '0 . 5 .', 1, .55), frappe('caisse', 'X...x...', .5, .6), frappe('cc_doux', 'x.xxx.xx', .5, .42), chant('violons+flute', "f5/2 bb/2 | g/1 c6/1 e/2 | c/3 a5/1 | f/4 | g/1 bb/1 d6/2 | c/1.5 bb5/.5 g/2 | a/2 d6/2 | c#/4", .74), nappe('choeur choeur choeur', 57, 76, .48), nappe('cors cors trombones', 50, 68, .5), effet('cymbale', 0, .7), effet('cresc', -4, .7), dyn=(1, 1.16))
    section(S, "Gm | Gm | Dm | Dm | Eb | Eb | A7 | A7", frappe('caisse', 'X..x..x.', .5, .65), frappe('tumba', 'x..x..x.x..x.xx.', .25, .5), basse('basses_sp+tuba', '0 . . 0 . . 0 .', .5, .58, 31, .6), chant('clarinette+basson', "g3/1 bb/1 d4/1 g/1 | f/1.5 d/.5 bb3/2 | a/1 d4/1 f/1 a/1 | g/1.5 f/.5 d/2 | g/1 bb/1 g/1 eb/1 | d/1.5 bb3/.5 g/2 | a/1 c#4/1 e/1 g/1 | e/4", .66), plaque('violons_tr altos_tr altos_tr', 57, 77, 'x.......', .5, .38, 3, 4), effet('vent', 0, 1, 60, 16), effet('timb_r', 24, .6, 45, 8), effet('cresc', -4, .7), dyn=(.78, 1.06))
    section(S, a, *f, o, chant('trompette+cors', t, .78), chant('violons+piccolo', t, .7, 12), chant('trombones+tuba', "d3/4 | bb2/4 | bb/4 | c3/4 | d/4 | c/4 | bb2/2 a/2 | d3/3 -/1", .64), effet('cymbale', 0, .9), effet('cymbale', 16, .75), timbale('0 . . 5', 1, .55), dyn=(1.12, 1.15))
@air(176, 3)
def gardien_ciseau(S): # le Grand Ciseau : trois temps, et il coupe le dernier, la mineur
    f = [basse('celli_sp+basses_sp', '0 . 0 8 0 .', .5, .62, 33, .5), frappe('caisse', 'X...x.', .5, .75), frappe('tom', 'x.xxxx', .5, .4), frappe('triangle_d', '....X.', .5, .5), frappe('charley', '..x.x.', .5, .5)]; o = plaque('altos_sp violons_sp violons_sp', 57, 79, 'x..xx.', .5, .5, 4, .3)
    t = "a4/1 c5/1 e/1 | a/2 g#/1 | a/1 f/1 d/1 | e/3 | f/1 e/1 d/1 | c/1 b4/1 a/1 | b/1 d5/1 g#4/1 | b/3 | a/1 c5/1 e/1 | a/2 b/1 | c6/1 b5/1 a/1 | g/3 | f/1 a/1 d5/1 | e/1 c/1 a4/1 | b/1 e/1 g#/1 | a/3"; a = "Am | Am | Dm | Am/C | Dm | Am | E7 | E7 | Am | Am/C | F | C/E | Dm | Am/E | E7 | Am"
    section(S, "Am | Bb | Am | Bb | Am | Bb | E7 | E7", *f, o, effet('cymbale', 0, .7), effet('gong', 0, .5), effet('cresc_c', -2, .6), dyn=(.88, 1))
    section(S, a, *f, o, chant('clarinette+xylo', t, .7), chant('celli', "a3/6 | f/3 e/3 | d/3 a/3 | g#/6 | a/3 e/3 | f/3 g/3 | f/3 e/3 | g#/3 a/3", .5))
    section(S, a, *f, o, chant('violons', t, .78, 12), chant('cors', "e4/3 | c/3 | a3/3 | e4/3 | f/3 | e/3 | d/3 | b3/3 | c4/3 | e/3 | f/3 | e/3 | d/3 | c/3 | b3/3 | c4/3", .62), chant('trombones', "a3/6 | f/3 e/3 | d/3 a/3 | g#/6 | a/3 e/3 | f/3 g/3 | f/3 e/3 | g#/3 a/3", .58), effet('cymbale', 0, .75), dyn=(1.03, 1.1))
    section(S, "F | G | Em | Am | Dm | G | E7sus4 | E7", basse('celli+basses', '0 . 5', 1, .55), frappe('caisse', 'X.....', .5, .65), arpege('piano', 50, 81, '0 1 2 3 4 3', .5, .5), chant('violons+flute', "c6/2 a5/1 | b/2 g/1 | g/1 b/1 e6/1 | c/3 | d/1 f/1 d/1 | b5/2 g/1 | a/2 b/1 | g#/3", .74), nappe('choeur choeur choeur', 57, 75, .46), nappe('cors cors trombones', 50, 67, .5), effet('cresc', -4, .8), dyn=(1, 1.14))
    section(S, "Am | Am | Bb | Bb | Am | Am | E7 | E7", frappe('triangle_d', 'x.....', .5, .6), frappe('charley', '..x.x.', .5, .55), basse('basses_pz', '0 . 5', 1, .62), chant('piano', "a4/1 e5/1 c/1 | b4/1 c5/1 a4/1 | bb/1 f5/1 d/1 | c/1 d/1 bb4/1 | a/1 e5/1 c/1 | a/1 e/1 c/1 | b4/1 d5/1 g#/1 | e/3", .6), plaque('violons_tr altos_tr altos_tr', 57, 77, 'x.....', .5, .38, 3, 3), effet('timb_r', 18, .7, 40, 6), effet('cresc', -4, .8), dyn=(.75, 1.05))
    section(S, a, *f, o, chant('trompette', t, .76), chant('violons+piccolo', t, .74, 12), chant('trombones+tuba', "a2/6 | d3/3 c/3 | d/3 a2/3 | e3/6 | a2/3 c3/3 | f/3 e/3 | d/3 e/3 | e/3 a2/3", .66), nappe('choeur choeur choeur', 57, 76, .5), effet('cymbale', 0, .95), effet('cymbale', 24, .8), timbale('0 . 5', 1, .55), dyn=(1.12, 1.15))
# ================================================================ les Pages Blanches
PAGE = "c5/1 f5/1.5 g5/.5 a5/1 | g5/1 c5/3 | d5/1 f5/1.5 e5/.5 d5/1 | c5/4 | c5/1 f5/1.5 g5/.5 a5/1 | bb5/1.5 a5/.5 g5/1 d5/1 | e5/1 g5/1 bb5/1 g5/1 | f5/3 -/1"
PAGE_ACC = "F | C/E | Bb/D | F/C | F | Gm7 | C7 | F"
@air(96, 4, 1.2, 2.8)
def blanc(S): # les Pages Blanches : un trait tout seul, puis un autre, et a la fin c'est tout un dessin
    pz = plaque('altos_pz', 57, 74, 'x...x...', .5, .36, 2); h = arpege('harpe', 53, 81, '0 1 2 3 4 3 2 1', .5, .36)
    section(S, "F | C/E | Bb/D | F/C", chant('piano', "c5/1 f5/3 | g5/1 c5/3 | d5/1 f5/3 | c5/4", .42), effet('celesta', 7, .3, 89), effet('celesta', 15, .3, 84), dyn=(.7, .8))
    section(S, PAGE_ACC, pz, chant('clarinette', PAGE, .52), dyn=(.8, .9))
    section(S, PAGE_ACC, pz, basse('basses_pz', '0 . 5 .', 1, .44), chant('flute', PAGE, .54), chant('basson', "a3/4 | g/4 | f/4 | a/4 | a/2 f/2 | g/2 bb/2 | g/2 e/2 | f/3 -/1", .40), frappe('triangle', 'x.......', .5, .28), dyn=(.88, .98))
    section(S, "Dm | Am | Bb | F/A | Gm7 | F/A | Bb | C7sus4 C7", h, basse('celli', '0 . . .', 1, .42), chant('hautbois', "a4/1 d5/1.5 e/.5 f/1 | e/3 c/1 | d/1.5 c/.5 bb4/1 f/1 | a/4 | bb/1 d5/1 g/1.5 f/.5 | e/1.5 d/.5 c/2 | d/1 f/1 bb/1 a/1 | g/2 e/2", .50), nappe('altos altos', 55, 70, .28), dyn=(.86, 1.02))
    section(S, PAGE_ACC, h, basse('celli+basses', '0 . 5 .', 1, .46), chant('violons', PAGE, .62, 12), chant('cors', "a3/2 c4/2 | c/2 bb3/2 | bb/4 | a/2 c4/2 | c/4 | d/2 bb3/2 | bb/2 e/2 | f/3 -/1", .44), nappe('altos celli', 50, 67, .34), effet('cymbale', 0, .35), effet('carillon', 0, .3), dyn=(1, 1.08))
    section(S, "Db | Ab/C | Bbm7 | F/A | Db | Eb | C7sus4 | C7", h, chant('violon', "f5/1 ab/1 c6/2 | c/1.5 bb5/.5 ab/2 | db6/1 bb5/1 f/2 | a/3 c6/1 | f5/1 ab/1 db6/2 | bb5/1.5 g/.5 eb/2 | f/1 g/1 bb/2 | g/4", .52), nappe('choeur choeur choeur', 56, 74, .34), basse('basses', '0 . . .', 1, .40), effet('cresc', -3, .45), dyn=(.86, 1.08))
    section(S, PAGE_ACC, plaque('altos_sp violons_sp', 57, 77, 'x.xox.xo', .5, .38, 4, .3), basse('celli+basses', '0 . 5 .', 1, .52), chant('violons+flute', PAGE, .66, 12), chant('clarinette', "f4/2 a/2 | g/4 | f/2 bb/2 | a/4 | f/2 a/2 | bb/2 g/2 | g/2 e/2 | f/3 -/1", .46), nappe('cors cors', 53, 69, .38), frappe('secoue', '..x...x.', .5, .34), effet('cymbale', 0, .45), dyn=(1.08, 1.12))
    section(S, "Bb | F/A | Gm7 | C7", pz, chant('piano', "d5/1 f/1 bb/2 | a/1 f/1 c/2 | bb4/1 d5/1 g/2 | e/4", .42), effet('celesta', 6, .3, 89), dyn=(.9, .72))
@air(70, 4, 1.45, 3.6)
def plumes(S): # dans l'Encrier : tout est grave, une goutte tombe, et la dame rayee chantonne au fond
    g = arpege('harpe', 43, 70, '0 . 2 . 3 . 2 .', .5, .36); b = basse('basses', '0 . . .', 1, .40); r = "g4/1.5 ab/.5 g/2 | eb/3 d/1 | c/1 eb/1 ab/1.5 g/.5 | f#/4 | g/1.5 ab/.5 bb/2 | c5/2 ab4/2 | g/1 f/1 d/2 | c/3 -/1"; a = "Cm | Cm/Eb | Fm | D7 | Eb | Ab | G7 | Cm"
    section(S, "Cm | Ab | Fm | G", g, effet('celesta', 3, .34, 91), effet('celesta', 10, .3, 87), effet('gong', 0, .28), dyn=(.7, .82))
    section(S, a, g, b, chant('clarinette', r, .48), effet('celesta', 13, .3, 91), dyn=(.8, .92))
    section(S, a, g, b, chant('basson', "eb3/4 | g/4 | ab/4 | a/4 | bb/4 | ab/4 | b/4 | c4/3 -/1", .40), chant('violon', r, .48, 12), nappe('altos celli', 48, 65, .28), dyn=(.86, .98))
    section(S, "Ab | Eb/G | Fm | Cm | Db | Ab/C | D7 | G7", arpege('piano', 48, 77, '0 2 3 1 2 4 3 2', .5, .34), basse('celli', '0 . . .', 1, .38), chant('hautbois', "c5/2 eb/1 c/1 | bb4/3 g/1 | ab/1 c5/1 f/1.5 eb/.5 | d/1 c/3 | f/2 db/1 ab4/1 | c5/3 ab4/1 | f#/1 a/1 c5/1 a4/1 | b/4", .48), nappe('choeur choeur choeur', 53, 72, .34), dyn=(.86, 1.04))
    section(S, a, g, b, chant('celli', r, .52, -12), chant('flute', "-/2 eb5/2 | -/4 | -/2 c/2 | -/4 | -/2 bb4/2 | -/2 eb5/2 | -/2 b4/2 | c5/3 -/1", .34), nappe('altos altos', 55, 70, .28), effet('gong', 0, .3), dyn=(.96, .8))
@air(158)
def combat_blanc(S): # contre les Gommes et les Copies : ca gratte, ca frotte, ca se cache, mi dorien
    f = [basse('celli_sp+basses_sp', '0 . 0 8 . 0 5 .', .5, .6, 33, .5), frappe('caisse', 'X..x..x.', .5, .62), frappe('secoue', 'x.xxx.xxx.xxx.xx', .25, .42), frappe('bois', '..x..x.x', .5, .42)]; o = plaque('altos_pz violons_pz', 57, 77, '.x.x.xx.', .5, .5, 4)
    t = "e4/.5 g/.5 b/1 a/.5 g/.5 a/1 | b/1.5 c#5/.5 d/2 | c#/.5 a4/.5 e/1 a/1 c#5/1 | b4/3 -/1 | e4/.5 g/.5 b/1 e5/1 d/1 | c#/1 a4/1 e5/1.5 c#/.5 | d/1 b4/1 a/1 f#/1 | e/3 -/1"; a = "Em | G | A | Em | Em | A | Bm | Em"
    section(S, "Em | A | Em | A", *f, o, effet('cymbale', 0, .6), effet('cresc_c', -2, .5), dyn=(.9, 1))
    section(S, a, *f, o, chant('clarinette+xylo', t, .66))
    section(S, a, *f, o, chant('violons', t, .72, 12), chant('cors', "b3/4 | d4/4 | c#/4 | b3/4 | b/4 | c#4/2 e/2 | d/2 f#/2 | e/3 -/1", .54), effet('cymbale', 0, .65), dyn=(1.02, 1.08))
    section(S, "C | D | Bm | Em | C | D | B7sus4 | B7", basse('celli_sp+basses_sp', '0 0 8 0 0 0 8 5', .5, .56, 33, .5), f[1], chant('violons+flute', "g5/2 e5/1 c5/1 | a5/2 f#5/1 d5/1 | b5/1.5 a5/.5 f#5/1 d5/1 | g5/3 e5/1 | e5/1 g5/1 c6/2 | a5/1.5 f#5/.5 d5/2 | e5/1 f#5/1 b5/2 | a5/2 d#5/2", .68), nappe('cors cors trombones', 50, 68, .44), effet('cresc', -4, .65), dyn=(.96, 1.1))
    section(S, "Em | Em | F#m | F#m | G | G | B7 | B7", f[2], f[3], basse('basses_pz', '0 . 5 .', 1, .6), chant('basson', "e3/1 g/.5 b/.5 e4/1 b3/1 | g/1 b/1 e/2 | f#/1 a/.5 c#4/.5 f#/1 c#/1 | a3/1 c#4/1 f#3/2 | g/1 b/.5 d4/.5 g/1 d/1 | b3/1 d4/1 g3/2 | b/1 d#4/1 f#/1 a/1 | b/4", .62), effet('timb_r', 24, .6, 47, 8), dyn=(.82, 1.02))
    section(S, a, *f, o, chant('trompette', t, .72), chant('violons+piccolo', t, .62, 12), chant('trombones', "e3/4 | g/4 | a/4 | e/4 | e/4 | a/4 | b/2 f#/2 | e/3 -/1", .58), nappe('cors cors', 53, 69, .44), effet('cymbale', 0, .85), effet('cymbale', 16, .7), timbale('0 . . 5', 1, .5), dyn=(1.1, 1.14))
@air(138, 4, 1.15, 2.6)
def gardien_rature(S): # la Rature : une chanson qu'on arrete toujours avant la fin... et qu'on lui laisse finir
    f = [basse('celli_sp+basses_sp', '0 . 0 0 8 . 5 .', .5, .62, 33, .5), frappe('caisse', 'X..x..x.', .5, .72), frappe('tom', 'x...x.x.x...x.xx', .25, .45), frappe('cc_doux', 'x.xxx.xxx.xxx.xx', .25, .38)]; o = arpege('altos_sp', 55, 76, '0 1 2 3 2 1 2 1', .25, .4)
    r = "g4/1.5 ab/.5 g/2 | eb/2 d/1 -/1 | c/1 eb/1 ab/1.5 g/.5 | f#/1 -/3 | g/1.5 ab/.5 bb/2 | c5/2 ab4/1 -/1 | g/1 f/1 d/2 | -/4"; a = "Cm | Cm/Eb | Fm | D7 | Eb | Ab | G7 | G7"
    fin = "c5/1 f5/1.5 g5/.5 a5/1 | g5/1 c5/3 | d5/1 f5/1.5 e5/.5 d5/1 | c5/4 | c5/1 f5/1.5 g5/.5 a5/1 | bb5/1.5 a5/.5 g5/1 d5/1 | e5/1 g5/1 bb5/1 g5/1 | f5/3 -/1"
    section(S, "Cm | Db/C | Cm | G7", *f, plaque('violons_tr altos_tr altos_tr', 57, 77, 'x.......', .5, .42, 3, 4), effet('gong', 0, .7), effet('cresc_c', -2, .7), dyn=(.86, 1))
    section(S, a, *f, o, chant('cors', r, .74), effet('cymbale', 0, .7), effet('cymbale', 12, .6))
    section(S, a, *f, o, chant('violons', r, .78, 12), chant('trombones', "c3/4 | eb/4 | f/2 c/2 | d/1 -/3 | eb/4 | ab/4 | g/2 d/2 | g/1 -/3", .6), nappe('choeur choeur choeur', 53, 72, .42), effet('cymbale', 0, .8), dyn=(1.03, 1.1))
    section(S, "Ab | Bb | Gm | Cm | Fm | Db | D7 | G7", basse('celli+basses', '0 . 5 .', 1, .55), frappe('caisse', 'X...x...', .5, .6), arpege('piano', 50, 80, '0 1 2 3 4 3 2 1', .5, .46), chant('violons+hautbois', "c6/2 ab5/1 eb/1 | d6/1.5 c/.5 bb5/2 | bb/1 g/1 d6/2 | c/3 g5/1 | ab/1 c6/1 f/1.5 eb/.5 | db/2 ab5/2 | a/1 c6/1 d/1 c/1 | b5/4", .74), nappe('cors cors trombones', 50, 67, .5), nappe('choeur choeur choeur', 55, 75, .44), effet('cresc', -4, .8), dyn=(1, 1.14))
    section(S, "Cm | Cm | Ab | Ab | Fm | Fm | G7 | C7sus4 C7", basse('basses', '0 . . .', 1, .46), arpege('harpe', 48, 77, '0 1 2 3 4 3 2 1', .5, .42), chant('clarinette', "g4/1.5 ab/.5 g/2 | eb/2 -/2 | c5/1.5 bb4/.5 ab/2 | eb/2 -/2 | f/1 ab/1 c5/1.5 ab4/.5 | f/2 -/2 | d4/1 f4/1 b4/1 d5/1 | c5/4", .54), nappe('altos celli', 48, 65, .32), effet('timb_r', 24, .55, 43, 8), effet('cresc_l', -6, .8), dyn=(.66, .96))
    section(S, PAGE_ACC, *f, o, chant('trompette+violons', fin, .78), chant('violons', fin, .62, 12), chant('cors', "a3/2 c4/2 | c/2 bb3/2 | bb/4 | a/2 c4/2 | c/4 | d/2 bb3/2 | bb/2 e4/2 | f/3 -/1", .6), chant('trombones+tuba', "f3/4 | e/4 | d/4 | c/4 | f/4 | g/4 | c/4 | f/3 -/1", .58), nappe('choeur choeur choeur choeur', 53, 76, .52), effet('cymbale', 0, .95), effet('cymbale', 16, .8), timbale('0 . 5 .', 1, .52), dyn=(1.12, 1.15))
# ================================================================ le royaume de Haru
@air(100)
def royaume(S): # Ourlebrume se batit : le theme de Haru, au marteau et au balai
    b = [basse('basses_pz', '0 . 5 .', 1, .52), plaque('altos_pz', 55, 72, '..x...x.', .5, .42, 3), frappe('log_h', 'x..o..x.', .5, .35), frappe('tamb', '..x...x.', .5, .32), frappe('bois', '......xx', .5, .25)]
    section(S, "D | G/D | D | A7", *b, dyn=(.8, .88))
    section(S, HARU_ACC, *b, chant('clarinette', HARU, .56), dyn=(.88, .96))
    section(S, HARU_ACC, *b, chant('violon', HARU, .56), chant('basson', "d3/2 f#/2 | a/4 | g/2 b/2 | a/2 g/2 | f#/4 | g/2 d/2 | e/2 a/2 | d/3 -/1", .46), nappe('altos altos', 55, 69, .28), dyn=(.94, 1.02))
    section(S, HARU_B_ACC, arpege('harpe', 50, 78, '0 2 1 3 2 4 3 1', .5, .42), basse('celli+basses', '0 . 5 .', 1, .44), chant('flute', HARU_B, .55), nappe('cors cors', 52, 66, .36), nappe('altos altos', 57, 71, .3), frappe('triangle', 'x.......', .5, .32), dyn=(.9, 1.08))
    section(S, "Bm | G | D | A | Bm | G | Em7 | A7", *b, chant('hautbois', "f#5/1 d/.5 f#/.5 b/2 | a/.5 g/.5 b4/1 d5/2 | f#/1 a4/1 d5/2 | e/3 -/1 | f#/1 d/.5 f#/.5 b/2 | b/.5 a/.5 g/1 d/2 | e/1 g/1 b/1 g/1 | a/2 c#/2", .48), chant('celli', "b3/4 | g/4 | f#/2 a/2 | c#/2 e/2 | d/4 | b2/2 d3/2 | g/4 | a/4", .42), dyn=(.9, .98))
    section(S, HARU_ACC, *b, chant('violons+flute', HARU, .6), chant('cors', "a3/2 d4/2 | f#/4 | d/2 g/2 | e/2 c#/2 | d/4 | d/2 g/2 | e/2 a3/2 | d4/3 -/1", .48), nappe('altos celli', 50, 67, .34), frappe('caisse', 'x...x...', .5, .42), dyn=(1.06, .9))
@air(118)
def guerre(S): # la bataille de regiments : la caisse claire marche, les drapeaux aussi, sol mineur
    f = [basse('celli_sp+basses_sp+tuba', '0 . 5 .', 1, .6, 31, .6), frappe('cc', 'x..xx.x.x..xx.xx', .25, .5), frappe('caisse', 'X...X...', .5, .7), frappe('tom', 'x...x...x...x.x.', .25, .45)]
    t = "d4/1 g/1.5 a/.5 bb/1 | d5/1.5 c/.5 bb4/1 g/1 | eb/1 g/1 c5/1.5 bb4/.5 | a/3 d/1 | g/1 bb/1 d5/1.5 f/.5 | eb/1.5 d/.5 c/1 eb/1 | d/1 bb4/1 a/1 f#/1 | g/3 -/1"; a = "Gm | Gm/Bb | Cm | D7 | Gm | Cm | D7 | Gm"
    section(S, "Gm | Gm | Eb | D7", *f, effet('cymbale', 0, .6), effet('timb_r', 12, .5, 38, 4), dyn=(.88, 1))
    section(S, a, *f, chant('trompette', t, .7), plaque('cors_st', 55, 70, '..x...x.', .5, .45, 3, .4))
    section(S, a, *f, chant('violons+clarinette', t, .7, 12), chant('trombones', "g3/4 | d/4 | eb/2 g/2 | f#/2 d/2 | bb/4 | g/2 eb/2 | f#/2 a/2 | g/3 -/1", .6), plaque('altos_sp', 55, 71, 'x.xxx.xx', .5, .42, 3, .3), nappe('cors cors', 53, 68, .42), effet('cymbale', 0, .7), dyn=(1.02, 1.1))
    section(S, "Bb | F/A | Gm | Dm | Eb | Bb/D | Cm7 | D7", basse('celli+basses', '0 . 5 .', 1, .55, 31), *f[1:3], chant('violons+hautbois', "d6/2 bb5/1 f/1 | c6/2 a5/1 c6/1 | bb5/1 a/.5 g/.5 d/2 | f/3 d/1 | g/1 bb/1 eb6/1.5 d/.5 | d/1 bb5/1 f/2 | g/1 bb/1 c6/1 eb/1 | d/2 c/2", .7), nappe('cors cors trombones', 50, 68, .52), nappe('choeur choeur choeur', 53, 72, .42), arpege('altos_sp', 55, 75, '0 1 2 1', .5, .42), effet('cymbale', 0, .7), effet('cresc_c', -2, .7), dyn=(1, 1.14))
    section(S, "Gm | Gm | Cm | Cm | Gm | Gm | A7 | D7", frappe('cc', 'x..xx.x.x..xx.xx', .25, .4), frappe('caisse', 'X...X...', .5, .6), frappe('tumba', 'x..x..x.', .5, .5), basse('basses_sp', '0 . . .', 1, .6), chant('cors', "g3/3 d4/1 | bb3/4 | c4/3 g/1 | eb/4 | d/3 g/1 | bb/2 g/2 | e/2 c#/2 | d/4", .6), effet('timb_r', 24, .65, 45, 8), effet('cresc', -4, .75), dyn=(.78, 1.05))
    section(S, a, *f, chant('trompette+violons', t, .75), chant('violons+piccolo', t, .62, 12), chant('trombones', "g3/4 | d/4 | eb/2 g/2 | f#/2 d/2 | bb/4 | g/2 eb/2 | f#/2 a/2 | g/3 -/1", .66), nappe('cors cors cors', 53, 70, .52), effet('cymbale', 0, .9), effet('cymbale', 16, .75), timbale('0 . 5 .', 1, .55), dyn=(1.12, 1.14))
@air(148, 4, 1.15, 2.6)
def gardien_point(S): # le Point final : le theme de Haru en mineur, qui refuse de finir, et repart en majeur
    f = [basse('celli_sp+basses_sp', '0 0 8 0 0 0 5 8', .5, .62, 33, .5), frappe('caisse', 'X..x..x.', .5, .75), frappe('tom', 'x..x..x.x..x.xx.', .25, .5), frappe('cc_doux', 'x.xxx.xxx.xxx.xx', .25, .4)]; o = plaque('altos_sp violons_sp violons_sp', 57, 79, 'X..x..x.', .5, .5, 4, .3)
    h = "a4/1 d5/1.5 e/.5 f/1 | a5/1.5 f/.5 d/2 | bb4/1 d/1 g/1.5 f/.5 | e/3 a4/1 | a5/1.5 g/.5 f/1 d/1 | bb5/1.5 a/.5 g/1 bb4/1 | e5/1 f/.5 g/.5 c#/1 e/1 | d/3 -/1"; a = "Dm | Dm/F | Gm | A7sus4 A | Dm | Gm | Em7b5 A7 | Dm"; c = "f4/4 | d/4 | d/2 bb3/2 | d4/2 c#/2 | f/4 | d/4 | bb3/2 c#4/2 | d/3 -/1"
    section(S, "Dm | Eb/D | Dm | A7/D", *f, plaque('violons_tr altos_tr altos_tr', 57, 77, 'x.......', .5, .42, 3, 4), effet('gong', 0, .7), effet('cresc_c', -2, .7), dyn=(.85, 1))
    section(S, a, *f, o, chant('cors', h, .76, -12), effet('cymbale', 0, .7))
    section(S, a, *f, o, chant('violons', h, .76), chant('trombones', "d3/4 | f/4 | g/2 d/2 | a/4 | d/4 | g/4 | e/2 a/2 | d/3 -/1", .6), chant('cors', c, .58), nappe('choeur choeur choeur', 53, 72, .45), effet('cymbale', 0, .75), dyn=(1.03, 1.1))
    section(S, "Bb | F/A | Gm | Dm | Eb | Bb/D | Em7b5 | A7", basse('celli+basses', '0 . 5 .', 1, .55), frappe('caisse', 'X...x...', .5, .6), arpege('harpe', 50, 84, '0 1 2 3 4 5 4 3', .5, .5), chant('violons+flute', "d6/2 bb5/2 | c6/3 a5/1 | bb/1.5 a/.5 g/1 bb/1 | a/4 | g/1 bb/1 eb6/2 | d/2 f5/2 | g/1 bb/1 d6/1 bb5/1 | c#6/4", .72), nappe('choeur choeur choeur choeur', 53, 76, .5), nappe('cors cors trombones', 50, 67, .5), effet('cresc', -4, .8), dyn=(1, 1.15))
    section(S, "Dm | Bb | Gm | A7", nappe('altos celli celli', 48, 65, .4), chant('piano', "a4/1 d5/1.5 e/.5 f/1 | -/2 d/2 | bb4/1 d5/1 g/1.5 f/.5 | e/4", .52), basse('basses', '0 . . .', 1, .45), effet('timb_r', 8, .65, 45, 8), effet('cresc_l', -6, .9), dyn=(.62, .9))
    section(S, HARU_ACC, *f, o, chant('trompette+violons', HARU, .8), chant('cors', "a3/2 d4/2 | f#/4 | d/2 g/2 | e/2 c#/2 | d/4 | d/2 g/2 | e/2 a3/2 | d4/3 -/1", .65), chant('trombones+tuba', "d3/4 | f#/4 | g/4 | a2/4 | d3/4 | g/4 | e/2 a2/2 | d3/3 -/1", .62), nappe('choeur choeur choeur choeur', 50, 76, .55), effet('cymbale', 0, .95), effet('cymbale', 16, .8), timbale('0 . 5 .', 1, .55), dyn=(1.12, 1.15))
@air(88, 4, 1.35, 3.2)
def couronne(S): # le banc, les amis, la couronne : le theme de Haru en grand
    f = [timbale('0 . 5 .', 1, .5), basse('celli+basses+tuba', '0 . 5 .', 1, .52)]
    section(S, "D | G/D | A/D | A7", chant('trompette+cors', "a4/1.5 a/.5 d5/2 | d/1.5 b4/.5 d5/2 | e/1.5 c#/.5 a4/2 | e5/4", .65), f[0], nappe('trombones trombones', 50, 64, .45), effet('cymbale', 0, .6), effet('timb_r', 12, .55, 45, 4), effet('cresc', -3, .6), dyn=(.95, 1.05))
    section(S, HARU_ACC, *f, chant('violons', HARU, .72), chant('trompette', "d5/4 | f#/2 a/2 | g/4 | e/2 g/2 | f#/4 | g/2 b/2 | g/2 e/2 | f#/3 -/1", .45), nappe('choeur choeur choeur choeur', 50, 74, .5), nappe('cors cors trombones', 50, 67, .42), arpege('harpe', 50, 86, '0 1 2 3 4 5 4 3', .5, .45), effet('cymbale', 0, .6), dyn=(1.05, 1.1))
    section(S, HARU_B_ACC, arpege('harpe', 47, 79, '0 1 2 3 4 3 2 1', .5, .42), basse('celli+basses', '0 . . .', 1, .42), chant('hautbois+violon', HARU_B, .52), nappe('altos altos', 57, 71, .32), nappe('cors cors', 52, 66, .34), effet('cresc', -3, .5), dyn=(.85, 1.08))
    section(S, HARU_ACC, *f, chant('violons+flute', HARU, .74), chant('cors', "a3/2 d4/2 | f#/4 | d/2 g/2 | e/2 c#/2 | d/4 | d/2 g/2 | e/2 a3/2 | d4/3 -/1", .6), nappe('choeur choeur choeur choeur', 50, 76, .52), nappe('trombones trombones', 45, 60, .42), effet('cymbale', 0, .7), effet('cymbale', 16, .55), frappe('caisse', 'x.......', .5, .5), dyn=(1.12, 1.1))
    section(S, "G | Gm6 | D/A | A7sus4", arpege('harpe', 47, 79, '0 1 2 3 4 3 2 1', .5, .4), chant('flute', "b5/2 d6/2 | bb5/3 g/1 | f#/2 a/2 | a/4", .48), nappe('altos altos celli', 50, 69, .32), effet('glock', 2, .35, 86), effet('glock', 10, .35, 93), dyn=(.9, .75))
# ================================================================
def fabriquer(a): # un morceau : (nom, dossier, seulement un controle ?)
    nom, dos, essai = a; import time; d = time.time(); f, bpm, mes, salle, t60 = AIRS[nom]; S = Scene(nom, bpm, mes, sum(map(ord, nom))); f(S)
    if essai: return f"{nom:20} {int(S.o * S.b) // 60}:{int(S.o * S.b) % 60:02d} notes {len(S.N)}" + ''.join('\n      ' + x for x in sorted(set(S.fautes)))
    y = S.rendre(salle, t60, 1.25 if nom.startswith(('combat', 'gardien')) else 1.0); ecrire(f'{dos}/m_{nom}.wav', y); n = len(y); k = int(.4 * SR)
    e = 20 * np.log10(np.sqrt(np.add.reduceat((y ** 2).mean(1), np.arange(0, n, k)) / k) + 1e-9); coin = np.abs(y[0] - y[-1]).max(); pas = np.percentile(np.abs(np.diff(y, axis=0)), 99.5)
    s = np.abs(np.fft.rfft(y.mean(1))) ** 2; fr = np.fft.rfftfreq(n, 1 / SR); b = [10 * np.log10(s[(fr >= u) & (fr < w)].sum() / s.sum()) for u, w in ((30, 120), (120, 400), (400, 1500), (1500, 5000), (5000, 16000))]
    return f"{nom:20} {int(n / SR) // 60}:{int(n / SR) % 60:02d} crete {np.abs(y).max():.2f} moyenne {20 * np.log10(np.sqrt((y ** 2).mean())):.1f} nuances {np.percentile(e, 5):.0f}..{np.percentile(e, 95):.0f} couture {coin / pas:.1f} bandes {' '.join('%.0f' % x for x in b)} notes {len(S.N)} ({time.time() - d:.0f} s) {chr(10) + '      ' + ' '.join(f'{q}:{v:.0f}' for q, v in sorted(S.niveaux.items(), key=lambda x: -x[1])) if hasattr(S, 'niveaux') else ''} {'FAUTES ' + ' ; '.join(sorted(set(S.fautes))[:6]) if S.fautes else ''}"
if __name__ == '__main__':
    from multiprocessing import Pool
    if 'lire' in sys.argv: [print(fabriquer((x, '', True))) for x in ([x for x in sys.argv[1:] if x in AIRS] or AIRS)]; sys.exit()   # la partition seule : justesse, tessitures, mesures
    A = [x for x in sys.argv[2:] if x in AIRS] or list(AIRS)
    with Pool(min(6, len(A))) as p:
        for l in p.imap_unordered(fabriquer, [(x, sys.argv[1], False) for x in A]): print(l, flush=True)
