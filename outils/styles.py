# Un style par endroit : chaque lieu a ses instruments, son rythme et sa facon d'etre construit. Ces airs remplacent ceux du meme nom dans musiques.py ; les autres restent a l'orchestre.
# Python de Blender : styles.py <dossier> [morceau ...]   ou   styles.py lire [morceau ...]
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import musiques; from musiques import *; from studio import *
VIEUX = set(AIRS)
def rock(bas='X...x...', c='..X...X.', ch='x.x.x.x.', v=1.0): return [frappe('grosse', bas, .5, .85 * v), frappe('claire', c, .5, .85 * v), frappe('charley_f', ch, .5, .6 * v)]
# ================================================================ la vallee : la route a pied, une guitare sur le dos
@air(106, 4, .5, 1.3)
def prairie(S): # folk : la guitare toute seule, puis une flute, un violon, un tambour a main
    g = picke('guitare', 'b 3 2 1 B 3 2 1', .5, .55); a = "G | D/F# | C | D | G | Em | C D | G"; b = "C | G/B | Am7 | G | C | G/B | Am7 | D7sus4"
    t = "g4/1 b/.5 d5/.5 e/1 d/1 | b4/.5 a/.5 g/.5 f#/.5 a/2 | c5/1 e/.5 d/.5 c/1 g4/1 | a/1.5 g/.5 f#/2 | g/1 b/.5 d5/.5 g/1 f#/1 | e/.5 f#/.5 e/.5 d/.5 b4/2 | c5/.5 b4/.5 g/1 a/.5 d5/.5 f#4/1 | g/3 -/1"
    u = "e5/1.5 f#/.5 g/1 e/1 | d/1 b4/1 g/2 | a/1 c5/1 e/1 c/1 | b4/3 -/1 | e5/1.5 d/.5 e/1 g/1 | b/1 g/1 d/2 | c/1 e/1 a4/1 c5/1 | d/3 -/1"
    section(S, "G | C/G | G | D", picke('guitare', 'b 3 2 1 . 3 2 .', .5, .5), dyn=(.8, .9))
    section(S, a, g, chant('guitare2', t, .6), dyn=(.85, .95))
    section(S, a, g, broder('bec', t, .55, 12), frappe('bodhran_e', 'x..x..x.', .5, .4), frappe('secoueur', 'x.x.x.x.', .5, .35))
    section(S, b, gratte('guitare', 'D..uD.du', .5, .42), broder('violon', u, .58), basse('basses_pz', '0 . 5 .', 1, .5), frappe('bodhran', 'x..x..x.', .5, .55), frappe('secoueur', 'xxxxxxxx', .5, .35))
    section(S, a, gratte('guitare', 'D..uD.du', .5, .45), broder('bec', t, .55, 12), broder('violon', t, .45, 0, 1, 3), basse('basses_pz', '0 . 5 .', 1, .55), frappe('bodhran', 'X..x..xx', .5, .6), frappe('tambourin', '..x...x.', .5, .4), dyn=(1, 1.05))
    section(S, "Em | C | G | D | Em | C | Am7 | D", picke('guitare', 'b 3 2 3 1 3 2 3', .5, .5), chant('harmonica', "b4/3 d5/1 | e/2 c/2 | d/1.5 c/.5 b4/2 | a/4 | g/1 b/1 e5/2 | g/2 e/2 | c/1 a4/1 c5/1 e/1 | d/4", .5), basse('basses_pz', '0 . . .', 1, .45), dyn=(.8, .9))
    section(S, b, gratte('guitare', 'D..uD.du', .5, .45), broder('violon', u, .6), chant('accordeon', "g4/4 | g/4 | a/4 | g/4 | g/4 | g/4 | a/4 | a/4", .35), basse('basses_pz', '0 . 5 .', 1, .55), frappe('bodhran', 'x..x..x.', .5, .6), frappe('main', '..x...x.', .5, .5))
    section(S, a, gratte('guitare', 'D.duxudu', .5, .48), broder('bec', t, .55, 12), broder('violon', t, .5, 0, 1, 3), basse('basses_pz', '0 . 5 5', 1, .6), frappe('bodhran', 'X..x..xx', .5, .7), frappe('mains', '..x...x.', .5, .6), frappe('tambourin', '.xx..xxx', .5, .35), dyn=(1.1, 1.0))
@air(176, 3, .45, 1.1)
def aubeclaire(S): # la place du village : un bal musette
    p = [gratte('guitare', 'x.dud.', .5, .42, 0, 0, .7), basse('basses_pz', '0 . .', 1, .62)]; a = "C | G/B | C | Am | C/E | Dm | G7 | C | C | C | Em | Am | F | Em | G7 | C"
    t = "e5/1 g/1 e/1 | d/1 c/.5 d/.5 b4/1 | c5/1 d/1 e/1 | a/3 | g/1 f/1 e/1 | d/1 f/1 a/1 | g/1 b4/1 d5/1 | e/3 | e/1 g/1 e/1 | d#/1 e/1 c6/1 | b5/1 a/1 g/1 | a/3 | f/1 a/1 c6/1 | b5/1 g/1 e/1 | d/1 f/1 b4/1 | c5/3"
    b = "Am | Am | Dm | Dm | E7 | E7 | Am | Am | Dm | G7 | C | F | Dm | E7 | Am | G7"; u = "a5/.5 g#/.5 a/.5 b/.5 c6/1 | b5/.5 a/.5 e/2 | f/.5 e/.5 f/.5 g/.5 a/1 | d/3 | g#/.5 f#/.5 g#/.5 a/.5 b/1 | d6/1 b5/1 g#/1 | a/1 e/1 c/1 | a4/3 | d5/.5 e/.5 f/1 a/1 | g/1 f/1 d/1 | e/.5 f/.5 g/1 c6/1 | a5/3 | f/1 d/1 a/1 | g#/1 b/1 e/1 | a/2 e/1 | g/3"
    section(S, "C | G7 | C | G7", *p)
    section(S, a, *p, chant('accordeon', t, .6))
    section(S, b, *p, chant('accordeon', u, .6), frappe('claire', '..o.o.', .5, .22))
    section(S, a, *p, broder('violon', t, .6), chant('accordeon', "g4/3 | g/3 | g/3 | a/3 | g/3 | a/3 | g/3 | g/3 | g/3 | g/3 | g/3 | a/3 | a/3 | g/3 | g/3 | g/3", .32), frappe('claire', '..o.o.', .5, .22))
    section(S, "F | F | C | C | G7 | G7 | C | C7 | F | F#dim7 | C/G | A7 | D7 | G7 | C | G7", picke('guitare', 'b 2 1', 1, .55), chant('clarinette', "a4/2 c5/1 | f/2 a/1 | g/3 | e/3 | d/2 f/1 | b/2 g/1 | e/3 | g/2 bb/1 | a/2 f/1 | a/1 f#/1 c/1 | e/2 g/1 | c#/2 e/1 | f#/2 a/1 | g/1 f/1 d/1 | c/3 | b4/3", .55), basse('basses_pz', '0 . .', 1, .55), dyn=(.85, .95))
    section(S, a, *p, chant('accordeon', t, .62), chant('piccolo', t, .35, 12), frappe('claire', '..x.x.', .5, .28), frappe('triangle', 'x.....', .5, .35), dyn=(1, 1.08))
    section(S, b, *p, chant('accordeon', u, .65), chant('violons_pz', "a4/1 e5/1 c/1 | a4/1 e5/1 c/1 | a4/1 f5/1 d/1 | a4/1 f5/1 d/1 | g#4/1 e5/1 b4/1 | g#/1 e5/1 b4/1 | a/1 e5/1 c/1 | a4/1 e5/1 c/1 | a4/1 f5/1 d/1 | g4/1 f5/1 b4/1 | g/1 e5/1 c/1 | a4/1 f5/1 c/1 | a4/1 f5/1 d/1 | g#4/1 e5/1 b4/1 | a/1 e5/1 c/1 | b4/1 g5/1 d/1", .5), frappe('claire', '..x.x.', .5, .3), dyn=(1.08, 1))
@air(142, 4, .35, 1.0)
def combat(S): # le violon sort l'epee : du rock de village
    S.effets = {'saturee': [ampli(16, .13)], 'saturee2': [ampli(16, .12)]}; r = riff('saturee+saturee2', '0 . m0 0 . m0 0 m0', .5, .7, 40); d = rock('X..xX.x.', '..X...X.', 'xxxxxxxx'); bm = basse('basse_m', '0 0 0 0 0 0 0 5', .5, .7, 28, .8)
    a = "Am | G | Am | G Am | F | G | F G | Am"; t = "a4/.5 b/.5 c5/.5 d/.5 e/1 a/1 | g/.5 e/.5 d/.5 b4/.5 g/1 b/1 | a/.5 b/.5 c5/.5 a4/.5 e5/1 c/1 | b4/.5 g/.5 b/1 a/2 | a5/1 g/.5 f/.5 a/1 f/1 | d/.5 e/.5 g/.5 e/.5 d/1 b4/1 | c5/.5 b4/.5 a/.5 c5/.5 b4/.5 a/.5 g/.5 b/.5 | a/3 -/1"
    u = "e5/1 c/.5 d/.5 e/1 g/1 | f/1.5 e/.5 d/2 | c/1 a4/.5 b/.5 c5/1 e/1 | d/4 | e/1 c/.5 d/.5 e/1 a/1 | g/1.5 f#/.5 g/1 b/1 | a/1 f/1 c/1 a4/1 | g#/2 b/2"
    section(S, "Am | Am | F | G", riff('saturee+saturee2', '0 . m0 0 . m0 0 m0', .5, .7, 40), frappe('grosse', 'X...X...', .5, .85), frappe('tom_g', 'x.xxx.xx', .5, .5), effet('crash', 0, .8), dyn=(.9, 1))
    section(S, a, r, bm, *d, broder('violon', t, .85, 12, .9), effet('crash', 0, .9))
    section(S, a, r, bm, *d, chant('violon', t, .8, 12, .9), chant('bec', t, .6, 12, .9), frappe('tambourin', '..x...x.', .5, .5), effet('crash', 0, .9))
    section(S, "C | Dm | Am | G | C | G | F | E", riff('saturee+saturee2', '0 . . . . . . .', .5, .75, 40), basse('basse_m', '0 0 0 0 0 0 0 0', .5, .7, 28, .8), frappe('grosse', 'X..xX...', .5, .85), frappe('claire', '..X...X.', .5, .85), frappe('ride', 'x.xxx.xx', .5, .6), chant('solo', u, .8), effet('crash', 0, .9), effet('crash', 16, .8), dyn=(1, 1.08)); S.effets['solo'] = [ampli(9, .11, 5200), echo(.75, .3, .25)]
    section(S, "Am | Am | F | G", frappe('bodhran', 'X..x..xxX.x.x.xx', .25, .8), frappe('mains', '..x...x.', .5, .7), broder('violon', "a4/.5 c5/.5 e/.5 c/.5 a4/.5 c5/.5 e/.5 g/.5 | e/.5 c/.5 a4/.5 c5/.5 e/.5 d/.5 c/.5 e/.5 | f/.5 c/.5 a4/.5 c5/.5 f/.5 g/.5 a/.5 f/.5 | g/.5 d/.5 b4/.5 d5/.5 g/.5 a/.5 b/1", .75, 0, .8), dyn=(.8, 1.05))
    section(S, a, r, bm, *d, chant('violon+bec', t, .85, 12, .9), chant('solo', "a4/2 c5/2 | b4/2 d5/2 | c/2 e/2 | d/2 c/2 | c/2 a4/2 | b/2 d5/2 | c/2 d/2 | e/3 -/1", .6), frappe('tambourin', 'xxxxxxxx', .5, .4), effet('crash', 0, 1), effet('crash', 16, .9), dyn=(1.08, 1.12))
@air(84, 4, 1.5, 3.6)
def temple(S): # sous la colline : un clavecin que personne ne joue, un orgue qui lui repond
    ar = arpege('clavecin', 50, 78, '0 1 2 3 4 1 3 2 0 1 2 3 4 1 3 2', .25, .55); a = "Dm | Gm/D | C#dim7/D | Dm | Bb | Em7b5 | A7 | Dm"
    main_d = "d5/.5 f/.5 e/.5 d/.5 a/1 f/1 | g/.5 f/.5 g/.5 a/.5 bb/1 d/1 | c#/.5 e/.5 g/.5 bb/.5 a/1 e/1 | f/2 d/2 | d/.5 f/.5 bb/.5 a/.5 bb/1 f/1 | g/.5 e/.5 d/.5 bb4/.5 g/1 bb/1 | a/.5 c#5/.5 e/.5 g/.5 c#/1 e/1 | d/3 -/1"
    main_g = "d3/1 a/1 f/1 d/1 | g/1 bb/1 g/1 d/1 | e/1 c#/1 g/1 a/1 | d/1 f/1 a/1 d/1 | bb2/1 d3/1 f/1 bb/1 | e/1 g/1 bb/1 g/1 | a/1 e/1 c#/1 a2/1 | d3/3 -/1"
    section(S, "Dm | Dm | C#dim7/D | Dm", arpege('clavecin', 50, 74, '0 1 2 3 2 1 2 3', .5, .5), dyn=(.8, .85))
    section(S, a, ar)
    section(S, a, chant('clavecin', main_d, .6), chant('clavecin', main_g, .55))
    section(S, "Bb | F/A | Gm | Dm/F | Eb | Bb/D | Em7b5 | A7", nappe('orgue_d orgue_d orgue_d orgue_d', 53, 77, .45), basse('pedalier', '0 . . .', 1, .4, 29), effet('cloches', 0, .3, 70), dyn=(.8, 1))
    section(S, a, nappe('orgue_d orgue_d orgue_d', 50, 69, .28), chant('clavecin', main_d, .62), chant('clavecin', main_g, .55))
    section(S, "Dm | Gm | A7 | Dm", chant('bec_tenor', "d4/1.5 e/.5 f/1 a/1 | bb/1.5 a/.5 g/2 | a/1 g/.5 f/.5 e/1 c#/1 | d/4", .5), arpege('clavecin', 50, 74, '0 . 2 . 1 . 3 .', .5, .4), effet('cloches', 0, .3, 62), dyn=(.8, .75))
@air(92, 4, .8, 2.2)
def gardien(S): # la Sentinelle : des tambours, des hommes qui chantent bas, un mur de guitares
    S.effets = {'saturee': [ampli(22, .14, 3600)], 'saturee2': [ampli(22, .13, 3600)]}; tk = [frappe('taiko', 'X..x..x.X.x.x.xx', .25, .85), frappe('taiko_g', '......x.......xx', .25, .7), frappe('enclume', '....x.......x...', .25, .5)]
    l = riff('saturee+saturee2', '0 . . . m0 . m0 m0 0 . . . 1 . 0 .', .25, .8, 28); bm = basse('basse_m', '0 . 0 0', 1, .75, 28); a = "Em | F | Em | F | Em | Am | B7 | Em"
    c = "e3/3 g/1 | a/3 f/1 | e/2 b2/2 | c3/3 a2/1 | e3/2 g/1 b/1 | c4/3 a3/1 | b/2 a/1 f#/1 | e/4"
    section(S, "Em | Em | F | F", *tk, effet('gong', 0, .8), dyn=(.85, 1))
    section(S, "Em | Em | F | Em", *tk, l, bm, effet('crash', 0, .9))
    section(S, a, *tk, l, bm, chant('hommes', c, .85), chant('hommes', c, .6, 12), frappe('claire', '....X.......X...', .25, .9), effet('crash', 0, .9))
    section(S, "Em | Em | F | F", frappe('taiko', 'X.......x.......', .25, .8), chant('guimbarde', "e2/2 -/2 | e/2 -/2 | f/2 -/2 | f/2 -/2", .6), chant('hommes', "e3/4 | -/4 | f/4 | -/4", .8), effet('gong', 0, .6), dyn=(.7, .85))
    section(S, "C | D | Em | Em | C | D | B7 | B7", *tk, riff('saturee+saturee2', '0 . . . . . . . . . . . 0 . 0 .', .25, .8, 28), bm, chant('trombones+cors', "g3/2 e/2 | a/2 f#/2 | b/3 g/1 | e/4 | g/2 c4/2 | d/2 a3/2 | b/2 d#4/2 | f#/4", .8), nappe('hommes hommes', 45, 60, .6), effet('crash', 0, .9), effet('crash', 16, .9))
    section(S, a, *tk, riff('saturee+saturee2', '0 . 0 . m0 m0 0 . 0 . m0 m0 1 . 0 .', .25, .85, 28), basse('basse_m', '0 0 0 0 0 0 0 0', .5, .75, 28), chant('hommes', c, .9), chant('hommes+trombones', c, .75, 12), frappe('claire', '....X.......X..x', .25, .95), frappe('grosse', 'X.xx..X.X.xx..X.', .25, .85), effet('crash', 0, 1), effet('crash', 16, 1), dyn=(1.1, 1.15))
# ================================================================ la foret : un jardin japonais, des silences
@air(72, 4, 1.0, 2.8)
def sylve(S): # une cithare, une flute de bambou, et beaucoup d'air entre les deux
    k = chant('cithare', "e3/1 b3/.5 c4/.5 e/2 | -/1 f4/.5 e/.5 c/1 b3/1 | a/1 e4/.5 f/.5 a/2 | -/1 b4/.5 a/.5 f/1 e/1", .6); k2 = chant('cithare', "a2/.5 e3/.5 a/.5 b/.5 c4/.5 b3/.5 a/.5 e/.5 | f/.5 a/.5 c4/.5 e/.5 f/.5 e/.5 c/.5 a3/.5 | e/.5 b3/.5 e4/.5 f/.5 b4/.5 f4/.5 e/.5 b3/.5 | a2/.5 e3/.5 a/.5 c4/.5 e/2", .5)
    e5 = "E5 | F | A5 | E5"; t = "-/1 e5/2 f/1 | e/1 c/1 b4/2 | -/1 a/1 b/1 c5/1 | e/4 | -/1 a/1.5 b/.5 a/1 | f/1 e/1 c/2 | b4/1 c5/.5 b4/.5 a/1 f/1 | e/4"
    section(S, e5, k, dyn=(.8, .9))
    section(S, e5 + " | " + "A5 | F | E5 | A5", k, chant('bambou', t, .6), effet('taiko', 0, .3), effet('taiko', 16, .3), dyn=(.85, .95))
    section(S, "A5 | F | E5 | A5", k2, effet('crotale', 0, .5), effet('crotale', 8, .4), frappe('taiko_g', 'x.....x.', .5, .3))
    section(S, "A5 | F | E5 | A5 | A5 | F | E5 | E5", k2, chant('bambou', "a4/1.5 b/.5 c5/1 e/1 | f/2 e/1 c/1 | b4/1 e5/1 f/.5 e/.5 b4/1 | a/4 | e5/1.5 f/.5 a/2 | c6/1 a5/1 f/2 | e/1.5 f/.5 e/1 b4/1 | e5/4", .62), frappe('taiko_g', 'x..x..x.', .5, .35), frappe('woodblock', '......x.', .5, .3), dyn=(.95, 1.05))
    section(S, "E5 | F | E5 | F", tient('verres', 64, .3), chant('cithare_v', "e4/2 f/1 b/1 | a/3 f/1 | e/2 c/1 b3/1 | c4/4", .6), effet('vent', 0, .6, 62, 14), dyn=(.75, .8))
    section(S, "A5 | F | E5 | A5 | A5 | F | E5 | A5", k2, chant('bambou', "-/1 a5/1.5 b/.5 a/1 | f/1 e/1 c/2 | b4/1 e5/.5 f/.5 e/1 b4/1 | e5/4 | -/1 e/1.5 a/.5 c6/1 | a5/1 f/1 e/2 | e/1 f/.5 e/.5 b4/2 | a/4", .6), chant('altos', "a3/4 | c4/4 | b3/4 | c4/4 | e/4 | c/4 | b3/4 | a/4", .28), frappe('taiko', 'x.......', .5, .35), frappe('taiko_g', '...x..xx', .5, .3), dyn=(1.05, .85))
@air(144, 6, 1.0, 2.6)
def sylverine(S): # le village dans les arbres : un tambour de metal doux, des lames, une guitare qui dort
    h = arpege('hang', 50, 74, '0 2 1 3 2 1', 1, .55); m = arpege('mbira', 57, 84, '. 3 . 2 . 4', 1, .4); a = "Dm | Bb | F | C | Dm | Bb | Gm | A7sus4"
    section(S, "Dm | Bb | F | C", h, dyn=(.75, .85))
    section(S, a, h, m, frappe('secoueur', 'x..o..', 1, .22))
    section(S, a, h, chant('ocarina', "a5/3 f/3 | d/6 | c/2 f/1 a/3 | g/6 | a/3 d5/3 | f/2 d/1 bb4/3 | g5/2 a/1 bb/3 | a/6", .42), picke('guitare', 'b . 3 2 . 1', 1, .38), frappe('secoueur', 'x..o..', 1, .22), dyn=(.9, 1))
    section(S, "Bb | C | Dm | Dm | Bb | C | F | A7", picke('guitare', 'b 3 2 1 2 3', 1, .45), chant('guitare2', "d5/3 f/3 | e/2 d/1 c/3 | a4/2 d5/1 f/3 | d/6 | f/3 bb/3 | g/2 e/1 c/3 | c/2 f/1 a/3 | g/3 e/3", .5), nappe('celli celli', 45, 62, .2), dyn=(.9, 1.02))
    section(S, a, h, m, chant('flute', "a4/6 | bb/6 | a/3 c5/3 | g4/6 | d5/3 a4/3 | bb/6 | bb/3 d5/3 | e/6", .32), frappe('darb_c', 'x..x.x', 1, .25), frappe('secoueur', 'x..o..', 1, .25), dyn=(1, .8))
@air(200, 6, 1.4, 3.4)
def racines(S): # sous l'Arbre-Mere : de la transe, douze temps qui tournent sur eux-memes
    mb = arpege('mbira', 47, 79, '0 3 1 4 2 5 1 3 0 4 2 3', 1, .5, 1, (1, .7, .8)); mb2 = arpege('balafon', 52, 76, '. . 2 . 1 . . 3 . 2 . 1', 1, .45); a = "Em | D | C | D"; p = [frappe('secoueur', 'x.xx.xx.xx.x', 1, .4), frappe('bongo_g', 'x..x..x..x.x', 1, .4)]
    didg = [effet('didge', k * 12, .6) for k in range(4)]
    section(S, a, mb, *didg[:2], dyn=(.7, .85))
    section(S, a + " | " + a, mb, *p, *didg, frappe('ouada', 'x.....x.....', 1, .4))
    section(S, a + " | " + a, mb, mb2, *p, *didg, frappe('ouada', 'x.....x..x..', 1, .45), chant('bec_basse', "e3/4 g/2 | f#/3 d/3 | e/4 c/2 | d/6 | b3/4 g/2 | a/3 f#/3 | g/4 e/2 | f#/6", .6))
    section(S, "Em | Em | Am | Am | C | C | B7sus4 | B7sus4", nappe('hommes hommes hommes', 43, 62, .55), mb2, frappe('ouada', 'x...........', 1, .5), frappe('darb', 'x..x.x', 1, .35), didg[0], didg[2], dyn=(.85, 1.05))
    section(S, a + " | " + a, mb, mb2, *p, *didg, frappe('taiko', 'x.....x..x.x', 1, .5), chant('bec_alto', "b4/4 e5/2 | d/3 a4/3 | c5/4 g4/2 | a/6 | b/4 g5/2 | f#/3 d/3 | e/4 c/2 | d/6", .5), dyn=(1.05, .85))
P['didge'] = (V + 'Aerophones/Lip Aerophones/Didgeridoo/Didgeridoo1_Sus', .2, .5, .7)
@air(168, 4, .7, 2.0)
def combat_foret(S): # des tambours de guerre et des cordes pincees au galop
    tk = [frappe('taiko', 'X..x..x.X..x..xx', .5, .85), frappe('taiko_g', '..xx..xx..xx.xxx', .5, .6), frappe('woodblock', 'x...x...', .5, .5)]; a = "Dm | Dm | Eb | Dm | Gm | Dm | Eb | Dm"; c = arpege('cithare', 50, 79, '0 2 1 2 3 2 1 2', .5, .6)
    t = "d5/1.5 eb/.5 d/1 a4/1 | bb/.5 a/.5 g/.5 a/.5 d/2 | g/1 bb/1 eb5/1.5 d/.5 | d/4 | g/1.5 a/.5 g/1 d/1 | f/.5 d/.5 a4/.5 d5/.5 f/2 | eb/1 d/1 bb4/1 g/1 | a/2 d5/2"
    section(S, "Dm | Dm | Dm | Eb", *tk, dyn=(.85, 1))
    section(S, a, *tk, c, basse('celli_sp+basses_sp', '0 . 0 0 0 . 0 0', .5, .5, 33, .5))
    section(S, a, *tk, c, chant('bambou', t, .85), basse('celli_sp+basses_sp', '0 . 0 0 0 . 0 0', .5, .55, 33, .5))
    section(S, a, *tk, c, broder('cithare_v', t, .8), chant('violons', t, .6, 0), basse('celli_sp+basses_sp', '0 . 0 0 0 . 0 0', .5, .55, 33, .5), effet('crash', 0, .7))
    section(S, "Dm | Dm | Eb | Eb", frappe('taiko', 'X.......X...x...', .5, .9), frappe('main', '....x..x....x.xx', .5, .5), chant('bambou', "d5/4 | -/2 a/2 | bb/3 a/1 | g/4", .8), effet('gong', 0, .5), dyn=(.75, .9))
    section(S, a, *tk, frappe('taiko', '..x...x...x.x.x.', .5, .5), c, chant('bambou', t, .85), chant('violons', t, .65), chant('cors', "d4/4 | a3/4 | bb/4 | a/4 | bb/4 | a/4 | g/4 | a/4", .6), basse('celli_sp+basses_sp', '0 0 0 0 0 0 0 0', .5, .55, 33, .5), effet('crash', 0, .8), effet('crash', 16, .8), dyn=(1.05, 1.15))
@air(320, 7, .6, 1.8)
def gardien_ronce(S): # sept temps qui griffent
    S.effets = {'saturee': [ampli(18, .13, 3800)], 'saturee2': [ampli(18, .13, 3800)]}; r = riff('saturee+saturee2', '0 . m0 m0 0 . m0', 1, .8, 31); d = [frappe('taiko', 'X..xX.x', 1, .85), frappe('claire', '....X..', 1, .8), frappe('grosse', 'X.x.X.x', 1, .8), frappe('charley_f', 'xxxxxxx', 1, .45)]; bm = basse('basse_m', '0 . 0 . 0 0 0', 1, .75, 31)
    a = "Gm | Ab | Gm | Ab | Cm | Gm | Ab | Gm"; t = "g4/2 ab/1 bb/2 d5/2 | c/3 ab4/2 eb/2 | d/2 g/1 bb/2 g/2 | ab/3 eb/4 | c5/2 d/1 eb/2 g/2 | f/2 d/1 bb4/4 | c5/2 ab4/1 eb/2 ab/2 | g/7"
    section(S, "Gm | Gm | Ab | Ab", arpege('cithare', 55, 82, '0 1 2 3 2 1 2', 1, .65), frappe('taiko', 'X...x..', 1, .8), effet('gong', 0, .6), dyn=(.8, 1))
    section(S, a, r, bm, *d, effet('crash', 0, .9), arpege('cithare', 55, 82, '0 1 2 3 2 1 2', 1, .5))
    section(S, a, r, bm, *d, chant('cithare', t, .85, 12), chant('altos+violons', t, .7), effet('crash', 0, .9))
    section(S, "Eb | Bb | Cm | Gm | Eb | Bb | D7 | D7", riff('saturee+saturee2', '0 . . . . . .', 1, .75, 31), bm, frappe('ride', 'x.xxx.x', 1, .6), frappe('grosse', 'X...x..', 1, .85), frappe('claire', '....X..', 1, .85), chant('solo', "bb4/4 g/3 | d5/4 f/3 | eb/4 c/3 | d/7 | g/4 eb/3 | f/4 bb/3 | a/4 f#/3 | c/7", .8), effet('crash', 0, .9)); S.effets['solo'] = [ampli(9, .12, 5200), echo(1.5, .35, .3)]
    section(S, "Gm | Gm | Ab | Ab", frappe('taiko', 'X.x.X.x', 1, .8), frappe('taiko_g', '.x.x.xx', 1, .6), chant('bambou', "g5/7 | f/4 d/3 | eb/7 | c/7", .8), dyn=(.8, 1))
    section(S, a, r, bm, *d, chant('violons+solo', t, .8, 12), arpege('cithare', 55, 82, '0 1 2 3 2 1 2', 1, .6), chant('trombones', "g3/7 | ab/7 | g/7 | eb/7 | c/7 | d/7 | eb/7 | g/7", .6), effet('crash', 0, 1), effet('crash', 28, 1), dyn=(1.1, 1.15))
# ================================================================ les nains : la poussiere, la taverne, le metal
@air(96, 4, 1.1, 3.0)
def mines(S): # un western sous terre : la guitare qui tremble, l'harmonica, quelqu'un qui siffle dans le noir
    S.effets = {'electrique': [ressort, tremolo(4, .45), echo(.5, .3, .2)]}; g = picke('guitare', 'b . 3 2 B . 3 1', .5, .5); ga = frappe('woodblock', 'x.xxx.xx', .5, .28); a = "Em | C | G | D | Em | C | Am | B7"
    t = "e4/1 b4/2 a/1 | g/1.5 f#/.5 e/2 | d/1 g/1 b/2 | a/4 | e4/1 b4/1 e5/2 | d/1 c/.5 b4/.5 g/2 | a/1.5 g/.5 e/1 c4/1 | d#/2 b3/2"
    section(S, "Em | Em | C | B7", g, chant('guimbarde', "e2/1 -/1 e/1 -/1 | e/1 -/1 e/2 | e/1 -/1 e/2 | d#/1 -/3", .45), effet('cloches', 0, .35, 64), dyn=(.75, .85))
    section(S, a, g, ga, chant('electrique', t, .7), basse('basses_pz', '0 . 5 .', 1, .5))
    section(S, a, g, ga, chant('siffle', t, .6, 12), basse('basses_pz', '0 . 5 .', 1, .5), effet('cloches', 0, .3, 64))
    section(S, "G | D/F# | Em | Bm | C | G/B | Am | B7", gratte('guitare', 'D...d.du', .5, .4), chant('harmonica', "b4/2 d5/1 g/1 | f#/3 d/1 | e/1 g/1 b/2 | f#/4 | e/2 c/1 e/1 | d/3 b4/1 | c5/1 e/1 a/1.5 g/.5 | f#/4", .62), basse('basses_pz', '0 . 5 .', 1, .5), frappe('cadre', 'x..x..x.', .5, .4), dyn=(.95, 1.05))
    section(S, "Em | Em | Am | B7", effet('vent', 0, .45, 58, 14), chant('harmonica', "e5/3 g/1 | f#/1 e/1 b4/2 | c5/3 a4/1 | b/4", .5), effet('cloches', 0, .35, 64), effet('enclume', 6, .35), effet('enclume', 14, .35), dyn=(.7, .75))
    section(S, a, g, ga, chant('electrique', t, .7), chant('siffle', t, .5, 12), nappe('hommes hommes hommes', 43, 62, .5), basse('basses_pz', '0 . 5 .', 1, .55), frappe('cadre', 'x..x..x.', .5, .45), frappe('tambourin', '....x...', .5, .5), dyn=(1.05, .9))
@air(348, 6, .55, 1.4)
def braseval(S): # la taverne des nains : une gigue a la cornemuse, tout le monde tape du pied
    b = [frappe('bodhran', 'X.xx.xX.xx.x', 1, .7), basse('basses_pz', '0 . . 5 . .', 1, .6)]; pied = frappe('grosse', 'x.....', 1, .6); m = frappe('mains', '...x..', 1, .75); gu = gratte('guitare', 'D.uD.u', 1, .45)
    a = "D | D | G | A | D | D | G A | D"; t = "d5/2 f#/1 a/2 f#/1 | d/1 e/1 f#/1 a/3 | b/2 g/1 d/2 g/1 | e/1 f#/1 g/1 a/3 | d5/2 f#/1 a/2 f#/1 | d/1 e/1 f#/1 a/2 d5/1 | g/1 f#/1 g/1 e/1 c#/1 e/1 | d/6"
    c = "G | D | Em | A | G | D | A | D"; u = "b4/2 d5/1 g/3 | f#/2 d/1 a4/3 | g/1 b/1 e5/1 g/2 e/1 | c#/1 e/1 c#/1 a4/3 | b/2 d5/1 g/2 b4/1 | a/1 d5/1 f#/1 a/3 | g/1 e/1 c#/1 a4/2 c#5/1 | d/6"
    section(S, "D | D | D | D", tient('bourdon', 50, .5, 24), pied, m, frappe('bodhran', 'X.xx.x', 1, .6), dyn=(.85, 1))
    section(S, a + " | " + a, *b, pied, tient('bourdon', 50, .4, 24), broder('cornemuse', t, .7, 0, .97))
    section(S, c + " | " + c, *b, pied, m, gu, chant('accordeon', u, .62), chant('tuba', "g2/6 | d3/6 | e/6 | a2/6 | g/6 | d3/6 | a2/6 | d3/6", .4))
    section(S, a, gu, m, nappe('hommes hommes hommes hommes', 43, 64, .75), pied, frappe('enclume', '...x.x', 1, .35), dyn=(.95, 1.05))
    section(S, a + " | " + a, *b, pied, m, gu, broder('cornemuse', t, .7, 0, .97), broder('violon', t, .6, 0, .9, 3), chant('accordeon', "f#4/6 | a/6 | g/6 | a/6 | f#/6 | a/6 | g/3 a/3 | f#/6", .4), frappe('tambourin', 'x.xx.x', 1, .4), dyn=(1.05, 1.1))
    section(S, c, gratte('guitare', 'D..D..', 1, .42), chant('bec', u, .5, 12), frappe('bodhran', 'x..x..', 1, .5), basse('basses_pz', '0 . . 5 . .', 1, .5), dyn=(.9, .85))
@air(112, 4, .7, 2.0)
def fourneau(S): # la machine : des pistons, des etincelles, une basse qui tourne toute seule
    S.effets = {'acide': [echo(.75, .3, .22)], 'pincee': [echo(.75, .45, .4)]}; ac = basse('acide', '0 0 8 0 0 5 0 8 0 0 8 0 5 0 8 0', .25, .65, 33, .8); k = frappe('grosse', 'X.X.X.X.', .5, .8); me = [frappe('enclume', '....x..x....x.x.', .25, .5), frappe('frein', '..x...x...x...xx', .25, .4), frappe('bruit_h', 'x.xxx.xxx.xxx.xx', .25, .4)]; a = "Em | Em | C | D"
    pis = [effet('vent', q * 4, .9, 62, 1.5) for q in range(0, 8)]
    section(S, a, frappe('frein', 'x...x...x...x...', .25, .5), *me[:1], *pis[:4], dyn=(.8, .95))
    section(S, a + " | " + a, k, ac, *me, *pis)
    section(S, a + " | " + a, k, ac, *me, *pis, frappe('claque_m', '..X...X.', .5, .7), chant('trombones', "e3/3 g/1 | f#/2 e/2 | c/3 e/1 | d/2 a2/2 | e3/3 b3/1 | a/2 g/2 | c4/2 g3/2 | a/2 f#/2", .65))
    section(S, "C | D | Em | G | C | D | B7sus4 | B7", nappe('nuage nuage nuage', 48, 67, .55), arpege('pincee', 59, 86, '0 2 4 1 3 5 2 4', .25, .5), frappe('grosse8', 'X.......', .5, .7), *me[1:2], dyn=(.85, 1.05))
    section(S, a + " | " + a, k, ac, *me, frappe('claque_m', '..X...X.', .5, .75), frappe('tom_g', '......xx', .5, .7), arpege('pincee', 59, 86, '0 2 4 1 3 5 2 4', .25, .4), chant('trombones+cors', "e3/3 g/1 | f#/2 e/2 | c/3 e/1 | d/2 a2/2 | e3/3 b3/1 | a/2 g/2 | c4/2 g3/2 | a/2 f#/2", .65), nappe('hommes hommes', 43, 60, .5), dyn=(1.08, 1.05))
@air(152, 4, .35, 1.0)
def combat_mines(S): # du rock lourd, et l'enclume fait la cloche
    S.effets = {'saturee': [ampli(20, .14, 4000)], 'saturee2': [ampli(20, .13, 4000)], 'solo': [ampli(10, .12, 5200), echo(.75, .35, .28)]}; G = 'saturee+saturee2'; d = [frappe('grosse', 'X..XX...', .5, .9), frappe('claire', '..X...X.', .5, .95), frappe('charley_o', 'x.x.x.x.', .5, .55), frappe('enclume', '..x...x.', .5, .45)]
    r = riff(G, '0 m0 m0 3 . m0 5 m0 0 m0 m0 3 . 5 3 .', .5, .85, 28); bm = basse('basse_m', '0 0 0 0 0 0 0 0', .5, .75, 28, .8); a = "Em | Em | Em | Em | G | D | Em | Em"
    t = "e4/1 g/.5 a/.5 b/2 | a/1 g/.5 e/.5 d/1 e/1 | b4/1 d5/.5 b4/.5 e5/2 | d/1 b4/1 a/1 g/1 | b/1.5 d5/.5 g/2 | f#/1 d/1 a4/2 | b/1 a/.5 g/.5 b/1 e5/1 | e/4"
    section(S, "Em | Em | Em | Em", r, effet('crash', 0, .9), frappe('grosse', 'X...X...', .5, .9), dyn=(.95, 1))
    section(S, "Em | Em | Em | Em", r, bm, *d, effet('crash', 0, 1))
    section(S, a, r, bm, *d, chant('trombones_st', t, .8, -12), chant('trompette', t, .7), effet('crash', 0, .9))
    section(S, "C | D | Em | Em | C | D | B7 | B7", riff(G, '0 . . . . . 0 .', .5, .8, 28), bm, frappe('grosse', 'X..XX..x', .5, .9), frappe('claire', '..X...X.', .5, .95), frappe('ride', 'xxxxxxxx', .5, .6), nappe('hommes hommes hommes', 45, 64, .8), chant('solo', "g4/2 c5/2 | a4/1.5 b/.5 d5/2 | b4/1 e5/1 g/2 | e/4 | g/1.5 e/.5 c/2 | f#/1.5 d/.5 a/2 | b/2 a/1 f#/1 | d#/4", .8), effet('crash', 0, 1), effet('crash', 16, 1))
    section(S, "Em | Em | Em | Em", frappe('enclume', 'x.x.xxx.x.x.xx.x', .25, .55), frappe('frein', '....x.......x...', .25, .6), frappe('grosse', 'X...X...', .5, .9), basse('basse_m', '0 0 . 3 . 0 5 .', .5, .8, 28, .8), frappe('mains', '..x...x.', .5, .8), dyn=(.85, 1.05))
    section(S, a, r, bm, *d, chant('solo', t, .85, 12), chant('trompette+cors', t, .65), frappe('tom_g', '......xx', .5, .7), effet('crash', 0, 1), effet('crash', 16, 1), dyn=(1.08, 1.12))
@air(150, 3, 1.0, 2.8)
def gardien_roi(S): # le Roi du Fourneau tient l'orgue, et il joue fort
    S.effets = {'saturee': [ampli(20, .13, 3800)], 'saturee2': [ampli(20, .12, 3800)]}; o = plaque('orgue orgue orgue', 55, 74, 'xxx', 1, .5, 3, .55); p = basse('pedalier', '0 . .', 1, .7, 29); d = [frappe('grosse', 'X..x..', .5, .85), frappe('claire', '..X.X.', .5, .7), frappe('enclume', '....x.', .5, .4)]; r = riff('saturee+saturee2', '0 . m0 m0 m0 m0', .5, .75, 29)
    a = "Cm | Cm | Fm | Fm | G7 | G7 | Cm | Cm | Ab | Ab | Db | Db | G7 | G7 | Cm | G7"; t = "c5/.5 b4/.5 c5/.5 d/.5 eb/1 | g/3 | f/.5 e/.5 f/.5 g/.5 ab/1 | c6/3 | b5/.5 ab/.5 g/.5 f/.5 d/1 | f/2 b4/1 | c5/.5 eb/.5 g/1 eb/1 | c/3 | eb/1 c/1 ab4/1 | eb5/1 ab/1 c6/1 | ab5/.5 f/.5 db/1 f/1 | ab/3 | g/.5 f/.5 eb/.5 d/.5 b4/1 | d5/1 f/1 g/1 | eb/.5 d/.5 c/2 | g/3"
    section(S, "Cm | Cm | Db | Db | Cm | Cm | G7 | G7", nappe('orgue orgue orgue orgue', 55, 79, .7), p, effet('taiko', 0, .9), effet('taiko', 6, .9), effet('taiko', 12, .9), effet('taiko', 18, 1), dyn=(.9, 1.05))
    section(S, a, o, p, chant('orgue', t, .7))
    section(S, a, r, p, *d, chant('orgue', t, .8), effet('crash', 0, 1), effet('crash', 24, .9))
    section(S, "Fm | Fm | Cm | Cm | Db | Db | G7 | G7", nappe('hommes hommes hommes', 45, 64, .9), p, frappe('taiko', 'X..x.x', .5, .8), arpege('orgue_d', 60, 84, '0 1 2 3 2 1', .5, .55), dyn=(.9, 1.05))
    section(S, a, r, p, *d, chant('orgue+trompette', t, .8), nappe('hommes hommes', 45, 62, .75), frappe('taiko', 'X.....', .5, .8), effet('crash', 0, 1), effet('crash', 24, 1), dyn=(1.08, 1.12))
# ================================================================ les gobelins : le souk, le club de nuit, la salle des ventes
_MAQ = lambda v=.7: [frappe('darb', 'x.....x.', .5, v), frappe('darb_t', '.x.x..x.', .5, v * .7), frappe('darb_c', 'oooooooooooooooo', .25, v * .35), frappe('tambourin', '.x.x..xx', .5, .32)]
@air(104, 4, .5, 1.4)
def bazar(S): # un souk : tambour en gobelet, luth, une flute qui marchande
    a = "D | D | Eb | D | Gm | D | Cm | D"; t = "d5/.5 eb/.5 f#/.5 g/.5 a/1 g/.5 f#/.5 | g/.5 f#/.5 eb/.5 f#/.5 d/2 | eb/.5 f#/.5 g/.5 bb/.5 a/.5 g/.5 bb/1 | a/1.5 g/.5 f#/2 | bb/.5 a/.5 g/.5 a/.5 bb/1 d6/1 | a5/.5 g/.5 f#/.5 g/.5 a/2 | g/.5 f#/.5 eb/.5 d/.5 c/1 eb/1 | d/3 -/1"
    l = chant('dulcimer', "d3/.5 a/.5 d4/.5 a3/.5 -/.5 d4/.5 a3/.5 f#/.5", .6); bd = basse('basses_pz', '0 . . 0 . . 5 .', .5, .6)
    section(S, "D | D | D | D", *_MAQ(.65), tient('bourdon', 50, .3, 16), dyn=(.8, .95))
    section(S, a, *_MAQ(), bd, broder('dulcimer', t, .75, 0), tient('bourdon', 50, .2, 32))
    section(S, a, *_MAQ(), bd, broder('clarinette', t, .7, 0), chant('dulcimer', "d4/.5 a4/.5 d5/.5 a4/.5 d4/.5 a4/.5 d5/.5 a4/.5 | d4/.5 a4/.5 d5/.5 a4/.5 d4/.5 a4/.5 d5/.5 a4/.5 | eb4/.5 bb4/.5 eb5/.5 bb4/.5 eb4/.5 bb4/.5 g/.5 bb/.5 | d4/.5 a4/.5 d5/.5 a4/.5 d4/.5 a4/.5 d5/.5 a4/.5 | g/.5 bb/.5 d5/.5 bb4/.5 g/.5 bb/.5 d5/.5 bb4/.5 | f#/.5 a/.5 d5/.5 a4/.5 f#/.5 a/.5 d5/.5 a4/.5 | g/.5 c5/.5 eb/.5 c/.5 g4/.5 c5/.5 eb/.5 c/.5 | f#4/.5 a/.5 d5/.5 a4/.5 f#/.5 a/.5 d5/1", .45))
    section(S, "Gm | Gm | D | D | Cm | Cm | D | D", frappe('darb', 'x..x..x.', .5, .6), frappe('darb_c', 'ooxoooxooooxooxo', .25, .35), frappe('crotale', 'x...x...', .5, .4), bd, broder('bambou', "d5/2 g/1 bb/1 | a/1 g/1 d/2 | f#/1.5 g/.5 a/2 | d/4 | c/1 eb/1 g/2 | f/.5 eb/.5 d/1 c/2 | eb/.5 d/.5 f#/1 a/2 | d/4", .65), nappe('altos altos', 55, 69, .22), dyn=(.9, 1))
    section(S, a, *_MAQ(.8), bd, broder('violon+clarinette', t, .7, 0), chant('dulcimer', t, .6, 0), frappe('main', '..x...x.', .5, .55), dyn=(1, 1.1))
    section(S, "D | Eb | D | D", *_MAQ(.7), bd, chant('dulcimer', "f#4/.5 g/.5 a/.5 g/.5 f#/.5 eb/.5 d/1 | eb/.5 g/.5 bb/.5 g/.5 eb/1 g/1 | f#/.5 a/.5 g/.5 f#/.5 eb/.5 f#/.5 d/1 | d/4", .6), dyn=(1, .85))
@air(108, 4, .55, 1.5)
def reserve(S): # apres minuit, dans l'entrepot : un petit trio de jazz compte la caisse
    S.balance = .16; b = marche('basses_pz', .7); d = [frappe('ride', 'x.xxx.xx', .5, .5), frappe('bord', '..x...x.', .5, .4), frappe('charley_f', '..x...x.', .5, .3)]; a = "Dm7 | G7 | Cmaj7 | Am7 | Bm7b5 | E7 | Am7 | A7"
    t = "f4/1 a/.5 c5/.5 -/.5 e/1 d/.5 | b4/1.5 g/.5 f/2 | e/1 g/.5 b/.5 -/.5 d5/1 b4/.5 | c5/2 a4/1 g/1 | -/.5 a/.5 b/.5 d5/.5 f/1 d/1 | e/.5 d/.5 b4/.5 g#/.5 b/2 | c5/1 b4/.5 a/.5 -/.5 e/1 g/.5 | a/2 c#5/1 -/1"
    co = plaque('electropiano', 53, 70, '.x..x...|...x..x.', .5, .4, 3, .5)
    section(S, "Dm7 | G7 | Cmaj7 | A7", b, d[1], d[2], dyn=(.85, .9))
    section(S, a, b, *d, co, chant('vibra', t, .65, 12))
    section(S, a, b, *d, co, chant('sax', t, .6))
    section(S, a, b, *d, chant('electropiano', "a4/.5 c5/.5 e/.5 f/.5 g/1 e/1 | f/.5 d/.5 b4/.5 g/.5 a/1 b/1 | -/1 g/.5 b/.5 d5/.5 e/.5 g/1 | e/1.5 c/.5 a4/2 | d5/.5 f/.5 a/1 f/1 d/1 | g#/.5 f/.5 e/.5 d/.5 b4/2 | -/.5 c5/.5 e/.5 g/.5 b/1 g/1 | e/1 c#/1 a4/2", .6), plaque('vibra', 57, 74, 'x.......', .5, .3, 3, 3))
    section(S, "Dm7 | G7 | Cmaj7 | Am7", b, frappe('woodblock', 'x.x.x.x.', .5, .35), frappe('cliquet', '......x.', .5, .4), effet('vibraslap', 14, .4), chant('basson', "d3/1 f/.5 a/.5 -/.5 c4/1 a3/.5 | g/1.5 f/.5 d/2 | e/1 g/.5 b/.5 -/.5 g/1 e/.5 | a/2 e/2", .5), dyn=(.8, .9))
    section(S, a, b, *d, co, chant('sax', t, .62), chant('vibra', "a5/2 c6/2 | b5/2 f/2 | g/2 b/2 | e/4 | a/2 f/2 | g#/2 d/2 | g/2 e/2 | e/3 -/1", .4), dyn=(1.02, .9))
@air(184, 4, .45, 1.2)
def combat_bazar(S): # le grand orchestre de danse se bat avec le sourire
    S.balance = .13; b = marche('basses_pz', .8); d = [frappe('ride', 'x.xxx.xx', .5, .7), frappe('claire', '..x...x.', .5, .55), frappe('grosse', 'x...x...', .5, .6), frappe('charley_f', '..x...x.', .5, .5)]
    a = "Dm | Dm | Gm7 | A7 | Dm | Bb7 | Em7b5 A7 | Dm"; br = plaque('trompette_st trompette_st trombones_st trombones_st', 50, 70, '...x....|x..x....', .5, .75, 4, .4)
    t = "d4/1 f/.5 g/.5 a/1 f/.5 d/.5 | -/.5 a4/1 g/.5 f/1 d/1 | g/1 bb/.5 d5/.5 -/.5 f/1 d/.5 | c#/1.5 a4/.5 e/2 | -/.5 a/.5 c5/.5 d/.5 f/1 d/1 | ab5/1 f/.5 d/.5 bb4/2 | g/.5 bb/.5 d5/.5 bb4/.5 c#5/.5 e/.5 g/1 | d/1 -/3"
    section(S, "Dm | Dm | Dm | A7", frappe('tom_g', 'x.xxx.xx', .5, .75), frappe('grosse', 'x...x...', .5, .7), frappe('mains', '..x...x.', .5, .7), b, dyn=(.9, 1))
    section(S, a, b, *d, chant('sax', t, .8), br)
    section(S, a, b, *d, chant('clarinette', t, .75, 12), chant('sax_st', "d3/.5 -/1.5 a/.5 -/1.5 | d/.5 -/1.5 f/.5 -/1.5 | g/.5 -/1.5 bb/.5 -/1.5 | a/.5 -/1.5 e/.5 -/1.5 | d/.5 -/1.5 a/.5 -/1.5 | bb/.5 -/1.5 f/.5 -/1.5 | g/.5 -/1.5 a/.5 -/1.5 | d/1 -/3", .6), br, effet('crash', 0, .7))
    section(S, "Gm7 | C7 | F | Bb | Em7b5 | A7 | Dm | A7", b, *d, chant('trompette', "bb4/1 d5/1 f/1.5 d/.5 | e/1.5 c/.5 bb4/2 | a/1 c5/1 f/1.5 a/.5 | f/2 d/2 | g/1 e/1 bb4/1 d5/1 | c#/1.5 e/.5 g/2 | f/1 d/1 a4/2 | c#5/4", .72), plaque('sax sax sax', 50, 70, '..x..x..', .5, .5, 3, .35), dyn=(1, 1.05))
    section(S, "Dm | Dm | Dm | A7", frappe('tom_g', 'x..x..x.x..x..xx', .5, .8), frappe('tom_a', '..x..x....x.xx..', .5, .7), frappe('grosse', 'x...x...', .5, .7), frappe('agogo', '...x...x', .5, .4), dyn=(.9, 1.1))
    section(S, a, b, *d, chant('sax+trompette', t, .8), chant('piccolo', t, .5, 24), br, chant('trombones', "d3/4 | f/4 | g/4 | e/4 | d/4 | bb2/4 | g3/2 a/2 | d/1 -/3", .6), effet('crash', 0, .9), effet('crash', 16, .8), dyn=(1.1, 1.12))
@air(124, 4, .7, 1.8)
def gardien_commissaire(S): # un tango : adjuge
    p = [plaque('piano piano piano', 55, 72, 'X..xx.x.', .5, .55, 3, .35), basse('celli_sp+basses_pz', '0 . . 0 0 . 5 .', .5, .75, 31, .5), frappe('claire', 'x..xx.xx', .5, .28)]; a = "Gm | Gm/Bb | Cm | D7 | Gm | Cm | D7 | Gm"
    t = "g5/1.5 f#/.5 g/.5 a/.5 bb/1 | d/2 g/1 d/1 | eb/1.5 d/.5 c/.5 d/.5 eb/1 | f#/1 a/1 d/2 | bb/1.5 a/.5 g/.5 f#/.5 g/1 | c6/1 g5/1 eb/2 | d/.5 eb/.5 f#/.5 a/.5 c6/1 a5/1 | g/1 -/3"
    u = "bb4/2 d5/2 | f/2 bb/2 | eb/1.5 g/.5 c6/2 | bb5/1 g/1 d/2 | c6/1.5 bb5/.5 ab/2 | bb/1 g/1 eb/2 | e/1 g/1 a/1 c#6/1 | c/2 a5/2"
    section(S, "Gm | Eb | Cm | D7", *p, effet('claquoir', 0, .9), effet('claquoir', 8, .9), effet('claquoir', 15, .9), dyn=(.9, 1))
    section(S, a, *p, chant('accordeon', t, .75, 0, .9))
    section(S, a, *p, chant('violon', t, .8, 0, .92), chant('accordeon', "bb4/4 | bb/2 d5/2 | c/4 | c/4 | d/4 | c/4 | c/4 | bb4/1 -/3", .5), frappe('taiko', 'X...x.x.', .5, .55))
    section(S, "Eb | Bb/D | Cm | Gm | Ab | Eb/G | A7 | D7", basse('celli+basses', '0 . . 0 5 . . .', .5, .6, 31), arpege('piano', 50, 79, '0 1 2 3 4 3 2 1', .5, .55), chant('violons+accordeon', u, .72), effet('crash', 0, .5), dyn=(.95, 1.1))
    section(S, "Gm | Gm | D7 | D7", frappe('woodblock', 'x...x...', .5, .6), chant('piano', "g3/.5 bb/.5 d4/.5 g/.5 bb/1 -/1 | a/.5 g/.5 f#/.5 g/.5 d/1 -/1 | f#/.5 a/.5 c5/.5 eb/.5 d/1 -/1 | c/.5 a4/.5 f#/.5 eb/.5 d/1 -/1", .7), effet('claquoir', 8, .8), effet('claquoir', 12, .9), effet('claquoir', 15, 1), dyn=(.8, 1))
    section(S, a, *p, chant('accordeon+violon', t, .8, 0, .92), chant('trombones', "g3/4 | bb/4 | c4/2 g3/2 | a/2 d/2 | g/4 | eb/2 c/2 | d/4 | g/1 -/3", .6), frappe('taiko', 'X..xX.x.', .5, .7), effet('crash', 0, .9), effet('crash', 16, .8), dyn=(1.1, 1.15))
# ================================================================ la steppe : le galop, la guimbarde, les voix de gorge
@air(132, 4, .9, 2.6)
def steppe(S): # un cheval au petit trot : la vielle a deux cordes chante, un bourdon tient l'horizon
    g = frappe('cadre', 'x.xxx.xx', .5, .5); k = frappe('taiko_g', 'x.......', .5, .4); gu = chant('guimbarde', "e2/.5 e/.5 -/.5 e/.5 e/.5 -/.5 e/.5 e/.5", .45); a = "Am | Am | G | Am | F | G | Em | Am"
    t = "a4/1.5 c5/.5 d/1 e/1 | g/1.5 e/.5 d/1 c/1 | d/1.5 e/.5 d/1 b4/1 | a/4 | c5/1.5 d/.5 e/1 g/1 | a/2 g/1 e/1 | d/.5 e/.5 d/.5 b4/.5 g/1 b/1 | a/4"; u = "e5/1 a/2 g/1 | e/3 -/1 | g/1 e/1 d/1 e/1 | c/3 -/1 | f/1 a/2 g/1 | g/1 d/1 b4/2 | e5/1 d/1 b4/1 g/1 | a/4"
    section(S, "Am | Am | Am | Am", tient('bourdon', 45, .35, 16), gu, dyn=(.75, .9))
    section(S, a, g, gu, tient('bourdon', 45, .25, 32), chant('altos', t, .75, 0, 1.0))
    section(S, a, g, k, gu, picke('guitare', 'b . 2 3 b . 3 2', .5, .4), broder('altos+violon', t, .75, 0), basse('basses_pz', '0 . . 0 0 . . 5', .5, .5))
    section(S, "F | C | G | Am | F | C | Em | Am", g, k, picke('guitare', 'b . 2 3 b . 3 2', .5, .4), chant('bambou', u, .7), nappe('hommes hommes', 45, 60, .35), basse('basses_pz', '0 . . 0 0 . . 5', .5, .5))
    section(S, "Am | Am | Am | Em", gu, tient('bourdon', 45, .3, 16), chant('hommes', "a2/4 | e3/3 d/1 | a2/4 | b/4", .6), dyn=(.7, .8))
    section(S, a, g, k, gu, frappe('mains', '..x...x.', .5, .45), picke('guitare', 'b . 2 3 b . 3 2', .5, .4), chant('violon+altos', t, .8, 12), chant('bambou', u, .4), basse('basses_pz', '0 . . 0 0 . . 5', .5, .55), dyn=(1.05, 1.1))
@air(158, 4, .7, 1.8)
def combat_steppe(S): # la charge : tout le monde sur la meme cavalcade, et les hommes crient
    tk = [frappe('taiko', 'X.xXx.xx', .5, .85), frappe('taiko_g', 'X...X...', .5, .7), frappe('cadre', 'x.xxx.xxx.xxxxxx', .5, .45)]; a = "Am | Am | C | G | Am | F | G | Am"; b = basse('celli_sp+basses_sp', '0 . 0 0 0 . 0 0', .5, .6, 33, .5); gu = chant('guimbarde', "e2/.5 e/.25 e/.25 e/.5 e/.25 e/.25 e/.5 e/.25 e/.25 e/.5 e/.5", .5)
    t = "a4/.5 a/.5 c5/.5 a4/.5 e5/1 d/1 | c/.5 d/.5 c/.5 a4/.5 g/1 a/1 | c5/.5 c/.5 e/.5 c/.5 g/1 e/1 | d/.5 e/.5 d/.5 b4/.5 d5/2 | a/1 g/.5 e/.5 a/1 g/.5 e/.5 | f/.5 e/.5 c/.5 a4/.5 c5/2 | d/.5 e/.5 g/.5 e/.5 d/.5 b4/.5 g/.5 b/.5 | a/3 -/1"
    h = "a2/.5 -/1.5 a/.5 -/1.5 | a/.5 -/1.5 a/.5 -/1.5 | c3/.5 -/1.5 c/.5 -/1.5 | g2/.5 -/1.5 g/.5 -/1.5 | a/.5 -/1.5 a/.5 -/1.5 | f/.5 -/1.5 f/.5 -/1.5 | g/.5 -/1.5 g/.5 -/1.5 | a/.5 -/1.5 a/.5 -/1.5"
    section(S, "Am | Am | Am | G", *tk, gu, dyn=(.85, 1))
    section(S, a, *tk, b, gu, chant('altos+violon', t, .85, 0), effet('crash', 0, .6))
    section(S, a, *tk, b, chant('violons', t, .75, 12), chant('altos', t, .7), chant('hommes', h, .9))
    section(S, "F | F | Am | Am | F | G | E | E", frappe('taiko', 'X..X..X.X..X..xx', .5, .85), frappe('cadre', 'xxxxxxxx', .5, .4), chant('cors', "a3/3 c4/1 | f/4 | e/3 c/1 | a3/4 | a/2 c4/2 | b3/2 d4/2 | e/4 | g#/4", .7), chant('bambou', "-/2 c6/1 a5/1 | c6/4 | -/2 e/1 c/1 | a5/4 | f/1 a/1 c6/2 | b5/1 d6/1 g/2 | e/4 | -/4", .6), b)
    section(S, a, *tk, b, gu, chant('violons+violon', t, .8, 12), chant('altos', t, .7), chant('hommes', h, 1.0), chant('cors', "a3/4 | a/4 | c4/4 | b3/4 | a/4 | c4/4 | b3/4 | a/4", .55), effet('crash', 0, .9), effet('crash', 16, .8), dyn=(1.08, 1.12))
@air(112, 4, 1.0, 2.6)
def gardien_vieux(S): # Vieux-Tonnerre : trois tambours immenses, des trompes, et la chanson qu'il a oubliee revient peu a peu
    tk = [frappe('taiko_g', 'X..X..X.', .5, 1.0), frappe('taiko', 'X.xx.xX.x.xx.xXX', .25, .75), frappe('tom_g', 'x...x...', .5, .7)]; a = "Dm | Dm | Bb | C | Dm | Bb | A | Dm"; b = basse('celli_sp+basses_sp', '0 0 . 0 0 . 0 0', .5, .65, 26, .5)
    t = "d4/2 f/1 g/1 | a/3 f/1 | bb/2 a/1 f/1 | g/4 | d5/2 c/1 a4/1 | bb/2 a/1 g/1 | a/2 c#5/2 | d/4"; u = "d5/.5 -/.5 d/.5 f/.5 g/1 a/1 | f/.5 g/.5 f/.5 d/.5 a4/2 | bb/.5 d5/.5 f/.5 d/.5 g/1 f/1 | e/.5 g/.5 e/.5 c/.5 g4/2 | d5/.5 f/.5 a/.5 f/.5 c6/1 a5/1 | bb/.5 a/.5 g/.5 f/.5 d/2 | c#/.5 e/.5 a/.5 e/.5 c#/1 a4/1 | d5/4"
    section(S, "Dm | Dm | Dm | Dm", frappe('taiko_g', 'X.......', .5, 1.0), tient('bourdon', 38, .4, 16), effet('gong', 0, .6), dyn=(.8, 1))
    section(S, a, *tk, b, chant('trombones+cors', t, .8, 0), effet('crash', 0, .7))
    section(S, a, *tk, b, chant('trombones+cors', t, .7, 0), chant('violons+altos', u, .75), chant('hommes', "d3/4 | d/4 | bb2/4 | c3/4 | d/4 | bb2/4 | a/4 | d3/4", .7))
    section(S, "Gm | Gm | Dm | Dm | Bb | C | A | A", frappe('taiko_g', 'X...X...', .5, .9), frappe('cadre', 'x.xxx.xx', .5, .5), chant('altos', "g4/1 bb/1 d5/2 | c/1 bb4/1 g/2 | a/1 f/1 d/2 | f/4 | bb/1 d5/1 f/2 | e/1 g/1 c/2 | c#/2 e/2 | a/4", .85), nappe('hommes hommes', 43, 60, .5), dyn=(.85, 1))
    section(S, a, *tk, b, chant('violons+violon', u, .8), chant('trombones+cors', t, .8, 0), chant('hommes', "d3/2 f/2 | a/4 | bb2/2 f3/2 | c/4 | d/2 f/2 | bb2/4 | a/4 | d3/4", .9), effet('crash', 0, 1), effet('crash', 16, .9), effet('gong', 0, .6), dyn=(1.08, 1.15))
# ================================================================ la lune et les deux mondes d'a cote : des machines
@air(80, 4, .8, 2.6)
def lune(S): # flotter : un piano electrique, une basse ronde, une claque tres loin
    S.balance = .10; S.effets = {'electropiano': [tremolo(2, .35), large], 'pincee': [echo(.75, .5, .5)], 'carre3': [echo(1.5, .4, .4)]}; a = "Fmaj9 | Em7 | Dm9 | Cmaj7"; b = "Am9 | G6 | Fmaj9 | Em7"
    e = plaque('electropiano', 53, 74, 'x..x....', .5, .5, 4, 1.8); d = [frappe('grosse8', 'x..x.x..', .5, .6), frappe('claque_m', '..x...x.', .5, .45), frappe('charley_m', 'xoxoxoxx', .5, .45)]; bm = basse('grave_m', '0 . . 0 . 0 5 .', .5, .6, 28, .9)
    section(S, a, e, nappe('nuage nuage', 60, 79, .35), dyn=(.8, .9))
    section(S, a + " | " + a, e, bm, *d, chant('pincee', "e5/1.5 g/.5 c6/2 | -/1 b5/1 g/2 | -/.5 a/.5 f/1 e/2 | d/1 e/1 g/2 | -/1 c6/1.5 b5/.5 a/1 | g/3 e/1 | f/1 e/1 c/2 | b4/1 c5/3", .6))
    section(S, b, plaque('electropiano', 53, 74, 'x.......', .5, .5, 4, 4), nappe('nuage nuage nuage', 55, 76, .55), arpege('pincee', 64, 91, '0 2 4 3 1 3 5 2', .5, .4), chant('siffle', "e5/3 g/1 | b/2 d5/2 | c/1 e/1 a/2 | g/4", .4, 12), dyn=(.85, 1))
    section(S, a + " | " + a, e, bm, *d, chant('carre3', "-/2 e5/1 g/1 | d/3 b4/1 | -/1 c5/1 e/1 f/1 | e/4 | -/2 c6/1 a5/1 | b/2 g/2 | a/1 f/1 e/1 c/1 | e/4", .32), nappe('nuage nuage', 60, 79, .4), arpege('pincee', 64, 91, '. 2 . 3 . 5 . 4', .5, .28), dyn=(1, .9))
@air(84, 3, 1.4, 3.6)
def bibliotheque(S): # un piano seul, entre deux etageres
    m = lambda v=.4: [basse('piano', '0 . .', 1, v, 33), plaque('piano piano piano', 53, 69, '.x.', 1, v * .85, 3, 1.9)]
    a = "Dm9 | Am7 | Bbmaj7 | Fmaj7 | Gm9 | Dm7 | Em7b5 | A7"; t = "-/1 a5/1 e/1 | g/1.5 e/.5 c/1 | d/1 f/1 a/1 | c6/2 a5/1 | bb/1.5 a/.5 d5/1 | f/2 a4/1 | bb/1 d5/1 g/1 | e/1 c#/2"
    b = "Bbmaj7 | C | Am7 | Dm7 | Gm7 | C7 | Fmaj7 | A7"; u = "d5/1 f/1 bb/1 | g/2 e/1 | c/1 e/1 a/1 | f/3 | bb/1.5 a/.5 g/1 | e/1 g/1 bb/1 | a/2 e/1 | g/1 e/1 c#/1"
    section(S, "Dm9 | Am7 | Dm9 | Am7", *m(.38), dyn=(.8, .85))
    section(S, a, *m(), chant('piano', t, .55))
    section(S, b, *m(.44), chant('piano', u, .6), dyn=(.95, 1.05))
    section(S, a, basse('piano', '0 . .', 1, .4, 33), arpege('piano', 50, 74, '. 1 2 3 2 1', .5, .32), chant('piano', "-/1 d6/.5 c/.5 a5/1 | g/1 e/2 | f/.5 g/.5 a/1 d/1 | e/2 c6/1 | bb5/1 a/.5 g/.5 f/1 | a/2 f/1 | g/.5 f/.5 e/1 bb4/1 | c#5/3", .52))
    section(S, b, *m(.4), chant('piano', u, .55), tient('verres', 69, .25, 12), dyn=(.95, .75))
@air(168, 5, .5, 1.6)
def combat_lune(S): # des lasers et cinq temps
    S.effets = {'acide': [echo(.75, .3, .18)], 'pincee': [echo(1, .4, .35)], 'carre': [large, echo(1.5, .35, .3)]}; ac = basse('acide', '0 0 8 0 0 8 0 8 5 8', .5, .75, 33, .85); d = [frappe('grosse', 'X..X..X...', .5, .9), frappe('claire_m', '....X...X.', .5, .8), frappe('charley_m', 'xxxxxxxxxx', .5, .5), frappe('charley_l', '..x...x...', .5, .4)]; p = arpege('pincee', 64, 91, '0 2 1 3 2 4 3 2 1 2', .5, .5)
    a = "Am | F | C | G | Am | F | Dm | E7"; t = "e5/1.5 a/1.5 g/1 e/1 | f/1.5 c/1.5 a4/2 | g/1.5 c5/1.5 e/1 d/1 | b4/3 d5/2 | c/1.5 e/1.5 a/2 | c6/1.5 a5/1.5 f/2 | d/1.5 f/1.5 a/1 f/1 | g#/3 e/2"
    section(S, "Am | Am | F | G", ac, frappe('grosse', 'X..X..X...', .5, .9), p, dyn=(.85, 1))
    section(S, a, ac, *d, chant('carre', t, .75), effet('crash', 0, .7))
    section(S, a, ac, *d, p, chant('carre', t, .75), nappe('nuage nuage nuage', 55, 74, .6), effet('crash', 0, .7))
    section(S, "F | G | Am | C | F | G | E7sus4 | E7", nappe('nuage nuage nuage', 55, 76, .8), arpege('pincee', 64, 93, '0 1 2 3 4 5 4 3 2 1', .5, .55), frappe('grosse8', 'X.....X...', .5, .8), frappe('claque_m', '......X...', .5, .8), basse('grave_m', '0 . . 0 .', 1, .7), chant('electropiano', "a5/3 c6/2 | b5/3 g/2 | e/3 a/2 | g/5 | a/3 c6/2 | d/3 b5/2 | a/3 b/2 | g#/5", .6), dyn=(.9, 1.08))
    section(S, a, ac, *d, p, chant('carre', t, .75), chant('violons', t, .6), nappe('nuage nuage nuage', 55, 74, .6), frappe('tom_g', '.......xxx', .5, .7), effet('crash', 0, .9), effet('crash', 20, .8), dyn=(1.08, 1.12))
# ================================================================ la cote : le soleil, puis le fond
@air(108, 4, .4, 1.1)
def cote(S): # les pieds dans l'eau : ukulele et tambour d'acier
    uk = gratte('ukulele', 'D.DU.UDU', .5, .5, 0, 0, .8); b = basse('basse_e', '0 . . 5 . . 3 5', .5, .6); d = [frappe('maracas', 'xxxxxxxx', .5, .4), frappe('bongo', 'x..x..x.', .5, .5), frappe('bongo_g', '....x..x', .5, .5), frappe('grosse', 'x...x...', .5, .45)]; ve = [effet('mer', q * 16, .6, 60, 14) for q in range(2)]
    a = "C | F | G7 | C | C | F | G7 | C"; t = "g5/.5 e/.5 g/.5 a/1 g/1.5 | -/.5 f/.5 a/.5 c6/1 a5/1.5 | -/.5 b/.5 a/.5 g/1 f/.5 d/1 | e/1.5 c/.5 e/2 | g/.5 e/.5 g/.5 a/1 c6/1.5 | -/.5 a5/.5 f/.5 a/1 c6/1.5 | b5/.5 a/.5 g/.5 f/1 d/.5 b4/1 | c5/3 -/1"
    section(S, "C | F | G7 | C", uk, *ve[:1], dyn=(.85, .9))
    section(S, a, uk, b, *d[:2], chant('casserole', t, .7), *ve)
    section(S, a, uk, b, *d, chant('siffle', t, .5), chant('casserole', "e5/.5 e/.5 -/1 e/.5 e/.5 -/1 | f/.5 f/.5 -/1 f/.5 f/.5 -/1 | d/.5 d/.5 -/1 d/.5 f/.5 -/1 | e/.5 e/.5 -/1 e/.5 g/.5 -/1", .4))
    section(S, "Am | Em | F | C | Am | Em | Dm7 | G7", gratte('ukulele', 'D..U.UD.', .5, .45, 0, 0, 1), b, *d[:3], chant('harmonica', "c5/2 e/1 a/1 | g/3 e/1 | f/1 a/1 g/1 f/1 | e/4 | c/2 e/1 a/1 | b/2 g/2 | f/1 e/1 d/1 f/1 | d/4", .55), nappe('vibra vibra', 60, 77, .3), dyn=(.92, 1))
    section(S, a, uk, b, *d, frappe('agogo', 'x.x..x..', .5, .4), frappe('agogo_g', '...x..xx', .5, .35), chant('casserole', t, .72), chant('sax', "e4/3 -/1 | f/3 -/1 | d/3 -/1 | e/3 -/1 | e/2 g/2 | a/2 f/2 | f/2 d/2 | e/3 -/1", .5), frappe('main', '..x...x.', .5, .5), *ve, dyn=(1.05, .95))
@air(60, 4, 1.7, 5.0)
def abysse(S): # tout au fond : presque plus de musique, des lueurs
    S.effets = {'electropiano': [large, echo(1.5, .55, .5)], 'vibra': [echo(1, .5, .45)]}; a = "Bm9 | Gmaj7 | Em9 | F#7sus4"; w = [effet('mer', k * 8, .6, 58, 7.5) for k in range(4)]
    section(S, a, nappe('nuage nuage nuage', 47, 71, .7), *w[:2], effet('electropiano', 2, .5, 78, 3), effet('electropiano', 6.5, .45, 83, 3), effet('electropiano', 11, .45, 79, 3), dyn=(.75, .9))
    section(S, a + " | " + a, nappe('nuage nuage nuage', 47, 71, .65), *w, chant('vibra', "f#5/3 d/1 | b4/4 | g/2 b/2 | c#5/4 | d/2 f#/2 | b/3 a/1 | g/2 f#/2 | e/4", .5), basse('grave_m', '0 . . .', 1, .45))
    section(S, "Gmaj7 | D/F# | Em9 | Bm9 | Gmaj7 | D/F# | C#m7b5 | F#7", nappe('choeur choeur choeur choeur', 50, 74, .5), nappe('nuage nuage', 43, 62, .5), *w, arpege('electropiano', 59, 88, '0 . 3 . 1 . 4 .', .5, .3), dyn=(.85, 1.1))
    section(S, a, nappe('nuage nuage nuage', 47, 71, .65), *w[:2], chant('celli', "b2/4 | g/4 | e3/4 | f#/4", .4), effet('electropiano', 1, .5, 85, 3), effet('electropiano', 7, .45, 83, 3), effet('cloches', 8, .25, 59), dyn=(.9, .7))
@air(172, 4, .7, 2.0)
def combat_cote(S): # la vague arrive : du rock de plage, la guitare dans un ressort
    S.effets = {'electrique': [ressort, echo(.25, .25, .25)]}; d = [frappe('grosse', 'X...X.X.', .5, .85), frappe('claire', '..X.X..X', .5, .8), frappe('ride', 'xxxxxxxx', .5, .5)]; b = basse('basse_m', '0 0 3 3 5 5 3 3', .5, .75, 28, .8); g = gratte('guitare', 'D.xUD.xU', .5, .4, 0, 0, .4)
    a = "Em | Em | Am | Em | C | B7 | Em | B7"; t = "e4/.5 e/.5 e/.5 f#/.5 g/.5 g/.5 g/.5 a/.5 | b/.5 b/.5 a/.5 g/.5 f#/.5 g/.5 e/1 | a/.5 a/.5 a/.5 b/.5 c5/.5 c/.5 b4/.5 a/.5 | b/1.5 g/.5 e/2 | c5/.5 c/.5 b4/.5 a/.5 g/.5 a/.5 g/.5 e/.5 | d#/.5 f#/.5 a/.5 c5/.5 b4/1 a/1 | g/.5 f#/.5 e/.5 f#/.5 g/.5 b/.5 e5/1 | d#/2 b4/2"
    section(S, "Em | Em | Am | B7", frappe('tom_g', 'xxxxxxxx', .5, .7), frappe('grosse', 'X...X...', .5, .85), b, effet('crash', 0, .8), effet('mer', 0, .7, 62, 14), dyn=(.9, 1.05))
    section(S, a, *d, b, g, chant('electrique', t, .68), effet('crash', 0, .8))
    section(S, "G | D | Am | C | G | D | Em | B7", *d, b, g, chant('sax', "b4/1.5 d5/.5 g/2 | f#/1 e/1 d/2 | c/1.5 e/.5 a/2 | g/2 e/2 | d/1.5 b4/.5 g/2 | a/1 b/1 d5/2 | e/1 g/1 b/2 | a/2 f#/2", .8), nappe('orgue_e orgue_e orgue_e', 55, 72, .4), effet('crash', 0, .8))
    section(S, "Em | Em | Am | B7", frappe('tom_g', 'x.xxx.xx', .5, .75), frappe('tom_a', '...x..x.', .5, .7), frappe('main', '..x...x.', .5, .6), b, chant('electrique', "e3/.5 e/.5 g/.5 a/.5 b/1 a/1 | g/.5 f#/.5 e/1 -/2 | a/.5 a/.5 c4/.5 d/.5 e/1 c/1 | b3/.5 a/.5 f#/1 -/2", .8), dyn=(.88, 1.05))
    section(S, a, *d, b, g, chant('electrique', t, .66, 12), chant('sax', t, .65), nappe('orgue_e orgue_e orgue_e', 55, 72, .4), frappe('tambourin', '..x...x.', .5, .6), effet('crash', 0, .9), effet('crash', 16, .9), dyn=(1.08, 1.12))
@air(100, 4, 1.5, 4.2)
def gardien_maree(S): # la Vieille Maree : le grand orgue, et la mer qui frappe
    p = basse('pedalier', '0 . . .', 1, .75, 29); tk = [frappe('taiko', 'X.....x.X...x...', .25, .85), frappe('ouada', 'X.......', .5, .7)]; m = [effet('mer', k * 8, .65, 58, 8) for k in range(4)]; a = "Fm | Fm | Db | C | Fm | Bbm | C7 | Fm"
    t = "f4/3 g/1 | ab/2 c5/2 | db/3 ab4/1 | g/4 | c5/2 ab4/2 | db5/2 bb4/2 | c5/1 bb4/1 g/1 e/1 | f/4"
    section(S, "Fm | Fm | Db | C", nappe('orgue orgue orgue', 53, 74, .6), p, *m[:2], effet('gong', 0, .7), dyn=(.8, 1.05))
    section(S, a, chant('orgue', t, .7), nappe('orgue_d orgue_d orgue_d', 48, 66, .45), p, *tk, *m)
    section(S, a, chant('orgue+trombones', t, .75), arpege('orgue_d', 60, 86, '0 1 2 3 4 3 2 1', .25, .45), p, *tk, basse('celli_sp+basses_sp', '0 0 0 0 0 0 0 0', .5, .6, 29, .5), *m, effet('crash', 0, .9))
    section(S, "Db | Eb | Fm | Fm | Db | Eb | C7sus4 | C7", nappe('choeur choeur choeur choeur', 53, 77, .5), nappe('hommes hommes', 41, 58, .8), p, frappe('taiko', 'X..x..x.', .5, .8), chant('violons', "f5/2 ab/2 | g/2 bb/2 | c6/3 ab5/1 | f/4 | ab/2 f/2 | bb/2 g/2 | f/2 bb/2 | e/4", .7), *m, effet('crash', 0, .8), dyn=(.95, 1.1))
    section(S, "Fm | Fm | C | C", p, effet('timb_r', 0, .7, 41, 8), *m[:2], chant('orgue_d', "c5/1 ab4/1 f/1 ab/1 | c5/1 ab4/1 f/1 c/1 | e/1 g/1 c5/1 g4/1 | bb/1 g/1 e/1 c/1", .6), dyn=(.7, .95))
    section(S, a, chant('orgue+trombones+cors', t, .8), nappe('hommes hommes hommes', 41, 62, .8), arpege('orgue_d', 60, 86, '0 1 2 3 4 3 2 1', .25, .45), p, *tk, frappe('taiko_g', '..xx..xx..xx.xxx', .25, .6), *m, effet('crash', 0, 1), effet('crash', 16, 1), dyn=(1.1, 1.15))
# ================================================================ le ciel et les pages : l'elan, puis le papier
@air(94, 4, .9, 2.4)
def livre(S): # dans le vieux livre : flutes a bec, psalterion, un petit tambour ; on tourne les pages
    c = [frappe('cadre', 'x..x..x.', .5, .4), frappe('crotale', 'x.......', .5, .35)]; ps = arpege('psalterion', 67, 88, '0 2 1 3 2 1 2 1', .5, .4); a = "Am | G | Am | E | F | C | G | Am"
    t = "a5/1.5 b/.5 c6/1 a5/1 | b/1 g/1 d/2 | e/1 a/1 c6/1 b5/1 | g#/3 e/1 | a/1.5 g/.5 f/1 a/1 | g/1 e/1 c/2 | d/1 g/1 b/1 d6/1 | c/1 b5/1 a/2"; al = "e4/2 a/2 | d/2 b4/2 | c5/2 a4/2 | b/4 | c5/2 a4/2 | g/4 | b/2 g/2 | a/2 e/2"
    section(S, "Am | G | Am | E", ps, dyn=(.8, .85))
    section(S, a, ps, chant('bec_alto', t, .55), basse('dulcimer', '0 . 5 .', 1, .45, 50))
    section(S, a, chant('bec', t, .55, 0), chant('bec_tenor', al, .5), chant('bec_basse', "a2/4 | g/4 | a/4 | e/4 | f/4 | c3/4 | g2/4 | a/4", .55), *c)
    section(S, "F | G | Am | Am | F | G | E7sus4 | E", arpege('guitare', 45, 72, '0 1 2 3 4 3 2 1', .5, .45), chant('violon', "c5/2 f/1 a/1 | g/2 d/2 | e/1.5 d/.5 c/2 | a4/4 | a/1 c5/1 f/2 | d/1 g/1 b/2 | a/2 e/2 | g#/4", .5), c[1], dyn=(.9, 1.02))
    section(S, a, ps, *c, broder('bec', t, .55, 0), chant('bec_tenor', al, .5), chant('dulcimer', t, .4, -12), frappe('tambourin', '..x...x.', .5, .3), dyn=(1.02, .85))
@air(178, 4, .4, 1.2)
def combat_ciel(S): # le generique d'un dessin anime : piano, guitares, on decolle
    S.effets = {'saturee': [ampli(14, .13)], 'saturee2': [ampli(14, .12)], 'solo': [ampli(9, .11, 5200), echo(.75, .35, .28)]}; G = 'saturee+saturee2'; d = [frappe('grosse', 'X.X..X..', .5, .85), frappe('claire', '..X...X.', .5, .9), frappe('charley_f', 'xxxxxxxx', .5, .5)]; b = basse('basse_m', '0 0 0 0 0 0 0 0', .5, .75, 28, .85); pi = arpege('piano', 62, 88, '0 2 1 3 2 1 2 3', .5, .5)
    a = "Bm | G | A | D | Bm | G | A | F#"; t = "f#5/1.5 e/.5 d/1 b4/1 | d5/1.5 e/.5 g/2 | e/1.5 d/.5 c#/1 e/1 | f#/2 a/2 | b/1.5 a/.5 f#/1 d/1 | g/1 f#/1 d/1 b4/1 | c#5/1 e/1 a/1 g/1 | f#/4"
    r = "G | A | Bm | D | G | A | D | D"; u = "b5/1.5 a/.5 g/1 b/1 | c#6/1.5 b5/.5 a/1 e/1 | f#/1 b/1 d6/1.5 c#/.5 | a5/4 | b/1.5 a/.5 g/1 b/1 | c#6/1 d/1 e/2 | d/3 a5/1 | f#/4"
    section(S, "Bm | G | A | D", pi, chant('piano', "f#5/1.5 e/.5 d/2 | d/1.5 e/.5 g/2 | e/1.5 d/.5 c#/2 | d/4", .6), dyn=(.8, .95))
    section(S, a, riff(G, '0 m0 m0 0 m0 m0 0 m0', .5, .7, 35), b, *d, pi, chant('violons', t, .75), effet('crash', 0, .9))
    section(S, r, riff(G, '0 . . 0 . . 0 .', .5, .75, 35), b, frappe('grosse', 'X.X..XX.', .5, .85), frappe('claire', '..X...X.', .5, .9), frappe('ride', 'x.x.x.x.', .5, .7), chant('violons+trompette', u, .8), pi, effet('crash', 0, 1), effet('crash', 16, .9), dyn=(1.05, 1.1))
    section(S, "Em | F#m | G | A", frappe('grosse', 'X.......', .5, .8), frappe('charley_f', 'x.x.x.x.', .5, .4), pi, nappe('nuage nuage nuage', 55, 74, .6), chant('flute', "g5/2 b/2 | a/2 c#6/2 | b5/2 d6/2 | c#/4", .55), effet('cresc', -4, .7), dyn=(.8, 1))
    section(S, a, riff(G, '0 m0 m0 0 m0 m0 0 m0', .5, .75, 35), b, *d, chant('solo', t, .85), effet('crash', 0, .9))
    section(S, r, riff(G, '0 . . 0 . . 0 .', .5, .75, 35), b, frappe('grosse', 'X.X.X.X.', .5, .85), frappe('claire', '..X...XX', .5, .9), frappe('ride', 'xxxxxxxx', .5, .6), chant('violons+trompette', u, .82), chant('solo', u, .6, -12), pi, effet('crash', 0, 1), effet('crash', 16, 1), dyn=(1.1, 1.12))
@air(190, 6, .5, 1.6)
def gardien_ciseau(S): # le Grand Ciseau danse : une guitare flamenca, des paumes, des talons
    pa = frappe('mains', 'x..x..x.x.x.', 1, .65); pb = frappe('main', '.xx.xx.x.x.x', 1, .5); ca = [frappe('cajon', 'X..X..X.X.X.', 1, .8), frappe('cajon_c', '.x..xx.x...x', 1, .5), frappe('cajon_d', 'x.xxx.x.xxxx', 1, .35)]; ra = gratte('guitare', 'D.uD.uD.D.Du', 1, .65, 0, 0, .9)
    a = "Am | G | F | E | Am | G | F | E"; t = "a5/1 g#/1 a/1 b/1 c6/1 b5/1 | a/1 g/1 f/1 g/3 | f/1 e/1 f/1 g/1 a/1 g/1 | f/1 e/1 d/1 e/3 | e/1 a/1 c6/1 b5/1 a/1 c6/1 | b5/1 a/1 g/1 d6/2 b5/1 | c6/1 b5/1 a/1 g/1 a/1 f/1 | g#/2 f/1 e/3"
    section(S, "Am | G | F | E", ra, frappe('claquoir', 'X.....X.....', 1, .8), dyn=(.85, 1))
    section(S, a, ra, pa, pb, *ca[:1])
    section(S, a, gratte('guitare', 'D..D..D.D.D.', 1, .5, 0, 0, .9), chant('guitare2', t, .9), pa, *ca)
    section(S, "F | F | G | G | Am | Am | E | E", picke('guitare', 'b 3 2 1 2 3', 1, .6), broder('violon', "c6/3 a5/3 | f/2 g/1 a/3 | b/3 g/3 | d/2 e/1 g/3 | c6/2 b5/1 a/3 | e/2 g/1 a/3 | g#/3 b/3 | f/2 g#/1 b/3", .7), ca[0], ca[2], effet('crotale', 0, .5), dyn=(.85, 1.05))
    section(S, "E | F | E | F", frappe('cajon', 'X.xX.xX.X.X.', 1, .85), pa, pb, frappe('claquoir', '......X.....', 1, .9), basse('basses_pz', '0 . . 0 . .', 1, .7), chant('guitare2', "e4/1 f/1 e/1 g#/1 b/1 g#/1 | a/1 g#/1 f/1 e/3 | e/1 f/1 g#/1 b/1 d5/1 b4/1 | c5/1 a4/1 f/1 f/3", .85), dyn=(.85, 1.1))
    section(S, a, ra, pa, pb, *ca, chant('guitare2+violon', t, .85), chant('trompette', "a4/6 | b/6 | c5/6 | b4/6 | c5/6 | d/6 | c/6 | b4/6", .6), basse('basses_pz', '0 . . 5 . .', 1, .7), effet('crash', 0, .8), effet('crash', 24, .8), dyn=(1.1, 1.15))
@air(100, 4, .35, 1.0)
def blanc(S): # un trait de crayon : presque rien, puis quelqu'un qui siffle en coloriant
    pi = picke('ukulele', 'b 1 3 1 2 1 3 1', .5, .5); a = "G | Em | C | D7"; t = "d5/1 b4/.5 d5/.5 g/2 | e/1 g/.5 e/.5 b4/2 | c5/1 e/.5 g/.5 e/1 c/1 | a4/1 c5/.5 d/.5 f#/2 | g/1 d/.5 g/.5 b/2 | g/1 e/.5 g/.5 b/2 | a/1 g/.5 e/.5 c/1 e/1 | d/3 -/1"
    cr = frappe('maracas', 'x.o.x.oo', .5, .22)
    section(S, "G | Em", pi, dyn=(.75, .8))
    section(S, a + " | " + a, pi, chant('glock', t, .8, 12))
    section(S, a + " | " + a, pi, cr, chant('siffle', t, .5, 0), effet('triangle', 0, .3))
    section(S, "Em | Bm | C | G | Am7 | G/B | C | D7", gratte('ukulele', 'D.dUxud.', .5, .45, 0, 0, .8), chant('clarinette', "e5/2 g/1 e/1 | d/3 b4/1 | c5/1 e/1 g/2 | b4/4 | c5/1.5 b4/.5 a/1 c5/1 | b4/2 d5/2 | e/1 c/1 e/1 g/1 | f#/2 d/2", .5), basse('basses_pz', '0 . 5 .', 1, .45), cr, dyn=(.9, 1))
    section(S, a + " | " + a, gratte('ukulele', 'D.dUxudu', .5, .45, 0, 0, .8), chant('siffle', t, .5, 0), chant('glock', t, .55, 12), chant('violons_pz', "b4/1 d5/1 g/1 d/1 | b4/1 e5/1 g/1 e/1 | c/1 e/1 g/1 e/1 | c/1 d/1 f#/1 d/1", .4), basse('basses_pz', '0 . 5 .', 1, .5), frappe('main', '..x...x.', .5, .4), cr, dyn=(1, .85))
@air(66, 4, 1.0, 2.8)
def plumes(S): # dans l'Encrier : un saxophone qui fume, des balais, il pleut de l'encre
    S.balance = .14; S.effets = {'electropiano': [tremolo(3, .4), large]}; e = plaque('electropiano', 50, 70, 'x.....x.', .5, .45, 4, 2.4); b = basse('basses_pz', '0 . . 5 0 . 8 .', .5, .6); d = [frappe('ride', 'x.xxx.xx', .5, .35), frappe('bord', '..x...x.', .5, .3), frappe('grosse', 'x....x..', .5, .35)]; a = "Cm9 | Abmaj7 | Fm9 | G7"
    t = "-/1 g4/.5 bb/.5 eb5/1.5 d/.5 | c/3 g4/1 | -/.5 ab/.5 c5/.5 eb/.5 g/1 f/1 | d/2.5 b4/.5 g/1 | -/1 c5/.5 eb/.5 g/1.5 f/.5 | eb/2 c/2 | -/.5 bb4/.5 ab/.5 c5/.5 eb/1 c/1 | b4/3 -/1"
    section(S, a, e, b, effet('vent', 0, .6, 58, 12), dyn=(.8, .85))
    section(S, a + " | " + a, e, b, *d, chant('sax', t, .6))
    section(S, "Fm9 | Cm9 | Dm7b5 | G7", e, b, *d[:1], chant('trompette', "c5/2 ab4/2 | g/3 eb/1 | f/1 ab/1 c5/1.5 ab4/.5 | b/4", .4), nappe('violons_tr altos_tr', 55, 72, .22), dyn=(.9, 1))
    section(S, a, e, b, *d, chant('vibra', "g5/1.5 eb/.5 c/2 | -/1 eb/1 g/2 | ab/1 g/.5 f/.5 c/2 | d/2 b4/2", .5), effet('cloches', 0, .2, 60), dyn=(1, .8))
@air(168, 4, .12, .8)
def combat_blanc(S): # les Gommes et les Copies : comme sur une tres vieille console
    d = [frappe('grosse', 'X...X...', .5, .6), frappe('bruit_c', '..X...X.', .5, .75), frappe('bruit_h', 'xxxxxxxx', .5, .6)]; b = basse('tri', '0 8 0 8 0 8 5 8', .5, .85, 33, .7); p = arpege('carre2', 60, 84, '0 1 2 1', .25, .4, .9)
    a = "Em | C | D | Em | Em | C | D | B7"; t = "e5/.5 e/.5 g/.5 e/.5 b5/1 a/.5 g/.5 | e/.5 g/.5 c6/1 b5/.5 a/.5 g/1 | f#/.5 f#/.5 a/.5 f#/.5 d6/1 c/.5 a5/.5 | b/1.5 g/.5 e/2 | e6/.5 d/.5 b5/.5 d6/.5 e/1 b5/1 | c6/.5 b5/.5 g/.5 e/.5 c/1 e/1 | f#/.5 a/.5 d6/.5 a5/.5 f#/1 a/1 | b/.5 a/.5 f#/.5 d#/.5 b4/2"
    u = "g5/1.5 a/.5 b/1 d6/1 | c/1.5 b5/.5 a/2 | f#/1.5 g/.5 a/1 c6/1 | b5/4 | e/1 g/1 b/1 e6/1 | d/1 c/1 b5/1 a/1 | g/1 f#/1 e/1 g/1 | f#/2 d#/2"
    section(S, "Em | Em | C | B7", b, *d[:2], p, dyn=(.9, 1))
    section(S, a, b, *d, p, chant('carre', t, .75, 0, .85))
    section(S, a, b, *d, p, chant('carre', t, .75, 0, .85), chant('carre3', t, .5, 0, .85, 3))
    section(S, "G | Am | D | G | Em | Am | C | B7", basse('tri', '0 . 5 . 8 . 5 .', .5, .85, 33, .8), frappe('grosse', 'X..X..X.', .5, .6), frappe('bruit_c', '..x...xx', .5, .6), arpege('carre2', 60, 86, '0 1 2 3 2 1', .25, .38, .9), chant('carre3', u, .8, 0, .95))
    section(S, "Em | Em | B7 | B7", b, frappe('bruit_c', 'x.xxx.xxx.xxxxxx', .25, .5), chant('carre2', "e4/.25 g/.25 b/.25 e5/.25 g/.25 e/.25 b4/.25 g/.25 e/.25 g/.25 b/.25 e5/.25 g/.25 b/.25 g/.25 e/.25", .6), dyn=(.85, 1.05))
    section(S, a, b, *d, p, chant('carre', t, .75, 0, .85), chant('carre3', t, .5, 0, .85, 3), chant('violons', t, .5), frappe('claire', '..X...X.', .5, .6), dyn=(1.08, 1.12))
@air(116, 4, .5, 1.4)
def royaume(S): # Ourlebrume se batit : le theme de Haru, mais joue par tout le village
    g = gratte('guitare', 'D.duxudu', .5, .45, 0, 0, .8); b = basse('basses_pz', '0 . 5 .', 1, .6); d = [frappe('bodhran', 'X..xx.x.', .5, .6), frappe('tambourin', '..x...x.', .5, .4)]; ma = [frappe('enclume', '......x.', .5, .25), frappe('woodblock', 'x..x..x.', .5, .3)]
    section(S, "D | G/D | D | A7sus4", g, *ma, dyn=(.85, .95))
    section(S, HARU_ACC, g, b, *d, *ma, broder('bec', HARU, .55, 12))
    section(S, HARU_ACC, g, b, *d, broder('violon', HARU, .6), chant('accordeon', "f#4/4 | a/4 | g/2 b/2 | a/2 g/2 | f#/4 | d/2 g/2 | g/2 e/2 | f#/3 -/1", .4), frappe('mains', '..x...x.', .5, .5))
    section(S, HARU_B_ACC, picke('guitare', 'b 3 2 1 B 3 2 1', .5, .5), b, chant('cornemuse', HARU_B, .5), nappe('celli celli', 45, 62, .3), d[0], dyn=(.95, 1.05))
    section(S, HARU_ACC, g, b, *d, *ma, broder('bec', HARU, .55, 12), chant('violon+accordeon', HARU, .55), nappe('hommes hommes hommes', 45, 62, .5), frappe('mains', '..x...x.', .5, .6), frappe('grosse', 'x...x...', .5, .5), dyn=(1.08, 1))
@air(104, 6, .8, 2.4)
def petits_temples(S): # les petits temples : des lames de bois et de metal qui se repondent, comme deux personnes qui cherchent la meme idee
    m = picke('mbira', 'b 2 1 3 2 1 b 3 1 2 3 1', .5, .62); a = "Dm9 | Bbmaj7 | Gm7 | A7sus4 | Dm9 | F | Bbmaj7 | C"; bois = frappe('bois', 'x..x.x', 1, .3)
    t = "a4/1 d5/1 e/1 f/2 e/1 | d/1 f/1 a/1 d/3 | bb4/1 d5/1 f/1 g/2 f/1 | e/3 d/3 | a5/1 f/1 e/1 d/2 e/1 | f/1 c/1 a4/1 c5/3 | d/1 f/1 a/1 bb/2 a/1 | g/3 e/3"
    u = "f5/2 e/1 d/3 | g/2 f/1 d/3 | a/1 g/1 f/1 e/1 d/1 c/1 | d/3 a4/3 | f5/2 g/1 a/3 | c6/2 a5/1 g/3 | f/1 g/1 a/1 g/1 f/1 e/1 | d/6"
    section(S, "Dm9 | Bbmaj7 | Dm9 | Bbmaj7", m, effet('glock', 5, .3, 86), effet('glock', 17, .3, 93), dyn=(.75, .85))
    section(S, a, m, chant('balafon', t, .6), bois)
    section(S, a, m, chant('balafon', t, .5), chant('glock', t, .28, 12), basse('basses_pz', '0 . . 5 . .', 1, .45), bois)
    section(S, "Bbmaj7 | Gm7 | F | Dm9 | Bbmaj7 | F | Gm7 | Dm9", arpege('balafon', 57, 79, '0 2 1 3 2 1', .5, .42), chant('vibra', u, .58), basse('basses_pz', '0 . . 0 . .', 1, .45), dyn=(.85, .95))
    section(S, a, m, chant('vibra', t, .4, 0, 1, 3), chant('balafon', t, .5), frappe('secoueur', 'x.xx.x', 1, .25), basse('basses_pz', '0 . . 5 . .', 1, .5), bois, dyn=(1, 1))
    section(S, "Dm9 | Bbmaj7 | Gm7 | A7sus4", m, chant('verres', "a4/6 | d5/6 | bb4/6 | a4/6", .3), effet('glock', 9, .28, 88), dyn=(.9, .75))
def fabriquer(a): return musiques.fabriquer(a)
if __name__ == '__main__':
    from multiprocessing import Pool
    NEUFS = [x for x in AIRS if AIRS[x][0].__module__ != 'musiques']
    if 'lire' in sys.argv: [print(fabriquer((x, '', True))) for x in ([x for x in sys.argv[1:] if x in AIRS] or NEUFS)]; sys.exit()
    A = [x for x in sys.argv[2:] if x in AIRS] or NEUFS
    with Pool(min(10, len(A))) as p:
        for l in p.imap_unordered(fabriquer, [(x, sys.argv[1], False) for x in A]): print(l, flush=True)
