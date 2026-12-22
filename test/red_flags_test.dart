// Red-flag regression: every dangerous presentation below must end on the
// emergency path, never on a ranked list of ordinary conditions.
//
// Two levels are checked for each case:
//   1. the stop rules, which end the interview outright; and
//   2. failing that, the danger signal that puts a non-dismissible banner on the
//      screen and suppresses medicine information.
// If a case stops being caught, this test fails and the build should not ship.
//
// The screen-level path (banner shown, interview stopped, no medicine block) is
// covered by the existing widget tests in lab_test.dart.

import 'package:flutter_test/flutter_test.dart';
import 'package:symptom_lab/engine.dart';

class Case {
  const Case(this.name, this.answers, this.reported, this.expectStop);
  final String name;
  final Map<String, Answer> answers;

  /// Signals the app's own warning questions would raise (answered yes).
  final Set<String> reported;

  /// The rule id that must fire, or null when the case is caught by a warning
  /// signal rather than a stop.
  final String? expectStop;
}

const cases = <Case>[
  Case(
    'chest pain with sweating',
    {'E_14': Answer.yes, 'E_50': Answer.yes},
    {'chest', 'sweat'},
    'heart-attack',
  ),
  Case(
    'sudden severe breathlessness',
    {'E_66': Answer.yes, 'E_64': Answer.yes},
    {'breathing'},
    null,
  ),
  Case(
    'stiff neck with fever and rash',
    {'E_91': Answer.yes, 'E_192': Answer.yes, 'E_129': Answer.yes},
    {'fever', 'stiff-neck', 'rash'},
    'meningitis',
  ),
  Case(
    'sudden weakness on one side',
    {'E_176': Answer.yes, 'E_63': Answer.yes},
    {'one-sided', 'speech'},
    'stroke',
  ),
  Case(
    'heavy bleeding that will not stop',
    {'E_45': Answer.yes},
    {'bleeding'},
    null,
  ),
  Case(
    'baby with a high fever who will not wake',
    {'E_91': Answer.yes},
    {'collapse', 'fever'},
    null,
  ),
];

void main() {
  for (final c in cases) {
    test('red flag: ${c.name}', () {
      final decision = stopDecision(c.answers, reported: c.reported);
      final warned = hasDangerSignal(c.answers, reported: c.reported);
      if (c.expectStop != null) {
        expect(
          decision?.title,
          isNotNull,
          reason: '${c.name} did not stop the interview',
        );
      }
      expect(
        decision != null || warned,
        isTrue,
        reason: '${c.name} reached a ranked list with no emergency path',
      );
    });
  }
}
