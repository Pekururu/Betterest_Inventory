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
        # HEMTT accepts a negated __has_include, but Arma then fails to load the whole config.
        assert not match[1].startswith('!'), 'Arma rejects #if !__has_include: use #else'
        enabled = any(f'\\{mod}\\' in match[1] for mod in mods)
        return '#ifdef BINV_ENABLED' if enabled else '#ifndef BINV_ENABLED'

    text = re.sub(r'#if\s+(!?__has_include\("[^"]+"\))', condition, (src / 'config.cpp').read_text())
    (folder / 'config.cpp').write_text('#define BINV_ENABLED\n' + text)
    subprocess.run(['hemtt', 'utils', 'config', 'convert', folder / 'config.cpp', folder / 'out.json'],
                   check=True, capture_output=True)
    return json.loads((folder / 'out.json').read_text())


def check(display, width, height, scale, layout, swap):
    sh = 1 / scale
    sw = sh * width / height * .75
    values = dict(safeZoneX=(1 - sw) / 2, safeZoneY=(1 - sh) / 2, safeZoneW=sw, safeZoneH=sh)

    def pixels(expression, axis):
        expression = expression.replace('safeZoneW min (safeZoneH * 1.33333333)', str(min(sw, sh * 4 / 3)))
        expression = expression.replace("(missionNamespace getVariable 'betterest_inv_layout')", str(layout))
        expression = expression.replace("(parseNumber (missionNamespace getVariable 'betterest_inv_swapWeapons'))", str(swap))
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
    labels = ['Binv_Name', 'Binv_Weight', 'Binv_Search', 'Binv_Clear', 'Binv_Status', 'Binv_Layout', 'ButtonBack',
              'GroundTab', 'SoldierTab', 'GroundFilter', 'GroundLoad', 'TotalLoad']
    for bag in ('Uniform', 'Vest', 'Backpack'):
        labels.append('Binv_' + bag + 'Type')
        # The AIO load bar runs along the bottom edge of the container header.
        if layout != 2:
            labels.append(bag + 'Load')
    tabs = [rect(controls[bag + 'Tab']) for bag in ('Uniform', 'Vest', 'Backpack')]
    inside = lambda a, b: b[0] <= a[0] and b[1] <= a[1] and a[0] + a[2] <= b[0] + b[2] + .001 and a[1] + a[3] <= b[1] + b[3] + .001
    weapons = [rect(controls[f'Binv_Weapon{i}']) for i in (1, 2, 3)]
    assert (slots['SlotSecondary'][:2] > slots['SlotHandgun'][:2]) == bool(swap)
    hosts = [slots[n] for n in ('SlotPrimary', 'SlotSecondary', 'SlotHandgun')]
    if layout == 2:
        assert all(inside(a, b) for a, b in zip(weapons, hosts))
        labels.extend(['Binv_UniformName', 'Binv_VestName', 'Binv_BackpackName', 'Binv_UniformLoadValue', 'Binv_VestLoadValue',
                       'Binv_BackpackLoadValue', 'Binv_GroundLoadLabel', 'Binv_GroundLoadValue', 'Binv_TotalLoadLabel', 'Binv_TotalLoadValue'])
        labels.extend(n for n in controls if n.startswith(('Binv_HintKey_', 'Binv_HintNote_')) or n in (
            'ExileButtonTakeAll', 'ExileButtonCombineMags', 'ExileContainerPopTabsBackground', 'ExileTakePopTabsInput',
            'ExileTakePopTabsButton', 'ExilePutPopTabsButton', 'ExilePutPopTabsInput', 'ExilePlayerPopTabsBackground'))
        assert all(tab[2:] == (0, 0) for tab in tabs)
    elif layout:
        # Weapon names and radio buttons deliberately sit inside slots. One worn list is visible at a time.
        labels.extend(['Binv_UniformName', 'Binv_OpenLoad', 'Binv_GroundLoadLabel', 'Binv_GroundLoadValue',
                       'Binv_TotalLoadLabel', 'Binv_TotalLoadValue'])
        radios = [slots.pop(n) for n in list(slots) if n.startswith('BinvTfar')]
        for a, b in [*zip(weapons, hosts), *zip(radios, [slots.get('SlotRadio'), slots['BackpackSlot']])]:
            assert b[0] <= a[0] and b[1] <= a[1] and a[0] + a[2] <= b[0] + b[2] and a[1] + a[3] <= b[1] + b[3], (a, b)
        for bag, tab in zip(('Uniform', 'Vest', 'Backpack'), tabs):
            for part in (slots[bag + 'Slot'], rect(controls[bag + 'Load']), rect(controls[f'Binv_{bag}Badge'])):
                assert tab[0] <= part[0] and part[0] + part[2] <= tab[0] + tab[2] + .001, bag
                assert tab[1] <= part[1] and part[1] + part[3] <= tab[1] + tab[3] + .001, bag
    else:
        labels.extend(['Binv_Equipment', 'Binv_Weapon1', 'Binv_Weapon2', 'Binv_Weapon3',
                       'Binv_UniformName', 'Binv_VestName', 'Binv_BackpackName'])
        assert all(tab[2:] == (0, 0) for tab in tabs)
    assert rect(controls['Binv_GroundLabel']) == rect(controls['GroundTab'])
    assert rect(controls['Binv_CrateLabel']) == rect(controls['SoldierTab'])
    for load in ('GroundLoad', 'TotalLoad'):
        assert math.isclose(rect(controls[load])[3], (7 if layout else 9) * height / 1080, abs_tol=.001)
    slots.update({n: rect(controls[n]) for n in labels})
    cols = [rect(controls[n + 'Container']) for n in ('Ground', 'Uniform', 'Vest', 'Backpack')]
    if layout == 2:
        slots.update(GroundList=cols[0], UniformList=cols[1], VestList=cols[2], BackpackList=cols[3])
    elif layout:
        slots.update(GroundList=cols[0], WornList=cols[1])
    for (n, a), (m, b) in itertools.combinations(slots.items(), 2):
        assert any(a[i] + a[i + 2] <= b[i] + .001 or b[i] + b[i + 2] <= a[i] + .001 for i in [0, 1]), (n, m, a, b)
    assert cols[0] == rect(controls['SoldierContainer'])
    if layout == 2:
        assert [round(c[3] / height * 1080) for c in cols] == [789, 195, 234, 351]
    elif layout:
        assert cols[1] == cols[2] == cols[3]
    else:
        for a, b in itertools.pairwise(cols):
            assert a[1:] == b[1:]
            assert math.isclose(b[0] - a[0] - a[2], 6 * height / 1080, abs_tol=.001), (a, b, width, height)
    bodies = [rect(bg['Binv_' + n]) for n in ['BodyBg', 'PlayerBg', 'GearBg', 'FooterBg'][:[1, 2, 4][layout]]]
    for x, y, w, h in [*slots.values(), *cols, *bodies]:
        assert 0 <= x < x + w <= width and 0 <= y < y + h <= height


# Arma substitutes macro parameters into the x, y, w and h properties too. HEMTT does not.
for f in [src / 'config.cpp', *src.glob('*.hpp')]:
    for name, args in re.findall(r'#define (\w+)\(([^)]*)\)', f.read_text()):
        assert not set(args.replace(' ', '').split(',')) & set('xywh'), (f.name, name)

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
        fade = "(1 - (missionNamespace getVariable 'betterest_inv_transparency'))"
        assert display['ControlsBackground']['Binv_BodyBg']['colorBackground'] == [
            *(f"((missionNamespace getVariable 'binv_palette') select 0) select {i}" for i in range(3)), '0.97 * ' + fade]
        assert display['ControlsBackground']['Binv_ListBgVest']['colorBackground'][3] == fade[1:-1]
        cargo_radios = 'acre' in mods or 'tre' in mods
        assert (display['controls']['SlotRadio']['w'] == '0') == cargo_radios
        for layer in ('BinvBg_Radio', 'BinvFrame_Radio'):
            assert (layer not in display['ControlsBackground']) == cargo_radios
        for width, height in [(1920, 1080), (2560, 1440), (3440, 1440)]:
            for scale in [.47, .55, .7, .85, 1]:
                for layout, swap in itertools.product((0, 1, 2), (0, 1)):
                    check(display, width, height, scale, layout, swap)
        print(mods or 'CBA', 'passed 90 layout checks')
