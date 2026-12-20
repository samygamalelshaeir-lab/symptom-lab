"""Read the app's own catalog out of lib/catalog.dart + lib/catalog_data.dart.

The harness must score against exactly what the app ships: 49 conditions,
111 items, 97 of them binary. Nothing is retyped by hand.
"""
import json
import os
import pathlib
import re

APP = pathlib.Path(os.environ.get('SYMPTOM_LAB', pathlib.Path(__file__).resolve().parents[1]))
NAME = re.compile(r"""\s*["']([^"']+)["']""")


def _parse_symptoms(src):
    out = []
    for blk in src.split('Symptom(')[1:]:
        m = NAME.match(blk)
        if not m:
            continue
        km = re.search(r'kind:\s*["\']([^"\']*)["\']', blk)
        out.append((m.group(1), km.group(1) if km else 'B'))
    return out


def _parse_conditions(src):
    out = []
    for blk in src.split('Condition(')[1:]:
        m = NAME.match(blk)
        if not m:
            continue
        out.append((m.group(1), re.findall(r'"(E_\d+)"', blk)))
    return out


def load_catalog(app=APP):
    """Returns (symptoms [(id, kind)], conditions [(name, [ids])], binary ids)."""
    src = (app / 'lib' / 'catalog_data.dart').read_text()
    cat = (app / 'lib' / 'catalog.dart').read_text()
    base = cat.split('const baseSymptoms = [')[1].split('];')[0]
    syms = _parse_symptoms(base) + _parse_symptoms(src)
    conds = _parse_conditions(src)
    binary = [s for s, k in syms if k == 'B']
    assert len(conds) == 49 and len(syms) == 111 and len(binary) == 97, (
        len(conds), len(syms), len(binary))
    return syms, conds, binary


def release_sets(app=APP):
    """The bundled upstream release, used only for the cross-check below."""
    rc = json.loads((app / 'data' / 'release_conditions.json').read_text())
    re_ = json.loads((app / 'data' / 'release_evidences.json').read_text())
    return rc, re_


if __name__ == '__main__':
    syms, conds, binary = load_catalog()
    rc, re_ = release_sets()
    ids = {s for s, _ in syms}
    print(f'{len(conds)} conditions, {len(syms)} items, {len(binary)} binary, '
          f'{sum(len(v) for _, v in conds)} links')
    print('condition names match release:', {n for n, _ in conds} == set(rc))
    print('profiles match release:',
          all(set(v) == set(rc[n]['symptoms']) for n, v in conds))
    print('binary set == release binary items held by the app:',
          set(binary) == {k for k, v in re_.items() if v['data_type'] == 'B'} & ids)
