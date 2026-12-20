# Could the knowledge base be materially bigger?

Research note, written 19 December 2026, re-measured and re-checked against the live sources
on 20 December 2026. Numbers marked *measured* were counted from the release files
themselves; the rest are cited with the page they come from. Update: the HPO release is now
used for a **search reference** inside the app (`lib/rare.dart`, asset `assets/rare_hpo.json`,
12,897 diseases and 11,703 terms). Nothing was built on Orphanet, OMIM, MedlinePlus, NHS,
SymCAT or Hetionet, and the common-symptom interview is unchanged.

## The short answer

Yes in raw size, no in usable shape. The only large, open, structured disease-to-finding
graph is the rare-disease one (HPO / Orphanet / OMIM): 12,897 diseases and 289,954
annotations, measured. It has no common conditions, its terms are clinical findings rather
than lay symptoms, and there is no case set of people presenting with symptoms to measure
accuracy against. The general sources (MedlinePlus, NHS) have breadth but only prose, no
structured links and no case set either. The one open graph with common conditions and real
edges (Hetionet) has 133 diseases and literature co-occurrence instead of curated links, and
no case set. So a bigger base is buildable, but it would be a different product with no
honest accuracy number, not an upgrade of this one.

## HPO + Orphanet / OMIM

Measured from HPO release `v2026-12-09` (`hp.obo`, `phenotype.hpoa`):

| | count |
|---|---:|
| phenotype terms, live | 19,999 |
| terms with a layperson synonym | 4,901 (24.5%) |
| diseases with annotations | 12,897 (8,495 OMIM, 4,355 ORPHA, 47 DECIPHER) |
| annotation rows | 289,954 |
| distinct terms actually used as annotations | 11,713 |
| annotations carrying a frequency value | 226,719 (78%) |
| phenotypes per disease | median 17, p10 4, p90 47, max 484 |
| diseases with 5 or fewer phenotypes | 2,091 |

Orphanet, July 2025 release, as published in JMIR Med Inform 2026;14:e84553: 9,784 active
clinical entities, of which 6,527 are disorders at the rare-disease definition, 1,084
subtypes, 2,173 groups; 72.2% genetic; 63.4% of disorders map to an OMIM phenotype.

OMIM entry statistics, updated 27 March 2026: 28,141 entries, of which 17,796 gene
descriptions, 7,116 phenotypes with known molecular basis, 1,494 with unknown basis and
1,735 with suspected Mendelian basis.

**Skew.** This is a rare-disease ontology. Searching the 12,897 disease names finds no
"common cold", no "type 2 diabetes", no "urinary tract infection" and no "anxiety";
"influenza" appears only as "Avian influenza"; "hypertension" appears only inside rare
syndromes. A lay user with a cough and a fever would be scored against metabolic and
malformation syndromes.

**Symptom links.** Strong in the sense of curated and specific (median 17 findings per
disease, frequency values on most rows). Weak for this app in two ways: the terms are
clinical findings ("Decreased circulating long-chain acylcarnitine concentration",
"Arachnodactyly"), and only a quarter of them carry a layperson synonym. The app's alias
matcher would need a real lay-to-HPO mapping, which is a separate curation project and a
language model problem, not a data download.

**Test set.** None. HPO annotates diseases, not patients. The usual evaluation trick is to
simulate patients from the same annotations, which is circular in exactly the way DDXPlus
already is. The one real case-level resource is Phenopacket Store v0.1.25: 8,207
phenopackets covering 521 Mendelian and chromosomal diseases, curated from 1,238
publications (Danis et al., HGG Advances 2025; counts as reported in Am J Hum Genet 2026).
That measures HPO-coded phenotypes to diagnosis in published rare-disease cases, not lay
symptoms to diagnosis, and publication bias makes it optimistic.

**What it would take.** Weeks to months: ingest HPO plus Orphanet, build the lay-term
mapping, add a prior (prevalence is not in the annotation file), and design an evaluation
that is not circular. Output would be a rare-disease differential tool for clinicians, with
a different UI and different safety rules.

## General sources

**MedlinePlus**: "over 1000 diseases, illnesses, health conditions and wellness issues"
(their own count). Symptoms sit in prose on each topic page. No structured symptom list, no
weights, no negatives, no case set.

**NHS Conditions A to Z**: 840 listed entries, 158 of them "see X" cross-references, so
about 682 actual condition pages. Same shape: prose, no structure, no case set.

Either one gives real breadth in common conditions, which HPO lacks. Building links means
reading and coding 700 to 1,000 pages by hand, roughly 7,000 to 10,000 symptom links, plus a
lay vocabulary. Then accuracy still cannot be measured: there is no labelled set of
symptom presentations, so the only number available would be another hand-written case
table like the 12 in BENCHMARK.md.

**Hetionet v1.0** is the other open graph that links diseases to symptoms, and the only one
whose disease set is mostly common conditions: 47,031 nodes and 2,250,197 edges over 11 node
types, including 3,357 `Disease - presents - Symptom` edges covering 133 diseases and 415
symptoms. The links were not curated by a clinician: they are MEDLINE co-occurrence
(Fisher's exact test, p<0.005) between MeSH disease and symptom topics, taken from
363,928 articles that mention both. So the breadth is real (133 diseases, 415 symptoms) and
the link quality is the weak part: no frequency, no negatives, no way to say a symptom is
absent, and the symptom vocabulary is clinical MeSH ("Dyspnea", "Asthenia"), not lay words.
No case set either. It is the cheapest way to get a common-condition graph, and it would
still give no accuracy number.

**SymCAT** is the one open graph with breadth and probabilities: 801 conditions, 474
symptoms, probability of each symptom given each condition, derived from US patient
records. The original site returned HTTP 503 when checked today, and what circulates is a
third-party scrape with unclear licensing, so it is not a safe dependency. No case set.

**Real records** (MIMIC-IV, eICU) are credentialed, carry ICD diagnoses and free-text
notes, and have no symptom checklist; using them means extracting symptoms with a model and
still having no lay-symptom labels.

## What this means for the app

The 49-condition base is not a limitation of effort, it is the only open base that comes
with a test set. Going bigger is possible in two directions and neither keeps the current
claim honest:

1. Rare-disease base (HPO + Orphanet + Phenopacket Store): big, curated, measurable on
   HPO-coded cases, but a different audience, no lay-symptom path, and no common conditions.
2. Common-condition base (MedlinePlus or NHS): right audience, no structure, and no way to
   measure accuracy at all.
3. Common-condition base with edges (Hetionet): 133 diseases and 415 symptoms with links
   mined from MEDLINE co-occurrence. Cheapest of the three to stand up, and the links are
   statistical, so they can be wrong in ways nothing in the data would reveal. No case set,
   so again no accuracy number.

If the goal is a bigger number of conditions on the same screen, the honest version is to
say the app covers 49 research conditions and to keep the accuracy claim scoped to them,
which is what docs/BENCHMARK-10K.md does.

## Sources

- HPO release v2026-12-09: https://github.com/obophenotype/human-phenotype-ontology/releases/tag/v2026-12-09
  (files `hp.obo`, `phenotype.hpoa`, counted 19 Dec 2026)
- HPO site: https://hpo.jax.org/
- Orphanet nomenclature, JMIR Med Inform 2026;14:e84553: https://medinform.jmir.org/2026/1/e84553
- OMIM entry statistics: https://www.omim.org/statistics/entry
- MedlinePlus health topics: https://medlineplus.gov/healthtopics.html
- NHS Conditions A to Z: https://www.nhs.uk/conditions/
- Phenopacket Store: https://monarch-initiative.github.io/phenopacket-store/ and
  Am J Hum Genet 2026;113:57-70: https://www.cell.com/ajhg/fulltext/S0002-9297(25)00472-0
- SymCAT data description (scrape): https://github.com/teliov/synthea-symcat-pipeline
- Hetionet: https://het.io/ ; edge counts from `describe/edges/metaedges.tsv` in
  https://github.com/hetio/hetionet ; Himmelstein et al., eLife 2017;6:e26726
  (https://elifesciences.org/articles/26726) for how the Disease-presents-Symptom edges were
  built

## What was re-checked on 20 December 2026

- HPO `v2026-12-09` re-downloaded and recounted: 19,999 live terms, 607 obsolete, 4,901 with
  a layperson synonym, 289,954 annotation rows over 12,897 diseases, 11,713 distinct terms
  used, 226,719 rows (78.2%) with a frequency value. Of the 12,897 diseases, 8,495 are OMIM,
  4,355 ORPHA and 47 DECIPHER ids with at least one row; the file header says 4,357 Orphanet
  entities, so two Orphanet entries carry no phenotype rows in this release.
- The app's own asset (`assets/rare_hpo.json`) holds 289,221 links, exactly the 289,954 rows
  minus the 733 rows with qualifier `NOT` (excluded phenotypes), so it is not missing data.
- OMIM entry statistics page: 28,141 entries, 17,796 gene descriptions, 7,116 phenotype
  descriptions with known molecular basis, 1,494 unknown, 1,735 suspected - as cited above.
- JMIR Med Inform 2026;14:e84553: 9,784 active entities, 6,527 disorders, 1,084 subtypes,
  2,173 groups, 4,715/6,527 (72.2%) genetic, 4,141/6,527 (63.4%) mapped to an OMIM phenotype.
- NHS Conditions A to Z: 840 list entries, 158 of them "see X" cross-references, so 682
  condition pages.
- MedlinePlus health topics: still "over 1000 diseases, illnesses, health conditions and
  wellness issues" in its own words.
- SymCAT: https://www.symcat.com/ still returns HTTP 503.
- DDXPlus: https://mila-iqia.github.io/ddxplus/ and https://doi.org/10.6084/m9.figshare.22687585.v2
