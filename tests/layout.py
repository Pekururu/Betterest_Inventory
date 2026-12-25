"""Expand optional Arma includes with HEMTT and check the resulting rectangles."""
import itertools
import json
import math
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
src = root / 'addons/main'


def expand(folder, mods):
    def condition(match):
        expr = match[1]
        negated = expr.startswith('!')
        path = expr[1:].strip().strip('"') if negated else expr.strip().strip('"')
        enabled = any(f'\\{mod}\\' in path for mod in mods)
        if negated:
            enabled = not enabled
        return '#ifdef BINV_ENABLED' if enabled else '#ifndef BINV_ENABLED'

    text = re.sub(r'#if\s+(!?__has_include\("[^"]+"\))', condition, (src / 'config.cpp').read_text())
    (folder / 'config.cpp').write_text('#define BINV_ENABLED\n' + text)
    subprocess.run(['hemtt', 'utils', 'config', 'convert', folder / 'config.cpp', folder / 'out.json'],
                   check=True, capture_output=True)
    return json.loads((folder / 'out.json').read_text())


def check(display, width, height, scale):
    sh = 1 / scale
    sw = sh * width / height * .75
    values = dict(safeZoneX=(1 - sw) / 2, safeZoneY=(1 - sh) / 2, safeZoneW=sw, safeZoneH=sh)

    def pixels(expression, axis):
        expression = expression.replace('safeZoneW min (safeZoneH * 1.33333333)', str(min(sw, sh * 4 / 3)))
        for key, value in values.items():
            expression = expression.replace(key, str(value))
        assert re.fullmatch(r'[0-9. ()+*/-]+', expression), expression
        value = eval(expression, {'__builtins__': {}})
        origin = values['safeZone' + axis.upper()] if axis in 'xy' else 0
        return round((value - origin) * (width / sw if axis in 'xw' else height / sh), 4)

    def rect(control):
        return tuple(pixels(control[k], k) for k in 'xywh')

    bg = display['ControlsBackground']
    controls = display['controls']
    slots = {name: rect(c) for name, c in controls.items()
             if (name.startswith('Slot') or name.endswith('Slot') or name.startswith('BinvTfar')) and name.endswith(('Btn', 'Primary', 'Muzzle', 'UnderBarrel', 'Flashlight', 'Optics', 'MagazineGL', 'Magazine', 'Secondary', 'Handgun', 'Slot', 'Headgear', 'Goggles', 'HMD', 'Binoculars', 'Map', 'GPS', 'Radio', 'Compass', 'Watch')) and c['w'] != '0'}
    backings = [rect(c) for name, c in bg.items() if name.startswith('BinvBg_')]
    for name, pos in slots.items():
        if name.startswith('BinvTfar'):
            frame_name = name.replace('Btn', 'Frame')
            assert pos == rect(controls[frame_name]), name
        else:
            assert pos in backings, name
    labels = ['Binv_Name', 'Binv_Weight', 'Binv_Search', 'Binv_Clear', 'Binv_Status', 'ButtonBack',
              'Binv_Equipment', 'Binv_Weapon1', 'Binv_Weapon2', 'Binv_Weapon3',
              'GroundTab', 'SoldierTab', 'GroundFilter', 'GroundLoad', 'TotalLoad']
    for bag in ('Uniform', 'Vest', 'Backpack'):
        labels.extend(['Binv_' + bag + 'Type', 'Binv_' + bag + 'Name', bag + 'Load'])
    assert rect(controls['Binv_GroundLabel']) == rect(controls['GroundTab'])
    assert rect(controls['Binv_CrateLabel']) == rect(controls['SoldierTab'])
    for load in ('GroundLoad', 'TotalLoad'):
        assert math.isclose(rect(controls[load])[3], 12 * height / 1440, abs_tol=.001)
    slots.update({n: rect(controls[n]) for n in labels})
    for (n, a), (m, b) in itertools.combinations(slots.items(), 2):
        assert any(a[i] + a[i + 2] <= b[i] + .001 or b[i] + b[i + 2] <= a[i] + .001 for i in [0, 1]), (n, m, a, b)
    cols = [rect(controls[n + 'Container']) for n in ('Ground', 'Uniform', 'Vest', 'Backpack')]
    assert cols[0] == rect(controls['SoldierContainer'])
    for a, b in itertools.pairwise(cols):
        assert a[1:] == b[1:]
        assert math.isclose(b[0] - a[0] - a[2], 6 * height / 1080, abs_tol=.001), (a, b, width, height)
    for x, y, w, h in [*slots.values(), *cols, rect(bg['Binv_BodyBg'])]:
        assert 0 <= x < x + w <= width and 0 <= y < y + h <= height


with tempfile.TemporaryDirectory() as tmp:
    folder = Path(tmp)
    for f in src.glob('*.hpp'):
        shutil.copy(f, folder)
    for mods in [(), ('ace', 'tfar'), ('acre', 'exile_client'), ('ace', 'tre')]:
        config = expand(folder, mods)
        assert ('betterest_inv_compat_ace' in config['CfgPatches']) == ('ace' in mods)
        assert ('betterest_inv_compat_exile' in config['CfgPatches']) == ('exile_client' in mods)
        display = config['RscDisplayInventory']
        assert ('BinvTfarSwBtn' in display['controls']) == ('tfar' in mods)
        cargo_radios = 'acre' in mods or 'tre' in mods
        assert (display['controls']['SlotRadio']['w'] == '0') == cargo_radios
        for layer in ('BinvBg_Radio', 'BinvFrame_Radio'):
            assert (layer not in display['ControlsBackground']) == cargo_radios
        for width, height in [(1920, 1080), (2560, 1440), (3440, 1440)]:
            for scale in [.47, .55, .7, .85, 1]:
                check(display, width, height, scale)
        print(mods or 'CBA', 'passed 15 layout checks')
