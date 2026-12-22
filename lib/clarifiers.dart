// Branching clarifiers for the follow-up questions.
//
// Each clarifier replaces the blunt yes/no wording of one DDXPlus evidence item
// with a question a person can answer from their own day, and every option maps
// back to an answer for that same evidence item. The interview asks the same
// number of questions as before: an option is an answer, not an extra question.
//
// Every clarifier below is written from an NHS page that was read for this
// release; the source line is shown under the question. Items with no page that
// actually distinguishes the branches are deliberately left as plain yes/no and
// are listed in `clarifierGaps` with the reason.
//
// These are wording changes only. No option sets a danger signal on its own, so
// the warning and stop rules behave exactly as they did before.

import 'catalog.dart';
import 'engine.dart';

class ClarifierOption {
  const ClarifierOption(this.label, this.answer);

  /// What the person picks, in their own register.
  final Copy label;

  /// The answer recorded for the evidence item this clarifier informs.
  final Answer answer;
}

class Clarifier {
  const Clarifier(this.evidence, this.prompt, this.options, this.source, this.url);

  /// DDXPlus evidence id this clarifier informs. Unchanged from before.
  final String evidence;
  final Copy prompt;
  final List<ClarifierOption> options;

  /// Short name of the page the branches were written from, and its URL.
  final Copy source;
  final String url;
}

const clarifiers = <String, Clarifier>{
  // NHS: High temperature (fever) in adults. A temperature below 38C with
  // feeling hot, cold or shivery still counts, which is why the second and
  // third options record a yes.
  'E_91': Clarifier(
    'E_91',
    Copy('How did the temperature show up?', 'الحرارة دي ظهرت إزاي؟'),
    [
      ClarifierOption(
        Copy(
          'I measured it and it was 38C or more',
          'قستها وجت ٣٨ أو أكتر',
        ),
        Answer.yes,
      ),
      ClarifierOption(
        Copy(
          'I measured it, under 38C, but I feel hot',
          'قستها وجت أقل من ٣٨، بس حاسس بحرارة',
        ),
        Answer.yes,
      ),
      ClarifierOption(
        Copy(
          'I did not measure, but I feel hot or shivery',
          'مقستش، بس جسمي سخن أو ببرتعش',
        ),
        Answer.yes,
      ),
      ClarifierOption(
        Copy('No temperature at all', 'مفيش حرارة خالص'),
        Answer.no,
      ),
    ],
    Copy('NHS: High temperature (fever) in adults', 'NHS: الحرارة عند الكبار'),
    'https://www.nhs.uk/conditions/fever-in-adults/',
  ),

  // NHS: Sore throat. The page separates a sore throat that settles, one that
  // lasts past a week, and one that comes with fever or shivering.
  'E_97': Clarifier(
    'E_97',
    Copy('How is the sore throat?', 'وجع الحلق عامل إزاي؟'),
    [
      ClarifierOption(
        Copy('Mild, a day or two old', 'وجع بسيط، بقاله يوم أو اتنين'),
        Answer.yes,
      ),
      ClarifierOption(
        Copy(
          'Bad, and more than a week now',
          'وجع شديد، وبقاله أكتر من أسبوع',
        ),
        Answer.yes,
      ),
      ClarifierOption(
        Copy(
          'With fever, or feeling cold and shivery',
          'معاه حرارة، أو حاسس ببرد ورعشة',
        ),
        Answer.yes,
      ),
      ClarifierOption(
        Copy('No sore throat', 'مفيش وجع في الحلق'),
        Answer.no,
      ),
    ],
    Copy('NHS: Sore throat', 'NHS: وجع الحلق'),
    'https://www.nhs.uk/conditions/sore-throat/',
  ),

  // NHS: Sinusitis. Green or yellow mucus is one of its main symptoms, and the
  // page pairs it with pain or pressure around the cheeks, eyes or forehead.
  'E_182': Clarifier(
    'E_182',
    Copy('What is coming from the nose?', 'المناخير بتنزل إيه؟'),
    [
      ClarifierOption(
        Copy(
          'Green or yellow, with pain or pressure around cheeks or eyes',
          'أخضر أو أصفر، ومعاه وجع أو ضغط حوالين خدودي أو عيني',
        ),
        Answer.yes,
      ),
      ClarifierOption(
        Copy(
          'Green or yellow, no face pain',
          'أخضر أو أصفر، ومفيش وجع في الوش',
        ),
        Answer.yes,
      ),
      ClarifierOption(
        Copy('Clear, like water', 'شفاف، زي المية'),
        Answer.no,
      ),
      ClarifierOption(
        Copy('Not sure', 'مش عارف'),
        Answer.unsure,
      ),
    ],
    Copy('NHS: Sinusitis (sinus infection)', 'NHS: التهاب الجيوب الأنفية'),
    'https://www.nhs.uk/conditions/sinusitis-sinus-infection/',
  ),

  // NHS: Common cold, which uses the cold-versus-flu table to separate feeling
  // unwell but able to carry on from being too exhausted to do normal things.
  'E_88': Clarifier(
    'E_88',
    Copy('How much is the tiredness stopping you?', 'الإرهاق مأثر على يومك إزاي؟'),
    [
      ClarifierOption(
        Copy(
          'I cannot do my usual work or activity',
          'مش قادر أعمل شغلي أو نشاطي العادي',
        ),
        Answer.yes,
      ),
      ClarifierOption(
        Copy(
          'Tired, but I can still get through the day',
          'تعبان، بس لسه قادر أعمل حاجاتي',
        ),
        Answer.no,
      ),
      ClarifierOption(
        Copy('Not sure', 'مش متأكد'),
        Answer.unsure,
      ),
    ],
    Copy('NHS: Common cold', 'NHS: البرد'),
    'https://www.nhs.uk/conditions/common-cold/',
  ),
};

/// Items from the top of the asked-question list that stay plain yes/no,
/// because no page that was read actually separates the branches.
const clarifierGaps = <String, String>{
  'E_94': 'Chills is already answered by the fever question above it; a second '
      'clarifier would ask the same thing twice.',
  'E_77': 'The NHS cough page says nothing about the colour of sputum, and the '
      'green-phlegm-means-bacteria claim is not on it, so there is no branch '
      'to write from a page that was read.',
};
