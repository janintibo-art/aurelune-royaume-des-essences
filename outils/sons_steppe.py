# Bruitages de la steppe. Python de Blender : sons_steppe.py <dossier>
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from instruments import *
ecrire('tambour', suite([(0, tamb(58, 1.1, 1.0)), (0, tamb(92, .7, .55)), (0, souffle(.12, 2400, 30) * .5), (.09, tamb(58, .9, .22)), (.18, tamb(57, .8, .10))], 1.3), gain=.85)
