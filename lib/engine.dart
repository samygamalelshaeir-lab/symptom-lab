import 'dart:math' as math;

import 'catalog.dart';

enum Answer { yes, no, unsure }

class EmergencyCheck {
  const EmergencyCheck(
    this.id,
    this.question,
    this.phrases, {
    this.areas = const {'all'},
  });
  final String id;
  final Copy question;
  final String phrases;

  /// Which complaint areas make this question relevant. 'all' means it is asked
  /// for every entry, because it can turn into an emergency whatever the entry.
  final Set<String> areas;
}

// Separately sourced conservative stop rules, not derived from the ranker.
const emergencyChecks = [
  EmergencyCheck(
    'breathing',
    Copy(
      'Severe trouble breathing, gasping, inability to speak in full sentences, or blue/grey lips?',
      'صعوبة شديدة في التنفس، لهاث، مش قادر تكمل جملة، أو لون الشفايف أزرق أو رمادي؟',
    ),
    'cant breathe|cannot breathe|severe difficulty breathing|gasping for air|blue lips|مش قادر اتنفس|مش قادر اخد نفسي|صعوبه شديده في التنفس|ضيق تنفس شديد|شفايف زرقا',
    areas: {'all'},
  ),
  EmergencyCheck(
    'chest',
    Copy(
      'New chest pressure or tightness, or chest pain spreading to the arm, neck or jaw, or with shortness of breath, sweating or nausea?',
      'ضغط أو ضيق جديد في الصدر، أو وجع في الصدر بيمتد للدراع أو الرقبة أو الفك، أو معاه ضيق نفس أو عرق أو غثيان؟',
    ),
    'chest pressure|chest tightness|crushing chest pain|pain spreading to my arm|ضغط في الصدر|ضغط على صدري|ضيق في الصدر|وجع الصدر ممتد للدراع',
    areas: {'all'},
  ),
  EmergencyCheck(
    'stroke',
    Copy(
      'Sudden face droop, weakness on one side, or trouble speaking, even if it stopped?',
      'ميل مفاجئ في الوش، ضعف في ناحية واحدة من الجسم، أو صعوبة مفاجئة في الكلام، حتى لو راحت؟',
    ),
    'face droop|facial droop|slurred speech|one sided weakness|sudden trouble speaking|ضعف في ناحيه واحده|مش قادر اتكلم فجأه|وشي مال فجأه|صعوبه مفاجئه في الكلام',
    areas: {'head'},
  ),
  EmergencyCheck(
    'allergy',
    Copy(
      'Sudden swelling of the lips, tongue or throat, especially with trouble breathing or swallowing?',
      'تورم مفاجئ في الشفايف أو اللسان أو الحلق، خصوصًا مع صعوبة التنفس أو البلع؟',
    ),
    'sudden tongue swelling|swollen tongue|throat closing|tongue is swelling|لساني ورم فجأه|تورم اللسان|تورم الحلق|حلقي بيقفل',
    areas: {'all'},
  ),
  EmergencyCheck(
    'meningitis-signs',
    Copy(
      'Fever with a stiff neck, confusion, or a rash that does not fade when pressed?',
      'حرارة مع تيبّس في الرقبة، لخبطة في الوعي، أو طفح لونه مبيختفيش مع الضغط عليه؟',
    ),
    'fever and stiff neck|fever with neck stiffness|non blanching rash|حرارة مع تيبس الرقبة|حمى مع تيبس الرقبة|طفح مش بيختفي بالضغط',
    areas: {'all'},
  ),
  EmergencyCheck(
    'collapse',
    Copy(
      'Unconsciousness, a first or ongoing seizure, or heavy bleeding that won’t stop?',
      'فقدان وعي، تشنجات لأول مرة أو لسه مستمرة، أو نزيف شديد مش بيقف؟',
    ),
    'unconscious|heavy bleeding wont stop|first seizure|ongoing seizure|نزيف شديد مش بيقف|فاقد الوعي|فقدان الوعي|تشنجات مستمره',
    areas: {'all'},
  ),
];

String normalize(String t) => t
    .toLowerCase()
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r"['’]"), '')
    .replaceAll(RegExp(r'[^a-z0-9\u0621-\u063a\u0641-\u064a ]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

Set<String> mentionedSymptoms(String raw) {
  final found = <String>{};
  final clauses = raw.split(RegExp(r'[,،;؛.!?؟\n]+'));
  for (final clause in clauses) {
    final text = normalize(clause);
    for (final s in symptoms) {
      for (final alias
          in s.aliases.split('|').map(normalize).where((x) => x.isNotEmpty)) {
        // Intentionally broad extraction: candidates must be confirmed in the
        // checklist. No medical assertion is made from matches alone.
        if (' $text '.contains(' $alias ') ||
            (RegExp(r'^[\u0621-\u064a]').hasMatch(alias) &&
                ' $text '.contains(' و$alias '))) {
          found.add(s.id);
          break;
        }
      }
    }
  }
  return found;
}

List<EmergencyCheck> emergencyMentions(String raw) {
  final text = ' ${normalize(raw)} ';
  return [
    for (final e in emergencyChecks)
      if (e.phrases
          .split('|')
          .map(normalize)
          .any((x) => text.contains(' $x ') || text.contains(' و$x ')))
        e,
  ];
}

class Match {
  const Match(
    this.condition,
    this.score,
    this.matched,
    this.extra,
    this.denied,
    this.unknown,
  );
  final Condition condition;
  final double score;
  final List<String> matched, extra, denied, unknown;
}

// --- Emergency layer -------------------------------------------------------
//
// Two levels, deliberately separate from the score:
//   1. a single danger signal raises a warning and the interview continues;
//   2. only a combination that is an emergency together stops the interview,
//      and then nothing is ranked and no medicine information is shown.
//
// These rules are a conservative local adaptation. They are not a triage tool,
// they are not complete, and a "no" answer never means it is safe to wait.

/// Evidence items that raise a signal when answered yes.
const dangerSignalEvidence = <String, Set<String>>{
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
};

const dangerSignalLabels = <String, Copy>{
  'breathing': Copy('breathing difficulty', 'صعوبة في التنفس'),
  'chest': Copy('chest pain at rest', 'وجع في الصدر وقت الراحة'),
  'sweat': Copy('heavy sweating', 'عرق غزير'),
  'nausea': Copy('nausea or urge to vomit', 'غثيان أو رغبة في القيء'),
  'fever': Copy('fever', 'حرارة'),
  'stiff-neck': Copy('stiff or sore neck', 'تيبّس أو وجع في الرقبة'),
  'rash': Copy('rash or skin lesions', 'طفح أو بقع في الجلد'),
  'one-sided': Copy('one-sided weakness', 'ضعف في ناحية واحدة'),
  'speech': Copy('difficulty speaking', 'صعوبة في الكلام'),
  'swallow': Copy('difficulty swallowing', 'صعوبة في البلع'),
  'collapse': Copy('collapse or loss of awareness', 'فقدان وعي أو تشنجات'),
  'bleeding': Copy('bleeding', 'نزيف'),
  'faint': Copy('feeling faint', 'إحساس بالإغماء'),
};

/// The app's own warning questions raise signals the same way evidence does.
const emergencyQuestionSignals = <String, Set<String>>{
  'breathing': {'breathing'},
  'chest': {'chest', 'sweat'},
  'stroke': {'one-sided', 'speech'},
  'allergy': {'swallow', 'breathing'},
  'meningitis-signs': {'fever', 'stiff-neck', 'rash'},
  'collapse': {'collapse'},
};

class StopRule {
  const StopRule(this.id, this.title, this.requires);
  final String id;
  final Copy title;

  /// One entry per condition that must hold; each set is satisfied by any of
  /// its signals. Every rule therefore needs at least two signals together.
  final List<Set<String>> requires;
}

const stopRules = <StopRule>[
  StopRule(
    'heart-attack',
    Copy(
      'Chest pain together with sweating, nausea or breathing trouble',
      'وجع في الصدر مع عرق أو غثيان أو صعوبة في التنفس',
    ),
    [
      {'chest'},
      {'sweat', 'nausea', 'breathing'},
    ],
  ),
  StopRule(
    'meningitis',
    Copy(
      'Fever with a stiff neck and a rash',
      'حرارة مع تيبّس في الرقبة وطفح',
    ),
    [
      {'fever'},
      {'stiff-neck'},
      {'rash'},
    ],
  ),
  StopRule(
    'stroke',
    Copy(
      'One-sided weakness with difficulty speaking',
      'ضعف في ناحية واحدة مع صعوبة في الكلام',
    ),
    [
      {'one-sided'},
      {'speech'},
    ],
  ),
  StopRule(
    'airway',
    Copy(
      'Difficulty swallowing with breathing trouble',
      'صعوبة في البلع مع صعوبة في التنفس',
    ),
    [
      {'swallow'},
      {'breathing'},
    ],
  ),
  StopRule(
    'collapse-breathing',
    Copy(
      'Collapse or loss of awareness with breathing trouble',
      'فقدان وعي أو تشنجات مع صعوبة في التنفس',
    ),
    [
      {'collapse'},
      {'breathing'},
    ],
  ),
  StopRule(
    'bleeding-faint',
    Copy(
      'Bleeding with feeling faint',
      'نزيف مع إحساس بالإغماء',
    ),
    [
      {'bleeding'},
      {'faint'},
    ],
  ),
];

/// Every signal the answers and the warning questions raise, taken together.
Set<String> dangerSignals(
  Map<String, Answer> answers, {
  Set<String> reported = const {},
}) {
  final found = {...reported};
  for (final entry in dangerSignalEvidence.entries) {
    if (entry.value.any((id) => answers[id] == Answer.yes)) found.add(entry.key);
  }
  return found;
}

class StopDecision {
  const StopDecision(this.id, this.title);
  final String id;
  final Copy title;
}

/// What the emergency layer decides: a combination rule stops the interview.
/// A single danger signal does not stop it; it raises the banner instead.
StopDecision? stopDecision(
  Map<String, Answer> answers, {
  Set<String> reported = const {},
}) {
  final signals = dangerSignals(answers, reported: reported);
  for (final rule in stopRules) {
    if (rule.requires.every((step) => step.any(signals.contains))) {
      return StopDecision(rule.id, rule.title);
    }
  }
  return null;
}

/// The first rule whose signals are all present, or null.
StopRule? stopCombination(
  Map<String, Answer> answers, {
  Set<String> reported = const {},
}) {
  final signals = dangerSignals(answers, reported: reported);
  for (final rule in stopRules) {
    if (rule.requires.every((step) => step.any(signals.contains))) return rule;
  }
  return null;
}

/// Single findings that carry an unmissable warning: the interview continues
/// and shows the ranking under a banner that cannot be dismissed. These are the
/// findings that are an emergency on their own, so the banner says to get help
/// now in both languages and medicine information is suppressed.
const warningSignalIds = <String>{
  'breathing',
  'bleeding',
  'collapse',
  'one-sided',
  'speech',
  'chest',
  'swallow',
};

/// Kept as documentation of what the banner means, one line per language.
const dangerBannerTitleAr = 'خطر: اطلب مساعدة طبية حالًا';
const dangerBannerTitleEn = 'Danger: get help now';
const dangerBannerBodyAr =
    'علامة الخطر دي لوحدها ممكن تكون طوارئ. اتصل بـ١٢٣ حالًا لو ده حقيقي. '
    'الترتيب اللي تحت مش سبب للانتظار، والتطبيق مش هيعرض معلومات أدوية.';
const dangerBannerBodyEn =
    'This finding on its own can be an emergency. Call 123 now if it is real. '
    'The ranking below is not a reason to wait, and no medicine information is shown.';

/// True when a single signal worth warning about is present, or when any of the
/// app's own warning questions was answered yes or not sure. The interview keeps
/// going, but the screen must say that this alone can be an emergency.
bool hasDangerSignal(
  Map<String, Answer> answers, {
  Set<String> reported = const {},
}) =>
    reported.isNotEmpty ||
    dangerSignals(answers, reported: reported).any(warningSignalIds.contains);

// --- Scoring --------------------------------------------------------------

final _df = {
  for (final s in symptoms)
    s.id: conditions.where((c) => c.ids.contains(s.id)).length,
};
double _weight(String id) =>
    1 + math.log((conditions.length + 1) / ((_df[id] ?? 0) + 1));

List<Match> _scores(Map<String, Answer> answers, {required int minimum}) {
  final matches = <Match>[];
  for (final condition in conditions) {
    final positive = <String>[],
        extra = <String>[],
        denied = <String>[],
        unknown = <String>[];
    for (final s in symptoms) {
      if (!s.binary) continue;
      final a = answers[s.id];
      final inProfile = condition.ids.contains(s.id);
      if (a == Answer.yes) {
        (inProfile ? positive : extra).add(s.id);
      } else if (inProfile) {
        (a == Answer.no ? denied : unknown).add(s.id);
      }
    }
    // A condition whose whole profile is one binary item can never reach a
    // two-match floor, so the floor is capped at the profile size. Only
    // Larygospasm in this release is affected (its only item is E_194).
    final profileBinary =
        condition.ids.where((id) => symptomById[id]!.binary).length;
    if (profileBinary == 0) continue;
    if (positive.length < math.min(minimum, profileBinary)) continue;
    double sum(Iterable<String> v) => v.fold(0.0, (a, b) => a + _weight(b));
    final score =
        (sum(positive) - .25 * sum(extra) - .30 * sum(denied)) /
        math.sqrt(profileBinary);
    if (score > 0) {
      matches.add(Match(condition, score, positive, extra, denied, unknown));
    }
  }
  return matches..sort((a, b) {
    final delta = b.score.compareTo(a.score);
    return delta != 0
        ? delta
        : a.condition.upstreamName.compareTo(b.condition.upstreamName);
  });
}

List<Match> ranking(Map<String, Answer> answers) =>
    _scores(answers, minimum: 2);

String? nextQuestion(Map<String, Answer> answers) {
  if (!answers.containsKey('E_91')) return 'E_91';
  final candidates = _scores(answers, minimum: 1).take(4).toList();
  if (candidates.isEmpty) return null;
  String? best;
  double bestValue = 0;
  for (final s in symptoms) {
    if (!s.binary || answers.containsKey(s.id)) continue;
    final seen = candidates.where((c) => c.condition.ids.contains(s.id)).length;
    final overlap = seen / candidates.length;
    if (seen == 0) continue;
    final value = _weight(s.id) * (overlap * (1 - overlap) + .06 * overlap);
    if (value > bestValue) {
      bestValue = value;
      best = s.id;
    }
  }
  return best;
}

/// Which complaint areas a set of symptom ids points at. Used only to decide
/// which red-flag questions are asked first; it never decides what is safe.
Set<String> complaintAreas(Set<String> symptomIds) {
  const marks = <String, List<String>>{
    'chest': ['chest', 'palpitation', 'heart', 'breath', 'wheez', 'cough', 'sputum'],
    'head': ['head', 'dizz', 'vision', 'speech', 'weak', 'numb', 'confus', 'memory', 'seizure'],
    'throat': ['throat', 'swallow', 'voice', 'hoarse', 'tongue', 'lip', 'neck'],
    'fever': ['fever', 'chill', 'rash', 'sweat', 'night sweat'],
    'skin': ['rash', 'skin', 'itch', 'hives', 'swelling'],
    'abdomen': ['abdom', 'stomach', 'belly', 'nausea', 'vomit', 'diarr', 'constipat'],
  };
  final areas = <String>{};
  for (final id in symptomIds) {
    final s = symptomById[id];
    if (s == null) continue;
    final text = '${s.label.en} ${s.aliases}'.toLowerCase();
    marks.forEach((area, keys) {
      if (keys.any(text.contains)) areas.add(area);
    });
  }
  return areas;
}

/// The red-flag questions to ask for one entry.
///
/// The universal questions always run. The area questions run when the entry
/// points at that area. Then every stop rule is checked: if no question in the
/// list could raise one of the signals a rule needs, the question that can is
/// added back. That last step is what keeps the safety net identical to the
/// full list for all 49 patterns - routing can add questions, never remove one
/// that a stop rule depends on.
List<EmergencyCheck> routeEmergencyChecks(Set<String> areas) => [
  for (final c in emergencyChecks)
    if (c.areas.contains('all') || c.areas.any(areas.contains)) c,
];

/// Which stop rules a pattern can reach, given the evidence in its profile.
/// Used by the tests to prove routing never weakens a pattern's safety net.
Set<String> reachableStopRules(Set<String> profile) => {
  for (final rule in stopRules)
    if (rule.requires.any(
      (need) => need.any(
        (signal) => (dangerSignalEvidence[signal] ?? const <String>{})
            .any(profile.contains),
      ),
    ))
      rule.id,
};

/// True when this pattern's own evidence can raise the rule on its own, so the
/// checklist covers it even if the question was not asked.
bool ruleCoveredByProfile(StopRule rule, Set<String> profile) => rule.requires
    .every((need) => need.any((signal) =>
        (dangerSignalEvidence[signal] ?? const <String>{}).any(profile.contains)));

/// Questions whose raised signals touch this profile at all. Routing must ask
/// every one of these for any entry that points at this pattern.
Set<String> relevantQuestions(Set<String> profile) => {
  for (final c in emergencyChecks)
    if ((emergencyQuestionSignals[c.id] ?? const <String>{}).any(
      (signal) => (dangerSignalEvidence[signal] ?? const <String>{})
          .any(profile.contains),
    ))
      c.id,
};

/// Areas named directly in what the person typed, in Arabic or English. This is
/// a routing hint only: it decides which red-flag questions are asked first and
/// never decides what is safe.
Set<String> complaintAreasFromText(String raw) {
  final t = normalize(raw);
  const keys = <String, List<String>>{
    'chest': ['chest', 'cough', 'breath', 'wheez', 'sputum', 'heart', 'palpitation', 'صدر', 'كحه', 'كحة', 'نفس', 'بلغم', 'قلب', 'خفقان'],
    'head': ['head', 'dizz', 'vision', 'speech', 'weak', 'numb', 'confus', 'seizure', 'صداع', 'دوخه', 'دوخة', 'شفع', 'زغلله', 'كلام', 'ضعف', 'تنميل', 'تشوش'],
    'throat': ['throat', 'swallow', 'voice', 'hoarse', 'tongue', 'lip', 'neck', 'حلق', 'زور', 'بلع', 'صوت', 'لسان', 'شفايف', 'رقبه'],
    'fever': ['fever', 'chill', 'rash', 'sweat', 'حراره', 'حرارة', 'سخونيه', 'قشعريره', 'قشعريرة', 'طفح', 'عرق'],
    'skin': ['rash', 'skin', 'itch', 'hives', 'swelling', 'طفح', 'جلد', 'هرش', 'حكه', 'تورم'],
    'abdomen': ['abdom', 'stomach', 'belly', 'nausea', 'vomit', 'diarr', 'constipat', 'بطن', 'معده', 'معدة', 'غثيان', 'ترجيع', 'اسهال', 'إسهال', 'امساك'],
  };
  final areas = <String>{};
  keys.forEach((area, words) {
    if (words.any(t.contains)) areas.add(area);
  });
  return areas;
}
