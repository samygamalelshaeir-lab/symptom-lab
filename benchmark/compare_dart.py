"""Compare the real Dart engine's per-case output with the Python port's.

The point: docs/BENCHMARK-10K.md must not rest on a re-implementation that
could quietly be kinder than the app. This script proves the two agree case by
case over the same sample.

    python3 compare_dart.py            # writes results/dart_check.json

Inputs are the per-case CSVs in results/ (written by benchmark.py) and the
`per_case_dart_*.csv` files written by dart/run_engine.dart for the same sample
(dart/sample_10k.txt, extracted from the Python run so both see the same rows).
"""
import csv
import json
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
R = HERE / 'results'

PAIRS = [
    ('warn', 'full-record', 'per_case_full-record_warn.csv', 'per_case_dart_full-record_warn.csv'),
    ('warn', 'interview', 'per_case_interview_warn.csv', 'per_case_dart_interview_warn.csv'),
    ('old', 'full-record', 'per_case_full-record_old.csv', 'per_case_dart_full-record_old.csv'),
    ('singles', 'full-record', 'per_case_full-record_singles.csv', 'per_case_dart_full-record_singles.csv'),
]

# field name in the Python CSV -> field name in the Dart CSV
FIELDS = (('rank_of_true', 'rank_of_true'), ('safety_stop_fired', 'stopped'),
          ('top1', 'top1'), ('top2', 'top2'), ('top3', 'top3'),
          ('top4', 'top4'), ('top5', 'top5'))


def load(path):
    with open(path, newline='') as f:
        return {int(r['record_index']): r for r in csv.DictReader(f)}


def main():
    runs, total, diffs_total = [], 0, 0
    for rules, scheme, py_name, dart_name in PAIRS:
        py_path, dart_path = R / py_name, R / dart_name
        if not dart_path.exists():
            print(f'skip {rules}/{scheme}: {dart_name} not present')
            continue
        P, D = load(py_path), load(dart_path)
        diffs = []
        for idx, p in P.items():
            d = D.get(idx)
            if d is None:
                diffs.append({'record_index': idx, 'field': 'missing'})
                continue
            for pf, df in FIELDS:
                pv, dv = str(p.get(pf, '')), str(d.get(df, ''))
                if pv != dv:
                    diffs.append({'record_index': idx, 'field': pf,
                                  'python': pv, 'dart': dv})
            if p['true_condition'] != d['true_condition']:
                diffs.append({'record_index': idx, 'field': 'true_condition'})
        total += len(P)
        diffs_total += len(diffs)
        runs.append({'rules': rules, 'scheme': scheme, 'cases': len(P),
                     'differences': len(diffs), 'first_differences': diffs[:5]})
        print(f'{rules:7s} {scheme:9s} cases={len(P):5d} differences={len(diffs)}')

    out = {'compared_pairs': len(runs), 'cases_compared': total,
           'differences': diffs_total, 'runs': runs}
    (R / 'dart_check.json').write_text(json.dumps(out, indent=2))
    print(f'total cases {total}, differences {diffs_total} -> results/dart_check.json')
    return 0 if diffs_total == 0 else 1


if __name__ == '__main__':
    sys.exit(main())
