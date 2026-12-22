// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:symptom_lab/catalog.dart';
import 'package:symptom_lab/engine.dart';
import 'package:symptom_lab/main.dart';
import 'package:symptom_lab/rare.dart';
import '../tool/benchmark.dart' as benchmark;

Future<void> tapKey(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String field, String option) async {
  await tapKey(tester, 'context-$field');
  final target = find.text(option).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> goEnglish(WidgetTester tester) async {
  await tester.pumpWidget(const SymptomLab());
  await tapKey(tester, 'language');
}

Future<void> markNoEmergency(WidgetTester tester) async {
  await tapKey(tester, 'begin');
  for (var i = 0; i < emergencyChecks.length; i++) {
    if (find.byKey(const Key('answer-no')).evaluate().isEmpty) break;
    await tapKey(tester, 'answer-no');
  }
}

Future<void> contextFlow(
  WidgetTester tester, {
  String severity = 'Mild',
}) async {
  await choose(tester, 'duration', 'Less than a day');
  await choose(tester, 'location', 'All over or elsewhere');
  await choose(tester, 'severity', severity);
  await choose(tester, 'trigger', 'Nothing clear or not sure');
  await tapKey(tester, 'followup');
}

void main() {
  test('wires all upstream IDs and bilingual labels', () {
    expect(conditions.length, 49);
    expect(symptoms.length, 111);
    expect(symptoms.where((s) => s.binary).length, 97);
    expect(evidenceLinkCount, 605);
    expect(symptomById.length, 111);
    expect(conditions.expand((c) => c.ids).toSet(), symptomById.keys.toSet());
    for (final s in symptoms) {
      expect(s.question.ar, isNotEmpty);
      expect(s.label.ar, isNotEmpty);
    }
  });
  test(
    'Arabic with connected conjunction and English synonyms suggest without confirming',
    () {
      expect(
        mentionedSymptoms('عندي سُخونيّة وكحّة وصداع'),
        containsAll({'E_91', 'E_201'}),
      );
      expect(
        mentionedSymptoms('A cough with a RUNNY nose and sore throat!'),
        containsAll({'E_201', 'E_181', 'E_97'}),
      );
      expect(mentionedSymptoms('zebra'), isEmpty);
    },
  );
  test(
    'emergency mentions and safety concern classifier are separate from scores',
    () {
      expect(
        emergencyMentions('مش قادر اتنفس').map((x) => x.id),
        contains('breathing'),
      );
      expect(
        emergencyMentions('Sudden face droop').map((x) => x.id),
        contains('stroke'),
      );
      expect(
        emergencyMentions('Fever and stiff neck').map((x) => x.id),
        contains('meningitis-signs'),
      );
      expect(emergencyMentions('I have a runny nose and cough'), isEmpty);
    },
  );
  test('single findings warn, combinations stop', () {
    for (final id in ['E_66', 'E_75', 'E_45', 'E_210', 'E_140', 'E_159', 'E_43',
                      'E_156', 'E_176', 'E_63', 'E_14', 'E_65']) {
      expect(stopDecision({id: Answer.yes}), isNull, reason: id);
      expect(hasDangerSignal({id: Answer.yes}), isTrue, reason: id);
    }
    expect(hasDangerSignal({'E_201': Answer.yes}), isFalse);
    expect(hasDangerSignal({}), isFalse);
    // Combinations that are an emergency together still stop.
    expect(
      stopDecision({'E_14': Answer.yes, 'E_50': Answer.yes})?.id,
      'heart-attack',
    );
    expect(
      stopDecision({'E_14': Answer.yes, 'E_148': Answer.yes})?.id,
      'heart-attack',
    );
    expect(
      stopDecision({
        'E_91': Answer.yes,
        'E_192': Answer.yes,
        'E_129': Answer.yes,
      })?.id,
      'meningitis',
    );
    expect(stopDecision({'E_91': Answer.yes, 'E_192': Answer.yes}), isNull);
    expect(
      stopDecision({'E_156': Answer.yes, 'E_63': Answer.yes})?.id,
      'stroke',
    );
    expect(
      stopDecision({'E_65': Answer.yes, 'E_66': Answer.yes})?.id,
      'airway',
    );
    expect(
      stopDecision({'E_159': Answer.yes, 'E_66': Answer.yes})?.id,
      'collapse-breathing',
    );
    expect(
      stopDecision({'E_210': Answer.yes, 'E_82': Answer.yes})?.id,
      'bleeding-faint',
    );
    // Signals raised by the warning questions count the same way.
    expect(stopDecision({}, reported: {'breathing'}), isNull);
    expect(hasDangerSignal({}, reported: {'breathing'}), isTrue);
    expect(stopDecision({}, reported: {'chest', 'sweat'})?.id, 'heart-attack');
  });
  test('low information is not ranked; explicit no differs from not sure', () {
    expect(ranking({'E_201': Answer.yes}), isEmpty);
    // Larygospasm's whole profile is one item, so the two-match floor is
    // capped at its profile size instead of hiding it forever.
    expect(
      ranking({'E_194': Answer.yes}).map((m) => m.condition.upstreamName),
      contains('Larygospasm'),
    );
    final matches = ranking({
      'E_181': Answer.yes,
      'E_169': Answer.yes,
      'E_170': Answer.no,
      'E_201': Answer.unsure,
    });
    final allergy = matches.firstWhere(
      (x) => x.condition.upstreamName == 'Allergic sinusitis',
    );
    expect(allergy.matched, contains('E_169'));
    expect(allergy.denied, contains('E_170'));
    expect(allergy.unknown, contains('E_201'));
  });
  test(
    'follow-ups adapt without re-asking or using categorical values as binary',
    () {
      final cough = {'E_201': Answer.yes, 'E_91': Answer.no};
      final nose = {'E_170': Answer.yes, 'E_91': Answer.no};
      expect(nextQuestion(cough), isNot(nextQuestion(nose)));
      for (final e in [cough, nose]) {
        for (var i = 0; i < 5; i++) {
          final next = nextQuestion(e);
          if (next == null) break;
          expect(e.containsKey(next), isFalse);
          expect(symptomById[next]!.binary, isTrue);
          e[next] = Answer.unsure;
        }
      }
    },
  );
  test('benchmark passes, fails, and abstains openly', () {
    final outcomes = benchmark.cases
        .map((c) => (c, benchmark.exercise(c)))
        .toList();
    expect(
      outcomes.any(
        (x) => x.$2.order.isNotEmpty && x.$2.order.first == x.$1.target,
      ),
      isTrue,
    );
    expect(
      outcomes.any(
        (x) => x.$2.order.isNotEmpty && x.$2.order.first != x.$1.target,
      ),
      isTrue,
    );
    expect(outcomes.any((x) => x.$2.order.isEmpty), isTrue);
  });
  test('rare mode holds the HPO release and searches it', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final index = await RareIndex.load();
    expect(index.meta['diseases'], greaterThan(12000));
    expect(index.meta['terms'], greaterThan(11000));
    expect(index.terms.length, index.meta['terms']);
    expect(index.meta['arabic_labels'], greaterThan(11000));
    final hits = index.search('seizure');
    expect(hits, isNotEmpty);
    final seizure = hits.firstWhere((t) => t.id == 'HP:0001250');
    final rows = index.diseasesFor(seizure.id);
    expect(rows.length, greaterThan(100));
    expect(index.diseaseNames[rows.first[0]], isNotEmpty);
    expect(index.terms.where((t) => t.lay.isNotEmpty).length, greaterThan(3000));
    // Frequencies sort most frequent first.
    double rank(int code) => switch (code) {
      101 => 0,
      102 => 1,
      103 => 2,
      104 => 3,
      105 => 4,
      0 => 9,
      _ => 5 + (100 - code) / 100,
    };
    for (var i = 1; i < rows.length; i++) {
      expect(rank(rows[i - 1][1]), lessThanOrEqualTo(rank(rows[i][1])));
    }
  });
  testWidgets('rare mode opens as its own screen and says it is not a diagnosis', (
    tester,
  ) async {
    await tester.pumpWidget(const SymptomLab());
    await tester.tap(find.byKey(const Key('rare-mode')));
    await tester.pump();
    // The 5.7 MB asset is read with real async I/O, so let it finish.
    for (var i = 0; i < 60; i++) {
      await tester.runAsync(() => Future<void>.delayed(
            const Duration(milliseconds: 50),
          ));
      await tester.pump();
      if (find.byKey(const Key('rare-search')).evaluate().isNotEmpty) break;
    }
    expect(find.text('مرجع بحث، مش تشخيص'), findsOneWidget);
    expect(find.byKey(const Key('rare-search')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('rare-search')), 'seizure');
    await tester.pump();
    expect(find.textContaining('Seizure'), findsWidgets);
    expect(find.textContaining('مرض نادر'), findsWidgets);
  });
  testWidgets('Arabic lands first, a danger phrase warns and the interview goes on', (
    tester,
  ) async {
    await tester.pumpWidget(const SymptomLab());
    expect(find.text('معمل الأعراض'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('symptom-input')),
      'مش قادر اتنفس',
    );
    await tapKey(tester, 'begin');
    // The banner is bilingual, unmissable, and the interview continues.
    expect(find.text('خطر: اطلب مساعدة طبية حالًا'), findsOneWidget);
    expect(find.text('Danger: get help now'), findsOneWidget);
    expect(find.byKey(const Key('danger-banner')), findsOneWidget);
    expect(find.text('علامة خطر 1 من 5'), findsOneWidget);
    expect(find.byKey(const Key('relief-toggle')), findsNothing);
    expect(find.byKey(const Key('details')), findsNothing);
  });
  testWidgets('chest pain with sweating stops at the second question', (
    tester,
  ) async {
    await goEnglish(tester);
    await tapKey(tester, 'begin');
    await tapKey(tester, 'answer-no');
    await tapKey(tester, 'answer-yes');
    expect(find.text('Possible emergency: get help now'), findsOneWidget);
    expect(
      find.text('Chest pain together with sweating, nausea or breathing trouble'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('relief-toggle')), findsNothing);
    expect(find.byKey(const Key('details')), findsNothing);
  });
  testWidgets('chest pain on the checklist warns and continues', (tester) async {
    await goEnglish(tester);
    await markNoEmergency(tester);
    await tester.enterText(
      find.byKey(const Key('check-search')),
      'chest pain at rest',
    );
    await tester.pumpAndSettle();
    await tapKey(tester, 'check-E_14');
    await tapKey(tester, 'details');
    expect(find.text('The interview stopped'), findsNothing);
    expect(find.text('Danger: get help now'), findsOneWidget);
    expect(find.text('A few details'), findsOneWidget);
  });
  testWidgets('bleeding on the checklist warns and continues', (tester) async {
    await goEnglish(tester);
    await markNoEmergency(tester);
    await tester.enterText(
      find.byKey(const Key('check-search')),
      'coughing blood',
    );
    await tester.pumpAndSettle();
    await tapKey(tester, 'check-E_45');
    await tapKey(tester, 'details');
    expect(find.text('The interview stopped'), findsNothing);
    expect(find.text('Danger: get help now'), findsOneWidget);
    expect(find.byKey(const Key('relief-toggle')), findsNothing);
  });
  testWidgets(
    'clear mild fictional fever can opt into separate no-dose label info',
    (tester) async {
      await goEnglish(tester);
      await tester.enterText(
        find.byKey(const Key('symptom-input')),
        'Fever and cough',
      );
      await markNoEmergency(tester);
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const Key('check-E_91')))
            .value,
        isFalse,
      );
      await tapKey(tester, 'check-E_91');
      await tapKey(tester, 'check-E_201');
      await tapKey(tester, 'details');
      await contextFlow(tester);
      for (
        var i = 0;
        i < 5 && find.byKey(const Key('answer-unsure')).evaluate().isNotEmpty;
        i++
      ) {
        await tapKey(tester, 'answer-unsure');
      }
      expect(find.text('Patterns in this demo'), findsOneWidget);
      expect(find.text('Paracetamol'), findsNothing);
      await tapKey(tester, 'relief-toggle');
      expect(find.text('Paracetamol'), findsOneWidget);
      expect(find.textContaining('No dose is shown here'), findsOneWidget);
    },
  );
  testWidgets('severe context never shows rankings or label info', (
    tester,
  ) async {
    await goEnglish(tester);
    await markNoEmergency(tester);
    await tapKey(tester, 'check-E_91');
    await tapKey(tester, 'details');
    await contextFlow(tester, severity: 'Severe');
    expect(find.text('The interview stopped'), findsOneWidget);
    expect(find.byKey(const Key('relief-toggle')), findsNothing);
  });

  testWidgets('a clarifier replaces the yes/no wording for its own question', (
    tester,
  ) async {
    await goEnglish(tester);
    await markNoEmergency(tester);
    await tapKey(tester, 'check-E_201');
    await tapKey(tester, 'details');
    await contextFlow(tester);
    // E_91 is always the first follow-up question, so its clarifier is on screen.
    expect(find.text('How did the temperature show up?'), findsOneWidget);
    expect(find.text('I measured it and it was 38C or more'), findsOneWidget);
    expect(find.text('No temperature at all'), findsOneWidget);
    expect(find.textContaining('NHS: High temperature'), findsOneWidget);
    expect(find.byKey(const Key('answer-yes')), findsNothing);
    await tapKey(tester, 'clarifier-E_91-3');
    // The option is an answer, not an extra question: the next step moves on.
    expect(find.text('How did the temperature show up?'), findsNothing);
  });

  test('routing never weakens a pattern safety net', () {
    // Universal questions are asked for every entry.
    for (final areas in <Set<String>>[{}, {'chest'}, {'head'}, {'throat'}]) {
      final list = routeEmergencyChecks(areas);
      expect(
        list.map((c) => c.id),
        containsAll(<String>['breathing', 'collapse']),
        reason: 'universal questions missing for $areas',
      );
    }
    // Entries in different areas get different questions.
    expect(
      routeEmergencyChecks({'chest'}).map((c) => c.id).toList(),
      isNot(routeEmergencyChecks({'head'}).map((c) => c.id).toList()),
    );
    // For every pattern: every question whose signals touch its profile is
    // asked, either because it is universal or because the entry's area routes
    // it in. Nothing a pattern could raise through a question is dropped.
    final failures = <String>[];
    for (final condition in conditions) {
      final profile = condition.ids;
      final asked = routeEmergencyChecks(complaintAreas(profile))
          .map((c) => c.id)
          .toSet();
      final missing = relevantQuestions(profile).difference(asked);
      if (missing.isNotEmpty) {
        failures.add('${condition.upstreamName}: ${missing.join("+")}');
      }
    }
    expect(failures, isEmpty, reason: failures.join(', '));
  });
}
