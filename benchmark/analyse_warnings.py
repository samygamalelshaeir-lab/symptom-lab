"""What the narrowed rule leaves as a warning only.

For the same 10,000-case sample: how many records carry each single danger
signal, how many of those never reach a stop rule, and which conditions they
actually are. This is the honest counterweight to the better top-1 number: a
single sign that a clinician would treat as an emergency now only warns.
"""
import ast
import collections
import csv
import json
import os
import pathlib
import random

from engine_port import (BINARY, DANGER_SIGNAL_EVIDENCE, STOP_RULES,
                         WARNING_SIGNAL_IDS, danger_signals, stop_decision)

# Path to the DDXPlus `release_test_patients` CSV. Override with DDXPLUS_RECORDS.
RECORDS = pathlib.Path(os.environ.get('DDXPLUS_RECORDS',
                                      pathlib.Path(__file__).resolve().parent / 'release_test_patients'))


def load(path):
    with open(path, newline='') as f:
        for row in csv.DictReader(f):
            ev = ast.literal_eval(row['EVIDENCES']) if row['EVIDENCES'] else []
            yield row['PATHOLOGY'], {e.split('_@_')[0] for e in ev}


def main(n=10000, seed=42):
    records = list(load(RECORDS))
    picked = sorted(random.Random(seed).sample(range(len(records)), n))
    sample = [records[i] for i in picked]

    per_signal = collections.Counter()
    warned_only = collections.Counter()
    warned_only_conditions = collections.Counter()
    banner = 0
    stopped = 0
    for truth, present in sample:
        answers = {s: ('yes' if s in present else 'no') for s in BINARY}
        signals = danger_signals(answers)
        if stop_decision(answers):
            stopped += 1
            continue
        for s in signals:
            per_signal[s] += 1
            if s in WARNING_SIGNAL_IDS:
                warned_only[s] += 1
        if signals & WARNING_SIGNAL_IDS:
            banner += 1
            warned_only_conditions[truth] += 1

    out = {
        'n': n, 'seed': seed, 'stopped': stopped,
        'banner_records': banner,
        'per_signal_warned_only': dict(warned_only.most_common()),
        'signals_in_rules': {k: sorted(v) for k, v in DANGER_SIGNAL_EVIDENCE.items()},
        'rules': [[r, [sorted(s) for s in req]] for r, req in STOP_RULES],
        'top_conditions_warned_only': dict(warned_only_conditions.most_common(15)),
        'warning_signal_ids': sorted(WARNING_SIGNAL_IDS),
    }
    print(json.dumps({k: v for k, v in out.items() if k != 'signals_in_rules'}, indent=1))
    (pathlib.Path(__file__).resolve().parent / 'results' / 'warnings.json').write_text(
        json.dumps(out, indent=2))


if __name__ == '__main__':
    main()
