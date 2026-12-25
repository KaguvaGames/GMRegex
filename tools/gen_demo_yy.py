"""Writes the demo's .yy files and GMRegex.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMRegex_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Other_63": (63, 7), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_rx_app')
write(os.path.join(d, 'obj_rx_app.yy'), object_yy('obj_rx_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_rx_demo", "scr_rx_pages", "scr_rx_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_rx_demo', 'rm_rx_demo.yy'), room_yy('rm_rx_demo', ['obj_rx_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMRegex", "extensions/GMRegex/GMRegex.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMRegex_API", "GMRegex_Tools"] + SCRIPTS]
res += [("obj_rx_app", "objects/obj_rx_app/obj_rx_app.yy"), ("rm_rx_demo", "rooms/rm_rx_demo/rm_rx_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_rx", "fnt_rx_mono"]]  # tools/make_fonts.py
write(os.path.join(G, 'GMRegex.yyp'), project_yy('GMRegex', res, ['rm_rx_demo']))
print('ok', len(res), 'resources')
