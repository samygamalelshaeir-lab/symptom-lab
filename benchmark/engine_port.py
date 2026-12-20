"""Exact Python port of lib/engine.dart: ranking(), nextQuestion(), safety stop.

Transcribed rule for rule from the Dart source, not re-designed:
  weight(s) = 1 + ln((49 + 1) / (df(s) + 1))
  score(c)  = (sum w of yes-in-profile
               - 0.25 * sum w of yes-not-in-profile
               - 0.30 * sum w of no-in-profile)
              / sqrt(number of binary items in the profile)
  keep c iff (yes-in-profile) >= minimum and score > 0
  sort by score descending, ties by upstream condition name ascending
Only the 97 binary items count; categorical and multi-choice items are ignored,
exactly as in Dart.
"""
import math

from catalog_parse import load_catalog

SYMS, CONDS, BINARY = load_catalog()
BINARY_SET = set(BINARY)
COND_IDS = {name: set(ids) for name, ids in CONDS}
DF = {s: sum(1 for _, ids in CONDS if s in set(ids)) for s in BINARY}
W = {s: 1 + math.log((len(CONDS) + 1) / (DF[s] + 1)) for s in BINARY}

# --- Emergency layer, mirroring lib/engine.dart -------------------------
# Old rule (the app before this change): any one of 16 items stopped the app.
OLD_CONCERN_IDS = ['E_14', 'E_39', 'E_43', 'E_45', 'E_63', 'E_65', 'E_66', 'E_75',
                   'E_128', 'E_140', 'E_156', 'E_159', 'E_176', 'E_179', 'E_194', 'E_210']

# New rule: a single signal only warns; only a combination stops.
DANGER_SIGNAL_EVIDENCE = {
    'breathing': {'E_66', 'E_75', 'E_128', 'E_194'},
    'chest': {'E_14'},
    'sweat': {'E_50'},
    'nausea': {'E_148'},
    'fever': {'E_91'},
    'stiff-neck': {'E_192'},
    'rash': {'E_129'},
    'one-sided': {'E_156', 'E_176'},
    'speech': {'E_63'},
    'swallow': {'E_65'},
    'collapse': {'E_159', 'E_43'},
    'bleeding': {'E_45', 'E_210', 'E_140', 'E_179'},
    'faint': {'E_82', 'E_76'},
}

STOP_RULES = [
    ('heart-attack', [{'chest'}, {'sweat', 'nausea', 'breathing'}]),
    ('meningitis', [{'fever'}, {'stiff-neck'}, {'rash'}]),
    ('stroke', [{'one-sided'}, {'speech'}]),
    ('airway', [{'swallow'}, {'breathing'}]),
    ('collapse-breathing', [{'collapse'}, {'breathing'}]),
    ('bleeding-faint', [{'bleeding'}, {'faint'}]),
]

# Single findings that carry the unmissable banner. The app ships this: the
# interview continues and the ranking is shown under the banner.
WARNING_SIGNAL_IDS = {'breathing', 'bleeding', 'collapse', 'one-sided', 'speech',
                      'chest', 'swallow'}

# The rejected variant, kept so its numbers stay reproducible: these five stop
# the interview on their own.
SINGLE_STOP = {'breathing', 'bleeding', 'collapse', 'one-sided', 'speech'}


def scores(answers, minimum=2):
    """answers maps evidence id -> 'yes' | 'no' | 'unsure'. Missing = unsure."""
    out = []
    for name, ids in CONDS:
        profile = COND_IDS[name]
        positive, extra, denied = [], [], []
        for s in BINARY:
            a = answers.get(s)
            in_profile = s in profile
            if a == 'yes':
                (positive if in_profile else extra).append(s)
            elif in_profile and a == 'no':
                denied.append(s)
        profile_binary = sum(1 for s in profile if s in BINARY_SET)
        if profile_binary == 0:
            continue
        # The match floor is capped at the profile size, so a condition whose
        # whole profile is one item (Larygospasm, E_194) can still be listed.
        if len(positive) < min(minimum, profile_binary):
            continue
        total = (sum(W[s] for s in positive)
                 - 0.25 * sum(W[s] for s in extra)
                 - 0.30 * sum(W[s] for s in denied))
        denom = math.sqrt(profile_binary)
        score = total / denom
        if score > 0:
            out.append({'condition': name, 'score': score, 'positive': len(positive),
                        'extra': len(extra), 'denied': len(denied)})
    out.sort(key=lambda m: (-m['score'], m['condition']))
    return out


def ranking(answers):
    return scores(answers, minimum=2)


def next_question(answers):
    if 'E_91' not in answers:
        return 'E_91'
    cands = scores(answers, minimum=1)[:4]
    if not cands:
        return None
    best, best_value = None, 0.0
    for s in BINARY:
        if s in answers:
            continue
        seen = sum(1 for c in cands if s in COND_IDS[c['condition']])
        if seen == 0:
            continue
        overlap = seen / len(cands)
        value = W[s] * (overlap * (1 - overlap) + 0.06 * overlap)
        if value > best_value:
            best_value, best = value, s
    return best


def reported_concern_old(answers):
    """The app's rule before this change: any single concern item stopped it."""
    for s in OLD_CONCERN_IDS:
        if answers.get(s) == 'yes':
            return s
    return None


def danger_signals(answers, reported=()):
    found = set(reported)
    for signal, ids in DANGER_SIGNAL_EVIDENCE.items():
        if any(answers.get(i) == 'yes' for i in ids):
            found.add(signal)
    return found


def stop_rule(answers, reported=()):
    """First rule whose signals are all present, or None."""
    signals = danger_signals(answers, reported)
    for rule_id, requires in STOP_RULES:
        if all(step & signals for step in requires):
            return rule_id
    return None


def stop_decision(answers, reported=()):
    """Shipped rule: only a combination stops the interview."""
    return stop_rule(answers, reported)


def stop_decision_singles(answers, reported=()):
    """Rejected variant: the five single findings stop on their own."""
    signals = danger_signals(answers, reported)
    for signal in ['breathing', 'bleeding', 'collapse', 'one-sided', 'speech']:
        if signal in signals:
            return signal
    return stop_rule(answers, reported)


def has_warning(answers, reported=()):
    if reported:
        return True
    return bool(danger_signals(answers) & WARNING_SIGNAL_IDS)
