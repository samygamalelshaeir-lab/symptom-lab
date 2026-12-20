/// Drinks a person in Egypt actually has, each with what it is for, how strong
/// the evidence is, and who must not have it.
///
/// Rules this file follows:
///  - an entry is only listed if it has a source; "no clinical evidence found"
///    is written as such rather than dressed up;
///  - the grade is the strength of the evidence, not the popularity of the drink;
///  - nothing here is a treatment for a named condition. It is comfort and
///    general measures, and it never replaces the care level or the red flags.
library;

enum Grade { good, moderate, weak, mixed, none, avoid }

class Fluid {
  final String id;
  final String en;
  final String ar;
  final String useEn;
  final String useAr;
  final Grade grade;
  final String evidenceEn;
  final String evidenceAr;
  final String cautionEn;
  final String cautionAr;
  final String source;

  const Fluid({
    required this.id,
    required this.en,
    required this.ar,
    required this.useEn,
    required this.useAr,
    required this.grade,
    required this.evidenceEn,
    required this.evidenceAr,
    required this.cautionEn,
    required this.cautionAr,
    required this.source,
  });
}

const fluids = <Fluid>[
  Fluid(
    id: 'water',
    en: 'Water',
    ar: 'ماء',
    useEn: 'replaces the fluid you lose with fever or a blocked nose',
    useAr: 'بيعوّض السوائل اللي بتخسرها مع الحرارة أو انسداد الأنف',
    grade: Grade.good,
    evidenceEn:
        'NHS: water is the best choice for a high temperature; drink enough that your pee is light yellow and clear.',
    evidenceAr:
        'NHS: الماء أفضل اختيار مع ارتفاع الحرارة؛ اشرب لحد ما لون البول يبقى أصفر فاتح وصافي.',
    cautionEn:
        'Nothing stops you drinking it, except in the emergency case, where nothing goes by mouth at all.',
    cautionAr:
        'مفيش حاجة تمنعك تشربه، إلا لو الحالة طوارئ - ساعتها مفيش أي حاجة بالفم.',
    source: 'https://www.nhs.uk/conditions/fever-in-adults/',
  ),
  Fluid(
    id: 'ors',
    en: 'Oral rehydration solution',
    ar: 'محلول معالجة الجفاف',
    useEn: 'a sachet from the pharmacy, mixed with water, for diarrhoea or vomiting',
    useAr: 'كيس من الصيدلية على ماء، للإسهال أو الترجيع',
    grade: Grade.good,
    evidenceEn:
        'Cochrane review: reduced-osmolarity solution is the standard treatment for dehydration from acute diarrhoea; NHS names the powder as what a pharmacist will offer.',
    evidenceAr:
        'مراجعة Cochrane: المحلول منخفض الأسمولية هو العلاج المعتاد للجفاف من الإسهال الحاد؛ وNHS بيذكر البودرة كحاجة الصيدلي هيعرضها.',
    cautionEn:
        'Ask a pharmacist first if you have kidney or heart problems, or diabetes: the salt and sugar in it are the point and also the risk.',
    cautionAr:
        'اسأل الصيدلي الأول لو عندك مشكلة في الكلى أو القلب أو سكري: الملح والسكر اللي فيه هو الفايدة وهو الخطر في نفس الوقت.',
    source: 'https://www.cochrane.org/evidence/CD002847',
  ),
  Fluid(
    id: 'honey',
    en: 'Warm water with lemon and honey',
    ar: 'ماء دافي بليمون وعسل',
    useEn: 'for a cough',
    useAr: 'للكحة',
    grade: Grade.moderate,
    evidenceEn:
        'NHS: hot lemon and honey can have an effect similar to cough syrup. That is a symptom effect, not a cure.',
    evidenceAr:
        'NHS: الليمون والعسل الدافيين ممكن يكون لهم تأثير زي شراب الكحة. ده تأثير على العَرَض، مش علاج للسبب.',
    cautionEn: 'No honey for anyone under one year old. Not a hot drink for small children.',
    cautionAr: 'ممنوع العسل لأي حد أقل من سنة. ومش مشروب سخن للأطفال الصغيرين.',
    source: 'https://www.nhs.uk/conditions/cough/',
  ),
  Fluid(
    id: 'ice',
    en: 'Ice cubes or an ice lolly',
    ar: 'مكعبات تلج أو آيس لولي',
    useEn: 'for a sore throat, to make swallowing hurt less',
    useAr: 'لوجع الزور، عشان البلع يبقى أقل وجع',
    grade: Grade.weak,
    evidenceEn: 'NHS lists sucking ice cubes or ice lollies as a way to soothe a sore throat.',
    evidenceAr: 'NHS بيذكر مص مكعبات التلج أو الآيس لولي كطريقة لتخفيف وجع الزور.',
    cautionEn: 'Comfort only. Nothing in it treats an infection.',
    cautionAr: 'تخفيف بس. مفيش فيه حاجة بتعالج عدوى.',
    source: 'https://www.nhs.uk/conditions/sore-throat/',
  ),
  Fluid(
    id: 'gargle',
    en: 'Warm salty water, gargled not swallowed',
    ar: 'ماء دافي بالملح للغرغرة، مش للبلع',
    useEn: 'for a sore throat',
    useAr: 'لوجع الزور',
    grade: Grade.weak,
    evidenceEn: 'NHS lists gargling with warm salty water to soothe a sore throat.',
    evidenceAr: 'NHS بيذكر الغرغرة بماء دافي وملح لتخفيف وجع الزور.',
    cautionEn: 'Do not swallow it, and children should not try it.',
    cautionAr: 'متبلعهوش، والأطفال ميجرّبوهوش.',
    source: 'https://www.nhs.uk/conditions/sore-throat/',
  ),
  Fluid(
    id: 'tea',
    en: 'Black tea',
    ar: 'شاي',
    useEn: 'a warm drink; comfort, and fluid',
    useAr: 'مشروب دافي؛ راحة وسوائل',
    grade: Grade.none,
    evidenceEn:
        'No clinical evidence for treating any of the symptoms here. Roughly 40-50 mg of caffeine a cup, and it counts towards your fluid.',
    evidenceAr:
        'مفيش دليل إكلينيي على إنه بيعالج أي عَرَض من اللي هنا. فيه حوالي ٤٠-٥٠ مج كافيين في الكوباية، وبيتحسب من سوائلك.',
    cautionEn:
        'Keep caffeine under 400 mg a day, and under 200 mg if you are pregnant. Strong tea on an empty stomach can make nausea worse.',
    cautionAr:
        'خلي الكافيين تحت ٤٠٠ مج في اليوم، وتحت ٢٠٠ مج في الحمل. والشاي التقيل على معدة فاضية ممكن يزود الغثيان.',
    source: 'https://www.efsa.europa.eu/en/topics/topic/caffeine',
  ),
  Fluid(
    id: 'green_tea',
    en: 'Green tea',
    ar: 'شاي أخضر',
    useEn: 'a warm drink; comfort, and fluid',
    useAr: 'مشروب دافي؛ راحة وسوائل',
    grade: Grade.none,
    evidenceEn:
        'No reliable evidence that it treats any symptom here. Caffeine per cup is lower than black tea, around 25-30 mg.',
    evidenceAr:
        'مفيش دليل يعتمد عليه إنه بيعالج أي عَرَض من اللي هنا. الكافيين فيه أقل من الشاي، حوالي ٢٥-٣٠ مج.',
    cautionEn:
        'Same limit: under 400 mg of caffeine a day, and under 200 mg in pregnancy. Avoid the concentrated extracts sold as supplements.',
    cautionAr:
        'نفس الحد: أقل من ٤٠٠ مج كافيين في اليوم، وأقل من ٢٠٠ مج في الحمل. وابعد عن المستخلصات المركزة اللي بتتباع كمكمّلات.',
    source: 'https://www.efsa.europa.eu/en/topics/topic/caffeine',
  ),
  Fluid(
    id: 'anise',
    en: 'Anise (yansoon)',
    ar: 'ينسون',
    useEn: 'for bloating and indigestion',
    useAr: 'للانتفاخ وسوء الهضم',
    grade: Grade.weak,
    evidenceEn:
        'Preliminary: one double-blind trial, 107 patients, anise powder 3 g three times a day for four weeks in functional dyspepsia. One small trial is not enough to call it effective, and a tea is not that dose.',
    evidenceAr:
        'مبدئي: تجربة واحدة مزدوجة التعمية، ١٠٧ مريض، بودرة ينسون ٣ جم تلات مرات في اليوم لمدة ٤ أسابيع في عُسر الهضم الوظيفي. تجربة صغيرة واحدة مش كفاية نقول إنه فعّال، والشاي مش الجرعة دي.',
    cautionEn:
        'Avoid concentrated anise oil, and do not use medicinal doses in pregnancy. A cup of tea is not a medicinal dose.',
    cautionAr:
        'ابعد عن زيت الينسون المركز، ومتستخدمش جرعات دوائية في الحمل. كوباية الشاي مش جرعة دوائية.',
    source: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC4354059/',
  ),
  Fluid(
    id: 'mint',
    en: 'Mint tea',
    ar: 'شاي بالنعناع',
    useEn: 'for wind and cramping',
    useAr: 'للغازات والتقلصات',
    grade: Grade.mixed,
    evidenceEn:
        'The evidence people quote is for enteric-coated peppermint oil capsules in irritable bowel syndrome, not for mint tea. Tea has not been shown to do the same thing.',
    evidenceAr:
        'الدليل اللي الناس بتستشهد بيه عن كبسولات زيت النعناع المغطّاة في القولون العصبي، مش عن شاي النعناع. الشاي ملوش دليل إنه بيعمل نفس الحاجة.',
    cautionEn:
        'Can make reflux worse. Do not give mint or menthol to infants or young children.',
    cautionAr: 'ممكن يزود الحموضة والارتجاع. ومتنفعش النعناع أو المنثول للرضّع والأطفال الصغيرين.',
    source: 'https://pubmed.ncbi.nlm.nih.gov/17420159/',
  ),
  Fluid(
    id: 'chamomile',
    en: 'Chamomile (baboonag)',
    ar: 'بابونج',
    useEn: 'for winding down and sleep',
    useAr: 'للراحة والنوم',
    grade: Grade.mixed,
    evidenceEn:
        'A systematic review of 12 trials found no clear effect on anxiety when the trials were pooled, and only single small trials looked at sleep. Mixed at best.',
    evidenceAr:
        'مراجعة منظمة لـ١٢ تجربة ملقيتش تأثير واضح على القلق لما اتجمعوا، وتجارب صغيرة مفردة بس اللي بَصّت على النوم. متناقض في أحسن الأحوال.',
    cautionEn: 'Avoid if you are allergic to ragweed or similar plants.',
    cautionAr: 'ابعد عنه لو عندك حساسية من نباتات زي حشيشة الرجيد.',
    source: 'https://pubmed.ncbi.nlm.nih.gov/31006899/',
  ),
  Fluid(
    id: 'cumin',
    en: 'Cumin (kammoon)',
    ar: 'كمون',
    useEn: 'a warm drink after food, traditionally for wind',
    useAr: 'مشروب دافي بعد الأكل، تقليديًا للغازات',
    grade: Grade.none,
    evidenceEn:
        'I could not find a clinical trial of cumin for any symptom in this list. Culinary amounts are fine; that is all that can be said.',
    evidenceAr:
        'ملقيتش تجربة إكلينيية على الكمون لأي عَرَض من اللي هنا. الكميات اللي في الأكل عادية؛ وده كل اللي ينفع يتقال.',
    cautionEn: 'Nothing beyond normal use.',
    cautionAr: 'مفيش حاجة غير الاستخدام العادي.',
    source: 'https://pubmed.ncbi.nlm.nih.gov/',
  ),
  Fluid(
    id: 'ginger',
    en: 'Ginger',
    ar: 'زنجبيل',
    useEn: 'for nausea',
    useAr: 'للغثيان',
    grade: Grade.mixed,
    evidenceEn:
        'Systematic reviews in pregnancy nausea find some effect on nausea, but no significant reduction in vomiting episodes against placebo, and the trials are small and uneven.',
    evidenceAr:
        'المراجعات المنظمة في غثيان الحمل بتلاقي تأثير ما على الغثيان، لكن مفيش نقص معنوي في مرات الترجيع مقارنة بالدواء الوهمي، والتجارب صغيرة وغير متساوية.',
    cautionEn:
        'Bleeding risk with warfarin and other anticoagulants; ask before use if you take one. Avoid large doses with gallstones.',
    cautionAr:
        'خطر نزيف مع الوارفارين ومضادات التجلط التانية؛ اسأل قبل ما تستخدمه لو بتاخد واحد منهم. وابعد عن الجرعات الكبيرة لو عندك حصوة مرارة.',
    source: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC3995184/',
  ),
  Fluid(
    id: 'cinnamon',
    en: 'Cinnamon',
    ar: 'قرفة',
    useEn: 'a warm drink; sometimes taken for blood sugar',
    useAr: 'مشروب دافي؛ وبيتاخد أحيانًا للسكر',
    grade: Grade.mixed,
    evidenceEn:
        'Meta-analyses of cinnamon and fasting glucose disagree with each other, which is what "inconsistent" looks like. It is not a treatment for diabetes.',
    evidenceAr:
        'التحليلات التلوية عن القرفة وسكر الصيام بتتناقض مع بعضها، وده معنى "متناقض". وهي مش علاج للسكري.',
    cautionEn:
        'Large doses, and cassia cinnamon in particular, can harm the liver over time (coumarin). Never use it instead of diabetes medicine.',
    cautionAr:
        'الجرعات الكبيرة، والقرفة الكاسيا بالتحديد، ممكن تأذي الكبد على المدى الطويل (الكومارين). ومتستخدمهاش بدل دوا السكري.',
    source: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10268424/',
  ),
  Fluid(
    id: 'hibiscus',
    en: 'Hibiscus (karkade)',
    ar: 'كركديه',
    useEn: 'a cold or warm drink; sometimes taken for blood pressure',
    useAr: 'مشروب بارد أو دافي؛ وبيتاخد أحيانًا للضغط',
    grade: Grade.moderate,
    evidenceEn:
        'A meta-analysis of trials found a significant fall in systolic and diastolic pressure, with the authors calling for better trials. Modest and real, but not a replacement for medicine.',
    evidenceAr:
        'تحليل تلوي للتجارب لقى نقص معنوي في الضغط الانقباضي والانبساطي، والمؤلفين طالبوا بتجارب أحسن. تأثير متواضع لكن حقيقي، ومش بديل عن الدوا.',
    cautionEn:
        'Can add to blood-pressure medicine and drop it too low. Ask your doctor if you take one.',
    cautionAr: 'ممكن يضاف على دوا الضغط وينزّله أكتر من اللازم. اسأل دكتورك لو بتاخد دوا ضغط.',
    source: 'https://pubmed.ncbi.nlm.nih.gov/25875025/',
  ),
  Fluid(
    id: 'coffee',
    en: 'Coffee',
    ar: 'قهوة',
    useEn: 'a warm drink; caffeine',
    useAr: 'مشروب دافي؛ كافيين',
    grade: Grade.none,
    evidenceEn:
        'Not a treatment for anything here. EFSA puts habitual intake up to 400 mg a day as not a safety concern for healthy adults, and a single dose up to 200 mg.',
    evidenceAr:
        'مش علاج لأي حاجة هنا. EFSA بتقول إن الاستهلاك المعتاد لحد ٤٠٠ مج في اليوم مش مشكلة للبالغين الأصحاء، والجرعة الواحدة لحد ٢٠٠ مج.',
    cautionEn:
        'Pregnancy: keep it to 200 mg a day. Avoid or cut down with heart conditions, anxiety or arrhythmia, and not in the evening if you need sleep.',
    cautionAr:
        'في الحمل: لحد ٢٠٠ مج في اليوم. قلّل أو ابعد عنه لو عندك مشكلة في القلب أو قلق أو عدم انتظام ضربات، ومتشربهوش بالليل لو محتاج تنام.',
    source: 'https://www.efsa.europa.eu/en/topics/topic/caffeine',
  ),
  Fluid(
    id: 'milk',
    en: 'Milk',
    ar: 'لبن',
    useEn: 'fluid and some protein when you are not eating much',
    useAr: 'سوائل وشوية بروتين لما مش بتاكل كتير',
    grade: Grade.none,
    evidenceEn: 'No treatment evidence here. It is food, and it is mostly water.',
    evidenceAr: 'مفيش دليل علاجي هنا. هو أكل، وأغلبه ماء.',
    cautionEn: 'Not with diarrhoea: it can make it worse. Skip it if lactose upsets you.',
    cautionAr: 'مش مع الإسهال: ممكن يزوّده. وابعد عنه لو اللاكتوز بيتعبك.',
    source: 'https://www.nhs.uk/conditions/diarrhoea-and-vomiting/',
  ),
  Fluid(
    id: 'broth',
    en: 'Broth and clear soup',
    ar: 'شوربة صافية',
    useEn: 'fluid and salt when you do not feel like eating',
    useAr: 'سوائل وملح لما مش نفسك في الأكل',
    grade: Grade.weak,
    evidenceEn:
        'No trial evidence for treating anything here. It is warm, salty fluid, which is what it is good for.',
    evidenceAr: 'مفيش تجارب على إنه بيعالج حاجة هنا. هو سوائل دافية ومالحة، ودي فايدته.',
    cautionEn: 'High in salt: go easy with high blood pressure, heart or kidney disease.',
    cautionAr: 'فيه ملح كتير: خد بالك لو عندك ضغط عالي أو مشكلة في القلب أو الكلى.',
    source: 'https://www.nhs.uk/conditions/fever-in-adults/',
  ),
  Fluid(
    id: 'coconut',
    en: 'Coconut water',
    ar: 'ماء جوز الهند',
    useEn: 'a drink',
    useAr: 'مشروب',
    grade: Grade.none,
    evidenceEn:
        'Trials comparing it with a sports drink and with water found no advantage for hydration or performance. It is not a rehydration solution.',
    evidenceAr:
        'التجارب اللي قارنته بمشروب رياضي وبالماء ملقيتش ميزة في الترطيب أو الأداء. وهو مش محلول معالجة جفاف.',
    cautionEn: 'High in potassium: ask first with kidney disease or on potassium-affecting medicine.',
    cautionAr: 'فيه بوتاسيوم كتير: اسأل الأول لو عندك مشكلة في الكلى أو بتاخد دوا بيأثر على البوتاسيوم.',
    source: 'https://pubmed.ncbi.nlm.nih.gov/12056182/',
  ),
  Fluid(
    id: 'juice',
    en: 'Fruit juice',
    ar: 'عصير فاكهة',
    useEn: 'not recommended here',
    useAr: 'مش منصوح بيه هنا',
    grade: Grade.avoid,
    evidenceEn:
        'NHS is explicit: with diarrhoea, fruit juice can make it worse. It is also a lot of sugar without the fibre of the fruit.',
    evidenceAr:
        'NHS واضح: مع الإسهال، العصير ممكن يزوّده. وكمان فيه سكر كتير من غير ألياف الفاكهة.',
    cautionEn: 'Whole fruit is the better choice. Skip it with diarrhoea.',
    cautionAr: 'الفاكهة الكاملة أحسن. وابعد عنه مع الإسهال.',
    source: 'https://www.nhs.uk/conditions/diarrhoea-and-vomiting/',
  ),
  Fluid(
    id: 'fizzy',
    en: 'Fizzy drinks',
    ar: 'مشروبات غازية',
    useEn: 'not recommended here',
    useAr: 'مش منصوح بيها هنا',
    grade: Grade.avoid,
    evidenceEn: 'NHS: with diarrhoea, fizzy drinks can make it worse. Mostly sugar and gas.',
    evidenceAr: 'NHS: مع الإسهال، المشروبات الغازية ممكن تزوّده. أغلبها سكر وغازات.',
    cautionEn: 'No nutritional job here. Water does the same work without the sugar.',
    cautionAr: 'مفيهاش فايدة هنا. الماء بيعمل نفس الشغل من غير السكر.',
    source: 'https://www.nhs.uk/conditions/diarrhoea-and-vomiting/',
  ),
  Fluid(
    id: 'sports',
    en: 'Sports drinks',
    ar: 'مشروبات رياضية',
    useEn: 'only for long, hard exercise with heavy sweating',
    useAr: 'بس لمجهود طويل وشديد مع عرق كتير',
    grade: Grade.weak,
    evidenceEn:
        'They replace salt and sugar after prolonged exercise. For an ordinary day of illness, they are sugary water, and they are not a rehydration solution.',
    evidenceAr:
        'بتعوّض الملح والسكر بعد مجهود طويل. في يوم عادي وإنت تعبان، هي ماء بسكر، ومش محلول معالجة جفاف.',
    cautionEn: 'Sugar load; not for diarrhoea.',
    cautionAr: 'فيه سكر كتير؛ ومش للإسهال.',
    source: 'https://www.cochrane.org/evidence/CD002847',
  ),
  Fluid(
    id: 'energy',
    en: 'Energy drinks',
    ar: 'مشروبات الطاقة',
    useEn: 'not recommended at all',
    useAr: 'مش منصوح بيها خالص',
    grade: Grade.avoid,
    evidenceEn:
        'Reviews of adverse effects report palpitations, raised blood pressure, insomnia and, rarely, serious cardiac events, on top of a large caffeine and sugar load.',
    evidenceAr:
        'مراجعات الآثار الضارة بتذكر خفقان وارتفاع ضغط وأرق، ونادرًا أحداث قلبية خطيرة، فوق حِمل كبير من الكافيين والسكر.',
    cautionEn:
        'Avoid with any heart condition, anxiety, arrhythmia, pregnancy, and with alcohol.',
    cautionAr: 'ابعد عنها لو عندك مشكلة في القلب أو قلق أو عدم انتظام ضربات أو حمل، ومتخلطهاش بكحول.',
    source: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC8083152/',
  ),
  Fluid(
    id: 'alcohol',
    en: 'Alcohol',
    ar: 'كحول',
    useEn: 'not recommended here',
    useAr: 'مش منصوح بيه هنا',
    grade: Grade.avoid,
    evidenceEn:
        'It dehydrates, disturbs sleep, and interacts with paracetamol and most medicines. It is the opposite of what this block is for.',
    evidenceAr:
        'بيجفّف الجسم، وبيلخبط النوم، وبيتفاعل مع الباراسيتامول ومع أغلب الأدوية. وهو عكس اللي البلوك ده معمول عشانه.',
    cautionEn: 'None of it while you are ill, and none with paracetamol.',
    cautionAr: 'مفيش منه وإنت تعبان، ومفيش مع الباراسيتامول.',
    source: 'https://www.nhs.uk/conditions/',
  ),
];
