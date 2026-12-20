# 10,000-case DDXPlus benchmark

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
| safety stop rate | 53.2% (5,324) | **11.6%** (1,162) | 52.8% (5,278) |
| top-1, all 10,000 | 40.1% | **78.4%** | 40.5% |
| top-3, all 10,000 | 44.5% | **85.5%** | 45.0% |
| top-5, all 10,000 | 45.8% | **87.1%** | 46.2% |
| cases with a ranking shown | 4,676 | **8,838** | 4,722 |
| top-1, ranked only | 85.7% | **88.7%** | 85.8% |
| top-3, ranked only | 95.2% | **96.8%** | 95.2% |
| top-5, ranked only | 97.9% | 98.6% | 97.9% |
| no match shown | 98 | 120 | 98 |
| app-shaped run, top-1 all | 38.6% | 77.3% | 39.0% |
| app-shaped run, top-1 ranked | 82.5% | 87.5% | 82.7% |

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
| warn rule, full-record | 10,000 | 0 |
| warn rule, interview | 10,000 | 0 |
| old rule, full-record | 10,000 | 0 |
| singles rule, full-record | 10,000 | 0 |

Compared on the record index, the true condition, whether the stop fired, the rank of the
true condition and the top five predictions: **0 differences over
40,000 case-results**. So the numbers here are the app's own ranking
code, not a re-implementation that could be kinder than the app.

Balanced cross-check, up to 200 records per condition (9,536 records, same seed):

| | original | banner (shipped) | singles as stops |
|---|---:|---:|---:|
| stop rate | 56.9% | 9.3% | 55.9% |
| top-1, all cases | 36.8% | 80.0% | 37.7% |
| top-3, all cases | 40.7% | 87.8% | 41.7% |
| top-1, ranked only | 85.5% | 88.2% | 85.6% |

The six opening warning questions are assumed answered "no" in all runs, because DDXPlus
records carry no equivalent data. In the real app a yes there adds signals, so its stop rate
can only be higher than 11.6%.

## The number that decides whether the banner is safe

4,162 records carry a single danger finding, fire no combination, and therefore
show the ranking under the banner. If a person read only the ranking:

| | banner-only cases |
|---|---:|
| records | 4,162 |
| true condition top-1 | **3,831 (92.0%)** |
| true condition top-3 | **4,103 (98.6%)** |
| true condition top-5 | 4,137 (99.4%) |
| no match shown at all | 22 |

By finding that raised the banner (a record can carry more than one):
breathing 3,209, bleeding 1,227, one-sided 186, collapse 129, chest 37, speech 23, swallow 20.

Per condition, banner-only cases with at least 10 records, worst first:

| true condition | banner-only cases | top-1 | top-3 | no match |
|---|---:|---:|---:|---:|
| Bronchiectasis | 159 | 64.8% | 100.0% | 0 |
| Myocarditis | 88 | 67.0% | 87.5% | 1 |
| Tuberculosis | 144 | 69.4% | 97.2% | 0 |
| Unstable angina | 64 | 70.3% | 93.8% | 0 |
| Bronchitis | 176 | 72.7% | 97.2% | 1 |
| Acute COPD exacerbation / infection | 111 | 74.8% | 100.0% | 0 |
| Spontaneous pneumothorax | 49 | 75.5% | 100.0% | 0 |
| Pulmonary neoplasm | 138 | 85.5% | 92.8% | 0 |
| Anemia | 128 | 90.6% | 94.5% | 4 |
| Epiglottitis | 45 | 91.1% | 100.0% | 0 |
| Pulmonary embolism | 134 | 91.8% | 100.0% | 0 |
| Possible NSTEMI / STEMI | 132 | 93.9% | 97.7% | 3 |
| Pericarditis | 136 | 94.1% | 94.1% | 8 |
| PSVT | 104 | 94.2% | 100.0% | 0 |
| Acute pulmonary edema | 167 | 94.6% | 99.4% | 0 |
| Croup | 25 | 96.0% | 100.0% | 0 |
| Chagas | 41 | 97.6% | 100.0% | 0 |
| Myasthenia gravis | 46 | 97.8% | 97.8% | 1 |
| GERD | 132 | 98.5% | 98.5% | 2 |
| Atrial fibrillation | 140 | 98.6% | 100.0% | 0 |
| Panic attack | 220 | 98.6% | 100.0% | 0 |
| Pneumonia | 233 | 98.7% | 99.6% | 0 |
| Scombroid food poisoning | 91 | 98.9% | 100.0% | 0 |
| Guillain-Barré syndrome | 193 | 99.0% | 99.0% | 2 |
| Anaphylaxis | 111 | 99.1% | 100.0% | 0 |
| Viral pharyngitis | 336 | 100.0% | 100.0% | 0 |
| Acute dystonic reactions | 182 | 100.0% | 100.0% | 0 |
| Boerhaave | 148 | 100.0% | 100.0% | 0 |
| Bronchospasm / acute asthma exacerbation | 130 | 100.0% | 100.0% | 0 |
| Stable angina | 105 | 100.0% | 100.0% | 0 |
| Sarcoidosis | 88 | 100.0% | 100.0% | 0 |
| SLE | 76 | 100.0% | 100.0% | 0 |
| Larygospasm | 57 | 100.0% | 100.0% | 0 |
| Spontaneous rib fracture | 23 | 100.0% | 100.0% | 0 |

Read this honestly. The banner cases are not the hard ones on average - 92.0%
top-1 is above the overall 78.4% - because they are dominated by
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
Bronchiolitis n=3, Croup n=28, Ebola n=5.

| condition | cases | stopped | ranked | top-1 (all cases) | top-1 (ranked only) | top-3 (ranked) | median rank |
|---|---:|---:|---:|---:|---:|---:|---:|
| Epiglottitis | 163 | 117 | 46 | 25.8% | 91.3% | 100.0% | 1 |
| Anemia | 585 | 411 | 174 | 26.2% | 87.9% | 96.0% | 1 |
| Unstable angina | 216 | 127 | 89 | 30.6% | 74.2% | 95.5% | 1 |
| Myasthenia gravis | 152 | 104 | 48 | 30.9% | 97.9% | 97.9% | 1 |
| Acute rhinosinusitis | 135 | 0 | 135 | 34.8% | 34.8% | 98.5% | 2 |
| Spontaneous pneumothorax | 111 | 44 | 67 | 39.6% | 65.7% | 100.0% | 1 |
| Pulmonary embolism | 287 | 142 | 145 | 45.3% | 89.7% | 100.0% | 1 |
| Anaphylaxis | 275 | 146 | 129 | 45.8% | 97.7% | 99.2% | 1 |
| Acute otitis media | 251 | 0 | 251 | 49.0% | 49.0% | 96.4% | 1 |
| Cluster headache | 212 | 0 | 212 | 58.5% | 58.5% | 83.0% | 1 |
| Bronchiectasis | 175 | 0 | 175 | 58.9% | 58.9% | 97.1% | 1 |
| Sarcoidosis | 197 | 71 | 126 | 60.4% | 94.4% | 94.4% | 1 |
| Localized edema | 290 | 0 | 290 | 62.1% | 62.1% | 62.1% | 1 |
| Tuberculosis | 154 | 0 | 154 | 70.1% | 70.1% | 96.1% | 1 |
| Bronchitis | 276 | 0 | 276 | 73.2% | 73.2% | 97.5% | 1 |
| Myocarditis | 120 | 0 | 120 | 74.2% | 74.2% | 90.8% | 1 |
| Acute COPD exacerbation / infection | 148 | 0 | 148 | 74.3% | 74.3% | 100.0% | 1 |
| Whooping cough | 37 | 0 | 37 | 78.4% | 78.4% | 78.4% | 1 |
| Pulmonary neoplasm | 140 | 0 | 140 | 85.7% | 85.7% | 92.9% | 1 |
| Viral pharyngitis | 627 | 0 | 627 | 87.2% | 87.2% | 98.4% | 1 |
| Possible NSTEMI / STEMI | 198 | 0 | 198 | 93.9% | 93.9% | 97.5% | 1 |
| Influenza | 284 | 0 | 284 | 95.4% | 95.4% | 99.6% | 1 |
| Acute pulmonary edema | 205 | 0 | 205 | 95.6% | 95.6% | 99.5% | 1 |
| PSVT | 188 | 0 | 188 | 95.7% | 95.7% | 100.0% | 1 |
| Pancreatic neoplasm | 199 | 0 | 199 | 96.0% | 96.0% | 99.5% | 1 |
| Allergic sinusitis | 179 | 0 | 179 | 96.1% | 96.1% | 96.1% | 1 |
| Chronic rhinosinusitis | 193 | 0 | 193 | 96.4% | 96.4% | 100.0% | 1 |
| Croup | 28 | 0 | 28 | 96.4% | 96.4% | 100.0% | 1 |
| Pericarditis | 226 | 0 | 226 | 96.5% | 96.5% | 96.5% | 1 |
| GERD | 251 | 0 | 251 | 96.8% | 96.8% | 97.6% | 1 |
| URTI | 635 | 0 | 635 | 97.8% | 97.8% | 98.1% | 1 |
| Atrial fibrillation | 189 | 0 | 189 | 97.9% | 97.9% | 98.9% | 1 |
| Inguinal hernia | 186 | 0 | 186 | 98.4% | 98.4% | 98.4% | 1 |
| Guillain-Barré syndrome | 203 | 0 | 203 | 98.5% | 98.5% | 98.5% | 1 |
| Pneumonia | 277 | 0 | 277 | 98.6% | 98.6% | 99.6% | 1 |
| HIV (initial infection) | 307 | 0 | 307 | 98.7% | 98.7% | 100.0% | 1 |
| Chagas | 78 | 0 | 78 | 98.7% | 98.7% | 100.0% | 1 |
| Panic attack | 244 | 0 | 244 | 98.8% | 98.8% | 100.0% | 1 |
| Scombroid food poisoning | 187 | 0 | 187 | 99.5% | 99.5% | 100.0% | 1 |
| Bronchiolitis | 3 | 0 | 3 | 100.0% | 100.0% | 100.0% | 1 |
| Ebola | 5 | 0 | 5 | 100.0% | 100.0% | 100.0% | 1 |
| Larygospasm | 57 | 0 | 57 | 100.0% | 100.0% | 100.0% | 1 |
| Spontaneous rib fracture | 58 | 0 | 58 | 100.0% | 100.0% | 100.0% | 1 |
| SLE | 108 | 0 | 108 | 100.0% | 100.0% | 100.0% | 1 |
| Bronchospasm / acute asthma exacerbation | 155 | 0 | 155 | 100.0% | 100.0% | 100.0% | 1 |
| Boerhaave | 166 | 0 | 166 | 100.0% | 100.0% | 100.0% | 1 |
| Stable angina | 176 | 0 | 176 | 100.0% | 100.0% | 100.0% | 1 |
| Acute dystonic reactions | 230 | 0 | 230 | 100.0% | 100.0% | 100.0% | 1 |
| Acute laryngitis | 234 | 0 | 234 | 100.0% | 100.0% | 100.0% | 1 |

## Ten worst confusions, shipped rule

Top-1 errors by count among cases where a ranking was shown. "share" is the fraction of that
condition's ranked cases that ended up here.

| true condition | predicted instead | cases | share of that condition's ranked cases |
|---|---|---:|---:|
| Localized edema | SLE | 110 | 37.9% |
| Acute rhinosinusitis | Chronic rhinosinusitis | 86 | 63.7% |
| Acute otitis media | Viral pharyngitis | 78 | 31.1% |
| Viral pharyngitis | Acute laryngitis | 70 | 11.2% |
| Bronchiectasis | Acute COPD exacerbation / infection | 58 | 33.1% |
| Cluster headache | Viral pharyngitis | 52 | 24.5% |
| Bronchitis | Acute COPD exacerbation / infection | 48 | 17.4% |
| Acute otitis media | Acute laryngitis | 41 | 16.3% |
| Acute COPD exacerbation / infection | Bronchospasm / acute asthma exacerbation | 38 | 25.7% |
| Tuberculosis | Bronchiectasis | 25 | 16.2% |

The pattern is profiles that overlap almost completely: acute vs chronic rhinosinusitis (the
engine cannot use duration), acute otitis media vs viral pharyngitis, localised oedema vs
SLE, cluster headache vs viral pharyngitis, COPD exacerbation vs asthma exacerbation.

## What this does and does not say

- The records are synthetic patients from DDXPlus, not people. The app's profiles come from
  the same release, so this measures agreement with DDXPlus's generative model.
- 49 conditions is the ceiling of the app: DDXPlus has exactly 49 and the app holds all of
  them. Nothing here says anything about a condition outside the 49.
- The banner rule raises the end-to-end number to 78.4% by showing a
  ranking in cases the other rules withhold. It does not make the ranking better; the
  ranking is the same code with the same 88.7% top-1 among ranked
  cases. The safety argument for it rests on the banner-only table above, not on the number.
- The stop set and the banner list are a conservative local adaptation, not a triage
  protocol. They are incomplete by design and a "no" answer never means it is safe to wait.

## Appendix: two thin profiles

**Larygospasm never ranked.** Its whole DDXPlus profile is a single item, E_194
(high-pitched sound on inhaling). The engine required two confirmed matches, so a one-item
condition could never be listed at all - not a scoring problem, a floor that is
unreachable by construction. Capping the floor at the profile size fixes it: on the same
sample, larygospasm goes from 0.0% to
100.0% top-1 over its 57 ranked
cases, and the cost elsewhere is Epiglottitis 95.7% to 91.3%, Croup 100.0% to 96.4%. Overall among ranked cases, top-1
88.1% to 88.7% and top-3
96.1% to 96.8%. The headline tables above
include the fix; the before/after here is the isolated measurement, produced by
`analyse_profile_floor.py`, which implements both floors.

**Bronchiectasis at 58.9% over all its ranked cases,
64.8%
among the banner-only ones.** Its profile is four items -
cough, coughing blood, breathing difficulty, phlegm - and that is exactly Pneumonia's
profile too. Cough sits in 20 of the 49 profiles and breathing difficulty in 34, so any
record that also carries wheeze matches COPD's profile better, and wheeze is not in
bronchiectasis's profile. Its banner-only misses go to COPD (47) and asthma (9). There is
no engine fix here: the release gives bronchiectasis no item that distinguishes it from
pneumonia or COPD, so the ranking cannot separate them. That is a data limit, not a bug.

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

Raw per-case output: `results/per_case_full-record_{old,warn,singles}.csv` and
`results/per_case_interview_{old,warn,singles}.csv` (record index, true condition, binary
items present, whether a stop fired and on what, whether the banner showed, rank of the true
condition, top five predicted). Aggregates: `results/summary_*.json`,
`results/warnings.json`, `results/banner_accuracy.json`, `results/dart_check.json`. The Dart
engine's own per-case output is `results/per_case_dart_*.csv`; `results/sample_*.txt` holds
the record indices of each sample.
