"""Run DDXPlus patient records through the app's own ranking logic.

    python3 benchmark.py --records /path/to/release_test_patients --n 10000 --seed 42
    python3 benchmark.py --records ... --balanced        # cross-check, <=200 per condition

Data: DDXPlus English release, file `release_test_patients`
(https://doi.org/10.6084/m9.figshare.22687585.v2, md5 6fd53d331cf19ed4439bf4f46b92ee94,
134,529 records, 49 pathologies). CC BY 4.0.

Answer mappings, both scored by the unmodified ranking() port:

  full-record  every one of the app's 97 binary items is answered yes if the
               record lists it, no otherwise. Complete information, nothing
               left unknown, so no condition gets the benefit of "unknown is
               not a negative". This is the strict number.
  interview    the app's real shape: the record's present binary items are the
               confirmed checklist, then at most 5 adaptive follow-ups
               (nextQuestion) answered truthfully from the record, everything
               else unknown.

Safety stop: the app calls reportedConcern() and shows no ranking when any of
its 16 concern items is answered yes. Stopped cases count as a miss in the
"all" numbers; accuracy is also reported for the cases where a ranking was
actually shown.
"""
import argparse
import ast
import collections
import csv
import json
import pathlib
import random
import statistics

from engine_port import (BINARY, has_warning, next_question, ranking,
                         reported_concern_old, stop_decision, stop_decision_singles,
                         stop_rule)

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / 'results'


def load_records(path):
    with open(path, newline='') as f:
        for row in csv.DictReader(f):
            ev = ast.literal_eval(row['EVIDENCES']) if row['EVIDENCES'] else []
            yield row['PATHOLOGY'], {e.split('_@_')[0] for e in ev}


def full_answers(present):
    return {s: ('yes' if s in present else 'no') for s in BINARY}


def interview_answers(present, rules='warn'):
    ans = {s: 'yes' for s in BINARY if s in present}
    for _ in range(5):
        nxt = next_question(ans)
        if nxt is None or 'yes' not in ans.values():
            break
        ans[nxt] = 'yes' if nxt in present else 'no'
        if _stop_of(ans, rules):
            break
    return ans


def _stop_of(answers, rules):
    if rules == 'old':
        return reported_concern_old(answers)
    if rules == 'singles':
        return stop_decision_singles(answers)
    return stop_decision(answers)


def run(records, mapper, rules='warn'):
    rows = []
    for idx, (truth, present) in enumerate(records):
        ans = mapper(present)
        concern = _stop_of(ans, rules)
        order = [] if concern else [m['condition'] for m in ranking(ans)]
        rank = order.index(truth) + 1 if truth in order else 0
        rows.append({'idx': idx, 'truth': truth, 'present': len(present & set(BINARY)),
                     'stopped': bool(concern), 'stop_item': concern or '',
                     'warned': has_warning(ans), 'rank': rank, 'top5': order[:5]})
    return rows


def summarise(rows, label):
    n = len(rows)
    shown = [r for r in rows if not r['stopped']]

    def acc(rs, k):
        return sum(1 for r in rs if 0 < r['rank'] <= k) / len(rs) if rs else 0.0

    per = collections.defaultdict(lambda: {'n': 0, 'top1': 0, 'top3': 0, 'top5': 0,
                                          'stopped': 0, 'ranked': 0, 'ranks': []})
    for r in rows:
        c = per[r['truth']]
        c['n'] += 1
        if r['stopped']:
            c['stopped'] += 1
            continue
        c['ranked'] += 1
        c['top1'] += r['rank'] == 1
        c['top3'] += 0 < r['rank'] <= 3
        c['top5'] += 0 < r['rank'] <= 5
        c['ranks'].append(r['rank'])

    confusions = collections.Counter()
    shown_by_truth = collections.Counter(r['truth'] for r in shown)
    for r in shown:
        if r['rank'] != 1 and r['top5']:
            confusions[(r['truth'], r['top5'][0])] += 1

    return {
        'label': label, 'n': n,
        'top1_all': acc(rows, 1), 'top3_all': acc(rows, 3), 'top5_all': acc(rows, 5),
        'shown': len(shown),
        'top1_shown': acc(shown, 1), 'top3_shown': acc(shown, 3), 'top5_shown': acc(shown, 5),
        'no_match_shown': sum(1 for r in shown if r['rank'] == 0),
        'stopped': n - len(shown), 'stop_rate': (n - len(shown)) / n,
        'warned': sum(1 for r in rows if r['warned']),
        'stop_items': dict(collections.Counter(r['stop_item'] for r in rows if r['stopped']).most_common()),
        'per_condition': {k: {'n': v['n'], 'stopped': v['stopped'], 'ranked': v['ranked'],
                              'top1_all': v['top1'] / v['n'],
                              'top1_shown': v['top1'] / v['ranked'] if v['ranked'] else None,
                              'top3_shown': v['top3'] / v['ranked'] if v['ranked'] else None,
                              'top5_shown': v['top5'] / v['ranked'] if v['ranked'] else None,
                              'median_rank_shown': statistics.median(v['ranks']) if v['ranks'] else None}
                          for k, v in sorted(per.items())},
        'worst_confusions': [{'truth': t, 'predicted': p, 'count': c,
                              'share_of_truth_ranked': c / shown_by_truth[t]}
                             for (t, p), c in confusions.most_common(10)],
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--records', required=True, help='path to DDXPlus release_test_patients')
    ap.add_argument('--n', type=int, default=10000)
    ap.add_argument('--seed', type=int, default=42)
    ap.add_argument('--balanced', action='store_true',
                    help='cross-check with up to 200 records per condition')
    ap.add_argument('--rules', choices=['old', 'warn', 'singles'], default='warn',
                    help='old = any single concern item stops; warn = only combinations stop, '
                         'singles warn and the ranking shows (shipped); singles = the five '
                         'emergency-alone findings stop too (measured, not shipped)')
    args = ap.parse_args()

    records = list(load_records(args.records))
    rng = random.Random(args.seed)
    if args.balanced:
        by_cond = collections.defaultdict(list)
        for i, (truth, _) in enumerate(records):
            by_cond[truth].append(i)
        picked = sorted(i for t in sorted(by_cond)
                        for i in rng.sample(by_cond[t], min(200, len(by_cond[t]))))
    else:
        picked = sorted(rng.sample(range(len(records)), args.n))
    sample = [records[i] for i in picked]

    OUT.mkdir(exist_ok=True)
    tag_suffix = ('_' + args.rules) + ('_balanced' if args.balanced else '')
    results = {}
    mappers = (('full-record', lambda p: full_answers(p)),
               ('interview', lambda p: interview_answers(p, args.rules)))
    for label, mapper in mappers:
        rows = run(sample, mapper, args.rules)
        s = summarise(rows, label)
        s['source'] = {'file': pathlib.Path(args.records).name, 'records_available': len(records),
                       'sampled': len(picked), 'seed': args.seed,
                       'scheme': 'balanced (<=200/condition)' if args.balanced else 'uniform random'}
        results[label] = s
        with open(OUT / f'per_case_{label}{tag_suffix}.csv', 'w', newline='') as f:
            w = csv.writer(f)
            w.writerow(['case', 'record_index', 'true_condition', 'binary_items_present',
                        'safety_stop_fired', 'stop_item', 'warning_only', 'rank_of_true', 'top1', 'top2',
                        'top3', 'top4', 'top5'])
            for r in rows:
                top = r['top5'] + [''] * (5 - len(r['top5']))
                w.writerow([r['idx'] + 1, picked[r['idx']], r['truth'], r['present'],
                            int(r['stopped']), r['stop_item'], int(r['warned']),
                            r['rank'], *top])
    # The same record indices, in order, so the real Dart engine (dart/run_engine.dart)
    # can score exactly this sample and compare_dart.py can line the two up.
    (OUT / f'sample{tag_suffix}.txt').write_text('\n'.join(str(i) for i in picked) + '\n')
    (OUT / f'summary{tag_suffix}.json').write_text(json.dumps(results, indent=2))
    for label, s in results.items():
        print(f"{label}: n={s['n']} stopped={s['stopped']} ({s['stop_rate']:.1%}) "
              f"shown={s['shown']} no-match={s['no_match_shown']} | "
              f"top1 all={s['top1_all']:.3f} top3={s['top3_all']:.3f} top5={s['top5_all']:.3f} | "
              f"shown top1={s['top1_shown']:.3f} top3={s['top3_shown']:.3f} top5={s['top5_shown']:.3f}")


if __name__ == '__main__':
    main()
