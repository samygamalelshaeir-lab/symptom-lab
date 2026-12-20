"""Why Larygospasm never ranks, and what capping the two-match floor at the
profile size does. Also the mechanism behind Bronchiectasis.

Larygospasm's whole DDXPlus profile is one binary item (E_194, stridor), so the
engine's two-match floor hides it by construction. Bronchiectasis has four items
that are a subset of Pneumonia's and overlap COPD and asthma, so it loses when a
record carries an item it does not hold.
"""
import ast
import collections
import csv
import json
import os
import math
import pathlib
import random

from engine_port import (BINARY, BINARY_SET, COND_IDS, CONDS, DF, W, ranking,
                         stop_decision)

HERE = pathlib.Path(__file__).resolve().parent
# Path to the DDXPlus `release_test_patients` CSV. Override with DDXPLUS_RECORDS.
RECORDS = pathlib.Path(os.environ.get('DDXPLUS_RECORDS',
                                      pathlib.Path(__file__).resolve().parent / 'release_test_patients'))


def scores_old_floor(answers, minimum=2):
    out = []
    for name, ids in CONDS:
        profile = COND_IDS[name]
        pos = [s for s in BINARY if answers.get(s) == 'yes' and s in profile]
        extra = [s for s in BINARY if answers.get(s) == 'yes' and s not in profile]
        denied = [s for s in BINARY if answers.get(s) == 'no' and s in profile]
        profile_binary = sum(1 for s in profile if s in BINARY_SET)
        if profile_binary == 0:
            continue
        if len(pos) < minimum:  # the old floor: two matches, always
            continue
        total = (sum(W[s] for s in pos) - .25 * sum(W[s] for s in extra)
                 - .30 * sum(W[s] for s in denied))
        score = total / math.sqrt(profile_binary)
        if score > 0:
            out.append((name, score))
    out.sort(key=lambda t: (-t[1], t[0]))
    return out


def main():
    records = []
    with open(RECORDS, newline='') as f:
        for row in csv.DictReader(f):
            ev = ast.literal_eval(row['EVIDENCES']) if row['EVIDENCES'] else []
            records.append((row['PATHOLOGY'], {e.split('_@_')[0] for e in ev}))
    picked = sorted(random.Random(42).sample(range(len(records)), 10000))

    base = collections.defaultdict(lambda: [0, 0, 0])
    adap = collections.defaultdict(lambda: [0, 0, 0])
    b1 = b3 = a1 = a3 = shown = 0
    for i in picked:
        truth, present = records[i]
        ans = {s: ('yes' if s in present else 'no') for s in BINARY}
        if stop_decision(ans):
            continue
        shown += 1
        oa = [m['condition'] for m in ranking(ans)]      # shipped, capped floor
        ob = [n for n, _ in scores_old_floor(ans)]       # old floor, for comparison
        rb = ob.index(truth) + 1 if truth in ob else 0
        ra = oa.index(truth) + 1 if truth in oa else 0
        b1 += rb == 1
        b3 += 0 < rb <= 3
        a1 += ra == 1
        a3 += 0 < ra <= 3
        for store, r in ((base, rb), (adap, ra)):
            c = store[truth]
            c[0] += 1
            c[1] += r == 1
            c[2] += 0 < r <= 3

    deltas = []
    for k in base:
        d = adap[k][1] / adap[k][0] - base[k][1] / base[k][0]
        if abs(d) > 1e-9:
            deltas.append({'condition': k, 'n': base[k][0],
                           'top1_before': base[k][1] / base[k][0],
                           'top1_after': adap[k][1] / adap[k][0],
                           'delta': d})

    bron = sorted(COND_IDS['Bronchiectasis'])
    out = {
        'shown': shown,
        'before': {'top1': b1 / shown, 'top3': b3 / shown},
        'after': {'top1': a1 / shown, 'top3': a3 / shown},
        'changed': sorted(deltas, key=lambda d: d['delta']),
        'larygospasm': {'profile': sorted(COND_IDS['Larygospasm']),
                        'n': base['Larygospasm'][0],
                        'top1_before': base['Larygospasm'][1] / base['Larygospasm'][0],
                        'top1_after': adap['Larygospasm'][1] / adap['Larygospasm'][0]},
        'bronchiectasis': {
            'profile': bron,
            'shared_with_pneumonia': sorted(set(bron) & COND_IDS['Pneumonia']),
            'df': {s: DF[s] for s in bron},
            'n': base['Bronchiectasis'][0],
            'top1': base['Bronchiectasis'][1] / base['Bronchiectasis'][0],
        },
    }
    (HERE / 'results' / 'profile_floor.json').write_text(json.dumps(out, indent=2))
    print(json.dumps({k: v for k, v in out.items() if k != 'changed'}, indent=1))
    print('changed conditions:')
    for d in out['changed']:
        print(f"  {d['condition']:<30} n={d['n']:>4} "
              f"{d['top1_before']:.3f} -> {d['top1_after']:.3f} ({d['delta']:+.3f})")


if __name__ == '__main__':
    main()
