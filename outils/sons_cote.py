# Bruitages de la Cote des Brumes. Python de Blender : sons_cote.py <dossier>
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from instruments import *
ecrire('gel', suite([(0, souffle(.5, 6200, 7) * .5)] + [(.03 + i * .045, celesta(F(n), .7, .5)) for i, n in enumerate((93, 88, 95, 90, 98))] + [(.10, souffle(.12, 7500, 30) * .7), (.24, souffle(.08, 5200, 45) * .6)], 1.0), gain=.55)
