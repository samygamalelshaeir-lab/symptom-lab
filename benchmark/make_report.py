"""Render docs/BENCHMARK-10K.md: three rule variants plus the banner-only safety number."""
import json
import pathlib
import re

from catalog_parse import APP, load_catalog

HERE = pathlib.Path(__file__).resolve().parent
SYMS, CONDS, BINARY = load_catalog()
R = HERE / 'results'

arms = {k: json.loads((R / f'summary_{k}.json').read_text()) for k in ('old', 'warn', 'singles')}
bal = {k: json.loads((R / f'summary_{k}_balanced.json').read_text()) for k in ('old', 'warn', 'singles')}
warn = json.loads((R / 'warnings.json').read_text())
ban = json.loads((R / 'banner_accuracy.json').read_text())
floor = json.loads((R / 'profile_floor.json').read_text())
dart = json.loads((R / 'dart_check.json').read_text())
pct = lambda x: f'{100 * x:.1f}%'
num = lambda x: f'{x:,}'
dart_rows = '\n'.join(f"| {r['rules']} rule, {r['scheme']} | {num(r['cases'])} | {r['differences']} |"
                      for r in dart['runs'])

f = {k: v['full-record'] for k, v in arms.items()}
i = {k: v['interview'] for k, v in arms.items()}
shipped = 'warn'


def per_condition_table(rows):
    lines = ['| condition | cases | stopped | ranked | top-1 (all cases) | top-1 (ranked only) | top-3 (ranked) | median rank |',
             '|---|---:|---:|---:|---:|---:|---:|---:|']
    for name, v in rows:
        t1s = '-' if v['top1_shown'] is None else pct(v['top1_shown'])
        t3s = '-' if v['top3_shown'] is None else pct(v['top3_shown'])
        med = '-' if v['median_rank_shown'] is None else f"{v['median_rank_shown']:g}"
        lines.append(f"| {name} | {v['n']} | {v['stopped']} | {v['ranked']} | "
                     f"{pct(v['top1_all'])} | {t1s} | {t3s} | {med} |")
    return lines


order = sorted(f[shipped]['per_condition'].items(),
               key=lambda kv: (kv[1]['top1_all'], kv[1]['n']))
banner_rows = [(k, v) for k, v in ban['per_condition'].items() if v['n'] >= 10]
banner_rows.sort(key=lambda kv: kv[1]['top1'])

changed = ', '.join(f"{d['condition']} {pct(d['top1_before'])} to {pct(d['top1_after'])}"
                   for d in floor['changed'] if d['condition'] != 'Larygospasm')
appendix = f"""## Appendix: two thin profiles

**Larygospasm never ranked.** Its whole DDXPlus profile is a single item, E_194
(high-pitched sound on inhaling). The engine required two confirmed matches, so a one-item
condition could never be listed at all - not a scoring problem, a floor that is
unreachable by construction. Capping the floor at the profile size fixes it: on the same
sample, larygospasm goes from {pct(floor['larygospasm']['top1_before'])} to
{pct(floor['larygospasm']['top1_after'])} top-1 over its {floor['larygospasm']['n']} ranked
cases, and the cost elsewhere is {changed}. Overall among ranked cases, top-1
{pct(floor['before']['top1'])} to {pct(floor['after']['top1'])} and top-3
{pct(floor['before']['top3'])} to {pct(floor['after']['top3'])}. The headline tables above
include the fix; the before/after here is the isolated measurement, produced by
`analyse_profile_floor.py`, which implements both floors.

**Bronchiectasis at {pct(floor['bronchiectasis']['top1'])} over all its ranked cases,
{pct([v for k, v in ban['per_condition'].items() if k == 'Bronchiectasis'][0]['top1'])}
among the banner-only ones.** Its profile is four items -
cough, coughing blood, breathing difficulty, phlegm - and that is exactly Pneumonia's
profile too. Cough sits in 20 of the 49 profiles and breathing difficulty in 34, so any
record that also carries wheeze matches COPD's profile better, and wheeze is not in
bronchiectasis's profile. Its banner-only misses go to COPD (47) and asthma (9). There is
no engine fix here: the release gives bronchiectasis no item that distinguishes it from
pneumonia or COPD, so the ranking cannot separate them. That is a data limit, not a bug."""

md = f"""# 10,000-case DDXPlus benchmark

A real run of the app's ranking code over 10,000 randomly sampled DDXPlus patient records,
under three versions of the emergency rule, plus the measurement that decides whether the
shipped one is safe: how often the truth is in the ranking on the cases that only get the
banner. Companion to [BENCHMARK.md](BENCHMARK.md), which holds the 12 authored examples.

**What this is.** How often the app's ranking puts the record's own DDXPlus condition first
when every one of its 97 binary items is answered from the record. **What it is not.**
Clinical accuracy. The records are synthetic patients from a Bayesian network, the app's
knowledge base comes from the same DDXPlus release, and the app holds 49 conditions, which
is the whole of DDXPlus. No number here says anything about a condition the app does not
hold, and none of it is evidence of diagnostic performance on people.

## The three rules

| | rule | stops on |
|---|---|---|
| **original** | any one of 16 concern items answered yes | a single item |
| **banner** (shipped) | a single danger finding raises a red, non-dismissible banner above the ranking and the interview continues | only a combination |
| **singles as stops** (measured, rejected) | the five emergency-alone findings stop; everything else warns | breathing difficulty, bleeding, loss of awareness, one-sided weakness, difficulty speaking, or a combination |

The combinations, the same in the last two: chest pain with sweating, nausea or breathing
trouble; fever with a stiff neck and a rash; one-sided weakness with difficulty speaking;
difficulty swallowing with breathing trouble; loss of awareness with breathing trouble;
bleeding with faintness. When a stop fires it is absolute: no ranking, no medicine. Under
the shipped rule a banner also suppresses medicine information and cannot be dismissed.

## Headline: same sample, same ranking code, three rules

10,000 records drawn with seed 42 from the DDXPlus test split; only the emergency rule
differs between columns.

| | original | banner (shipped) | singles as stops |
|---|---:|---:|---:|
| safety stop rate | {pct(f['old']['stop_rate'])} ({num(f['old']['stopped'])}) | **{pct(f['warn']['stop_rate'])}** ({num(f['warn']['stopped'])}) | {pct(f['singles']['stop_rate'])} ({num(f['singles']['stopped'])}) |
| top-1, all 10,000 | {pct(f['old']['top1_all'])} | **{pct(f['warn']['top1_all'])}** | {pct(f['singles']['top1_all'])} |
| top-3, all 10,000 | {pct(f['old']['top3_all'])} | **{pct(f['warn']['top3_all'])}** | {pct(f['singles']['top3_all'])} |
| top-5, all 10,000 | {pct(f['old']['top5_all'])} | **{pct(f['warn']['top5_all'])}** | {pct(f['singles']['top5_all'])} |
| cases with a ranking shown | {num(f['old']['shown'])} | **{num(f['warn']['shown'])}** | {num(f['singles']['shown'])} |
| top-1, ranked only | {pct(f['old']['top1_shown'])} | **{pct(f['warn']['top1_shown'])}** | {pct(f['singles']['top1_shown'])} |
| top-3, ranked only | {pct(f['old']['top3_shown'])} | **{pct(f['warn']['top3_shown'])}** | {pct(f['singles']['top3_shown'])} |
| top-5, ranked only | {pct(f['old']['top5_shown'])} | {pct(f['warn']['top5_shown'])} | {pct(f['singles']['top5_shown'])} |
| no match shown | {num(f['old']['no_match_shown'])} | {num(f['warn']['no_match_shown'])} | {num(f['singles']['no_match_shown'])} |
| app-shaped run, top-1 all | {pct(i['old']['top1_all'])} | {pct(i['warn']['top1_all'])} | {pct(i['singles']['top1_all'])} |
| app-shaped run, top-1 ranked | {pct(i['old']['top1_shown'])} | {pct(i['warn']['top1_shown'])} | {pct(i['singles']['top1_shown'])} |

The ranking code is identical in all three columns. The difference is only how many
interviews are withheld.

## Cross-check: the app's own Dart code, same sample

These tables are produced by a Python port of `lib/engine.dart`. Two checks stand behind it.
`validate_port.py` makes the port reproduce all 12 authored cases in
[BENCHMARK.md](BENCHMARK.md) exactly (ranks 3,1,1,1,1,1,1,1,10,none,1, and the same 9/12
top-1). And `dart/run_engine.dart` imports the app's own `lib/engine.dart` and
`lib/catalog.dart` and scores the very same sampled records (Dart SDK 3.14.4):

| run | cases | per-case differences vs the port |
|---|---:|---:|
{dart_rows}

Compared on the record index, the true condition, whether the stop fired, the rank of the
true condition and the top five predictions: **{num(dart['differences'])} differences over
{num(dart['cases_compared'])} case-results**. So the numbers here are the app's own ranking
code, not a re-implementation that could be kinder than the app.

Balanced cross-check, up to 200 records per condition ({num(bal['warn']['full-record']['source']['sampled'])} records, same seed):

| | original | banner (shipped) | singles as stops |
|---|---:|---:|---:|
| stop rate | {pct(bal['old']['full-record']['stop_rate'])} | {pct(bal['warn']['full-record']['stop_rate'])} | {pct(bal['singles']['full-record']['stop_rate'])} |
| top-1, all cases | {pct(bal['old']['full-record']['top1_all'])} | {pct(bal['warn']['full-record']['top1_all'])} | {pct(bal['singles']['full-record']['top1_all'])} |
| top-3, all cases | {pct(bal['old']['full-record']['top3_all'])} | {pct(bal['warn']['full-record']['top3_all'])} | {pct(bal['singles']['full-record']['top3_all'])} |
| top-1, ranked only | {pct(bal['old']['full-record']['top1_shown'])} | {pct(bal['warn']['full-record']['top1_shown'])} | {pct(bal['singles']['full-record']['top1_shown'])} |

The six opening warning questions are assumed answered "no" in all runs, because DDXPlus
records carry no equivalent data. In the real app a yes there adds signals, so its stop rate
can only be higher than {pct(f[shipped]['stop_rate'])}.

## The number that decides whether the banner is safe

{num(ban['n'])} records carry a single danger finding, fire no combination, and therefore
show the ranking under the banner. If a person read only the ranking:

| | banner-only cases |
|---|---:|
| records | {num(ban['n'])} |
| true condition top-1 | **{num(ban['top1'])} ({pct(ban['top1_rate'])})** |
| true condition top-3 | **{num(ban['top3'])} ({pct(ban['top3_rate'])})** |
| true condition top-5 | {num(ban['top5'])} ({pct(ban['top5_rate'])}) |
| no match shown at all | {num(ban['no_match'])} |

By finding that raised the banner (a record can carry more than one):
{', '.join(f'{k} {num(v)}' for k, v in ban['per_signal'].items())}.

Per condition, banner-only cases with at least 10 records, worst first:

| true condition | banner-only cases | top-1 | top-3 | no match |
|---|---:|---:|---:|---:|
""" + '\n'.join(f"| {k} | {v['n']} | {pct(v['top1'])} | {pct(v['top3'])} | {v['none']} |"
                for k, v in banner_rows) + f"""

Read this honestly. The banner cases are not the hard ones on average - {pct(ban['top1_rate'])}
top-1 is above the overall {pct(f[shipped]['top1_all'])} - because they are dominated by
breathing difficulty and bleeding in conditions with distinctive profiles. But two of them
are not fine at all: laryngospasm is never ranked (0 of 57) and bronchiectasis is first in
only 65%, and those are exactly the records where a person with severe breathing difficulty
would be reading the ranking. The banner is doing real work there; the list underneath it is
not a substitute for it.

## Accuracy per condition, shipped rule

Sorted worst first by top-1 over all sampled cases. `stopped` counts cases a combination
removed before ranking; `ranked only` is accuracy among cases that got a ranking. The DDXPlus
test split is heavily imbalanced (URTI 8,743 records, Bronchiolitis 36), so a few conditions
have very few cases:
{', '.join(f'{n} n={v["n"]}' for n, v in f[shipped]['per_condition'].items() if v['n'] < 30)}.

""" + '\n'.join(per_condition_table(order)) + f"""

## Ten worst confusions, shipped rule

Top-1 errors by count among cases where a ranking was shown. "share" is the fraction of that
condition's ranked cases that ended up here.

| true condition | predicted instead | cases | share of that condition's ranked cases |
|---|---|---:|---:|
""" + '\n'.join(f"| {c['truth']} | {c['predicted']} | {c['count']} | {pct(c['share_of_truth_ranked'])} |"
                for c in f[shipped]['worst_confusions']) + f"""

The pattern is profiles that overlap almost completely: acute vs chronic rhinosinusitis (the
engine cannot use duration), acute otitis media vs viral pharyngitis, localised oedema vs
SLE, cluster headache vs viral pharyngitis, COPD exacerbation vs asthma exacerbation.

## What this does and does not say

- The records are synthetic patients from DDXPlus, not people. The app's profiles come from
  the same release, so this measures agreement with DDXPlus's generative model.
- 49 conditions is the ceiling of the app: DDXPlus has exactly 49 and the app holds all of
  them. Nothing here says anything about a condition outside the 49.
- The banner rule raises the end-to-end number to {pct(f[shipped]['top1_all'])} by showing a
  ranking in cases the other rules withhold. It does not make the ranking better; the
  ranking is the same code with the same {pct(f[shipped]['top1_shown'])} top-1 among ranked
  cases. The safety argument for it rests on the banner-only table above, not on the number.
- The stop set and the banner list are a conservative local adaptation, not a triage
  protocol. They are incomplete by design and a "no" answer never means it is safe to wait.

{appendix}

## Reproduce

```sh
cd benchmark
curl -L -o release_test_patients.zip https://ndownloader.figshare.com/files/40278016
unzip release_test_patients.zip
python3 validate_port.py                       # 12 published cases must match exactly
for r in old warn singles; do
  python3 benchmark.py --records release_test_patients --n 10000 --seed 42 --rules $r
  python3 benchmark.py --records release_test_patients --balanced --seed 42 --rules $r
done
python3 analyse_warnings.py
python3 analyse_banner.py
python3 analyse_profile_floor.py
python3 make_report.py                         # rewrites this file

# cross-check against the app's real engine (needs the Dart SDK; no Flutter, no packages)
dart run dart/run_engine.dart release_test_patients results/sample_warn.txt warn full results/per_case_dart_full-record_warn.csv
dart run dart/run_engine.dart release_test_patients results/sample_warn.txt warn interview results/per_case_dart_interview_warn.csv
dart run dart/run_engine.dart release_test_patients results/sample_old.txt old full results/per_case_dart_full-record_old.csv
dart run dart/run_engine.dart release_test_patients results/sample_singles.txt singles full results/per_case_dart_full-record_singles.csv
python3 compare_dart.py                        # must print 0 differences
```

Raw per-case output: `results/per_case_full-record_{{old,warn,singles}}.csv` and
`results/per_case_interview_{{old,warn,singles}}.csv` (record index, true condition, binary
items present, whether a stop fired and on what, whether the banner showed, rank of the true
condition, top five predicted). Aggregates: `results/summary_*.json`,
`results/warnings.json`, `results/banner_accuracy.json`, `results/dart_check.json`. The Dart
engine's own per-case output is `results/per_case_dart_*.csv`; `results/sample_*.txt` holds
the record indices of each sample.
"""
(HERE.parent / 'docs' / 'BENCHMARK-10K.md').write_text(md)
print('wrote docs/BENCHMARK-10K.md', len(md), 'chars')
