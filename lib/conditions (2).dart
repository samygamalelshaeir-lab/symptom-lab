/// Long-term conditions that change the advice, and the concrete thing to do
/// for each. Every entry ends in an action, not in "see a doctor": the rule for
/// this file is that a condition narrows what is safe, it never produces silence.
///
/// Where a line could be read as a prescription it is worded as "ask a
/// pharmacist first", which is the correct instruction, not a gap.
library;

class ChronicFlag {
  final String id;
  final String en;
  final String ar;
  final String shortEn;
  final String shortAr;
  const ChronicFlag(this.id, this.en, this.ar, this.shortEn, this.shortAr);
}

const chronicFlags = <ChronicFlag>[
  ChronicFlag('diabetes', 'Diabetes', 'سكري', 'Diabetes', 'سكري'),
  ChronicFlag('heart', 'Heart failure', 'قصور في القلب', 'Heart failure', 'قصور القلب'),
  ChronicFlag('kidney', 'Kidney disease', 'مرض في الكلى', 'Kidney disease', 'مرض الكلى'),
  ChronicFlag('pregnant', 'Pregnant', 'حامل', 'Pregnant', 'حامل'),
  ChronicFlag('thinner', 'On a blood thinner', 'باخد مضاد تجلط', 'Blood thinner', 'مضاد تجلط'),
  ChronicFlag('immune', 'Immunosuppressed or on cancer treatment', 'مناعة ضعيفة أو علاج كيميائي', 'Low immunity', 'مناعة ضعيفة'),
];

/// One adjusted instruction: what to do, and where it comes from.
class AdjustedLine {
  final String en;
  final String ar;
  final String source;
  const AdjustedLine(this.en, this.ar, this.source);
}

const adjustments = <String, List<AdjustedLine>>{
  'diabetes': [
    AdjustedLine(
      'Water first. For diarrhoea or vomiting, ask a pharmacist before a rehydration sachet: the sugar in it counts, and they may pick a different one for you.',
      'ماء الأول. في الإسهال أو الترجيع، اسأل الصيدلي قبل كيس محلول معالجة الجفاف: السكر اللي فيه بيتحسب، وممكن يختارلك نوع تاني.',
      'https://www.nhs.uk/conditions/diarrhoea-and-vomiting/',
    ),
    AdjustedLine(
      'If you cannot keep fluids down, or you are very thirsty with a dry mouth and passing a lot of urine, go to hospital today. That is the dehydration and ketoacidosis case, not a wait-and-see.',
      'لو مش قادر تحتفظ بالسوائل، أو عطشان جدًا وبقك ناشف وبتبوّل كتير، روح المستشفى النهاردة. دي حالة جفاف وحُماض كيتوني، مش حالة تستنى فيها.',
      'https://www.nhs.uk/conditions/diabetic-ketoacidosis/',
    ),
    AdjustedLine(
      'Check your sugar more often while you are ill, and never stop your diabetes medicine because you are not eating - ask your team what to do with it.',
      'قيس السكر أكتر وإنت تعبان، ومتوقفش دوا السكري عشان مش بتاكل - اسأل الدكتور بتاعك يعمل إيه فيه.',
      'https://www.nhs.uk/conditions/type-2-diabetes/',
    ),
  ],
  'heart': [
    AdjustedLine(
      'Keep to the fluid and salt limit your doctor gave you, and count tea, soup and ice lollies in it.',
      'التزم بحد السوائل والملح اللي الدكتور قالك عليه، واحسب الشاي والشوربة والآيس لولي ضمنه.',
      'https://www.nhs.uk/conditions/heart-failure/',
    ),
    AdjustedLine(
      'Ask a pharmacist before a rehydration sachet: it is a salt load, and that is exactly what you are meant to be limiting.',
      'اسأل الصيدلي قبل كيس محلول معالجة الجفاف: ده حِمل ملح، وده بالظبط اللي المفروض تقلله.',
      'https://www.nhs.uk/conditions/heart-failure/treatment/',
    ),
    AdjustedLine(
      'Weigh yourself each morning. Two kilos up in three days, new breathlessness lying flat, or new ankle swelling: call your team today, do not wait for the appointment.',
      'اتوزن كل صباح. زيادة ٢ كيلو في ٣ أيام، أو ضيق نفس جديد وإنت نايم على ضهرك، أو تورم جديد في الكعب: كلم الدكتور النهاردة، متستناش الميعاد.',
      'https://www.nhs.uk/conditions/heart-failure/',
    ),
  ],
  'kidney': [
    AdjustedLine(
      'Follow the fluid limit your kidney team gave you. If nobody gave you one, ask before you start pushing fluids.',
      'التزم بحد السوائل اللي فريق الكلى قالك عليه. لو محدش قالك، اسأل قبل ما تبدأ تشرب كميات كبيرة.',
      'https://www.nhs.uk/conditions/chronic-kidney-disease/',
    ),
    AdjustedLine(
      'Skip coconut water and heavy broth: potassium and salt are the two things your kidneys handle worst.',
      'ابعد عن ماء جوز الهند والشوربة التقيلة: البوتاسيوم والملح هما أصعب حاجة على كليتك.',
      'https://www.nhs.uk/conditions/chronic-kidney-disease/',
    ),
    AdjustedLine(
      'Ask a pharmacist before a rehydration sachet, and tell them your kidney stage. Not passing urine for 12 hours is an emergency.',
      'اسأل الصيدلي قبل كيس محلول معالجة الجفاف، وقولهم مرحلتك في الكلى. حبس البول ١٢ ساعة طوارئ.',
      'https://www.nhs.uk/conditions/chronic-kidney-disease/',
    ),
  ],
  'pregnant': [
    AdjustedLine(
      'Paracetamol is the pain and fever medicine to use in pregnancy. Do not take ibuprofen.',
      'الباراسيتامول هو مسكن وخافض الحرارة في الحمل. متاخديش إيبوبروفين.',
      'https://www.nhs.uk/pregnancy/related-conditions/common-symptoms/',
    ),
    AdjustedLine(
      'Ask before any herbal drink taken at a medicinal strength, including anise. A normal cup of tea is not a medicinal dose.',
      'اسألي قبل أي مشروب أعشاب بجرعة دوائية، بما فيهم الينسون. كوباية الشاي العادية مش جرعة دوائية.',
      'https://www.nhs.uk/pregnancy/related-conditions/common-symptoms/',
    ),
    AdjustedLine(
      'Keep caffeine to 200 mg a day, about two mugs of instant coffee. Any fever, any bleeding, or fewer movements: be seen the same day, not tomorrow.',
      'خلي الكافيين لحد ٢٠٠ مج في اليوم، حوالي كوبايتين قهوة سريعة. أي حرارة، أو نزيف، أو حركة الجنين قلت: كشف في نفس اليوم، مش بكرة.',
      'https://www.nhs.uk/pregnancy/related-conditions/complications/',
    ),
  ],
  'thinner': [
    AdjustedLine(
      'No ibuprofen, no aspirin, no diclofenac: they raise the bleeding risk with your medicine. Paracetamol is the one to use.',
      'مفيش إيبوبروفين، مفيش أسبرين، مفيش ديكلوفيناك: بيزودوا خطر النزيف مع دواك. الباراسيتامول هو اللي تستخدمه.',
      'https://www.nhs.uk/conditions/anticoagulants/',
    ),
    AdjustedLine(
      'Skip ginger at a medicinal dose: it is one of the herbs that adds to the bleeding risk.',
      'ابعد عن الزنجبيل بجرعة دوائية: من الأعشاب اللي بتزود خطر النزيف.',
      'https://www.nhs.uk/conditions/anticoagulants/',
    ),
    AdjustedLine(
      'Unusual bruising, black stools, blood in your urine, or a nosebleed that will not stop after 10 minutes: emergency, not tomorrow.',
      'كدمات غريبة، براز أسود، دم في البول، أو نزيف من الأنف مش بيقف بعد ١٠ دقايق: طوارئ، مش بكرة.',
      'https://www.nhs.uk/conditions/anticoagulants/',
    ),
  ],
  'immune': [
    AdjustedLine(
      'A temperature of 38C or more, or feeling shivery and unwell, is an emergency today even if nothing else is wrong. Call your cancer team or 123 now.',
      'حرارة ٣٨ أو أكتر، أو إحساس بالرعشة وإنك تعبان، طوارئ النهاردة حتى لو مفيش أي عَرَض تاني. كلم فريق الأورام بتاعك أو اتصل بـ١٢٣ حالًا.',
      'https://www.nhs.uk/conditions/neutropenic-sepsis/',
    ),
    AdjustedLine(
      'Do not take paracetamol to bring a fever down and then wait: it hides the one sign that gets you treated fast.',
      'متاخدش باراسيتامول تنزّل الحرارة وتستنى: ده بيخفي العلامة الوحيدة اللي بتخليك تتعالج بسرعة.',
      'https://www.nhs.uk/conditions/neutropenic-sepsis/',
    ),
    AdjustedLine(
      'Anything that looks like an infection - a sore throat, a cough, a cut that is red - is worth a phone call the same day, not a wait.',
      'أي حاجة شكلها عدوى - وجع زور، كحة، جرح محمر - تستاهل تليفون في نفس اليوم، مش استنى.',
      'https://www.nhs.uk/conditions/neutropenic-sepsis/',
    ),
  ],
};
