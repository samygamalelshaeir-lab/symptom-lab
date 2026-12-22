// Extra "what to do" lines for the treatment block: what to monitor, the
// prescribed drugs named by class with no dose, and what happens next.
//
// Same rule as the rest of the block: written from the NHS pages that were read
// for this release, and left out where the page gave nothing to say.

import 'catalog.dart';

class TreatmentExtra {
  const TreatmentExtra({
    this.monitor = const [],
    this.classes = const [],
    this.next = const [],
  });

  /// What to keep an eye on, in the person's own hands.
  final List<Copy> monitor;

  /// Prescribed drugs named by class, never with a dose.
  final List<Copy> classes;

  /// What happens next: tests, referral, or how the illness usually runs.
  final List<Copy> next;
}

const treatmentExtras = <String, TreatmentExtra>{
  'URTI': TreatmentExtra(
    monitor: [
      Copy('Temperature and how long it lasts.', 'الحرارة ومدة استمرارها.'),
      Copy('Whether you can keep fluids down.', 'هل قادر تشرب سوائل وتفضل معاك.'),
    ],
    next: [
      Copy(
        'Most colds settle in 1 to 2 weeks; a cough can last 3 to 4 weeks.',
        'أغلب البرد بيتحسن في أسبوع أو اتنين؛ والكحة ممكن تفضل ٣ أو ٤ أسابيع.',
      ),
    ],
  ),
  'Influenza': TreatmentExtra(
    monitor: [
      Copy('Temperature, and whether breathlessness appears.', 'الحرارة، وهل ظهر ضيق نفس.'),
    ],
    next: [
      Copy(
        'Flu usually improves over about a week; a cough can linger.',
        'الإنفلونزا عادة بتتحسن في حدود أسبوع؛ والكحة ممكن تفضل فترة.',
      ),
    ],
  ),
  'Viral pharyngitis': TreatmentExtra(
    monitor: [
      Copy('Pain when swallowing, and whether you can drink.', 'وجع البلع، وهل قادر تشرب.'),
    ],
    next: [
      Copy('Most sore throats settle within a week.', 'أغلب حالات وجع الحلق بتتحسن في أسبوع.'),
    ],
  ),
  'Acute laryngitis': TreatmentExtra(
    monitor: [
      Copy('Your voice, and whether breathing gets hard.', 'صوتك، وهل التنفس بقى صعب.'),
    ],
    next: [
      Copy('Usually settles in 1 to 2 weeks without treatment.', 'عادة بيتحسن في أسبوع لأسبوعين من غير علاج.'),
    ],
  ),
  'Acute rhinosinusitis': TreatmentExtra(
    monitor: [
      Copy('Face pain and nasal discharge.', 'وجع الوش والإفرازات من الأنف.'),
    ],
    next: [
      Copy('Most sinusitis clears within 4 weeks.', 'أغلب التهاب الجيوب بيتحسن في ٤ أسابيع.'),
    ],
  ),
  'Chronic rhinosinusitis': TreatmentExtra(
    monitor: [
      Copy('How often it comes back, and what triggers it.', 'كل قد إيه بيرجع، وإيه اللي بيثيره.'),
    ],
    next: [
      Copy(
        'A pharmacist or GP can offer treatment; keep a note of flare-ups.',
        'الصيدلي أو الدكتور يقدر يوصف علاج؛ وسجّل النوبات.',
      ),
    ],
  ),
  'Allergic sinusitis': TreatmentExtra(
    monitor: [
      Copy('Which seasons or places make it worse.', 'أنهي مواسم أو أماكن بتزوّدها.'),
    ],
    next: [
      Copy('Avoiding the trigger is the main treatment.', 'الابتعاد عن المسبب هو العلاج الأساسي.'),
    ],
  ),
  'Bronchitis': TreatmentExtra(
    monitor: [
      Copy('Colour of phlegm, and any breathlessness.', 'لون البلغم، وأي ضيق نفس.'),
    ],
    next: [
      Copy(
        'Usually clears in about 3 weeks; a GP may listen to your chest and, rarely, order an X-ray.',
        'عادة بيتحسن في حدود ٣ أسابيع؛ والدكتور ممكن يسمع صدرك، ونادرًا يطلب أشعة.',
      ),
    ],
  ),
  'Pneumonia': TreatmentExtra(
    classes: [
      Copy('Antibiotics, if the treating team prescribes them.', 'مضاد حيوي، لو الفريق المعالج وصفه.'),
    ],
    monitor: [
      Copy('Breathing rate, temperature, and how much you can drink.', 'معدل التنفس والحرارة وقد إيه قادر تشرب.'),
    ],
    next: [
      Copy(
        'A GP or hospital team decides on treatment; recovery takes longer than a cold.',
        'الدكتور أو فريق المستشفى بيقرروا العلاج؛ والشفاء بياخد وقت أطول من البرد.',
      ),
    ],
  ),
  'Acute otitis media': TreatmentExtra(
    monitor: [
      Copy('Ear pain, discharge, and hearing.', 'وجع الودن، الإفرازات، والسمع.'),
    ],
    next: [
      Copy(
        'Many ear infections settle in about 3 days; a pharmacist can advise for children over 1.',
        'كثير من التهابات الودن بتتحسن في حدود ٣ أيام؛ والصيدلي يقدر ينصح للأطفال فوق سنة.',
      ),
    ],
  ),
  'Whooping cough': TreatmentExtra(
    classes: [
      Copy('Antibiotics, prescribed to shorten the contagious period.', 'مضاد حيوي، بيتكتب لتقصير فترة العدوى.'),
    ],
    monitor: [
      Copy('Coughing fits, and whether the lips or face change colour.', 'نوبات الكحة، وهل الشفايف أو الوش بيتغير لونهم.'),
    ],
    next: [
      Copy('The cough can last weeks even with treatment.', 'الكحة ممكن تفضل أسابيع حتى مع العلاج.'),
    ],
  ),
  'Bronchospasm / acute asthma exacerbation': TreatmentExtra(
    classes: [
      Copy('Reliever inhaler for attacks; controller inhaler every day.', 'بخاخة إغاثة للنوبات؛ وبخاخة تحكّم كل يوم.'),
      Copy('A steroid course or other add-on medicine, if your team prescribes one.', 'كورس كورتيزون أو دوا إضافي، لو فريقك وصفه.'),
    ],
    monitor: [
      Copy('How often you need the reliever, and waking at night.', 'كل قد إيه محتاج بخاخة الإغاثة، والاستيقاظ بالليل.'),
    ],
    next: [
      Copy(
        'A written action plan from your care team; review after any attack within 2 days.',
        'خطة مكتوبة من فريقك؛ ومراجعة خلال يومين بعد أي نوبة.',
      ),
    ],
  ),
  'Acute COPD exacerbation / infection': TreatmentExtra(
    classes: [
      Copy('Your usual inhalers, and sometimes a steroid course or antibiotics.', 'بخاخاتك المعتادة، وأحيانًا كورس كورتيزون أو مضاد حيوي.'),
    ],
    monitor: [
      Copy('Breathlessness compared with your normal, and phlegm colour.', 'ضيق النفس مقارنة بيومك العادي، ولون البلغم.'),
    ],
    next: [
      Copy('Pulmonary rehabilitation and yearly flu and COVID vaccinations.', 'تأهيل رئوي وتطعيمات الإنفلونزا وكورونا كل سنة.'),
    ],
  ),
  'Tuberculosis': TreatmentExtra(
    classes: [
      Copy('A combination of antibiotics for several months.', 'مجموعة مضادات حيوية لعدة شهور.'),
    ],
    monitor: [
      Copy('Weight, night sweats, and the cough.', 'الوزن، العرق الليلي، والكحة.'),
    ],
    next: [
      Copy('A specialist team monitors the course and the tests.', 'فريق متخصص بيتابع العلاج والتحاليل.'),
    ],
  ),
  'Anaphylaxis': TreatmentExtra(
    classes: [
      Copy('Adrenaline auto-injector, then emergency care.', 'حقنة أدرينالين ذاتية، وبعدها إسعاف.'),
    ],
    monitor: [
      Copy('Breathing and swelling while you wait for help.', 'التنفس والتورم وإنت مستني المساعدة.'),
    ],
    next: [
      Copy('Hospital observation, then an allergy review and a replacement prescription.', 'ملاحظة في المستشفى، وبعدها مراجعة حساسية وروشتة بديلة.'),
    ],
  ),
  'Bronchiectasis': TreatmentExtra(
    classes: [
      Copy('Airway clearance techniques, and antibiotics for infections.', 'تقنيات تنظيف الشعب، ومضادات حيوية للعدوى.'),
    ],
    monitor: [
      Copy('Daily phlegm amount and colour.', 'كمية البلغم ولونه كل يوم.'),
    ],
    next: [
      Copy('Your care team sets an airway clearance routine.', 'فريقك بيحدد روتين تنظيف الشعب.'),
    ],
  ),
  'Bronchiolitis': TreatmentExtra(
    monitor: [
      Copy('Feeding, wet nappies, and breathing effort.', 'الرضاعة، الحفاضات المبلولة، ومجهود التنفس.'),
    ],
    next: [
      Copy('Usually peaks at 3 to 5 days and then improves.', 'عادة بيوصل قمته في ٣ لـ٥ أيام وبعدها بيتحسن.'),
    ],
  ),
  'Croup': TreatmentExtra(
    monitor: [
      Copy('The barking cough and any noisy breathing.', 'الكحة النباحية وأي صوت في التنفس.'),
    ],
    next: [
      Copy('Often worse at night for a few nights.', 'غالبًا بيكون أسوأ بالليل كام ليلة.'),
    ],
  ),
  'Pulmonary embolism': TreatmentExtra(
    classes: [
      Copy('Blood thinners, prescribed and monitored.', 'مسيلات دم، بتتكتب وتتابع.'),
    ],
    monitor: [
      Copy('Breathlessness and any new chest pain.', 'ضيق النفس وأي وجع صدر جديد.'),
    ],
    next: [
      Copy('Hospital assessment first; then a set course of blood thinners.', 'تقييم في المستشفى الأول؛ وبعدها كورس مسيلات دم.'),
    ],
  ),
  'GERD': TreatmentExtra(
    monitor: [
      Copy('Which foods trigger it, and whether it wakes you at night.', 'أنهي أكل بيثيرها، وهل بتصحيك بالليل.'),
    ],
    next: [
      Copy('A pharmacist can advise on heartburn remedies; a GP if it persists.', 'الصيدلي يقدر ينصح بأدوية الحرقان؛ والدكتور لو استمر.'),
    ],
  ),
  'HIV (initial infection)': TreatmentExtra(
    classes: [
      Copy('PEP within 72 hours; then HIV treatment if positive.', 'علاج وقاية خلال ٧٢ ساعة؛ وبعدها علاج الفيروس لو النتيجة إيجابية.'),
    ],
    monitor: [
      Copy('Any fever, rash or swollen glands after exposure.', 'أي حرارة أو طفح أو تورم غدد بعد التعرض.'),
    ],
    next: [
      Copy('Testing at a sexual health clinic; free and confidential.', 'تحليل في عيادة صحة جنسية؛ مجاني وسري.'),
    ],
  ),
  'Anemia': TreatmentExtra(
    monitor: [
      Copy('Tiredness, breathlessness and palpitations.', 'التعب وضيق النفس والخفقان.'),
    ],
    next: [
      Copy('A blood test confirms it; then iron or another treatment.', 'تحليل دم بيأكدها؛ وبعدها حديد أو علاج تاني.'),
    ],
  ),
  'Inguinal hernia': TreatmentExtra(
    monitor: [
      Copy('Pain, and whether the lump becomes tender or hard.', 'الوجع، وهل الكتلة بقت مؤلمة أو صلبة.'),
    ],
    next: [
      Copy('A GP assessment; repair is usually an operation.', 'كشف عند دكتور؛ والإصلاح عادة عملية.'),
    ],
  ),
  'Myasthenia gravis': TreatmentExtra(
    classes: [
      Copy('Medicines that improve muscle strength, prescribed by a specialist.', 'أدوية بتحسّن قوة العضلات، بيتكتبها متخصص.'),
    ],
    monitor: [
      Copy('Double vision, droopy eyelids, chewing and swallowing.', 'شفع، جفون مرتخية، المضغ والبلع.'),
    ],
    next: [
      Copy('Specialist tests and monitoring.', 'تحاليل ومتابعة عند متخصص.'),
    ],
  ),
  'Guillain-Barré syndrome': TreatmentExtra(
    monitor: [
      Copy('Weakness spreading, and any trouble breathing or swallowing.', 'ضعف بيمتد، وأي صعوبة تنفس أو بلع.'),
    ],
    next: [
      Copy('Hospital treatment and rehabilitation.', 'علاج في المستشفى وتأهيل.'),
    ],
  ),
  'Atrial fibrillation': TreatmentExtra(
    classes: [
      Copy('Rate or rhythm medicines, and blood thinners if your stroke risk is raised.', 'أدوية لضبط النبض، ومسيلات دم لو خطر الجلطة عالي.'),
    ],
    monitor: [
      Copy('Pulse regularity, and any breathlessness or swelling.', 'انتظام النبض، وأي ضيق نفس أو تورم.'),
    ],
    next: [
      Copy('A GP will arrange an ECG and decide on treatment.', 'الدكتور هيطلب رسم قلب ويقرر العلاج.'),
    ],
  ),
  'Localized edema': TreatmentExtra(
    monitor: [
      Copy('Whether the swelling is one leg or both, and any breathlessness.', 'هل التورم في رجل واحدة أو الاتنين، وأي ضيق نفس.'),
    ],
    next: [
      Copy('A GP looks for the cause: heart, kidney, veins or a medicine.', 'الدكتور بيدور على السبب: قلب، كلى، أوردة، أو دوا.'),
    ],
  ),
  'SLE': TreatmentExtra(
    classes: [
      Copy('Steroids or other immune medicines, prescribed by a specialist.', 'كورتيزون أو أدوية مناعة تانية، بيتكتبها متخصص.'),
    ],
    monitor: [
      Copy('Rashes, joint pain, and tiredness.', 'الطفح، وجع المفاصل، والتعب.'),
    ],
    next: [
      Copy('Blood tests and specialist follow-up.', 'تحاليل دم ومتابعة عند متخصص.'),
    ],
  ),
  'Stable angina': TreatmentExtra(
    classes: [
      Copy('A GTN spray or tablets to use during an attack, plus daily prevention.', 'سبراي أو أقراص GTN وقت النوبة، ومعاها وقاية يومية.'),
    ],
    monitor: [
      Copy('How often attacks come, and what brings them on.', 'كل قد إيه بتيجي النوبات، وإيه اللي بيجيبها.'),
    ],
    next: [
      Copy('A GP or cardiology review, with tests.', 'مراجعة عند دكتور أو قلب، مع تحاليل.'),
    ],
  ),
  'Unstable angina': TreatmentExtra(
    classes: [
      Copy('Blood thinners and other heart medicines, started in hospital.', 'مسيلات دم وأدوية قلب تانية، بتبدأ في المستشفى.'),
    ],
    monitor: [
      Copy('Chest pain at rest, or pain that is getting easier to trigger.', 'وجع صدر وقت الراحة، أو بقى بييجي بمجهود أقل.'),
    ],
    next: [
      Copy('Urgent assessment the same day.', 'تقييم عاجل في نفس اليوم.'),
    ],
  ),
  'Possible NSTEMI / STEMI': TreatmentExtra(
    classes: [
      Copy('Clot-breaking medicines and other hospital treatment.', 'أدوية إذابة الجلطة وعلاج تاني في المستشفى.'),
    ],
    monitor: [
      Copy('Chest pain and breathing until help arrives.', 'وجع الصدر والتنفس لحد ما المساعدة توصل.'),
    ],
    next: [
      Copy('Hospital tests and treatment; recovery and rehab afterwards.', 'تحاليل وعلاج في المستشفى؛ وبعدها تأهيل.'),
    ],
  ),
  'Pericarditis': TreatmentExtra(
    classes: [
      Copy('Anti-inflammatory painkillers, prescribed after assessment.', 'مسكنات مضادة للالتهاب، بتتكتب بعد الكشف.'),
    ],
    monitor: [
      Copy('Chest pain on deep breathing, and any breathlessness.', 'وجع الصدر مع النفس العميق، وأي ضيق نفس.'),
    ],
    next: [
      Copy('A GP will examine you and may arrange tests.', 'الدكتور هيكشف عليك وممكن يطلب تحاليل.'),
    ],
  ),
  'Cluster headache': TreatmentExtra(
    classes: [
      Copy('Specific treatments such as high-flow oxygen, prescribed by a specialist.', 'علاجات مخصصة زي الأكسجين بجرعة عالية، بيتكتبها متخصص.'),
    ],
    monitor: [
      Copy('When attacks come, how long they last, and what helps.', 'وقت النوبات، مدتها، وإيه اللي بيساعد.'),
    ],
    next: [
      Copy('A GP referral; there are no specific tests for it.', 'تحويل لدكتور؛ ومفيش تحاليل مخصصة له.'),
    ],
  ),
  'Sarcoidosis': TreatmentExtra(
    monitor: [
      Copy('Breathlessness, cough, and any eye or skin changes.', 'ضيق النفس، الكحة، وأي تغير في العين أو الجلد.'),
    ],
    next: [
      Copy('Specialist monitoring; many people need no treatment.', 'متابعة عند متخصص؛ وناس كتير مش محتاجة علاج.'),
    ],
  ),
  'Panic attack': TreatmentExtra(
    monitor: [
      Copy('How often attacks come, and what seems to set them off.', 'كل قد إيه بتيجي النوبات، وإيه اللي بيجيبها.'),
    ],
    next: [
      Copy('Talking therapy is the main treatment; a GP can refer you.', 'العلاج الكلامي هو الأساس؛ والدكتور يقدر يحوّلك.'),
    ],
  ),
};
