// Condition library, translated from MedlinePlus health topic summaries.
//
// Source: MedlinePlus, National Library of Medicine. The summaries are public
// domain; the rest of a topic page is not, and is not copied here. Each topic
// keeps its English source URL, which the page shows.
//
// Translation status is per topic: `reviewed` is false for everything so far.
// These are machine-assisted translations of the English summary, checked
// section by section against the English, and they have NOT been reviewed by a
// native medical reviewer. The app says so on its about panel.
//
// Where the English summary gave no clear line for a section, the section is
// left out rather than filled in.

import 'catalog.dart';

class LibrarySection {
  const LibrarySection(this.heading, {this.paras = const [], this.bullets = const []});
  final Copy heading;
  final List<Copy> paras;
  final List<Copy> bullets;
}

class LibraryTopic {
  const LibraryTopic({
    required this.id,
    required this.title,
    required this.url,
    required this.sections,
    this.reviewed = false,
  });
  final String id;
  final Copy title;
  final String url;
  final List<LibrarySection> sections;
  final bool reviewed;
}

const _what = Copy('What it is', 'إيه هو');
const _symptoms = Copy('Symptoms', 'الأعراض');
const _causes = Copy('Causes', 'الأسباب');
const _treatment = Copy('Treatment', 'العلاج');
const _doctor = Copy('When to see a doctor', 'امتى تشوف دكتور');
const _prevent = Copy('Prevention', 'الوقاية');

const libraryTopics = <LibraryTopic>[
  LibraryTopic(
    id: 'diabetestype2',
    title: Copy('Type 2 diabetes', 'سكري النوع التاني'),
    url: 'https://medlineplus.gov/diabetestype2.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'Type 2 diabetes is a disease where the glucose (sugar) in your blood is too high. Glucose is your main source of energy and comes from food. A hormone called insulin helps it get into your cells, and in type 2 diabetes the body does not use insulin well.',
          'سكري النوع التاني مرض بيكون فيه سكر الدم عالي. السكر هو المصدر الأساسي للطاقة وبييجي من الأكل. هرمون اسمه الإنسولين بيساعد السكر يدخل الخلايا، وفي النوع التاني الجسم مش بيستخدم الإنسولين كويس.',
        ),
      ]),
      LibrarySection(_symptoms, paras: [
        Copy(
          'Many people have no symptoms at all. When they do appear they come on slowly over years and can be mild enough to miss.',
          'ناس كتير مش بيبقى عندهم أعراض خالص. ولما تظهر بتيجي ببطء على مدى سنين وممكن تكون خفيفة لدرجة إنك متاخدش بالك.',
        ),
      ], bullets: [
        Copy('More thirst and more urination', 'عطش أكتر وتبول أكتر'),
        Copy('More hunger', 'جوع أكتر'),
        Copy('Feeling tired', 'إحساس بالتعب'),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'Treatment is about keeping blood glucose in range. Many people do that with a healthy eating plan and regular physical activity; some also need medicine, including tablets, insulin or other injectables, and most people check their glucose regularly.',
          'العلاج هدفه إن سكر الدم يفضل في المدى الطبيعي. ناس كتير بيعملوا ده بأكل صحي ونشاط بدني منتظم؛ وبعضهم محتاج دوا، زي أقراص أو إنسولين أو حقن تانية، وأغلب الناس بيقيسوا السكر بانتظام.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'See a provider if you have the symptoms above, or if you are over 45 or have other risk factors, so your blood glucose can be tested.',
          'روح لدكتور لو عندك الأعراض اللي فوق، أو لو سنك فوق ٤٥ أو عندك عوامل خطر، عشان يتقاس سكر الدم.',
        ),
      ]),
      LibrarySection(_prevent, paras: [
        Copy(
          'Losing weight if you are overweight, eating fewer calories and moving more can prevent or delay type 2 diabetes.',
          'خسارة الوزن لو وزنك زايد، وأكل سعرات أقل، وحركة أكتر، ممكن يمنعوا أو يأخروا سكري النوع التاني.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'diabetestype1',
    title: Copy('Type 1 diabetes', 'سكري النوع الأول'),
    url: 'https://medlineplus.gov/diabetestype1.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'In type 1 diabetes the body makes little or no insulin, the hormone that moves glucose from the blood into cells. It is an autoimmune disease: the immune system attacks the pancreas cells that make insulin.',
          'في سكري النوع الأول الجسم بيفرز إنسولين قليل أو مفيش. ده مرض مناعي: جهاز المناعة بيهاجم خلايا البنكرياس اللي بتفرز الإنسولين.',
        ),
      ]),
      LibrarySection(_symptoms, paras: [
        Copy(
          'Symptoms often start quickly, especially in children; in adults they can come on more slowly.',
          'الأعراض غالبًا بتبدأ بسرعة، خصوصًا عند الأطفال؛ وعند الكبار ممكن تيجي أبطأ.',
        ),
      ], bullets: [
        Copy('Feeling very thirsty', 'عطش شديد'),
        Copy('Feeling very hungry', 'جوع شديد'),
        Copy('Peeing much more, including at night', 'تبول أكتر بكتير، حتى بالليل'),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'It is a long-term condition. You need insulin every day, by injection or pump, and some people take another diabetes medicine as well.',
          'الحالة مزمنة. محتاج إنسولين كل يوم، بحقن أو مضخة، وبعض الناس بياخدوا دوا سكر تاني كمان.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'Get medical help quickly if you have the symptoms above, especially a child who is thirsty, tired and peeing a lot.',
          'اطلب مساعدة طبية بسرعة لو عندك الأعراض اللي فوق، خصوصًا طفل عطشان وتعبان وبيتبول كتير.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'highbloodpressure',
    title: Copy('High blood pressure', 'ضغط الدم العالي'),
    url: 'https://medlineplus.gov/highbloodpressure.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'Blood pressure is the force of blood pushing against the walls of your arteries. High blood pressure means that force stays too high, which makes the heart work harder over time.',
          'ضغط الدم هو قوة دفع الدم على جدران الشرايين. الضغط العالي معناه إن القوة دي بتفضل عالية، وده بيخلّي القلب يشتغل بمجهود أكبر مع الوقت.',
        ),
      ]),
      LibrarySection(_symptoms, paras: [
        Copy(
          'High blood pressure usually has no symptoms, so the only way to find it is regular blood pressure checks.',
          'الضغط العالي عادة مفيش له أعراض، فالطريقة الوحيدة لمعرفته هي قياس الضغط بانتظام.',
        ),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'Treatment is heart-healthy lifestyle changes plus, for many people, medicines.',
          'العلاج تغييرات في نمط الحياة مفيدة للقلب، ومعاها أدوية لناس كتير.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'Get your blood pressure checked regularly; untreated high blood pressure raises the risk of heart attack, stroke and kidney problems.',
          'اتابع قياس الضغط بانتظام؛ الضغط العالي من غير علاج بيزوّد خطر الأزمة القلبية والجلطة ومشاكل الكلى.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'asthma',
    title: Copy('Asthma', 'الربو'),
    url: 'https://medlineplus.gov/asthma.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'Asthma is a long-term lung disease. It affects the airways, the tubes that carry air in and out of the lungs, which can become inflamed and narrow.',
          'الربو مرض مزمن في الرئة. بيأثر على الشعب الهوائية اللي بتنقل الهوا للرئة ومنها، وممكن تلتهب وتضيق.',
        ),
      ]),
      LibrarySection(_symptoms, bullets: [
        Copy('Chest tightness', 'إحساس بضيق في الصدر'),
        Copy('Coughing, especially at night or early morning', 'كحة، خصوصًا بالليل أو بدري الصبح'),
        Copy('Shortness of breath', 'ضيق في النفس'),
      ]),
      LibrarySection(_causes, paras: [
        Copy(
          'The exact cause is unknown; genetics and environment both play a part. Allergic asthma is triggered by allergens such as dust mites and mould.',
          'السبب الدقيق غير معروف؛ الوراثة والبيئة ليهم دور. الربو التحسسي بيحصل بسبب مثيرات حساسية زي عثة التراب والعفن.',
        ),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'You and your provider make a plan: avoiding triggers, quick-relief medicines for symptoms, and daily control medicines to prevent attacks.',
          'إنت والدكتور بتعملوا خطة: الابتعاد عن المثيرات، وأدوية إغاثة سريعة للأعراض، وأدوية تحكّم يومية لمنع النوبات.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'Get urgent help if breathing gets worse, if the reliever inhaler is not helping, or if you have no inhaler.',
          'اطلب مساعدة عاجلة لو التنفس بقى أسوأ، أو بخاخة الإغاثة مش بتفيد، أو مفيش بخاخة معاك.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'anemia',
    title: Copy('Anemia', 'الأنيميا (فقر الدم)'),
    url: 'https://medlineplus.gov/anemia.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'Anemia means your blood has fewer red blood cells, or less haemoglobin, than it should. Red blood cells carry oxygen, so anemia can leave you tired and short of breath.',
          'الأنيميا معناها إن الدم فيه كرات حمراء أقل من الطبيعي، أو هيموجلوبين أقل. الكرات الحمراء بتنقل الأكسجين، عشان كده الأنيميا ممكن تخلّيك تعبان وضيق النفس.',
        ),
      ]),
      LibrarySection(_symptoms, bullets: [
        Copy('Feeling tired or weak', 'إحساس بالتعب أو الضعف'),
        Copy('Shortness of breath', 'ضيق في النفس'),
        Copy('Pale skin, or a fast heartbeat', 'شحوب في الجلد، أو ضربات قلب سريعة'),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'Treatment depends on the cause: iron or vitamins for a deficiency, treating the underlying condition, or in some cases a blood transfusion.',
          'العلاج بيعتمد على السبب: حديد أو فيتامينات لو فيه نقص، وعلاج المرض الأساسي، وفي حالات نقل دم.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'See a provider if you are tired, pale or short of breath; anemia is found with a blood test.',
          'روح لدكتور لو تعبان أو شاحب أو ضيق النفس؛ الأنيميا بتتكشف بتحليل دم.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'anxiety',
    title: Copy('Anxiety', 'القلق'),
    url: 'https://medlineplus.gov/anxiety.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'Anxiety is a feeling of fear, dread and uneasiness. It can make you sweat, feel restless and tense, and have a fast heartbeat. It is a normal reaction to stress, but when it does not go away and gets worse it can be an anxiety disorder.',
          'القلق إحساس بالخوف والتوتر وعدم الارتياح. ممكن يخليك تعرق وتحس بعدم راحة وتوتر وضربات قلب سريعة. هو رد فعل طبيعي للضغط، لكن لما بيفضل ومبيتحسنش ممكن يكون اضطراب قلق.',
        ),
      ]),
      LibrarySection(_symptoms, bullets: [
        Copy('Anxious thoughts that are hard to control', 'أفكار قلق صعب تتحكم فيها'),
        Copy('Physical signs: pounding heart, aches, dizziness', 'علامات جسدية: ضربات قلب قوية، وجع، دوخة'),
        Copy('Avoiding everyday activities you used to do', 'تجنّب أنشطة يومية كنت بتعملها'),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'The main treatments are talking therapy, medicines, or both. Cognitive behavioural therapy is one of the talking therapies used.',
          'العلاج الأساسي علاج كلامي، أو أدوية، أو الاتنين. العلاج المعرفي السلوكي واحد من العلاجات الكلامية المستخدمة.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'See a provider if anxiety interferes with work, sleep or relationships, or if you have panic attacks.',
          'روح لدكتور لو القلق بيعطّل الشغل أو النوم أو العلاقات، أو لو بتيجيلك نوبات هلع.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'depression',
    title: Copy('Depression', 'الاكتئاب'),
    url: 'https://medlineplus.gov/depression.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'Depression is more than feeling sad or irritable for a few days. It is a serious mood disorder and one of the most common mental disorders.',
          'الاكتئاب أكتر من إنك حاسس بحزن أو عصبية كام يوم. هو اضطراب مزاج جدي، ومن أكتر الاضطرابات النفسية شيوعًا.',
        ),
      ]),
      LibrarySection(_symptoms, paras: [
        Copy(
          'Depression does not look the same in everyone and does not always look like sadness.',
          'الاكتئاب مش شكله واحد عند الكل، ومش دايمًا بيبان كحزن.',
        ),
      ], bullets: [
        Copy('Low mood, or losing interest in things you enjoyed', 'مزاج منخفض، أو فقدان الاهتمام بحاجات كنت بتحبها'),
        Copy('Changes in sleep, appetite and energy', 'تغيّر في النوم والشهية والطاقة'),
        Copy('Trouble concentrating, or feeling worthless', 'صعوبة في التركيز، أو إحساس إنك مش نافع'),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'Most treatment is medicines, talking therapy, or both, and it may need to be long-term. Light therapy helps seasonal affective disorder.',
          'أغلب العلاج أدوية أو علاج كلامي أو الاتنين، وممكن يحتاج فترة طويلة. علاج الضوء بيفيد الاكتئاب الموسمي.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'Talk to a provider or mental health professional if you think you have depression.',
          'اتكلم مع دكتور أو متخصص صحة نفسية لو حاسس إن عندك اكتئاب.',
        ),
        Copy(
          'If you have thoughts of harming yourself, get help immediately.',
          'لو عندك أفكار إنك تأذي نفسك، اطلب مساعدة فورًا.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'migraine',
    title: Copy('Migraine', 'الصداع النصفي (الشقيقة)'),
    url: 'https://medlineplus.gov/migraine.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'Migraines are a recurring type of headache. They cause moderate to severe throbbing or pulsing pain, often on one side of the head.',
          'الصداع النصفي نوع من الصداع بيرجع. بيسبب وجع متوسط لشديد نابض، غالبًا في ناحية واحدة من الراس.',
        ),
      ]),
      LibrarySection(_symptoms, bullets: [
        Copy('Throbbing pain, often on one side', 'وجع نابض، غالبًا في ناحية'),
        Copy('Nausea, and sensitivity to light or sound', 'غثيان، وحساسية للنور أو الصوت'),
        Copy('Some people see flashing lights before the headache (aura)', 'بعض الناس بيشوفوا أنوار وامضة قبل الصداع (هالة)'),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'There is no cure. Treatment aims to relieve the attack and prevent more: resting with eyes closed in a quiet dark room, a cool cloth on the forehead, and drinking fluids help some people; medicines are used for others.',
          'مفيش شفاء تام. العلاج هدفه تخفيف النوبة ومنع تكرارها: الراحة بعينين مقفولين في أوضة هادية ومظلمة، وكمادة باردة على الجبهة، وشرب سوائل، بيساعدوا بعض الناس؛ وناس تانية بتستخدم أدوية.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'See a provider if headaches are frequent, severe, or different from your usual ones.',
          'روح لدكتور لو الصداع متكرر أو شديد أو مختلف عن اللي بتتعود عليه.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'heartattack',
    title: Copy('Heart attack', 'الأزمة القلبية'),
    url: 'https://medlineplus.gov/heartattack.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'A heart attack, also called a myocardial infarction, happens when blood flow to the heart suddenly becomes blocked and the heart muscle does not get the oxygen it needs.',
          'الأزمة القلبية بتحصل لما تدفق الدم للقلب يتقفل فجأة، وعضلة القلب مبقاش بيوصلها الأكسجين اللي محتاجاه.',
        ),
      ]),
      LibrarySection(_symptoms, bullets: [
        Copy('Chest discomfort, often in the centre or left side', 'عدم ارتياح في الصدر، غالبًا في النص أو الناحية الشمال'),
        Copy('Shortness of breath, sometimes the only symptom', 'ضيق نفس، وأحيانًا بيكون العرض الوحيد'),
        Copy('Discomfort spreading to the arm, jaw, neck or back', 'عدم ارتياح بيمتد للذراع أو الفك أو الرقبة أو الضهر'),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'Hospital treatment can include medicines such as blood thinners, oxygen, and procedures to restore blood flow.',
          'علاج المستشفى ممكن يشمل أدوية زي مسيلات الدم، وأكسجين، وإجراءات لإعادة تدفق الدم.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'Call emergency services immediately for chest pain, especially if it spreads or comes with sweating, nausea or breathlessness. Do not drive yourself.',
          'اتصل بالإسعاف فورًا لو فيه وجع في الصدر، خصوصًا لو بيمتد أو معاه عرق أو غثيان أو ضيق نفس. متسوقش نفسك.',
        ),
      ]),
    ],
  ),
  LibraryTopic(
    id: 'stroke',
    title: Copy('Stroke', 'الجلطة الدماغية'),
    url: 'https://medlineplus.gov/stroke.html',
    sections: [
      LibrarySection(_what, paras: [
        Copy(
          'A stroke happens when blood flow to part of the brain is lost, so brain cells do not get oxygen and start to die.',
          'الجلطة الدماغية بتحصل لما تدفق الدم لجزء من المخ يتوقف، فخلايا المخ مش بتوصلها أكسجين وتبدأ تموت.',
        ),
      ]),
      LibrarySection(_symptoms, paras: [
        Copy('Symptoms usually come on quickly.', 'الأعراض عادة بتبدأ بسرعة.'),
      ], bullets: [
        Copy('Sudden numbness or weakness of the face, arm or leg, especially on one side', 'تنميل أو ضعف مفاجئ في الوش أو الذراع أو الرجل، خصوصًا في ناحية واحدة'),
        Copy('Sudden confusion, trouble speaking or understanding', 'لخبطة مفاجئة، أو صعوبة في الكلام أو الفهم'),
        Copy('Sudden trouble seeing, walking, or a severe headache', 'مشكلة مفاجئة في النظر أو المشي، أو صداع شديد'),
      ]),
      LibrarySection(_treatment, paras: [
        Copy(
          'Treatment includes medicines, surgery and rehabilitation; what you get depends on the type of stroke and the stage.',
          'العلاج بيشمل أدوية وجراحة وتأهيل؛ واللي بتاخده بيعتمد على نوع الجلطة والمرحلة.',
        ),
      ]),
      LibrarySection(_doctor, bullets: [
        Copy(
          'A stroke is an emergency. Call emergency services at once; treatment works best the sooner it starts.',
          'الجلطة طوارئ. اتصل بالإسعاف حالًا؛ والعلاج بيفيد أكتر كل ما بدأ أسرع.',
        ),
      ]),
    ],
  ),
];
