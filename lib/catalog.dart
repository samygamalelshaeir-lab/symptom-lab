part 'catalog_data.dart';

class Copy {
  const Copy(this.en, this.ar);
  final String en, ar;
  String of(bool arUi) => arUi ? ar : en;
}

class Symptom {
  const Symptom(
    this.id,
    this.label,
    this.question,
    this.aliases, {
    this.kind = 'B',
  });
  final String id;
  final Copy label, question;
  final String aliases, kind;
  bool get binary => kind == 'B';
}

// Local translation and aliases. IDs refer to DDXPlus release_evidences.json.
const baseSymptoms = [
  Symptom(
    'E_201',
    Copy('Cough', 'كحة'),
    Copy('Is there a cough?', 'فيه كحة؟'),
    'cough|coughing|كحة|سعال|بكح|كحه',
  ),
  Symptom(
    'E_91',
    Copy('Fever', 'حرارة'),
    Copy(
      'Did you feel feverish or measure a fever?',
      'حسيت بحرارة أو قستها وكانت عالية؟',
    ),
    'fever|feverish|high temperature|حمى|حرارة|سخونية|سخونيه|سخن',
  ),
  Symptom(
    'E_181',
    Copy('Runny or blocked nose', 'رشح أو انسداد الأنف'),
    Copy('Is your nose running or blocked?', 'مناخيرك بتسيل أو مسدودة؟'),
    'runny nose|stuffy nose|blocked nose|nasal congestion|رشح|زكام|انسداد الانف|احتقان الانف|مناخيري مسدودة',
  ),
  Symptom(
    'E_97',
    Copy('Sore throat', 'وجع في الحلق'),
    Copy('Is your throat sore?', 'حلقك بيوجعك؟'),
    'sore throat|throat hurts|throat pain|وجع الحلق|الم الحلق|التهاب الحلق|حلقي بيوجعني|وجع في الزور|وجع زور|احتقان الزور',
  ),
  Symptom(
    'E_94',
    Copy('Chills', 'قشعريرة'),
    Copy('Did you have chills or shivering?', 'جالك رعشة أو قشعريرة؟'),
    'chills|shivering|قشعريرة|رعشة|برتعش',
  ),
  Symptom(
    'E_144',
    Copy('Widespread muscle aches', 'وجع منتشر في العضلات'),
    Copy(
      'Do the aches affect muscles across your body?',
      'حسيت بوجع منتشر في عضلات جسمك؟',
    ),
    'body aches|muscle aches|aching all over|my whole body aches|وجع عضلات|الم العضلات|جسمي مكسر|وجع في كل جسمي|تكسير في الجسم',
  ),
  Symptom(
    'E_88',
    Copy('Exhaustion that stops normal activity', 'إرهاق مانع النشاط العادي'),
    Copy(
      'Are you too tired to do normal activities?',
      'الإرهاق مانعك تعمل نشاطك العادي؟',
    ),
    'too tired to get out of bed|exhausted all day|مش قادر اقوم من السرير|ارهاق شديد',
  ),
  Symptom(
    'E_50',
    Copy('Unusually heavy sweating', 'عرق أكتر من المعتاد'),
    Copy(
      'Are you sweating much more than usual?',
      'بتعرق أكتر من المعتاد بوضوح؟',
    ),
    'heavy sweating|sweating a lot|عرق كتير|تعرق شديد',
  ),
  Symptom(
    'E_77',
    Copy('Unusual or discolored phlegm', 'بلغم مختلف أو أكتر من المعتاد'),
    Copy(
      'Is the cough bringing up unusually colored or extra phlegm?',
      'الكحة معاها بلغم بلون مختلف أو كمية أكبر من العادي؟',
    ),
    'colored phlegm|green phlegm|yellow phlegm|lots of phlegm|بلغم اخضر|بلغم اصفر|بلغم كتير',
  ),
  Symptom(
    'E_214',
    Copy('Wheezing when breathing out', 'صفير عند الزفير'),
    Copy(
      'Do you hear a whistling sound breathing out?',
      'بتسمع صفير لما تطلع نفسك؟',
    ),
    'wheezing|wheeze|صفير النفس|صفير عند الزفير',
  ),
  Symptom(
    'E_219',
    Copy('Symptoms stronger at night', 'الأعراض بتزيد بالليل'),
    Copy('Do symptoms get stronger at night?', 'الأعراض بتزيد بالليل؟'),
    'worse at night|nighttime symptoms|بتزيد بالليل|بتزيد بليل|اسوا بالليل',
  ),
  Symptom(
    'E_170',
    Copy('Very itchy eyes', 'حكة قوية في العين'),
    Copy(
      'Are one or both eyes very itchy?',
      'عين واحدة أو الاتنين فيهم حكة قوية؟',
    ),
    'very itchy eyes|itchy eyes|حكة العين|حكة في العين|عيني بتحكني|عينيا بتحكني',
  ),
  Symptom(
    'E_169',
    Copy('Itchy nose or back of throat', 'حكة في الأنف أو آخر الحلق'),
    Copy(
      'Is the nose or back of the throat itchy?',
      'فيه حكة في مناخيرك أو آخر الحلق؟',
    ),
    'itchy nose|itchy throat|حكة الانف|حكة في الانف|مناخيري بتحكني|حكة في الحلق',
  ),
  Symptom(
    'E_182',
    Copy('Yellow or green nasal discharge', 'إفرازات أنف صفرا أو خضرا'),
    Copy(
      'Is the discharge from your nose yellow or green?',
      'الإفرازات من مناخيرك لونها أصفر أو أخضر؟',
    ),
    'yellow nasal discharge|green nasal discharge|green mucus from nose|افرازات انف صفرا|افرازات الانف خضراء|مخاط اخضر من الانف',
  ),
  Symptom(
    'E_103',
    Copy('Loss of smell', 'فقدان الشم'),
    Copy('Have you lost your sense of smell?', 'حاسة الشم اختفت؟'),
    'loss of smell|lost my sense of smell|cant smell|فقدان الشم|فقدت الشم|مش بشم',
  ),
  Symptom(
    'E_212',
    Copy('Hoarse or changed voice', 'بحة أو تغير في الصوت'),
    Copy(
      'Has your voice become hoarse, deeper, or softer?',
      'صوتك اتبح أو بقى أوطى من العادي؟',
    ),
    'hoarse|hoarseness|hoarse voice|voice is raspy|بحة|بحه|صوتي مبحوح|صوتي اتبح',
  ),
  Symptom(
    'E_173',
    Copy('Burning rising from stomach to throat', 'حرقان طالع من المعدة للحلق'),
    Copy(
      'Is there burning rising from the stomach into the throat?',
      'الحرقان بيبدأ من المعدة وبيطلع للحلق؟',
    ),
    'heartburn|acid reflux|burning rising from stomach|حموضة|حرقان المعدة|حرقان في المعدة|حرقان طالع من المعدة',
  ),
  Symptom(
    'E_215',
    Copy('Worse after eating', 'بيزيد بعد الأكل'),
    Copy('Is it worse after eating?', 'الأعراض بتزيد بعد الأكل؟'),
    'worse after eating|worse after meals|بعد الاكل|بيزيد بعد الاكل',
  ),
  Symptom(
    'E_217',
    Copy(
      'Worse lying down, better sitting up',
      'بيزيد مع التمدد وبيخف مع القعدة',
    ),
    Copy(
      'Is it worse lying down and better sitting up?',
      'بيزيد لما تتمدد وبيخف لما تقعد؟',
    ),
    'worse lying down|better sitting up|بيزيد لما اتسطح|بيزيد لما اتمدد|بيخف لما اقعد',
  ),
  Symptom(
    'E_175',
    Copy(
      'New tiredness or feeling generally unwell',
      'إرهاق جديد أو إحساس عام بالتعب',
    ),
    Copy(
      'Do you feel unusually tired or generally unwell?',
      'حاسس بإرهاق جديد أو تعب عام مش معتاد؟',
    ),
    'unusually tired|generally unwell|تعب عام|ارهاق جديد',
  ),
  Symptom(
    'E_161',
    Copy(
      'Reduced appetite or getting full quickly',
      'قلة الشهية أو الشبع بسرعة',
    ),
    Copy(
      'Is your appetite reduced, or do you feel full sooner?',
      'شهيتك قلت أو بتشبع بسرعة؟',
    ),
    'low appetite|loss of appetite|قلة الشهية|شهيتي قلت|بشبع بسرعة',
  ),
];

class Condition {
  const Condition(this.upstreamName, this.label, this.ids);
  final String upstreamName;
  final Copy label;
  final Set<String> ids;
}

const symptoms = [...baseSymptoms, ...generatedSymptoms];
final symptomById = {for (final s in symptoms) s.id: s};
int get evidenceLinkCount =>
    conditions.fold(0, (total, c) => total + c.ids.length);
