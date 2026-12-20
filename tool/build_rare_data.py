"""Build assets/rare_hpo.json for the rare-disease search mode.

Inputs (download once, see tool/README-rare-data.md):
  hp.obo               HPO release v2026-12-09  (labels, layperson synonyms)
  phenotype.hpoa       HPO release v2026-12-09  (disease -> phenotype annotations)
  hp-ar.babelon.tsv    official HPO Arabic labels (hpo-translations, babelon/)

Output: a compact JSON search index. Terms are the phenotype terms that at least
one disease is annotated with; diseases are every annotated disease; links carry a
frequency code per pair.

Frequency codes: 0 not given, 101 obligate, 102 very frequent (80-99%),
103 frequent (30-79%), 104 occasional (5-29%), 105 very rare (1-4%),
otherwise a percentage 1-100.

Run: python3 tool/build_rare_data.py /path/to/hp.obo /path/to/phenotype.hpoa /path/to/hp-ar.tsv
"""
import csv
import json
import pathlib
import sys

HPO_RELEASE = 'v2026-12-09'
CLASSES = {'HP:0040280': 101, 'HP:0040281': 102, 'HP:0040282': 103,
           'HP:0040283': 104, 'HP:0040284': 105}


def parse_obo(path):
    """id -> (label, [layperson synonyms]) for live terms."""
    terms, cur, obsolete = {}, None, False
    for line in open(path, encoding='utf-8'):
        line = line.rstrip('\n')
        if line == '[Term]':
            cur, obsolete = None, False
        elif line.startswith('id: HP:'):
            cur = line[4:].strip()
        elif line.startswith('name: ') and cur:
            terms.setdefault(cur, {'label': line[6:].strip(), 'lay': []})['label'] = line[6:].strip()
        elif line.startswith('synonym: ') and cur:
            if 'layperson' in line.lower():
                start = line.find('"')
                end = line.find('"', start + 1)
                if start >= 0 and end > start:
                    lay = line[start + 1:end].strip()
                    if lay:
                        terms[cur]['lay'].append(lay)
        elif line.startswith('is_obsolete: true'):
            obsolete = True
        elif line.strip() == '' and cur:
            if obsolete:
                terms.pop(cur, None)
            cur, obsolete = None, False
    return terms


def freq_code(raw):
    raw = (raw or '').strip()
    if not raw or raw == '-':
        return 0
    if raw in CLASSES:
        return CLASSES[raw]
    if raw.endswith('%'):
        try:
            return max(1, min(100, round(float(raw[:-1]))))
        except ValueError:
            return 0
    if '/' in raw:
        num, den = raw.split('/', 1)
        try:
            num, den = float(num), float(den)
            if den > 0:
                return max(1, min(100, round(100 * num / den)))
        except ValueError:
            return 0
    return 0


def main(obo, hpoa, arabic):
    terms = parse_obo(obo)
    ar = {}
    with open(arabic, encoding='utf-8') as f:
        for row in csv.DictReader(f, delimiter='\t'):
            if row['predicate_id'] == 'rdfs:label' and row['translation_value'].strip():
                ar[row['subject_id']] = row['translation_value'].strip()

    disease_ids, disease_names, links = [], {}, {}
    with open(hpoa, encoding='utf-8') as f:
        for line in f:
            if line.startswith('#') or line.startswith('database_id'):
                continue
            p = line.rstrip('\n').split('\t')
            if len(p) < 8:
                continue
            dis, name, qual, hpo, freq = p[0], p[1], p[2], p[3], p[7]
            if qual == 'NOT' or hpo not in terms:
                continue
            if dis not in disease_names:
                disease_names[dis] = name
                disease_ids.append(dis)
            links.setdefault(hpo, []).append((dis, freq_code(freq)))

    idx = {d: i for i, d in enumerate(disease_ids)}
    out = {
        'meta': {
            'hpo_release': HPO_RELEASE,
            'annotations': sum(len(v) for v in links.values()),
            'diseases': len(disease_ids),
            'terms': len(links),
            'arabic_labels': sum(1 for t in links if t in ar),
            'lay_terms': sum(1 for t in links if terms[t]['lay']),
            'source': 'HPO phenotype.hpoa + hp.obo + official Arabic labels (hpo-translations)',
        },
        'terms': [
            {'id': t,
             'en': terms[t]['label'],
             'ar': ar.get(t, ''),
             'lay': terms[t]['lay']}
            for t in sorted(links, key=lambda x: terms[x]['label'].lower())
        ],
        'diseases': [{'id': d, 'name': disease_names[d]} for d in disease_ids],
        'links': {t: [[idx[d], c] for d, c in v] for t, v in links.items()},
    }
    dest = pathlib.Path(__file__).resolve().parents[1] / 'assets' / 'rare_hpo.json'
    dest.write_text(json.dumps(out, ensure_ascii=False, separators=(',', ':')))
    print(f"{out['meta']}")
    print(f"wrote {dest} {dest.stat().st_size/1e6:.1f} MB")


if __name__ == '__main__':
    main(*sys.argv[1:4])
