// Data for the treatment block. One entry per catalog pattern; the key is the
// condition's upstream name. Written from the NHS pages cited in each block.

import 'catalog.dart';
import 'treatment.dart';

const _para = Med(
  Copy('Paracetamol 500mg tablets', 'باراسيتامول ٥٠٠ مجم أقراص'),
  Copy(
    'One dose is 1 or 2 tablets, at least 4 hours apart, no more than 8 tablets in 24 hours.',
    'الجرعة قرص أو قرنين، بين كل جرعة والتانية ٤ ساعات على الأقل، ومتاخدش أكتر من ٨ أقراص في ٢٤ ساعة.',
  ),
  Copy('NHS: Paracetamol', 'NHS: الباراسيتامول'),
  'https://www.nhs.uk/conditions/paracetamol/',
);

const _ibu = Med(
  Copy('Ibuprofen 200mg tablets', 'إيبوبروفين ٢٠٠ مجم أقراص'),
  Copy(
    'One dose is 1 or 2 tablets, up to 3 times a day, at least 4 hours apart, no more than 6 tablets in 24 hours, with or after food.',
    'الجرعة قرص أو قرنين، لحد ٣ مرات في اليوم، بين كل جرعة ٤ ساعات على الأقل، ومتاخدش أكتر من ٦ أقراص في ٢٤ ساعة، مع الأكل أو بعده.',
  ),
  Copy('NHS: Ibuprofen for adults', 'NHS: الإيبوبروفين للكبار'),
  'https://www.nhs.uk/conditions/ibuprofen/',
);

typedef Page = (Copy, String);

const _cold = (
  Copy('NHS: Common cold', 'NHS: البرد'),
  'https://www.nhs.uk/conditions/common-cold/',
);
const _flu = (
  Copy('NHS: Flu', 'NHS: الإنفلونزا'),
  'https://www.nhs.uk/conditions/flu/',
);
const _throat = (
  Copy('NHS: Sore throat', 'NHS: وجع الحلق'),
  'https://www.nhs.uk/conditions/sore-throat/',
);
const _laryng = (
  Copy('NHS: Laryngitis', 'NHS: التهاب الحنجرة'),
  'https://www.nhs.uk/conditions/laryngitis/',
);
const _sinus = (
  Copy('NHS: Sinusitis', 'NHS: التهاب الجيوب الأنفية'),
  'https://www.nhs.uk/conditions/sinusitis-sinus-infection/',
);
const _bronch = (
  Copy('NHS: Bronchitis', 'NHS: التهاب الشعب'),
  'https://www.nhs.uk/conditions/bronchitis/',
);
const _pneum = (
  Copy('NHS: Pneumonia', 'NHS: الالتهاب الرئوي'),
  'https://www.nhs.uk/conditions/pneumonia/',
);
const _ear = (
  Copy('NHS: Ear infections', 'NHS: التهاب الودن'),
  'https://www.nhs.uk/conditions/ear-infections/',
);
const _whoop = (
  Copy('NHS: Whooping cough', 'NHS: الكحة الديكية'),
  'https://www.nhs.uk/conditions/whooping-cough/',
);
const _asthma = (
  Copy('NHS: Asthma', 'NHS: الربو'),
  'https://www.nhs.uk/conditions/asthma/',
);
const _copd = (
  Copy('NHS: COPD', 'NHS: الانسداد الرئوي المزمن'),
  'https://www.nhs.uk/conditions/chronic-obstructive-pulmonary-disease-copd/',
);
const _tb = (
  Copy('NHS: Tuberculosis', 'NHS: الدرن'),
  'https://www.nhs.uk/conditions/tuberculosis-tb/',
);
const _anaph = (
  Copy('NHS: Anaphylaxis', 'NHS: الحساسية المفرطة'),
  'https://www.nhs.uk/conditions/anaphylaxis/',
);
const _bronchx = (
  Copy('NHS: Bronchiectasis', 'NHS: توسّع الشعب'),
  'https://www.nhs.uk/conditions/bronchiectasis/',
);
const _bronchiol = (
  Copy('NHS: Bronchiolitis', 'NHS: التهاب القصيبات'),
  'https://www.nhs.uk/conditions/bronchiolitis/',
);
const _croup = (
  Copy('NHS: Croup', 'NHS: الخُنّاق'),
  'https://www.nhs.uk/conditions/croup/',
);
const _epig = (
  Copy('NHS: Epiglottitis', 'NHS: التهاب لسان المزمار'),
  'https://www.nhs.uk/conditions/epiglottitis/',
);
const _pe = (
  Copy('NHS: Pulmonary embolism', 'NHS: الانصمام الرئوي'),
  'https://www.nhs.uk/conditions/pulmonary-embolism/',
);

/// Warning that holds for every pattern, including those with no home care.
const genericUrgent = <Copy>[
  Copy(
    'Severe trouble breathing, choking or unable to speak: call 999 (Egypt: 123).',
    'صعوبة تنفس شديدة، أو بتتخنق، أو مش قادر تتكلم: اتصل بـ٩٩٩ (في مصر: ١٢٣).',
  ),
  Copy(
    'Chest pain, coughing up blood, or fainting: get urgent help now.',
    'وجع في الصدر، أو كحة بدم، أو إغماء: اطلب مساعدة عاجلة حالًا.',
  ),
];

const _noHome = Copy(
  'No home-care guidance for this pattern came from the pages read for this release, so nothing is filled in here. A pharmacist or doctor is the right next step, and the warning signs below still apply.',
  'مفيش إرشادات منزلية للنمط ده من الصفحات اللي اتراجعت في الإصدار ده، فمفيش حاجة متألّفة هنا. الخطوة الصح إنك تسأل صيدلي أو دكتور، وعلامات الخطر اللي تحت لسه بتنطبق.',
);

/// Used for a pattern where the honest answer is "get assessed", not home care.
const assessOnly = Treatment(
  home: [_noHome],
  avoid: [],
  meds: [],
  seeGp: [],
  urgent: genericUrgent,
  sources: [],
);

const respiratoryTreatments = <String, Treatment>{
  'URTI': Treatment(
    home: [
      Copy('Rest properly.', 'استريح كفاية.'),
      Copy('Drink plenty of fluid, water first.', 'اشرب سوائل كتير، والمية الأول.'),
      Copy('Gargle warm salty water for a sore throat (not for children).', 'اغرغر بمية دافية وملح لوجع الحلق (مش للأطفال).'),
      Copy('Steam eases a blocked nose; not for a child from a bowl of hot water.', 'البخار بيفتح الأنف، بس مش لطفل من طبق مية سخنة.'),
    ],
    avoid: [
      Copy('No aspirin for anyone under 16.', 'مفيش أسبرين لأي حد تحت ١٦ سنة.'),
      Copy('Do not smoke.', 'متدخّنش.'),
    ],
    meds: [_para, _ibu],
    seeGp: [
      Copy('Temperature over 3 days, or symptoms getting worse.', 'حرارة أكتر من ٣ أيام، أو أعراض بتزيد.'),
      Copy('Short of breath, chest pain, or no improvement after 10 days.', 'ضيق نفس، أو وجع صدر، أو مفيش تحسن بعد ١٠ أيام.'),
    ],
    urgent: genericUrgent,
    sources: [_cold],
  ),
  'Influenza': Treatment(
    home: [
      Copy('Rest and sleep.', 'استريح ونام.'),
      Copy('Paracetamol or ibuprofen for the temperature and the aches.', 'باراسيتامول أو إيبوبروفين للحرارة ووجع الجسم.'),
      Copy('Water, enough that your pee is light yellow or clear.', 'مية كفاية إن لون البول يبقى فاتح أو صافي.'),
    ],
    avoid: [
      Copy('Not with cold and flu remedies that also contain paracetamol.', 'مش مع أدوية برد فيها باراسيتامول كمان.'),
      Copy('No aspirin for anyone under 16.', 'مفيش أسبرين لأي حد تحت ١٦ سنة.'),
    ],
    meds: [_para, _ibu],
    seeGp: [
      Copy('You are 65 or over, pregnant, or have a long-term condition.', 'سنك ٦٥ أو أكتر، أو حامل، أو عندك مرض مزمن.'),
      Copy('No improvement after 7 days, or you are worried.', 'مفيش تحسن بعد ٧ أيام، أو قلقان.'),
    ],
    urgent: [
      Copy('Sudden chest pain, severe trouble breathing, or coughing up blood: call 999 (Egypt: 123).', 'وجع صدر مفاجئ، أو صعوبة تنفس شديدة، أو كحة بدم: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_flu],
  ),
  'Viral pharyngitis': Treatment(
    home: [
      Copy('Gargle half a teaspoon of salt in a glass of warm water, then spit it out.', 'اغرغر بنص ملعقة صغيرة ملح في كوب مية دافية، وبعدها تفلّها.'),
      Copy('Water, cool or soft food, and rest.', 'مية، وأكل بارد أو طري، واستريح.'),
      Copy('Suck ice cubes or hard sweets, not for young children.', 'مص مكعبات تلج أو حلويات صلبة، مش للأطفال الصغيرين.'),
    ],
    avoid: [Copy('Smoking and smoky places.', 'التدخين والأماكن اللي فيها دخان.')],
    meds: [_para, _ibu],
    seeGp: [Copy('No improvement after a week.', 'مفيش تحسن بعد أسبوع.')],
    urgent: [
      Copy('Trouble breathing, unable to swallow, drooling, or a high-pitched sound when breathing: call 999 (Egypt: 123).', 'صعوبة تنفس، أو مش قادر تبلع، أو ريالة، أو صوت حاد وقت التنفس: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
      Copy('Very high temperature or signs of dehydration: get urgent advice now.', 'حرارة عالية جدًا أو علامات جفاف: اطلب نصيحة عاجلة حالًا.'),
    ],
    sources: [_throat],
  ),
  'Acute laryngitis': Treatment(
    home: [
      Copy('Speak as little as possible.', 'اتكلم قليل قد ما تقدر.'),
      Copy('Fluids, and keep the air moist.', 'سوائل، ورطّب الهوا.'),
      Copy('Gargle warm salty water (not for children).', 'اغرغر بمية دافية وملح (مش للأطفال).'),
    ],
    avoid: [
      Copy('Do not talk loudly or whisper; both strain the voice.', 'متتكلمش بصوت عالي ولا بالهمس؛ الاتنين بيتعبوا الصوت.'),
      Copy('No smoking, smoky or dusty places, and not much caffeine or alcohol.', 'مفيش تدخين ولا أماكن متربة، وقليل من الكافيين والكحول.'),
    ],
    meds: const [],
    medicineNote: Copy(
      'The page read for this pattern names no medicine with a dose; a pharmacist can advise on something for the pain.',
      'الصفحة اللي اتراجعت للنمط ده مش بتسمّي دوا بجرعة؛ الصيدلي يقدر ينصحك بحاجة للوجع.',
    ),
    seeGp: [Copy('No improvement after 2 weeks, or repeated voice problems.', 'مفيش تحسن بعد أسبوعين، أو مشاكل صوت بتتكرر.')],
    urgent: [
      Copy('Very painful or hard to swallow: urgent advice now.', 'وجع شديد أو صعوبة بلع: نصيحة عاجلة حالًا.'),
      Copy('Difficulty breathing: call 999 (Egypt: 123).', 'صعوبة تنفس: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_laryng],
  ),
  'Acute rhinosinusitis': _sinusitisBlock,
  'Chronic rhinosinusitis': _sinusitisBlock,
  'Allergic sinusitis': _sinusitisBlock,
  'Bronchitis': Treatment(
    home: [
      Copy('Rest, and stay home while you have a temperature.', 'استريح، واقعد في البيت طول ما عندك حرارة.'),
      Copy('Fluids; paracetamol or ibuprofen for pain and temperature.', 'سوائل؛ وباراسيتامول أو إيبوبروفين للوجع والحرارة.'),
      Copy('Honey in a warm drink soothes the throat (not under 1 year).', 'عسل في مشروب دافي بيريّح الحلق (مش تحت سنة).'),
    ],
    avoid: [Copy('Do not smoke.', 'متدخّنش.')],
    meds: [_para, _ibu],
    seeGp: [
      Copy('Cough over 3 weeks that is not getting better.', 'كحة أكتر من ٣ أسابيع ومش بتتحسن.'),
      Copy('Chest pain, or you are over 65, pregnant, or have a long-term condition.', 'وجع صدر، أو فوق ٦٥، أو حامل، أو عندك مرض مزمن.'),
    ],
    urgent: [
      Copy('Coughing up blood, or struggling to breathe: call 999 (Egypt: 123).', 'كحة بدم، أو صعوبة شديدة في التنفس: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
      Copy('Pale, blue or grey lips or skin, or sudden confusion: call 999 (Egypt: 123).', 'شفايف أو جلد باهت أو أزرق أو رمادي، أو تشوش مفاجئ: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_bronch],
  ),
  'Pneumonia': Treatment(
    home: [
      Copy('Rest until you feel better; stay home while you have a temperature.', 'استريح لحد ما تحس أحسن؛ واقعد في البيت طول ما عندك حرارة.'),
      Copy('Fluids; paracetamol or ibuprofen if you have been told you can take them.', 'سوائل؛ وباراسيتامول أو إيبوبروفين لو اتقالك إنك تقدر تاخدهم.'),
      Copy('Cover your mouth and nose when you cough, and wash your hands.', 'غطي فمك وأنفك وقت الكحة، واغسل إيديك.'),
    ],
    avoid: [
      Copy('No cough medicine; coughing clears the infection.', 'مفيش دوا كحة؛ الكحة بتساعد الجسم يتخلص من العدوى.'),
      Copy('Do not smoke.', 'متدخّنش.'),
    ],
    meds: [_para, _ibu],
    seeGp: [
      Copy('Cough up to 3 weeks, yellow or green phlegm, chest pain or breathlessness: urgent GP appointment or 111.', 'كحة لحد ٣ أسابيع، أو بلغم أصفر أو أخضر، أو وجع صدر، أو ضيق نفس: موعد عاجل أو ١١١.'),
    ],
    urgent: [
      Copy('Struggling to breathe, pale or blue lips, coughing up blood, or sudden confusion: call 999 (Egypt: 123).', 'صعوبة شديدة في التنفس، أو شفايف باهتة أو زرقاء، أو كحة بدم، أو تشوش مفاجئ: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_pneum],
  ),
  'Acute otitis media': Treatment(
    home: [
      Copy('Paracetamol or ibuprofen for the pain.', 'باراسيتامول أو إيبوبروفين للوجع.'),
      Copy('Wipe any discharge away with cotton wool.', 'امسح أي إفرازات بقطنة.'),
    ],
    avoid: [
      Copy('Nothing inside the ear, no cotton buds.', 'مفيش حاجة جوه الودن، ولا أعواد قطن.'),
      Copy('Keep water and shampoo out; do not swim.', 'خلي المية والشامبو برة الودن؛ ومتسبحش.'),
      Copy('Decongestants and antihistamines do not help.', 'مضادات الاحتقان ومضادات الهيستامين مش بتفيد.'),
    ],
    meds: [_para, _ibu],
    seeGp: [Copy('Earache not better after 3 days, or repeated infections.', 'وجع ودن مش بيتحسن بعد ٣ أيام، أو التهابات بتتكرر.')],
    urgent: [
      Copy('High temperature, swelling around the ear, fluid from the ear, hearing change, or dizziness and vomiting: urgent appointment or 111.', 'حرارة عالية، أو تورم حوالين الودن، أو سائل من الودن، أو تغيّر في السمع، أو دوخة وقيء: موعد عاجل أو ١١١.'),
    ],
    sources: [_ear],
  ),
  'Whooping cough': Treatment(
    home: [
      Copy('Rest and plenty of fluids.', 'استريح واشرب سوائل كتير.'),
      Copy('Paracetamol or ibuprofen if uncomfortable.', 'باراسيتامول أو إيبوبروفين لو حاسس بعدم راحة.'),
      Copy('Stay off work or school until 48 hours after starting antibiotics.', 'اقعد بعيد عن الشغل أو المدرسة لحد ٤٨ ساعة بعد بداية المضاد الحيوي.'),
    ],
    avoid: [Copy('No aspirin for anyone under 16.', 'مفيش أسبرين لأي حد تحت ١٦ سنة.')],
    meds: [_para, _ibu],
    seeGp: [
      Copy('A baby under 6 months with symptoms, a cough getting worse, or pregnancy with contact: urgent GP appointment or 111.', 'طفل تحت ٦ شهور عنده أعراض، أو كحة بتزيد، أو حمل مع مخالطة: موعد عاجل أو ١١١.'),
    ],
    urgent: [
      Copy('Blue or grey lips or skin, shallow breathing, or chest pain worse on breathing: call 999 (Egypt: 123).', 'شفايف أو جلد أزرق أو رمادي، أو تنفس سطحي، أو وجع صدر بيزيد مع التنفس: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_whoop],
  ),
  'Bronchospasm / acute asthma exacerbation': Treatment(
    home: [
      Copy('Keep your inhaler with you and use it as your care team told you.', 'خلي البخاخة معاك واستخدمها زي ما فريق العلاج قالك.'),
      Copy('Avoid triggers: smoke, air pollution, pollen, animals.', 'ابعد عن المحفزات: الدخان، تلوث الهوا، حبوب اللقاح، الحيوانات.'),
    ],
    avoid: [
      Copy('Do not smoke.', 'متدخّنش.'),
      Copy('Check with a pharmacist before taking aspirin, ibuprofen or beta blockers.', 'اسأل صيدلي قبل ما تاخد أسبرين أو إيبوبروفين أو حاصرات بيتا.'),
    ],
    meds: const [],
    medicineNote: Copy(
      'Asthma medicines are prescribed for you, so the page gives no standard dose to print here. Use your own inhaler as your care team told you.',
      'أدوية الربو بتتكتب ليك، فالصفحة مش بتدي جرعة قياسية تتنشر هنا. استخدم البخاخة بتاعتك زي ما فريق العلاج قالك.',
    ),
    seeGp: [
      Copy('Symptoms not controlled, needing the inhaler more often, or waking at night.', 'أعراض مش متحكّم فيها، أو محتاج البخاخة أكتر، أو بتصحى بالليل.'),
      Copy('After an asthma attack, see a GP within 2 days even if you feel better.', 'بعد نوبة ربو، روح لدكتور خلال يومين حتى لو حسيت إنك أحسن.'),
    ],
    urgent: [
      Copy('Getting worse during an attack, no better after the maximum reliever dose, or no inhaler: call 999 (Egypt: 123).', 'بتزيد أثناء النوبة، أو مفيش تحسن بعد أقصى جرعة من بخاخة الإغاثة، أو مفيش بخاخة: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_asthma],
  ),
  'Acute COPD exacerbation / infection': Treatment(
    home: [
      Copy('Quitting smoking is the main thing that helps.', 'بطلان التدخين أهم حاجة بتساعد.'),
      Copy('Gentle regular activity, and your flu and COVID vaccinations.', 'نشاط خفيف منتظم، وتطعيمات الإنفلونزا وكورونا.'),
      Copy('Keep a diary of what triggers flare-ups.', 'سجّل إيه اللي بيسبب النوبات.'),
    ],
    avoid: [Copy('Do not smoke.', 'متدخّنش.')],
    meds: const [],
    medicineNote: Copy(
      'COPD medicines are prescribed, so the page gives no standard dose to print. Keep using your own inhalers as prescribed.',
      'أدوية الانسداد الرئوي بتتكتب، فالصفحة مش بتدي جرعة قياسية. كمّل بخاخاتك زي ما مكتوب لك.',
    ),
    seeGp: [
      Copy('More short of breath than usual, or repeated chest infections: urgent appointment or 111.', 'ضيق نفس أكتر من المعتاد، أو التهابات صدر بتتكرر: موعد عاجل أو ١١١.'),
    ],
    urgent: [
      Copy('Severe difficulty breathing, tight heavy chest, pain spreading to arms, neck or jaw, or pale blue lips: call 999 (Egypt: 123).', 'صعوبة تنفس شديدة، أو ضغط وتقل في الصدر، أو وجع بيمتد للذراعين أو الرقبة أو الفك، أو شفايف زرقاء: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_copd],
  ),
  'Tuberculosis': Treatment(
    home: [
      Copy('TB is treated with a long course of antibiotics from a specialist; take it exactly as prescribed.', 'الدرن بيتعالج بمضاد حيوي لمدة طويلة من متخصص؛ خده بالظبط زي ما مكتوب.'),
      Copy('Cover your mouth when you cough, and keep rooms ventilated.', 'غطي فمك وقت الكحة، وخلّي الأوضة متجددة الهوا.'),
    ],
    avoid: [Copy('Do not stop the antibiotics early, even if you feel better.', 'متوقفش المضاد الحيوي بدري حتى لو حسيت إنك أحسن.')],
    meds: const [],
    medicineNote: Copy(
      'TB medicines are prescribed and monitored by a specialist team, so no standard dose is printed here.',
      'أدوية الدرن بتتكتب وتتابع من فريق متخصص، فمفيش جرعة قياسية تتنشر هنا.',
    ),
    seeGp: [
      Copy('Cough over 3 weeks, tiredness all the time, night sweats, weight loss, or contact with TB: see a GP.', 'كحة أكتر من ٣ أسابيع، أو تعب طول الوقت، أو عرق ليلي، أو نزول وزن، أو مخالطة حالة درن: روح لدكتور.'),
    ],
    urgent: [
      Copy('Coughing blood: urgent appointment or 111.', 'كحة بدم: موعد عاجل أو ١١١.'),
      Copy('Stiff neck with severe headache, dislike of bright light, seizure or confusion: call 999 (Egypt: 123).', 'تيبّس رقبة مع صداع شديد، أو انزعاج من النور، أو تشنجات أو تشوش: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_tb],
  ),
  'Anaphylaxis': Treatment(
    home: [
      Copy('Avoid the food, medicine or thing you are allergic to, and check labels.', 'ابعد عن الأكل أو الدوا أو الحاجة اللي عندك حساسية منها، واقرا المكونات.'),
      Copy('Carry 2 adrenaline auto-injectors at all times and check their expiry dates.', 'خلي معاك حقنتين أدرينالين دايمًا، وراجع تاريخ الانتهاء.'),
    ],
    avoid: [Copy('Do not leave the auto-injectors somewhere too hot or too cold.', 'متسيبش الحقن في مكان حر جدًا أو بارد جدًا.')],
    meds: const [],
    medicineNote: Copy(
      'The dose is set by your own auto-injector device and your prescription, so no dose is printed here. Use your device as you were trained, then call 999.',
      'الجرعة بتتحدد بالجهاز اللي معاك والروشتة، فمفيش جرعة تتنشر هنا. استخدم جهازك زي ما اتدربت، وبعدها اتصل بـ٩٩٩.',
    ),
    seeGp: [Copy('Ask your GP or allergy clinic about a review and a replacement prescription.', 'اسأل دكتورك أو عيادة الحساسية عن مراجعة وروشتة بديلة.')],
    urgent: [
      Copy('Swelling of lips, mouth, throat or tongue, fast or struggling breathing, or a tight throat: use your auto-injector and call 999 (Egypt: 123).', 'تورم في الشفايف أو الفم أو الزور أو اللسان، أو تنفس سريع أو صعب، أو زور مقفول: استخدم الحقنة واتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_anaph],
  ),
  'Bronchiectasis': Treatment(
    home: [
      Copy('Regular exercise helps clear your lungs; your care team can advise.', 'التمرين المنتظم بيساعد تنظيف الرئة؛ فريق العلاج يقدر ينصحك.'),
      Copy('Healthy diet, healthy weight, and wash your hands often.', 'أكل صحي، ووزن صحي، واغسل إيديك كتير.'),
    ],
    avoid: [Copy('Do not smoke.', 'متدخّنش.')],
    meds: const [],
    medicineNote: Copy(
      'Bronchiectasis treatment (including inhalers and antibiotics) is prescribed for you, so no standard dose is printed here.',
      'علاج توسّع الشعب (بما فيه البخاخات والمضادات الحيوية) بيتكتب ليك، فمفيش جرعة قياسية تتنشر هنا.',
    ),
    seeGp: [Copy('Cough over 3 weeks, or you think you may have it.', 'كحة أكتر من ٣ أسابيع، أو حاسس إن عندك الحالة.')],
    urgent: [
      Copy('Coughing more than a few streaks of blood, or severe difficulty breathing: call 999 (Egypt: 123).', 'كحة بأكتر من شوية خطوط دم، أو صعوبة تنفس شديدة: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
      Copy('Much more phlegm, or more breathless than usual: urgent appointment or 111.', 'بلغم أكتر بكتير، أو ضيق نفس أكتر من المعتاد: موعد عاجل أو ١١١.'),
    ],
    sources: [_bronchx],
  ),
  'Bronchiolitis': Treatment(
    home: [
      Copy('Children paracetamol over 2 months, or ibuprofen over 3 months, if distressed (not both together).', 'باراسيتامول للأطفال فوق شهرين، أو إيبوبروفين فوق ٣ شهور، لو الطفل متضايق (مش الاتنين مع بعض).'),
      Copy('Keep the child upright when awake, and give plenty of fluids.', 'خلّي الطفل قاعد لما يكون صاحي، وادّيه سوائل كتير.'),
    ],
    avoid: [Copy('Do not give both medicines at the same time.', 'متدّيش الدواين مع بعض في نفس الوقت.')],
    meds: const [],
    medicineNote: Copy(
      'Only children doses are given on the page read; check the leaflet or ask a pharmacist for the right dose for your child.',
      'الصفحة اللي اتراجعت بتدي جرعات أطفال بس؛ راجع النشرة أو اسأل صيدلي عن الجرعة الصح لطفلك.',
    ),
    seeGp: [
      Copy('A cold getting worse, feeding much less, or a dry nappy for 12 hours: urgent appointment or 111.', 'برد بيزيد، أو بياكل أقل بكتير، أو حفاضة ناشفة ١٢ ساعة: موعد عاجل أو ١١١.'),
    ],
    urgent: [
      Copy('Difficulty breathing, pauses in breathing, or blue or grey skin or lips: call 999 (Egypt: 123).', 'صعوبة تنفس، أو وقفات في التنفس، أو جلد أو شفايف أزرق أو رمادي: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_bronchiol],
  ),
  'Croup': Treatment(
    home: [
      Copy('Sit the child upright, keep them calm; crying makes it worse.', 'قعّد الطفل، وخلّيه هادي؛ العياط بيزوّد الأعراض.'),
      Copy('Plenty of fluids, and paracetamol or ibuprofen for temperature or discomfort.', 'سوائل كتير، وباراسيتامول أو إيبوبروفين للحرارة أو عدم الراحة.'),
    ],
    avoid: [Copy('Do not use steam rooms or steam inhalation for the child.', 'متستخدمش البخار أو أوضة مليانة بخار للطفل.')],
    meds: [_para, _ibu],
    seeGp: [Copy('You think your child has croup, or they are getting worse: urgent appointment or 111.', 'حاسس إن طفلك عنده خُنّاق، أو حالته بتسوء: موعد عاجل أو ١١١.')],
    urgent: [
      Copy('Struggling to breathe, grunting, tummy sucking under the ribs, or blue or pale skin: call 999 (Egypt: 123).', 'صعوبة تنفس، أو صوت زفير، أو البطن بتتشفحت تحت الضلوع، أو جلد أزرق أو باهت: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_croup],
  ),
  'Epiglottitis': Treatment(
    home: [Copy('There is no home care for this. Stay upright and get emergency help.', 'مفيش علاج منزلي للحالة دي. اقعد عدل واطلب إسعاف.')],
    avoid: [Copy('Do not lie down; it can make breathing worse.', 'متنامش على ضهرك؛ ممكن يزوّد صعوبة التنفس.')],
    meds: const [],
    medicineNote: Copy(
      'This is treated in hospital, so no medicine or dose is printed here.',
      'الحالة دي بتتعالج في المستشفى، فمفيش دوا أو جرعة تتنشر هنا.',
    ),
    seeGp: [],
    urgent: [
      Copy('If you think you or your child may have epiglottitis: call 999 now (Egypt: 123).', 'لو حاسس إنك أو طفلك عندك التهاب لسان المزمار: اتصل بـ٩٩٩ حالًا (في مصر: ١٢٣).'),
    ],
    sources: [_epig],
  ),
  'Pulmonary embolism': Treatment(
    home: [
      Copy('Treatment is in hospital, then blood thinners for a period set by your team.', 'العلاج في المستشفى، وبعدها مسيلات دم لمدة بيحددها فريقك.'),
      Copy('While seated, bend and straighten legs and feet every 30 minutes; walk when you can.', 'وإنت قاعد، حرّك رجليك وقدميك كل ٣٠ دقيقة؛ وامشي لما تقدر.'),
    ],
    avoid: [Copy('Do not sit for long periods without moving, and not much alcohol.', 'متقعدش فترات طويلة من غير حركة، وقليل من الكحول.')],
    meds: const [],
    medicineNote: Copy(
      'Blood thinners are prescribed and monitored, so no standard dose is printed here.',
      'مسيلات الدم بتتكتب وتتابع، فمفيش جرعة قياسية تتنشر هنا.',
    ),
    seeGp: [Copy('Coughing up blood, or any symptom that worries you: urgent appointment or 111.', 'كحة بدم، أو أي عرض مقلق: موعد عاجل أو ١١١.')],
    urgent: [
      Copy('Sudden breathlessness, chest or upper back pain, a very fast heartbeat, or passing out: call 999 (Egypt: 123).', 'ضيق نفس مفاجئ، أو وجع في الصدر أو أعلى الضهر، أو ضربات قلب سريعة جدًا، أو إغماء: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_pe],
  ),
};

const _sinusitisBlock = Treatment(
  home: [
    Copy('Rest, and plenty of fluids.', 'استريح، واشرب سوائل كتير.'),
    Copy('Paracetamol or ibuprofen for the pain.', 'باراسيتامول أو إيبوبروفين للوجع.'),
    Copy('Stay away from what triggers your allergies.', 'ابعد عن اللي بيهيّج الحساسية.'),
  ],
  avoid: [Copy('Do not use decongestant sprays for more than a few days without advice.', 'متستخدمش بخاخات الاحتقان أكتر من كام يوم من غير نصيحة.')],
  meds: [_para, _ibu],
  seeGp: [
    Copy('No improvement after 7 days of pharmacy or GP treatment, or 3 weeks of self-care.', 'مفيش تحسن بعد ٧ أيام علاج من الصيدلية أو الدكتور، أو ٣ أسابيع علاج بنفسك.'),
    Copy('Sinusitis that keeps coming back.', 'التهاب جيوب بيرجع تاني.'),
  ],
  urgent: [
    Copy('Very unwell, painkillers not helping or symptoms worse, or a weak immune system: urgent appointment or 111.', 'تعبان جدًا، أو المسكنات مش بتفيد أو الأعراض بتزيد، أو مناعة ضعيفة: موعد عاجل أو ١١١.'),
  ],
  sources: [_sinus],
);

const _heartburn = (
  Copy('NHS: Heartburn and acid reflux', 'NHS: الحرقان وارتجاع المريء'),
  'https://www.nhs.uk/conditions/heartburn-and-acid-reflux/',
);
const _hivPage = (
  Copy('NHS: HIV', 'NHS: فيروس نقص المناعة'),
  'https://www.nhs.uk/conditions/hiv/',
);
const _anaemia = (
  Copy('NHS: Iron deficiency anaemia', 'NHS: أنيميا نقص الحديد'),
  'https://www.nhs.uk/conditions/iron-deficiency-anaemia/',
);
const _hernia = (
  Copy('NHS: Hernia', 'NHS: الفتق'),
  'https://www.nhs.uk/conditions/hernia/',
);
const _mg = (
  Copy('NHS: Myasthenia gravis', 'NHS: الوهن العضلي'),
  'https://www.nhs.uk/conditions/myasthenia-gravis/',
);
const _gbs = (
  Copy('NHS: Guillain-Barré syndrome', 'NHS: متلازمة غيلان-باريه'),
  'https://www.nhs.uk/conditions/guillain-barre-syndrome/',
);
const _af = (
  Copy('NHS: Atrial fibrillation', 'NHS: الرجفان الأذيني'),
  'https://www.nhs.uk/conditions/atrial-fibrillation/',
);
const _oedema = (
  Copy('NHS: Oedema', 'NHS: تورم بالسوائل'),
  'https://www.nhs.uk/conditions/oedema/',
);
const _lupus = (
  Copy('NHS: Lupus', 'NHS: الذئبة'),
  'https://www.nhs.uk/conditions/lupus/',
);
const _angina = (
  Copy('NHS: Angina', 'NHS: الذبحة الصدرية'),
  'https://www.nhs.uk/conditions/angina/',
);
const _panic = (
  Copy('NHS: Panic disorder', 'NHS: اضطراب الهلع'),
  'https://www.nhs.uk/conditions/panic-disorder/',
);
const _heartAttack = (
  Copy('NHS: Heart attack', 'NHS: الأزمة القلبية'),
  'https://www.nhs.uk/conditions/heart-attack/',
);
const _pericard = (
  Copy('NHS: Pericarditis', 'NHS: التهاب التامور'),
  'https://www.nhs.uk/conditions/pericarditis/',
);
const _sarcoid = (
  Copy('NHS: Sarcoidosis', 'NHS: الساركويد'),
  'https://www.nhs.uk/conditions/sarcoidosis/',
);
const _cluster = (
  Copy('NHS: Cluster headaches', 'NHS: الصداع العنقودي'),
  'https://www.nhs.uk/conditions/cluster-headaches/',
);

const otherTreatments = <String, Treatment>{
  'Possible NSTEMI / STEMI': _heartAttackBlock,
  'GERD': Treatment(
    home: [
      Copy('Smaller, more frequent meals; lose weight if you are overweight.', 'وجبات أصغر وأكتر؛ ولو وزنك زايد خسّ شوية.'),
      Copy('Try to relax; stress makes it worse.', 'حاول تهدى؛ التوتر بيزوّدها.'),
    ],
    avoid: [
      Copy('No food or drink that triggers it, and nothing to eat 3 to 4 hours before bed.', 'مفيش أكل أو شرب بيحفّزها، ومفيش أكل قبل النوم بـ٣ أو ٤ ساعات.'),
      Copy('Tight clothes at the waist, smoking, and too much alcohol.', 'هدوم ضيقة على الوسط، والتدخين، وكحول كتير.'),
      Copy('Do not stop a prescribed medicine without asking a doctor.', 'متوقفش دوا مكتوب لك من غير ما تسأل دكتور.'),
    ],
    meds: const [],
    medicineNote: Copy(
      'The page points to pharmacy medicines for heartburn but gives no dose, so none is printed here. Ask a pharmacist.',
      'الصفحة بتشير لأدوية من الصيدلية للحرقان بس مش بتدي جرعة، فمفيش جرعة تتنشر هنا. اسأل صيدلي.',
    ),
    seeGp: [
      Copy('Heartburn most days, or lifestyle changes and pharmacy medicines not helping.', 'حرقان معظم الأيام، أو التغييرات وأدوية الصيدلية مش بتفيد.'),
      Copy('Food getting stuck, frequent vomiting, or weight loss for no reason.', 'أكل بيقف في الزور، أو ترجيع متكرر، أو نزول وزن من غير سبب.'),
    ],
    urgent: genericUrgent,
    sources: [_heartburn],
  ),
  'HIV (initial infection)': Treatment(
    home: [
      Copy('If you may have been exposed in the last 72 hours, go to a sexual health clinic or A&E for PEP now.', 'لو ممكن تكون اتعرّضت في آخر ٧٢ ساعة، روح عيادة صحة جنسية أو الطوارئ فورًا لعلاج الوقاية PEP.'),
      Copy('Condoms protect against HIV; do not share needles.', 'الكندوم بيحمي من الفيروس؛ ومتشاركش السرنجات.'),
    ],
    avoid: [Copy('Do not wait to see if symptoms appear; testing is the only way to know.', 'متستناش أعراض تظهر؛ التحليل هو الطريقة الوحيدة للتأكد.')],
    meds: const [],
    medicineNote: Copy(
      'HIV medicines and PEP are prescribed and monitored by a clinic, so no standard dose is printed here.',
      'أدوية الفيروس وPEP بتتكتب وتتابع في عيادة، فمفيش جرعة قياسية تتنشر هنا.',
    ),
    seeGp: [Copy('Get tested at a sexual health clinic; it is free and confidential.', 'اعمل تحليل في عيادة صحة جنسية؛ مجاني وسري.')],
    urgent: [Copy('Exposure in the last 72 hours: go to a sexual health clinic now, PEP may still work.', 'تعرض في آخر ٧٢ ساعة: روح عيادة صحة جنسية حالًا، علاج الوقاية ممكن يشتغل.')],
    sources: [_hivPage],
  ),
  'Anemia': Treatment(
    home: [
      Copy('Iron deficiency is found with a blood test and treated with iron, usually from a GP.', 'نقص الحديد بيتكشف بتحليل دم وبيتعالج بالحديد، عادة من دكتور.'),
    ],
    avoid: [Copy('Do not treat suspected anaemia with supplements alone without a test.', 'متعالجش أنيميا مشخّصة بالمكملات لوحدها من غير تحليل.')],
    meds: const [],
    medicineNote: Copy(
      'Iron is prescribed after a blood test, so no standard dose is printed here.',
      'الحديد بيتكتب بعد تحليل دم، فمفيش جرعة قياسية تتنشر هنا.',
    ),
    seeGp: [Copy('You think you may have iron deficiency anaemia: see a GP for a blood test.', 'حاسس إن عندك أنيميا نقص حديد: روح لدكتور لتحليل دم.')],
    urgent: genericUrgent,
    sources: [_anaemia],
  ),
  'Inguinal hernia': Treatment(
    home: [
      Copy('Healthy weight, regular activity, and quitting smoking if you smoke.', 'وزن صحي، ونشاط منتظم، وبطّل التدخين لو بتدخن.'),
      Copy('See a GP if you have a cough that does not settle, since coughing strains the hernia.', 'روح لدكتور لو عندك كحة مش بتخلص، لأن الكحة بتزوّد الفتق.'),
    ],
    avoid: [Copy('Do not push the hernia back or ignore new pain in it.', 'متزقش الفتق لداخل ولا تتجاهل وجع جديد فيه.')],
    meds: const [],
    medicineNote: Copy(
      'A hernia is usually repaired with surgery; the page names no medicine with a dose.',
      'الفتق عادة بيتصلّح بجراحة؛ والصفحة مش بتسمّي دوا بجرعة.',
    ),
    seeGp: [Copy('You think you have a hernia.', 'حاسس إن عندك فتق.')],
    urgent: [
      Copy('Pain in or around the hernia, bloated tummy, vomiting, vomiting blood, constipation or a high temperature: get urgent help now.', 'وجع في الفتق أو حواليه، أو انتفاخ في البطن، أو ترجيع، أو ترجيع دم، أو إمساك، أو حرارة: اطلب مساعدة عاجلة حالًا.'),
    ],
    sources: [_hernia],
  ),
  'Myasthenia gravis': Treatment(
    home: [Copy('This is managed by a specialist team with prescribed medicines; rest when muscles tire.', 'الحالة بتتدارك من فريق متخصص بأدوية مكتوبة؛ استريح لما العضلات تتعب.')],
    avoid: [Copy('Do not start or stop any medicine without asking your team.', 'متبدأش أو توقف أي دوا من غير ما تسأل فريقك.')],
    meds: const [],
    medicineNote: Copy('Treatment is prescribed and adjusted by a specialist, so no standard dose is printed here.', 'العلاج بيتكتب ويتعدل من متخصص، فمفيش جرعة قياسية تتنشر هنا.'),
    seeGp: [Copy('Long-lasting or worrying weakness, droopy eyelids, or trouble swallowing: see a GP.', 'ضعف مستمر أو مقلق، أو جفون بترخي، أو صعوبة بلع: روح لدكتور.')],
    urgent: genericUrgent,
    sources: [_mg],
  ),
  'Guillain-Barré syndrome': Treatment(
    home: [Copy('This needs hospital assessment and treatment; do not wait at home.', 'الحالة محتاجة تقييم وعلاج في المستشفى؛ متستناش في البيت.')],
    avoid: [Copy('Do not delay because symptoms seem mild at first.', 'متأجّلش لأن الأعراض بتبان خفيفة في الأول.')],
    meds: const [],
    medicineNote: Copy('Treatment is given in hospital, so no medicine or dose is printed here.', 'العلاج بيتعطى في المستشفى، فمفيش دوا أو جرعة تتنشر هنا.'),
    seeGp: [Copy('You think you may have it: urgent appointment or 111.', 'حاسس إن عندك الحالة: موعد عاجل أو ١١١.')],
    urgent: [
      Copy('Face drooping, trouble swallowing, cannot lift an arm, or slurred speech: call 999 (Egypt: 123).', 'وش مرتخي، أو صعوبة بلع، أو مش قادر تشيل دراعك، أو كلام متلخبط: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_gbs],
  ),
  'Atrial fibrillation': Treatment(
    home: [
      Copy('Healthy weight, balanced diet, and at least 150 minutes of moderate exercise a week.', 'وزن صحي، وأكل متوازن، و١٥٠ دقيقة تمرين متوسط في الأسبوع على الأقل.'),
      Copy('Avoid triggers: caffeine, spicy food, stress, dehydration, lack of sleep.', 'ابعد عن المحفزات: كافيين، أكل حرّاق، توتر، قلة شرب، قلة نوم.'),
    ],
    avoid: [Copy('No smoking, not too much alcohol, and do not over-exercise.', 'مفيش تدخين، وقليل من الكحول، ومتتمرنش بعنف.')],
    meds: const [],
    medicineNote: Copy('Blood thinners and rate medicines are prescribed and monitored, so no standard dose is printed here.', 'مسيلات الدم وأدوية ضبط النبض بتتكتب وتتابع، فمفيش جرعة قياسية تتنشر هنا.'),
    seeGp: [Copy('An irregular or pounding heartbeat: see a GP.', 'ضربات قلب غير منتظمة أو قوية: روح لدكتور.')],
    urgent: [
      Copy('Fast or irregular heartbeat with chest pain, breathlessness, sweating, sickness, faintness, or one-sided weakness: call 999 (Egypt: 123).', 'ضربات سريعة أو غير منتظمة مع وجع صدر، أو ضيق نفس، أو عرق، أو ترجيع، أو دوخة، أو ضعف في ناحية: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_af],
  ),
  'Localized edema': Treatment(
    home: [
      Copy('Raise the swollen area on a chair or pillows, and walk gently.', 'ارفع المكان المتورم على كرسي أو مخدة، وامشي شوية.'),
      Copy('Wide comfortable shoes, and wash, dry and moisturise your feet.', 'جزم واسعة مريحة، واغسل وجفف ورطّب رجليك.'),
    ],
    avoid: [Copy('Do not stand or sit still for long periods.', 'متقفش أو تقعد ساكن فترة طويلة.')],
    meds: const [],
    medicineNote: Copy('The page names no medicine with a dose for swelling; a GP or pharmacist can advise.', 'الصفحة مش بتسمّي دوا بجرعة للتورم؛ الدكتور أو الصيدلي يقدر ينصح.'),
    seeGp: [
      Copy('Both ankles, feet or legs swollen and not better after a few days at home, or you have a heart, kidney or vein condition.', 'الكعبين أو الرجلين متورمين ومش أحسن بعد كام يوم علاج منزلي، أو عندك مشكلة قلب أو كلى أو أوردة.'),
    ],
    urgent: [
      Copy('Swelling in one leg you cannot explain, severe or sudden swelling, or swelling with breathlessness or chest pain: get urgent help now.', 'تورم في رجل واحدة مش عارف سببه، أو تورم شديد أو مفاجئ، أو تورم مع ضيق نفس أو وجع صدر: اطلب مساعدة عاجلة حالًا.'),
    ],
    sources: [_oedema],
  ),
  'SLE': Treatment(
    home: [
      Copy('High-factor sunscreen (at least 50) and a hat in the sun.', 'صن سكرين عالي (٥٠ على الأقل) وقبعة في الشمس.'),
      Copy('Pace yourself, stay active on good days, and manage stress.', 'نظّم مجهودك، واتحرك في الأيام الحلوة، وتحكم في التوتر.'),
    ],
    avoid: [Copy('Do not skip sun protection, even on cloudy days.', 'متتجاهلش واقي الشمس حتى في الأيام الغيمة.')],
    meds: const [],
    medicineNote: Copy('Lupus medicines are prescribed and monitored by a specialist, so no standard dose is printed here.', 'أدوية الذئبة بتتكتب وتتابع من متخصص، فمفيش جرعة قياسية تتنشر هنا.'),
    seeGp: [Copy('You often get symptoms of lupus; early treatment works better.', 'الأعراض بتيجي كتير؛ العلاج المبكر أحسن.')],
    urgent: genericUrgent,
    sources: [_lupus],
  ),
  'Stable angina': _anginaBlock,
  'Unstable angina': _anginaBlock,
  'Panic attack': Treatment(
    home: [
      Copy('Slow breathing and staying where you are can help a panic attack pass.', 'التنفس الهادي والبقاء في مكانك ممكن يساعدوا النوبة تعدي.'),
      Copy('Panic disorder is treated with talking therapy, and sometimes medicine, from a GP.', 'اضطراب الهلع بيتعالج بعلاج كلامي، وأحيانًا دوا، من دكتور.'),
    ],
    avoid: [Copy('Do not assume chest symptoms are panic without being checked once.', 'متفترضش إن أعراض الصدر هلع من غير كشف مرة.')],
    meds: const [],
    medicineNote: Copy('The page gives no medicine with a dose for panic attacks; a GP can discuss options.', 'الصفحة مش بتدي دوا بجرعة لنوبات الهلع؛ الدكتور يقدر يناقش الخيارات.'),
    seeGp: [Copy('You have been having panic attacks: see a GP.', 'بتجيلك نوبات هلع: روح لدكتور.')],
    urgent: [
      Copy('Chest pain, breathlessness or faintness for the first time: get it checked urgently rather than assuming panic.', 'وجع صدر أو ضيق نفس أو دوخة أول مرة: اكشف عاجل بدل ما تفترض إنه هلع.'),
    ],
    sources: [_panic],
  ),
  'Pericarditis': Treatment(
    home: [Copy('This needs a GP or hospital assessment; rest until you are told otherwise.', 'الحالة محتاجة كشف دكتور أو مستشفى؛ استريح لحد ما يتقالك غير كده.')],
    avoid: [Copy('Do not ignore chest pain that is sharp or worse on deep breathing.', 'متتجاهلش وجع صدر حاد أو بيزيد مع النفس العميق.')],
    meds: const [],
    medicineNote: Copy('Treatment is prescribed after assessment, so no standard dose is printed here.', 'العلاج بيتكتب بعد الكشف، فمفيش جرعة قياسية تتنشر هنا.'),
    seeGp: [Copy('Sharp chest pain that worsens with deep breath, swallowing, coughing or lying down: urgent appointment or 111.', 'وجع صدر حاد بيزيد مع النفس العميق أو البلع أو الكحة أو الاستلقاء: موعد عاجل أو ١١١.')],
    urgent: [
      Copy('Sudden chest pain spreading to arms, back, neck or jaw, tight or heavy, with breathlessness or sweating, over 15 minutes: call 999 (Egypt: 123).', 'وجع صدر مفاجئ بيمتد للذراعين أو الضهر أو الرقبة أو الفك، أو ضغط وتقل، مع ضيق نفس أو عرق، أكتر من ١٥ دقيقة: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
    ],
    sources: [_pericard],
  ),
  'Cluster headache': Treatment(
    home: [Copy('Cluster headache needs a GP diagnosis; the page gives no home treatment for an attack.', 'الصداع العنقودي محتاج تشخيص دكتور؛ والصفحة مش بتدي علاج منزلي للنوبة.')],
    avoid: [Copy('Paracetamol and ibuprofen usually do not help cluster headache; do not keep doubling them.', 'الباراسيتامول والإيبوبروفين عادة مش بيفيدوا الصداع العنقودي؛ متضاعفش الجرعة.')],
    meds: const [],
    medicineNote: Copy('Treatment for cluster headache is prescribed (often oxygen or a specific medicine), so no dose is printed here.', 'علاج الصداع العنقودي بيتكتب (غالبًا أكسجين أو دوا مخصص)، فمفيش جرعة تتنشر هنا.'),
    seeGp: [Copy('You think you have cluster headaches, or your usual treatment stops working.', 'حاسس إن عندك صداع عنقودي، أو علاجك المعتاد بقى مش بيفيد.')],
    urgent: [
      Copy('A drooping eyelid or a smaller pupil on one side, for the first time: call 999 (Egypt: 123).', 'جفن مرتخي أو بؤبؤ أصغر في ناحية، أول مرة: اتصل بـ٩٩٩ (في مصر: ١٢٣).'),
      Copy('Severe headache with jaw pain when eating, blurred or double vision, or numbness or weakness: urgent appointment or 111.', 'صداع شديد مع وجع فك وقت الأكل، أو زغللة أو شفع، أو تنميل أو ضعف: موعد عاجل أو ١١١.'),
    ],
    sources: [_cluster],
  ),
  'Sarcoidosis': Treatment(
    home: [Copy('Sarcoidosis is monitored by a specialist; many people need no treatment at all.', 'الساركويد بيتابع من متخصص؛ ناس كتير مش محتاجين علاج خالص.')],
    avoid: [Copy('Do not start steroids or any medicine for it on your own.', 'متبدأش كورتيزون أو أي دوا للحالة لوحدك.')],
    meds: const [],
    medicineNote: Copy('Treatment, when needed, is prescribed and monitored, so no standard dose is printed here.', 'العلاج، لو محتاج، بيتكتب ويتابع، فمفيش جرعة قياسية تتنشر هنا.'),
    seeGp: [Copy('A persistent cough, breathlessness, or unexplained lumps or rashes: see a GP.', 'كحة مستمرة، أو ضيق نفس، أو تورمات أو طفح مش معروف سببه: روح لدكتور.')],
    urgent: genericUrgent,
    sources: [_sarcoid],
  ),
};

const _anginaBlock = Treatment(
  home: [
    Copy('Avoid triggers: stress, cold, and large meals.', 'ابعد عن المحفزات: التوتر، والبرد، والوجبات الكبيرة.'),
    Copy('Keep your angina medicine with you and use it as your doctor told you.', 'خلي دوا الذبحة معاك واستخدمه زي ما الدكتور قالك.'),
  ],
  avoid: [Copy('Do not smoke, and keep weight, blood pressure and cholesterol in check.', 'متدخّنش، وخلي الوزن والضغط والكوليسترول تحت السيطرة.')],
  meds: const [],
  medicineNote: Copy('Angina medicine (usually a GTN spray or tablets) is prescribed, so no standard dose is printed here.', 'دوا الذبحة (غالبًا سبراي أو أقراص GTN) بيتكتب، فمفيش جرعة قياسية تتنشر هنا.'),
  seeGp: [Copy('Chest symptoms that come and go, or your angina feels worse, more often, longer, or at rest: urgent appointment or 111.', 'أعراض صدر بتيجي وتروح، أو الذبحة بقت أسوأ أو أكتر أو أطول أو وقت الراحة: موعد عاجل أو ١١١.')],
  urgent: [
    Copy('Chest pain that does not stop after resting a few minutes or after your angina medicine: call 999 now (Egypt: 123).', 'وجع صدر مش بيقف بعد دقايق راحة أو بعد دوا الذبحة: اتصل بـ٩٩٩ حالًا (في مصر: ١٢٣).'),
  ],
  sources: [_angina],
);

const _heartAttackBlock = Treatment(
  home: [
    Copy('If chest pain is happening now, sit and rest while you wait for help.', 'لو الوجع بيحصل دلوقتي، اقعد واستريح لحد ما المساعدة توصل.'),
    Copy('Afterwards: stop smoking, eat a balanced diet, keep weight, blood pressure and cholesterol healthy, and exercise regularly.', 'بعد كده: بطّل التدخين، وكل أكل متوازن، وخلي الوزن والضغط والكوليسترول صحيين، واتمرن بانتظام.'),
  ],
  avoid: [Copy('Do not drive yourself to hospital; call 999.', 'متسوقش نفسك للمستشفى؛ اتصل بـ٩٩٩.')],
  meds: const [],
  medicineNote: Copy(
    'Heart attack treatment starts in hospital, so no medicine or dose is printed here.',
    'علاج الأزمة القلبية بيبدأ في المستشفى، فمفيش دوا أو جرعة تتنشر هنا.',
  ),
  seeGp: [
    Copy('Suddenly more short of breath, chest pain with sickness, or a racing or fluttering heartbeat: call 111.', 'ضيق نفس مفاجئ أكتر من المعتاد، أو وجع صدر مع ترجيع، أو ضربات قلب سريعة أو مرتجفة: اتصل بـ١١١.'),
  ],
  urgent: [
    Copy('Chest pain that feels tight or squeezing, or spreads to arms, neck or jaw: call 999 now (Egypt: 123).', 'وجع صدر بضغط أو تقل، أو بيمتد للذراعين أو الرقبة أو الفك: اتصل بـ٩٩٩ حالًا (في مصر: ١٢٣).'),
    Copy('Severe difficulty breathing, or pale, blue or grey lips or skin: call 999 now (Egypt: 123).', 'صعوبة تنفس شديدة، أو شفايف أو جلد باهت أو أزرق أو رمادي: اتصل بـ٩٩٩ حالًا (في مصر: ١٢٣).'),
  ],
  sources: [_heartAttack],
);
