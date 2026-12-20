"""How good is the ranking on the cases that only get the danger banner?

These are the records where a single danger finding is present, no combination
fires, and the app therefore shows the ranking under an unmissable banner. The
question this answers: if someone ignores the banner, how often is the truth
still in the list? Overall, per signal, and per true condition.
"""
import ast
import collections
import csv
import json
import os
import pathlib
import random

from engine_port import BINARY, WARNING_SIGNAL_IDS, danger_signals, stop_decision

HERE = pathlib.Path(__file__).resolve().parent
# Path to the DDXPlus `release_test_patients` CSV. Override with DDXPLUS_RECORDS.
RECORDS = pathlib.Path(os.environ.get('DDXPLUS_RECORDS',
                                      pathlib.Path(__file__).resolve().parent / 'release_test_patients'))
CASE = HERE / 'results' / 'per_case_full-record_warn.csv'


def load(path):
    with open(path, newline='') as f:
        for row in csv.DictReader(f):
            ev = ast.literal_eval(row['EVIDENCES']) if row['EVIDENCES'] else []
            yield row['PATHOLOGY'], {e.split('_@_')[0] for e in ev}


def main():
    records = list(load(RECORDS))
    rows = list(csv.DictReader(CASE.open()))
    banner = [r for r in rows if r['warning_only'] == '1' and r['safety_stop_fired'] == '0']
    n = len(banner)
    top1 = sum(1 for r in banner if r['rank_of_true'] == '1')
    top3 = sum(1 for r in banner if 0 < int(r['rank_of_true']) <= 3)
    top5 = sum(1 for r in banner if 0 < int(r['rank_of_true']) <= 5)
    none = sum(1 for r in banner if r['rank_of_true'] == '0')

    per_cond = collections.defaultdict(lambda: {'n': 0, 'top1': 0, 'top3': 0, 'none': 0})
    per_signal = collections.Counter()
    for r in banner:
        truth = r['true_condition']
        c = per_cond[truth]
        c['n'] += 1
        c['top1'] += r['rank_of_true'] == '1'
        c['top3'] += 0 < int(r['rank_of_true']) <= 3
        c['none'] += r['rank_of_true'] == '0'
        present = records[int(r['record_index'])][1]
        answers = {s: ('yes' if s in present else 'no') for s in BINARY}
        for sig in danger_signals(answers) & WARNING_SIGNAL_IDS:
            per_signal[sig] += 1

    out = {
        'n': n, 'top1': top1, 'top3': top3, 'top5': top5, 'no_match': none,
        'top1_rate': top1 / n, 'top3_rate': top3 / n, 'top5_rate': top5 / n,
        'per_condition': {k: {'n': v['n'], 'top1': v['top1'] / v['n'],
                              'top3': v['top3'] / v['n'], 'none': v['none']}
                          for k, v in sorted(per_cond.items(), key=lambda kv: -kv[1]['n'])},
        'per_signal': dict(per_signal.most_common()),
    }
    (HERE / 'results' / 'banner_accuracy.json').write_text(json.dumps(out, indent=2))
    print(f"banner-only records: {n}")
    print(f"top-1 {top1} ({top1/n:.1%})  top-3 {top3} ({top3/n:.1%})  "
          f"top-5 {top5} ({top5/n:.1%})  no match {none}")
    print('per signal:', dict(per_signal.most_common()))
    print('worst conditions:')
    for k, v in sorted(per_cond.items(), key=lambda kv: kv[1]['top1'] / kv[1]['n'])[:10]:
        print(f"  {k:<40} n={v['n']:>3} top1={v['top1']/v['n']:.0%} top3={v['top3']/v['n']:.0%}")


if __name__ == '__main__':
    main()
