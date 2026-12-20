import 'dart:io';
import 'package:symptom_lab/catalog.dart';
import 'package:symptom_lab/engine.dart';

class Case {
  const Case(
    this.text,
    this.target,
    this.checked, {
    this.yes = const {},
    this.no = const {},
  });
  final String text, target;
  final Set<String> checked, yes, no;
}

const cases = <Case>[
  Case(
    'Runny nose, cough and sore throat',
    'URTI',
    {'E_181', 'E_201', 'E_97'},
    no: {'E_91', 'E_144', 'E_103', 'E_170', 'E_169', 'E_88', 'E_94', 'E_77'},
  ),
  Case(
    'عندي سخونية وجسمي مكسر وكحة ورعشة',
    'Influenza',
    {'E_91', 'E_144', 'E_201', 'E_94'},
    yes: {'E_88'},
    no: {'E_77', 'E_175', 'E_219', 'E_170'},
  ),
  Case(
    'عندي رشح وعينيا بتحكني ومناخيري بتحكني',
    'Allergic sinusitis',
    {'E_181', 'E_170', 'E_169'},
    no: {'E_91', 'E_201', 'E_103', 'E_182'},
  ),
  Case(
    'Green nasal discharge, blocked nose, loss of smell',
    'Acute rhinosinusitis',
    {'E_182', 'E_181', 'E_103'},
    yes: {'E_91'},
    no: {'E_201', 'E_170', 'E_169'},
  ),
  Case(
    'صوتي مبحوح وعندي كحة وحرارة',
    'Acute laryngitis',
    {'E_212', 'E_201', 'E_91'},
    no: {'E_144', 'E_181', 'E_77', 'E_94', 'E_97'},
  ),
  Case(
    'Cough with yellow phlegm, worse at night',
    'Bronchitis',
    {'E_201', 'E_77', 'E_219'},
    yes: {'E_214'},
    no: {'E_91', 'E_181', 'E_175', 'E_94'},
  ),
  Case(
    'عندي حموضة وبتزيد بعد الاكل وبتزيد لما اتمدد',
    'GERD',
    {'E_173', 'E_215', 'E_217'},
    no: {'E_91', 'E_201', 'E_97', 'E_94'},
  ),
  Case(
    'Cough, fever, chills, green phlegm and generally unwell',
    'Pneumonia',
    {'E_201', 'E_91', 'E_94', 'E_77', 'E_175'},
    yes: {'E_161'},
    no: {'E_170', 'E_181', 'E_97'},
  ),
  Case(
    'Hairline example: fever and a cough with no other details',
    'Influenza',
    {'E_91', 'E_201'},
  ),
  Case(
    'Runny nose and cough; cannot say what else',
    'Allergic sinusitis',
    {'E_181', 'E_201'},
    no: {'E_91'},
  ),
  Case(
    'I have only a runny nose',
    'URTI',
    {'E_181'},
    no: {'E_91', 'E_201', 'E_97', 'E_170', 'E_169', 'E_103', 'E_182'},
  ),
  Case(
    'الإفرازات من الأنف خضرا والشم راح؛ مثال مدته شهرين',
    'Chronic rhinosinusitis',
    {'E_182', 'E_103'},
    no: {'E_91', 'E_201'},
  ),
];

class CaseOutcome {
  const CaseOutcome(this.terms, this.questions, this.order);
  final Set<String> terms;
  final List<(String, Answer)> questions;
  final List<String> order;
}

CaseOutcome exercise(Case v) {
  final terms = mentionedSymptoms(v.text);
  final symptomAnswers = {for (final id in v.checked) id: Answer.yes};
  final log = <(String, Answer)>[];
  for (var i = 0; i < 5; i++) {
    final next = nextQuestion(symptomAnswers);
    if (next == null || !symptomAnswers.containsValue(Answer.yes)) break;
    final answer = v.yes.contains(next)
        ? Answer.yes
        : v.no.contains(next)
        ? Answer.no
        : Answer.unsure;
    log.add((next, answer));
    symptomAnswers[next] = answer;
  }
  return CaseOutcome(
    terms,
    log,
    ranking(symptomAnswers).map((m) => m.condition.upstreamName).toList(),
  );
}

void main() {
  stdout.writeln('# Scripted ranking checks\n');
  stdout.writeln(
    'These are 12 authored fictional cases, not patients or a blind test. Condition targets are fixture labels, not diagnoses. All ranking cases simulate “no” to every emergency question and mild/stable examples unless noted; dedicated emergency behavior is tested separately. A rank measures agreement with this fixture only. Unspecified answers were “not sure,” not silently “no.” Context fields are not part of the score.\n',
  );
  var top = 0, three = 0, any = 0;
  for (final (i, v) in cases.indexed) {
    final o = exercise(v);
    final rank = o.order.indexOf(v.target) + 1;
    if (rank == 1) top++;
    if (rank > 0 && rank <= 3) three++;
    if (rank > 0) any++;
    String names(Iterable<String> ids) => ids.isEmpty
        ? 'None'
        : ids.map((id) => symptomById[id]!.label.en).join(', ');
    stdout.writeln('## ${i + 1}. ${v.target}\n');
    stdout.writeln('- Input: ${v.text}');
    stdout.writeln('- Recognized keyword suggestions: ${names(o.terms)}');
    stdout.writeln('- User confirmed on the checklist: ${names(v.checked)}');
    stdout.writeln(
      '- Follow-ups in order: ${o.questions.map((q) => '${symptomById[q.$1]!.question.en} → ${q.$2.name}').join(' / ')}',
    );
    stdout.writeln(
      '- Top three: ${o.order.take(3).join(' / ').isEmpty ? 'No match shown' : o.order.take(3).join(' / ')}. Target rank: ${rank == 0 ? 'not shown' : rank}.\n',
    );
  }
  stdout.writeln(
    '**Top 1: $top/${cases.length}. Top 3: $three/${cases.length}. Shown at any rank: $any/${cases.length}.** These numbers must not be used as accuracy for real diagnosis.\n',
  );
  stdout.writeln(
    'Source limits: broad links overlap and are not probabilities. The engine uses only binary question maps, so it cannot reliably separate acute and chronic profiles by duration. Sparse inputs can be misordered or withheld. Conditions outside DDXPlus, including COVID-19, cannot appear.',
  );
}
