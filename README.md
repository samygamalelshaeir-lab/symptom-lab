# Symptom Lab

A small bilingual (Arabic / English) web app that takes a list of symptoms and ranks the conditions in a research dataset by how well they match. Built with Flutter, runs entirely in the browser, no backend, no accounts, nothing leaves the device.

**Live demo: https://samygamalelshaeir-lab.github.io/symptom-lab/**

![Symptom Lab on the live site: a case typed in, ranked patterns below](screenshot.png)

> **This ranks possibilities. It is not a diagnosis and not medical advice.** A result is a similarity match against a research dataset, not a judgement about a person. It cannot rule a condition in or out, its safety rules are examples rather than triage, and it should never be used to choose treatment or to delay care. If something looks like an emergency, call emergency services (Egypt: 123).

## What it does

1. You type symptoms in Arabic or English, or tap the demo case. Words you type surface as suggestions in a checklist; nothing is ticked for you.
2. Six safety questions come first. A single danger finding raises a red, non-dismissible banner and the interview continues. A combination that is an emergency together, or a severity of "severe", stops the interview outright: no ranking, no medicine information.
3. You confirm symptoms on a 97-item yes/no checklist, answer four context questions, and get up to five follow-up questions chosen from your answers. Four of those follow-up questions are worded from NHS pages (fever, sore throat, nasal discharge, exhaustion) and show the page they came from under the question; any item without a page that actually separates the answers stays a plain yes/no.
4. The result is a ranked list, each with the symptoms that matched, the ones you denied, and the ones still unknown.
5. A separate rare-disease screen searches 12,897 HPO-annotated conditions by phenotype term. It is a search reference with no accuracy figure, and it is deliberately kept apart from the ranking mode.

The interface is Arabic-first with a full English switch, right-to-left layout, and a bundled Noto Sans Arabic font.

## How it works

Scoring is a transparent heuristic, not a model. For each condition, over the 97 binary items:

```
score = ( Σ weight of confirmed items in the profile
        − 0.25 × Σ weight of confirmed items not in the profile
        − 0.30 × Σ weight of denied items in the profile ) / √(binary items in the profile)

weight(item) = 1 + ln(50 / (conditions containing the item + 1))
```

A condition is listed only if it has at least two confirmed matches (or the whole profile, when a profile has one item) and a positive score. Ties sort by the dataset's condition label. Unknown answers are not treated as denials. The point of the weighting is that common symptoms count for little and distinctive ones count for a lot.

The safety layer is a small rule set over named findings: chest pain with sweating, nausea or breathing trouble; fever with a stiff neck and a rash; one-sided weakness with trouble speaking; trouble swallowing with breathing trouble; loss of awareness with breathing trouble; bleeding with faintness. These are conservative examples, not a triage protocol, and a "no" never means it is safe to wait.

## The 10,000-case benchmark

Every one of the 97 binary items was answered from 10,000 randomly sampled DDXPlus test records (seed 42), and the app's own ranking code was asked for its top predictions.

| | all 10,000 cases | the 8,838 cases that show a ranking |
|---|---:|---:|
| true condition ranked first | **78.4%** | **88.7%** |
| in the top three | 85.5% | 96.8% |
| in the top five | 87.1% | 98.6% |

- The safety stop fired on 1,162 cases (11.6%), by design.
- 120 cases returned no condition at all.
- A run that mirrors the real interview (checklist plus at most five follow-ups) gives 77.3% over all cases and 87.5% over ranked ones.
- A balanced sample (up to 200 records per condition, 9,536 records) gives 80.0% and 88.2%.

**What these numbers are not.** The records are synthetic patients sampled from a Bayesian network, not people. The app's knowledge base comes from the same DDXPlus release, so this measures agreement with DDXPlus's generative model, not clinical accuracy. **The app holds 49 conditions, and DDXPlus has exactly 49, so 49 is the whole dataset and the ceiling of the app**: nothing here says anything about a condition outside it. No number here is evidence of diagnostic performance on a person.

The full tables, per-condition accuracy, the ten worst confusions, the profile-size floor and the two thin profiles (laryngospasm, bronchiectasis) are in [BENCHMARK-10K.md](documentation/BENCHMARK-10K.md). The 12 authored walk-through cases are in [BENCHMARK.md](documentation/BENCHMARK.md). Raw per-case output is under `benchmark/results/`.

## Run it

Needs Flutter 3.50.3 / Dart 3.14.3 or a compatible SDK.

```sh
flutter pub get
flutter run -d chrome          # or: flutter build web --no-web-resources-cdn
flutter analyze
flutter test
```

The bundled `data/` JSON files are the DDXPlus source, included so the catalog can be audited and regenerated; the app does not load them at runtime. To regenerate the Dart catalog from them: `python3 tool/generate_catalog.py && dart format lib/catalog_data.dart`.

`assets/rare_hpo.json` is the exception. The file in this repository is an empty placeholder, because the real one is 5.7 MB. `python3 tool/build_rare_data.py` builds it from the HPO release, and the three input files with their download links are in `tool/README-rare-data.md`. The built app under `docs/` already carries the real file, so the live demo works; clone the repo and the rare-disease screen will tell you the data did not load until you build it.

The benchmark harness in `benchmark/` is Python 3 and needs the DDXPlus test split downloaded from Figshare; `benchmark/README.md` has the commands.

`docs/` is the built web app that GitHub Pages serves. It is build output, not source. It was built with:

```sh
flutter build web --no-web-resources-cdn --base-href /symptom-lab/
```

The base path matters: served from a project page, an app built with the default `/` base loads nothing and shows a blank screen. `docs/flutter_bootstrap.js` also pins `canvasKitVariant: "full"`, because the Chromium CanvasKit build in this snapshot is truncated; a clean rebuild can drop that pin once `docs/canvaskit/chromium/canvaskit.wasm` is a real file again.

## Data, sources and licence

- **DDXPlus** by Arsene Fansi Tchango, Rishab Goel, Zhi Wen, Julien Martel and Joumana Ghosn, NeurIPS 2022. [Repository](https://github.com/mila-iqia/ddxplus) · [dataset release](https://doi.org/10.6084/m9.figshare.22687585.v2) · [paper](https://proceedings.neurips.cc/paper_files/paper/2022/file/cae73a974390c0edd95ae7aeae09139c-Paper-Datasets_and_Benchmarks.pdf). Licensed **CC BY 4.0**, which is why this project carries the attribution above. The two files in `data/` match the release checksums. What this project adds: Arabic labels, shortened English labels, exact text aliases, the scoring function above, and the safety rules. None of that implies endorsement by the DDXPlus authors, and none of it is clinically validated.
- **HPO** for the rare-disease screen: 12,897 conditions, 11,703 phenotype terms, 289,221 annotations, with official Arabic translations where they exist.
- Safety wording follows NHS patient pages (heart attack, stroke, anaphylaxis, meningitis, first aid, seizures, vomiting and coughing blood) and the Egypt ambulance number from UK Foreign Travel Advice. It is a local adaptation, not an NHS decision tool.
- The Noto Sans Arabic font ships under its own licence, `assets/FONT-LICENSE.txt`.

## Known limits

- The engine cannot use how long symptoms have lasted, so acute and chronic forms of the same thing look identical to it (acute rhinosinusitis is first only 34.8% of the time because of this).
- A condition whose profile is one item can only be listed because the match floor is capped at the profile size; before that fix it could never appear.
- Bronchiectasis shares its whole four-item profile with pneumonia and has nothing that separates it; the ranking cannot fix a data limit.
- Free-text matching is exact-alias matching, not language understanding: unusual phrasing or a negation can be missed. The checklist is the source of truth, which is why nothing is ticked automatically.
- Only the web target was verified by hand. The Android scaffolding is not in this repo.

## Built with

Flutter and Dart for the app; Python 3 for the catalog generator and the benchmark harness. No analytics, no tracking, no network calls at runtime.
