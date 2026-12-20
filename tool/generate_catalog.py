"""Generate the local Dart catalog from the bundled English research release."""
from pathlib import Path
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]

def load(name, checksum):
    content = (ROOT / 'data' / name).read_bytes()
    assert hashlib.md5(content).hexdigest() == checksum
    return json.loads(content)

conditions = load('release_conditions.json', 'a992eadcff3099dd72e1820fbd2115aa')
evidence = load('release_evidences.json', '0660962abe0bbf99e1fb77188c253597')
base_ids = {line.strip() for line in (ROOT / 'tool' / 'bilingual_base_ids.txt').read_text().splitlines() if line.strip()}
extra = {f'E_{number}': (en, ar, aliases, question) for number, en, ar, aliases, question in (line.split('\t') for line in (ROOT / 'tool' / 'additional_symptoms.tsv').read_text().splitlines())}
arabic = dict(line.split('\t') for line in (ROOT / 'tool' / 'condition_ar.tsv').read_text().splitlines())
ids = set().union(*(c['symptoms'] for c in conditions.values()))
assert len(conditions) == 49 and len(evidence) == 223 and len(ids) == 111
assert sum(len(c['symptoms']) for c in conditions.values()) == 605
assert set(extra).isdisjoint(base_ids) and set(extra) | base_ids == ids
assert all(evidence[id]['data_type'] == 'B' for id in base_ids)
assert all(len(row) == 4 and row[1] and row[3] for row in extra.values())
assert arabic.keys() == conditions.keys()

def dart(text):
    return json.dumps(text, ensure_ascii=False).replace('$', '\\$')

def copy(en, ar):
    return f'Copy({dart(en)}, {dart(ar)})'

out = ["// Generated from the local DDXPlus release; see tool/generate_catalog.py.\npart of 'catalog.dart';\n", 'const generatedSymptoms = <Symptom>[']
for k in sorted(extra, key=lambda v: int(v[2:])):
    en, ar, aliases, arabic_question = extra[k]
    upstream = evidence[k]
    question = copy(upstream['question_en'], arabic_question)
    terms = '|'.join(filter(None, (en, ar, aliases))) if upstream['data_type'] == 'B' else ''
    out.append(f'Symptom({dart(k)}, {copy(en, ar)}, {question}, {dart(terms)}, kind: {dart(upstream["data_type"])}),')
out += ['];', 'const conditions = <Condition>[']
for name, c in conditions.items():
    underlying = ', '.join(dart(k) for k in c['symptoms'])
    en = {'URTI':'Upper respiratory tract infection','Larygospasm':'Laryngospasm','GERD':'Gastroesophageal reflux','PSVT':'Paroxysmal supraventricular tachycardia','SLE':'Systemic lupus erythematosus','Allergic sinusitis':'Allergic sinusitis / nasal allergy pattern','Possible NSTEMI / STEMI':'Possible myocardial infarction (NSTEMI / STEMI)'}.get(name, name)
    out.append(f'Condition({dart(name)}, {copy(en, arabic[name])}, {{{underlying}}}),')
out += ['];', '']
(ROOT / 'lib' / 'catalog_data.dart').write_text('\n'.join(out))
print(f'{len(conditions)} conditions; {len(ids)} evidence entries; {sum(evidence[id]["data_type"] == "B" for id in ids)} binary; {sum(len(c["symptoms"]) for c in conditions.values())} links')
