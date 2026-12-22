// Keep the Flutter SDK Material import for compatibility with earlier Flutter 3 builds.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'catalog.dart';
import 'clarifiers.dart';
import 'conditions.dart';
import 'engine.dart';
import 'fluids.dart';
import 'library_view.dart';
import 'rare.dart';
import 'treatment.dart';
import 'treatment_extra.dart';

void main() => runApp(const SymptomLab());

class SymptomLab extends StatelessWidget {
  const SymptomLab({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Symptom Lab',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff14675a)),
      scaffoldBackgroundColor: const Color(0xfff4f8f7),
      fontFamilyFallback: const ['NotoSansArabic'],
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        filled: true,
        fillColor: const Color(0xfff7faf9),
      ),
    ),
    home: const _LabScreen(),
  );
}

enum Step { input, emergency, stopped, confirm, details, follow, result }

/// Care level for the "what to do now" block.
enum CareLevel { home, doctor, emergency }

class _LabScreen extends StatefulWidget {
  const _LabScreen();
  @override
  State<_LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<_LabScreen> {
  final _text = TextEditingController();
  final _root = ScrollController();
  bool _ar = true, _demo = false, _urgent = false;
  final _flags = <String>{};
  Step _step = Step.input;
  int _red = 0, _asked = 0;
  List<EmergencyCheck> _checks = emergencyChecks;
  String? _question;
  Copy? _stop;
  String? _duration, _location, _severity, _trigger;
  final _chronic = <String>{};
  final _reported = <String, Answer>{};
  Set<String> _suggested = {};
  final _descriptors = <String, String>{};
  String _search = '';
  bool _expanded = false, _showRelief = false;
  int get _binaryCount => symptoms.where((s) => s.binary).length;
  Iterable<Symptom> get _visibleSymptoms {
    final query = normalize(_search);
    final binary = symptoms.where((s) => s.binary);
    final ordered = [
      ...binary.where((s) => _suggested.contains(s.id)),
      ...binary.where((s) => !_suggested.contains(s.id)),
    ];
    if (query.isNotEmpty) {
      return ordered.where(
        (s) => normalize(
          '${s.label.en} ${s.label.ar} ${s.aliases}',
        ).contains(query),
      );
    }
    return _expanded ? ordered : ordered.take(12);
  }

  String tr(String en, String ar) => _ar ? ar : en;
  String label(Copy t) => t.of(_ar);
  String answerLabel(Answer a) => switch (a) {
    Answer.yes => tr('Yes', 'أيوه'),
    Answer.no => tr('No', 'لأ'),
    Answer.unsure => tr('Not sure', 'مش متأكد'),
  };
  @override
  void dispose() {
    _text.dispose();
    _root.dispose();
    super.dispose();
  }

  void _act(VoidCallback f) {
    FocusScope.of(context).unfocus();
    setState(f);
    if (_root.hasClients) _root.jumpTo(0);
  }

  void _reset() => _act(() {
    _text.clear();
    _reported.clear();
    _suggested = {};
    _search = '';
    _expanded = false;
    _showRelief = false;
    _descriptors.clear();
    _step = Step.input;
    _red = 0;
    _asked = 0;
    _question = null;
    _stop = null;
    _duration = null;
    _location = null;
    _severity = null;
    _trigger = null;
    _chronic.clear();
    _demo = false;
    _urgent = false;
    _flags.clear();
  });
  void _start() => _act(() {
    // A danger phrase in the text raises a signal; it does not stop the
    // interview on its own.
    for (final e in emergencyMentions(_text.text)) {
      _flags.addAll(emergencyQuestionSignals[e.id] ?? const <String>{});
    }
    _suggested = mentionedSymptoms(_text.text);
    // Red-flag questions follow the entry: the universal ones always run, the
    // area ones run for this complaint, and any question a stop rule still
    // depends on is added back inside routeEmergencyChecks.
    _checks = routeEmergencyChecks({
      ...complaintAreas({..._suggested, ..._flags}),
      ...complaintAreasFromText(_text.text),
    });
    _red = 0;
    // A phrase that is an emergency on its own still stops before any question.
    if (_stopIfCombination()) return;
    _step = Step.emergency;
  });
  void _emergencyAnswer(Answer answer) => _act(() {
    if (answer != Answer.no) {
      _flags.addAll(
        emergencyQuestionSignals[_checks[_red].id] ?? const <String>{},
      );
    }
    _red++;
    // Stop as soon as a combination is present, not only after the last one.
    if (_stopIfCombination()) return;
    if (_red == _checks.length) _step = Step.confirm;
  });

  /// True when any single danger signal is present. The interview continues.
  bool get _danger => hasDangerSignal(_reported, reported: _flags);

  /// Stops the interview on a single-stop finding or a combination rule.
  /// Absolute when it fires: no ranking and no medicine information.
  bool _stopIfCombination() {
    final decision = stopDecision(_reported, reported: _flags);
    if (decision == null) return false;
    _stop = decision.title;
    _urgent = true;
    _step = Step.stopped;
    return true;
  }

  void _beginMatching() => _act(() {
    if (_severity == 'severe' || _trigger == 'worsening') {
      _stop = const Copy(
        'You reported severe or worsening symptoms.',
        'ذكرت إن الأعراض شديدة أو بتزيد.',
      );
      _step = Step.stopped;
    } else {
      _advance();
    }
  });
  void _advance() {
    _question = _asked >= 5 || !_reported.containsValue(Answer.yes)
        ? null
        : nextQuestion(_reported);
    _step = _question == null ? Step.result : Step.follow;
  }

  void _follow(Answer a) => _act(() {
    _reported[_question!] = a;
    _asked++;
    if (!_stopIfCombination()) _advance();
  });
  Map<String, Answer> get _resultAnswers => Map.unmodifiable(_reported);

  @override
  Widget build(BuildContext context) {
    final stateTitle = switch (_step) {
      Step.input => tr('Describe an example', 'اكتب الحالة اللي عايز تجربها'),
      Step.emergency => tr('Emergency questions first', 'أسئلة الطوارئ الأول'),
      Step.stopped => tr('The interview stopped', 'الأسئلة وقفت هنا'),
      Step.confirm => tr('Confirm the symptoms', 'أكد الأعراض'),
      Step.details => tr('A few details', 'تفاصيل عن الأعراض'),
      Step.follow => tr('Follow-up questions', 'أسئلة متابعة'),
      Step.result => tr('Patterns in this demo', 'الأنماط اللي لقاها النموذج'),
    };
    return Directionality(
      textDirection: _ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tr('Symptom Lab', 'معمل الأعراض'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: Colors.white,
          actions: [
            TextButton.icon(
              key: const Key('rare-mode'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RareScreen(ar: _ar),
                ),
              ),
              icon: const Icon(Icons.biotech_outlined, size: 18),
              label: Text(tr('Rare diseases', 'أمراض نادرة')),
            ),
            TextButton(
              key: const Key('language'),
              onPressed: () => setState(() => _ar = !_ar),
              child: Text(tr('عربي', 'English')),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            controller: _root,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _warning(),
                    const SizedBox(height: 10),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        key: const Key('library-mode'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LibraryScreen(ar: _ar),
                          ),
                        ),
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: Text(
                          tr(
                            'Condition library (MedlinePlus)',
                            'مكتبة الأمراض (MedlinePlus)',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_step != Step.input)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: _reset,
                          icon: const Icon(Icons.restart_alt),
                          label: Text(tr('Start over', 'ابدأ من جديد')),
                        ),
                      ),
                    _panel(stateTitle, switch (_step) {
                      Step.input => _input(),
                      Step.emergency => _emergency(),
                      Step.stopped => _stopped(),
                      Step.confirm => _confirm(),
                      Step.details => _details(),
                      Step.follow => _followUp(),
                      Step.result => _results(),
                    }),
                    const SizedBox(height: 16),
                    if (_canShowRelief) ...[
                      _relief(),
                      const SizedBox(height: 16),
                    ],
                    if (_step == Step.result) ...[
                      _whatToDo(),
                      const SizedBox(height: 16),
                    ],
                    _about(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Care level for the "what to do now" block. It depends on what the person
  /// reported, never on which condition the ranking put first.
  CareLevel get _careLevel {
    if (_stop != null || _danger) return CareLevel.emergency;
    // Fever on cancer treatment or with low immunity is an emergency on its own.
    if (_chronic.contains('immune') && _reportedYes('E_91')) {
      return CareLevel.emergency;
    }
    if (_severity == 'severe' || _trigger == 'worsening') {
      return CareLevel.emergency;
    }
    if (_duration == 'longer') return CareLevel.doctor;
    return CareLevel.home;
  }

  bool _reportedYes(String id) => _reported[id] == Answer.yes;

  bool get _restrictedHealth =>
      _chronic.contains('diabetes') ||
      _chronic.contains('heart') ||
      _chronic.contains('kidney');

  /// Drinks follow the reported symptoms, not the ranked condition.
  bool _needs(String id) => _reportedYes(id);

  List<Fluid> get _relevantFluids {
    final ids = <String>{};
    if (_needs('E_91') || _needs('E_51') || _needs('E_211') || _needs('E_201') || _needs('E_97')) {
      ids.add('water');
    }
    if (_needs('E_51') || _needs('E_211')) ids.add('ors');
    if (_needs('E_201')) ids.add('honey');
    if (_needs('E_97')) {
      ids.add('ice');
      ids.add('gargle');
    }
    if (_needs('E_148') || _needs('E_211')) ids.add('ginger');
    if (_needs('E_30')) {
      ids.add('mint');
      ids.add('anise');
      ids.add('cumin');
    }
    if (_needs('E_16')) ids.add('chamomile');
    if (ids.isEmpty) ids.add('water');
    // A restricted health answer replaces the rehydration line with water.
    if (_restrictedHealth && ids.contains('ors')) {
      ids.remove('ors');
      ids.add('water');
    }
    return [
      for (final f in fluids)
        if (ids.contains(f.id) && f.grade != Grade.avoid && !_fluidBlocked(f)) f,
    ];
  }

  /// Conditions remove specific drinks rather than the whole block.
  bool _fluidBlocked(Fluid f) {
    if (_chronic.contains('heart') && (f.id == 'broth' || f.id == 'coconut')) {
      return true;
    }
    if (_chronic.contains('kidney') && (f.id == 'coconut' || f.id == 'broth')) {
      return true;
    }
    if (_chronic.contains('thinner') && f.id == 'ginger') return true;
    if (_chronic.contains('pregnant') && f.id == 'anise') return true;
    return false;
  }

  List<Fluid> get _otherFluids => [
    for (final f in fluids)
      if (!_relevantFluids.contains(f) && f.grade != Grade.avoid && !_fluidBlocked(f)) f,
  ];

  List<Fluid> get _avoidFluids => [
    for (final f in fluids)
      if (f.grade == Grade.avoid) f,
  ];

  String _gradeLabel(Grade g) => switch (g) {
    Grade.good => tr('good evidence', 'دليل قوي'),
    Grade.moderate => tr('moderate evidence', 'دليل متوسط'),
    Grade.weak => tr('weak evidence', 'دليل ضعيف'),
    Grade.mixed => tr('mixed or inconsistent', 'متناقض'),
    Grade.none => tr('no evidence for it', 'مفيش دليل عليه'),
    Grade.avoid => tr('not recommended', 'مش منصوح بيه'),
  };

  Widget _fluidCard(Fluid f) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(tr('${f.en} - ${f.useEn}', '${f.ar} - ${f.useAr}')),
        const SizedBox(height: 2),
        _body('${tr('Evidence', 'الدليل')} (${_gradeLabel(f.grade)}): ${tr(f.evidenceEn, f.evidenceAr)}'),
        _body('${tr('Who must not', 'مين مينفعش')}: ${tr(f.cautionEn, f.cautionAr)}'),
        SelectableText(
          f.source,
          style: const TextStyle(fontSize: 10.5, color: Color(0xff4a4a4a)),
        ),
      ],
    ),
  );

  Widget _fluidLine(Fluid f) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: _body(
      '${tr(f.en, f.ar)} - ${tr(f.useEn, f.useAr)}. ${tr('Evidence', 'الدليل')}: ${_gradeLabel(f.grade)}.',
    ),
  );

  Widget _bullets(List<String> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final i in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('•  '),
              Expanded(child: _body(i)),
            ],
          ),
        ),
    ],
  );

  /// Renders one condition's lines, printing a source once and only when the
  /// claim it supports changes.
  Widget _adjustmentBlock(String id) {
    final lines = adjustments[id] ?? const <AdjustedLine>[];
    String? lastShown;
    final widgets = <Widget>[];
    for (final a in lines) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: _body(tr(a.en, a.ar)),
        ),
      );
      if (a.source != lastShown) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SelectableText(
              a.source,
              style: const TextStyle(fontSize: 10.5, color: Color(0xff4a4a4a)),
            ),
          ),
        );
        lastShown = a.source;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _whatToDo() {
    final level = _careLevel;
    final emergency = level == CareLevel.emergency;
    final levelText = switch (level) {
      CareLevel.emergency => tr(
        'Emergency now: call 123',
        'طوارئ دلوقتي: اتصل بـ١٢٣',
      ),
      CareLevel.doctor => tr(
        'See a doctor within a day',
        'روح لدكتور في خلال يوم',
      ),
      CareLevel.home => tr('Rest at home', 'ارتاح في البيت'),
    };
    return _panel(
      tr('What to do now', 'تعمل إيه دلوقتي'),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(levelText),
          if (_chronic.isNotEmpty) ...[
            const SizedBox(height: 10),
            _header(tr('Because of your condition', 'بسبب حالتك')),
            const SizedBox(height: 4),
            for (final id in _chronic) _adjustmentBlock(id),
          ],
          const SizedBox(height: 8),
          if (emergency)
            _bullets([
              tr(
                'Nothing by mouth: no food and no drink.',
                'مفيش حاجة بالفم: مفيش أكل ولا شرب.',
              ),
              tr(
                'Call emergency services now. In Egypt call 123.',
                'اتصل بالإسعاف دلوقتي. في مصر الرقم ١٢٣.',
              ),
              tr(
                'Do not drive yourself; wait for the ambulance.',
                'متسوقش بنفسك؛ استنى الإسعاف.',
              ),
              tr(
                'Unlock the door and stay where someone can find you.',
                'افتح الباب واقعد في مكان حد يلاقيك فيه.',
              ),
            ])
          else ...[
            _header(tr('Drink', 'اشرب')),
            const SizedBox(height: 6),
            for (final f in _relevantFluids) _fluidCard(f),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(tr('Every other drink, and the evidence', 'كل المشروبات التانية والدليل')),
              subtitle: Text(tr('Most of it is water with flavour.', 'أغلبها ماء بطعم.')),
              children: [for (final f in _otherFluids) _fluidLine(f)],
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(tr('Bad ideas, and why', 'أفكار وحشة، وليه')),
              children: [for (final f in _avoidFluids) _fluidCard(f)],
            ),
            const SizedBox(height: 6),
            _header(tr('Do', 'اعمل')),
            const SizedBox(height: 4),
            _bullets([
              tr(
                'Rest, and eat if you feel like it.',
                'ارتاح، وكُل لو نفسك فاتحة.',
              ),
              tr('No alcohol, and no smoking.', 'مفيش كحوليات، ومفيش تدخين.'),
              tr(
                'For fever or pain: paracetamol at the dose printed on your own pack, adults only, and not alongside another product that contains paracetamol.',
                'للحرارة أو الوجع: باراسيتامول بالجرعة المكتوبة على علبتك، للبالغين بس، ومتجمعوش مع منتج تاني فيه باراسيتامول.',
              ),
              tr(
                'Ask a pharmacist if you take other medicines or are unsure.',
                'اسأل الصيدلي لو بتاخد أدوية تانية أو مش متأكد.',
              ),
            ]),
            const SizedBox(height: 6),
            _header(tr("Don't", 'متـعملش')),
            const SizedBox(height: 4),
            _bullets([
              tr(
                'No antibiotics without a prescription.',
                'مفيش مضاد حيوي من غير وصفة.',
              ),
              tr(
                'No aspirin for anyone under 16.',
                'مفيش أسبرين لأي حد أقل من ١٦ سنة.',
              ),
              tr(
                'Do not double a missed dose, and do not stop a medicine you were prescribed.',
                'مضاعفش جرعة فاتت، وموقفش دوا متوصّفلك.',
              ),
            ]),
          ],
          const SizedBox(height: 6),
          _header(tr('Go to hospital now if', 'روح المستشفى دلوقتي لو')),
          const SizedBox(height: 4),
          _bullets([
            tr('you cannot keep fluids down', 'مش قادر تحتفظ بالسوائل'),
            tr('you get confused, or very sleepy', 'حسيت بتوهان أو نعاس شديد'),
            tr('you are breathless at rest', 'عندك ضيق نفس وأنت مرتاح'),
            tr(
              'you have chest pain, or any bleeding',
              'عندك وجع في الصدر، أو أي نزيف',
            ),
            tr(
              'you have a stiff neck, or a rash that does not fade under pressure',
              'عندك تيبس في الرقبة، أو طفح مش بيختفي بالضغط',
            ),
            tr('you pass no urine for 12 hours', 'مفيش بول لمدة ١٢ ساعة'),
          ]),
          const SizedBox(height: 10),
          SelectableText(
            tr(
              'Sources: NHS diarrhoea and vomiting https://www.nhs.uk/conditions/diarrhoea-and-vomiting/ · cough https://www.nhs.uk/conditions/cough/ · sore throat https://www.nhs.uk/conditions/sore-throat/ · fever in adults https://www.nhs.uk/conditions/fever-in-adults/ · Egypt OTC status: Egyptian Drug Authority list, see README. These drinks follow the symptoms you reported, not the ranked condition.',
              'المصادر: NHS إسهال وترجيع https://www.nhs.uk/conditions/diarrhoea-and-vomiting/ · كحة https://www.nhs.uk/conditions/cough/ · وجع الزور https://www.nhs.uk/conditions/sore-throat/ · حرارة للبالغين https://www.nhs.uk/conditions/fever-in-adults/ · وضع البيع بدون وصفة في مصر: قائمة هيئة الدواء المصرية، راجع README. المشروبات دي بتتبع الأعراض اللي إنت ذكرتها، مش الحالة اللي طلعت في الترتيب.',
            ),
            style: const TextStyle(
              fontSize: 11,
              height: 1.45,
              color: Color(0xff4a4a4a),
            ),
          ),
        ],
      ),
    );
  }

  Widget _warning() {
    const deepRed = Color(0xff8e261d);
    final strong = _step == Step.stopped && _urgent;
    final noticed = !strong && _danger;
    final signals = dangerSignals(_reported, reported: _flags).toList()..sort();
    final ar = signals
        .where(dangerSignalLabels.containsKey)
        .map((s) => dangerSignalLabels[s]!.ar)
        .join('، ');
    final en = signals
        .where(dangerSignalLabels.containsKey)
        .map((s) => dangerSignalLabels[s]!.en)
        .join(', ');
    // The banner is not dismissible: it is part of the screen, not a snackbar.
    return Semantics(
      liveRegion: strong || noticed,
      child: DecoratedBox(
        key: const Key('danger-banner'),
        decoration: BoxDecoration(
          color: strong || noticed ? deepRed : const Color(0xffffeee9),
          border: Border.all(
            color: noticed ? const Color(0xff5c1410) : const Color(0xffce786c),
            width: noticed ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.emergency_outlined,
                size: 30,
                color: strong || noticed ? Colors.white : deepRed,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: DefaultTextStyle(
                  style: TextStyle(
                    color: strong || noticed ? Colors.white : const Color(0xff5a2923),
                    height: 1.5,
                    fontSize: 14,
                    fontFamilyFallback: const ['NotoSansArabic'],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (noticed) ...[
                        Text(
                          dangerBannerTitleAr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          dangerBannerTitleEn,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$dangerBannerBodyAr\n$dangerBannerBodyEn',
                          style: const TextStyle(fontSize: 13),
                        ),
                        if (ar.isNotEmpty)
                          Text(
                            '\n$ar\n$en',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ] else ...[
                        Text(
                          strong
                              ? tr(
                                  'Possible emergency: get help now',
                                  'احتمال طوارئ: اطلب مساعدة حالًا',
                                )
                              : tr(
                                  'Emergency signs? Do not wait for this app',
                                  'فيه علامات طوارئ؟ متستناش التطبيق',
                                ),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          tr(
                            'Severe breathing trouble, chest pressure, sudden one-sided weakness or trouble speaking, a swollen tongue/throat, fever with a stiff neck, collapse or uncontrolled bleeding: call emergency services. Egypt: 123.',
                            'صعوبة تنفس شديدة، ضغط في الصدر، ضعف أو صعوبة كلام فجأة، تورم اللسان أو الحلق، حرارة مع تيبّس الرقبة، فقدان وعي أو نزيف مش بيقف: اتصل بالإسعاف. في مصر: ١٢٣.',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel(String title, Widget child) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
  Widget _header(String text) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
  );
  Widget _body(String text) => Text(text, style: const TextStyle(height: 1.6));
  Widget _subHeader(String text) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 2),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
  );
  Widget _bullet(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Text('• $text', style: const TextStyle(height: 1.5)),
  );

  /// The treatment block for one pattern. General guidance written from the
  /// pages in `treatment.dart`, shown under the pattern it belongs to, with the
  /// urgent line boxed so it cannot be missed. It never replaces or hides the
  /// emergency banner above the results.
  Widget _treatmentBlock(String conditionId) {
    final t = treatmentFor(conditionId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        _subHeader(tr('What to do about it', 'تعمل إيه في النمط ده')),
        _body(tr('At home', 'في البيت')),
        for (final c in t.home) _bullet(label(c)),
        if (t.avoid.isNotEmpty) ...[
          _subHeader(tr('What to avoid', 'تتجنّب إيه')),
          for (final c in t.avoid) _bullet(label(c)),
        ],
        _subHeader(tr('Medicines', 'أدوية')),
        if (t.meds.isNotEmpty) ...[
          for (final m in t.meds) ...[
            _bullet('${label(m.name)}: ${label(m.dose)}'),
            Padding(
              padding: const EdgeInsets.only(bottom: 6, right: 12, left: 12),
              child: Text(
                '${tr('Source', 'المصدر')}: ${label(m.source)} — ${m.url}',
                style: const TextStyle(fontSize: 11, color: Color(0xff6b7280)),
              ),
            ),
          ],
          _body(label(standardDoseNote)),
        ] else if (t.medicineNote != null)
          _body(label(t.medicineNote!)),
        if (treatmentExtras[conditionId]?.classes.isNotEmpty ?? false) ...[
          _subHeader(tr('Prescribed medicines (no dose here)', 'أدوية موصوفة (من غير جرعة هنا)')),
          for (final c in treatmentExtras[conditionId]!.classes) _bullet(label(c)),
        ],
        if (treatmentExtras[conditionId]?.monitor.isNotEmpty ?? false) ...[
          _subHeader(tr('What to keep an eye on', 'راقب إيه')),
          for (final c in treatmentExtras[conditionId]!.monitor) _bullet(label(c)),
        ],
        if (treatmentExtras[conditionId]?.next.isNotEmpty ?? false) ...[
          _subHeader(tr('What happens next', 'اللي بعد كده')),
          for (final c in treatmentExtras[conditionId]!.next) _bullet(label(c)),
        ],
        _subHeader(tr('See a GP if', 'روح لدكتور لو')),
        if (t.seeGp.isEmpty)
          _bullet(tr('Not listed for this pattern.', 'مش مذكور للنمط ده.'))
        else
          for (final c in t.seeGp) _bullet(label(c)),
        Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xffffe9e6),
            border: Border.all(color: const Color(0xffc0392b)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr('Get urgent help now if', 'اطلب مساعدة عاجلة حالًا لو'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xff8e261d),
                ),
              ),
              const SizedBox(height: 6),
              for (final c in t.urgent)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${label(c)}',
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: Color(0xff8e261d),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (t.sources.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '${tr('Sources', 'المصادر')}: ${t.sources.map((s) => '${label(s.$1)} — ${s.$2}').join(' | ')}',
            style: const TextStyle(fontSize: 11, color: Color(0xff6b7280)),
          ),
        ],
      ],
    );
  }
  Widget _input() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _body(
        tr(
          'Try a fictional adult case. Use Arabic or English, then confirm symptoms on the checklist. This is not a diagnosis or a care decision.',
          'جرّب حالة وهمية لشخص بالغ. اكتب عربي أو إنجليزي وبعدها أكد الأعراض من القائمة. ده مش تشخيص ومينفعش تعتمد عليه في قرار طبي.',
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        key: const Key('symptom-input'),
        controller: _text,
        minLines: 3,
        maxLines: 5,
        maxLength: 400,
        decoration: InputDecoration(
          labelText: tr('Symptoms (optional)', 'الأعراض (اختياري)'),
          hintText: tr(
            'For example: runny nose and itchy eyes',
            'مثال: عندي رشح وعينيا بتحكني',
          ),
        ),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            key: const Key('example'),
            onPressed: () => setState(() {
              _demo = true;
              _text.text = tr(
                'Fever, cough, muscle aches, chills, exhausted all day.',
                'حرارة، كحة، وجع عضلات، قشعريرة، ارهاق شديد.',
              );
            }),
            icon: const Icon(Icons.science_outlined),
            label: Text(tr('Fill a fictional example', 'جرّب مثال وهمي')),
          ),
          FilledButton(
            key: const Key('begin'),
            onPressed: _start,
            child: Text(tr('Start safety questions', 'ابدأ أسئلة الطوارئ')),
          ),
        ],
      ),
      if (_demo)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            tr(
              'Example filled. You can change it.',
              'المثال اتكتب. تقدر تعدله.',
            ),
          ),
        ),
    ],
  );
  Widget _emergency() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _body(
        tr(
          'These questions look for a few warning signs. A “no” answer does not mean it is safe to wait.',
          'الأسئلة دي بتدور على بعض علامات الخطر. إجابة «لأ» مش معناها إن الانتظار آمن.',
        ),
      ),
      const SizedBox(height: 12),
      Text(
        tr(
          'Warning sign ${_red + 1} of ${_checks.length}',
          'علامة خطر ${_red + 1} من ${_checks.length}',
        ),
      ),
      const SizedBox(height: 6),
      _header(label(_checks[_red].question)),
      const SizedBox(height: 14),
      _answers(_emergencyAnswer),
    ],
  );
  Widget _answers(ValueChanged<Answer> handler) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final a in Answer.values)
        OutlinedButton(
          key: Key('answer-${a.name}'),
          onPressed: () => handler(a),
          child: Text(answerLabel(a)),
        ),
    ],
  );
  Widget _stopped() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_stop != null) _header(label(_stop!)),
      const SizedBox(height: 6),
      _body(
        _urgent
            ? tr(
                'If this may be happening, call your local emergency number now. In Egypt call 123. This app will not show any rankings or medicine.',
                'لو ممكن تكون العلامة دي موجودة، اتصل بالإسعاف حالًا. في مصر الرقم ١٢٣. التطبيق مش هيعرض أنماط أو أدوية.',
              )
            : tr(
                'If this is real, get urgent medical advice now. If any emergency sign appears, call emergency services. No rankings or medication information are shown.',
                'لو دي حالة حقيقية، اطلب نصيحة طبية عاجلة دلوقتي. لو ظهرت أي علامة طوارئ، اتصل بالإسعاف. مفيش أنماط أو معلومات أدوية هتظهر.',
              ),
      ),
      const SizedBox(height: 10),
      _header(tr('Nothing by mouth', 'مفيش حاجة بالفم')),
      const SizedBox(height: 4),
      _body(
        tr(
          'No food and no drink until someone qualified has seen you. Do not drive yourself.',
          'مفيش أكل ولا شرب لحد ما حد متخصص يشوفك. متسوقش بنفسك.',
        ),
      ),
    ],
  );
  Widget _confirm() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _body(
        tr(
          'Select only symptoms that are present. Suggestions are unconfirmed keyword matches. The app can miss terms and cannot understand negation reliably.',
          'اختار الأعراض الموجودة فعلًا. اقتراحات النص مجرد كلمات متطابقة ومش متأكدة. التطبيق ممكن يفوّت كلمات ومش بيعرف يميّز النفي بشكل يعتمد عليه.',
        ),
      ),
      if (_text.text.trim().isNotEmpty && _suggested.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: _header(
            tr(
              'No supported terms recognized. You can still use the checklist.',
              'ملقيناش كلمات مدعومة في النص. ممكن تستخدم القائمة.',
            ),
          ),
        ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('check-search'),
        onChanged: (v) => setState(() => _search = v),
        decoration: InputDecoration(
          labelText: tr('Search the checklist', 'دور في قائمة الأعراض'),
          prefixIcon: const Icon(Icons.search),
        ),
      ),
      TextButton(
        onPressed: () => setState(() => _expanded = !_expanded),
        child: Text(
          _expanded
              ? tr('Show a shorter list', 'اعرض قائمة أقصر')
              : tr(
                  'Show all $_binaryCount yes/no items',
                  'اعرض كل الـ $_binaryCount بند بنعم أو لا',
                ),
        ),
      ),
      if (_visibleSymptoms.isEmpty)
        _body(
          tr(
            'No checklist items match this search.',
            'مفيش بنود بتطابق البحث ده.',
          ),
        ),
      for (final s in _visibleSymptoms)
        CheckboxListTile(
          key: Key('check-${s.id}'),
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(label(s.label)),
          value: _reported[s.id] == Answer.yes,
          subtitle: _suggested.contains(s.id)
              ? Text(
                  tr('Suggested from your text', 'اقتراح من الكلام اللي كتبته'),
                )
              : null,
          onChanged: (yes) => setState(() {
            if (yes == true) {
              _reported[s.id] = Answer.yes;
            } else {
              _reported.remove(s.id);
            }
          }),
        ),
      FilledButton(
        key: const Key('details'),
        onPressed: () => _act(() {
          if (!_stopIfCombination()) _step = Step.details;
        }),
        child: Text(tr('Continue', 'كمّل')),
      ),
    ],
  );
  Widget _selector(
    String field,
    String title,
    String? value,
    List<(String, String, String)> options,
    ValueChanged<String?> change,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<String>(
      key: Key('context-$field'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: title),
      items: [
        for (final o in options)
          DropdownMenuItem(
            value: o.$1,
            child: Text(tr(o.$2, o.$3), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: change,
    ),
  );
  List<String> get _contextKeys => [
    if (_reported['E_53'] == Answer.yes) ...[
      'E_54',
      'E_55',
      'E_56',
      'E_57',
      'E_58',
      'E_59',
    ],
    if (_reported['E_129'] == Answer.yes) ...[
      'E_130',
      'E_131',
      'E_132',
      'E_133',
      'E_134',
      'E_135',
      'E_136',
    ],
    if (_reported['E_151'] == Answer.yes) 'E_152',
  ];

  Widget _details() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _body(
        tr(
          'These details are for context. Most do not change the similarity score.',
          'دي تفاصيل للسياق. أغلبها مش بيغيّر درجة التشابه.',
        ),
      ),
      const SizedBox(height: 12),
      _selector('duration', tr('How long?', 'من إمتى؟'), _duration, const [
        ('day', 'Less than a day', 'أقل من يوم'),
        ('week', '1 to 7 days', 'من يوم لأسبوع'),
        ('longer', 'More than a week', 'أكتر من أسبوع'),
        ('unknown', 'Not sure', 'مش متأكد'),
      ], (v) => setState(() => _duration = v)),
      _selector(
        'location',
        tr('Where is it mainly?', 'أغلب الأعراض فين؟'),
        _location,
        const [
          ('head', 'Nose, eyes or head', 'الأنف أو العين أو الرأس'),
          ('throat', 'Throat or voice', 'الحلق أو الصوت'),
          ('chest', 'Chest', 'الصدر'),
          ('stomach', 'Stomach or abdomen', 'المعدة أو البطن'),
          ('general', 'All over or elsewhere', 'في الجسم كله أو مكان تاني'),
          ('unknown', 'Not sure', 'مش متأكد'),
        ],
        (v) => setState(() => _location = v),
      ),
      _selector(
        'severity',
        tr('How strong are the symptoms?', 'الأعراض شدتها إيه؟'),
        _severity,
        const [
          ('mild', 'Mild', 'خفيفة'),
          ('moderate', 'Moderate', 'متوسطة'),
          ('severe', 'Severe', 'شديدة'),
          ('unknown', 'Not sure', 'مش متأكد'),
        ],
        (v) => setState(() => _severity = v),
      ),
      _selector(
        'trigger',
        tr('What changes the symptoms most?', 'إيه أكتر حاجة بتغيّر الأعراض؟'),
        _trigger,
        const [
          ('food', 'Worse after eating', 'بتزيد بعد الأكل'),
          (
            'lying',
            'Worse lying down, better sitting up',
            'بتزيد مع التمدد وبتخف مع القعدة',
          ),
          ('night', 'Worse at night', 'بتزيد بالليل'),
          ('rest', 'Better with rest', 'بتخف مع الراحة'),
          (
            'worsening',
            'Getting worse regardless',
            'بتزيد بغض النظر عن اللي بعمله',
          ),
          (
            'unknown',
            'Nothing clear or not sure',
            'مفيش حاجة واضحة أو مش متأكد',
          ),
        ],
        (v) => setState(() {
          _trigger = v;
          // Confirm in the adaptive questions rather than overwrite checklist answers.
        }),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                'Any of these? Optional, and it changes what you are told to do.',
                'عندك أي من دول؟ اختياري، وبيغيّر اللي هيقولك تعمله.',
              ),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in chronicFlags)
                  FilterChip(
                    key: Key('chronic-${f.id}'),
                    label: Text(tr(f.shortEn, f.shortAr)),
                    selected: _chronic.contains(f.id),
                    onSelected: (v) => setState(
                      () => v ? _chronic.add(f.id) : _chronic.remove(f.id),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      if (_contextKeys.isNotEmpty)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(
            tr(
              'Optional details for selected symptoms',
              'تفاصيل اختيارية للأعراض المختارة',
            ),
          ),
          subtitle: Text(
            tr(
              'Context only. Not part of the similarity score.',
              'للسياق بس ومش داخلة في درجة التشابه.',
            ),
          ),
          children: [
            for (final id in _contextKeys)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextFormField(
                  initialValue: _descriptors[id],
                  onChanged: (x) => _descriptors[id] = x,
                  maxLength: 80,
                  decoration: InputDecoration(
                    labelText: label(symptomById[id]!.question),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
          ],
        ),
      if ([_duration, _location, _severity, _trigger].contains(null))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            tr(
              'Answer to continue: ',
              'لسه محتاج إجابة: ',
            ) +
                [
                  if (_duration == null) tr('How long?', 'من إمتى؟'),
                  if (_location == null)
                    tr('Where is it mainly?', 'أغلب الأعراض فين؟'),
                  if (_severity == null)
                    tr('How strong are the symptoms?', 'الأعراض شدتها إيه؟'),
                  if (_trigger == null)
                    tr(
                      'What changes the symptoms most?',
                      'إيه أكتر حاجة بتغيّر الأعراض؟',
                    ),
                ].join(tr(', ', '، ')),
            style: const TextStyle(fontSize: 13, color: Color(0xff8e261d)),
          ),
        ),
      FilledButton(
        key: const Key('followup'),
        onPressed: [_duration, _location, _severity, _trigger].contains(null)
            ? null
            : _beginMatching,
        child: Text(tr('Continue', 'كمّل')),
      ),
    ],
  );
  Widget _followUp() {
    final clarifier = clarifiers[_question];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _body(
          tr(
            'The next question depends on the answers you already gave.',
            'السؤال اللي جاي بيعتمد على إجاباتك اللي فاتت.',
          ),
        ),
        const SizedBox(height: 8),
        _header(
          label(clarifier?.prompt ?? symptomById[_question]!.question),
        ),
        const SizedBox(height: 12),
        if (clarifier == null)
          _answers(_follow)
        else ...[
          _clarifierOptions(clarifier),
          const SizedBox(height: 10),
          Text(
            '${tr('Source', 'المصدر')}: ${label(clarifier.source)}',
            style: const TextStyle(fontSize: 11, color: Color(0xff6b7280)),
          ),
        ],
      ],
    );
  }

  Widget _clarifierOptions(Clarifier clarifier) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (var i = 0; i < clarifier.options.length; i++)
        OutlinedButton(
          key: Key('clarifier-${clarifier.evidence}-$i'),
          onPressed: () => _clarifierAnswer(clarifier.options[i]),
          child: Text(label(clarifier.options[i].label)),
        ),
    ],
  );

  /// A clarifier option is an answer to the same question, so the interview
  /// advances exactly as it does for a yes/no reply.
  void _clarifierAnswer(ClarifierOption option) => _act(() {
    _reported[_question!] = option.answer;
    _asked++;
    if (!_stopIfCombination()) _advance();
  });
  String _names(Iterable<String> ids) => ids.isEmpty
      ? tr('None recorded', 'مفيش حاجة متسجلة')
      : ids.map((id) => label(symptomById[id]!.label)).join(tr(', ', '، '));
  Widget _results() {
    final matches = ranking(_resultAnswers);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _body(
          tr(
            'Ordered by overlap in this research dataset, not by medical likelihood. A missing match cannot rule anything out. The general guidance under each pattern is not a prescription for you.',
            'الترتيب حسب تشابه الأعراض في بيانات بحثية، مش حسب الاحتمال الطبي. عدم وجود تطابق ما يستبعدش أي مرض. الإرشادات العامة اللي تحت كل نمط مش وصفة ليك.',
          ),
        ),
        const SizedBox(height: 8),
        _body(
          tr(
            'For real symptoms, get medical advice if they persist, worsen, or worry you. Do not use this result to choose treatment or delay care.',
            'لو الأعراض حقيقية واستمرت أو زادت أو قلقتك، اسأل دكتور. متستخدمش النتيجة لاختيار علاج أو لتأخير الكشف.',
          ),
        ),
        if (matches.isEmpty) ...[
          const SizedBox(height: 14),
          _header(
            tr(
              'Not enough information for a match',
              'المعلومات مش كفاية عشان نطلع تشابه',
            ),
          ),
        ],
        for (var i = 0; i < matches.length; i++) ...[
          const Divider(height: 26),
          _header('${i + 1}. ${label(matches[i].condition.label)}'),
          _body('${tr('Matched', 'متطابق')}: ${_names(matches[i].matched)}'),
          _body(
            '${tr('Reported, not in this profile', 'مذكور ومش موجود في النمط ده')}: ${_names(matches[i].extra)}',
          ),
          _body(
            '${tr('In this profile, you answered no', 'موجود في النمط لكن إنت قلت لأ')}: ${_names(matches[i].denied)}',
          ),
          _body(
            '${tr('In this profile, not confirmed either way', 'موجود في النمط ولسه مش متأكدين منه')}: ${_names(matches[i].unknown)}',
          ),
          _treatmentBlock(matches[i].condition.upstreamName),
        ],
      ],
    );
  }

  bool get _canShowRelief =>
      _step == Step.result &&
      _red == _checks.length &&
      !_urgent &&
      _stop == null &&
      _severity == 'mild' &&
      !_danger &&
      _duration == 'day' &&
      _location != 'chest' &&
      (_reported['E_91'] == Answer.yes || _reported['E_53'] == Answer.yes);

  Widget _relief() => _panel(
    tr('Read about symptom relief', 'اقرأ عن تخفيف الأعراض'),
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _body(
          tr(
            'General label information for adults with a fictional example of mild fever or pain. It is separate from the ranking and is not telling you to take anything.',
            'معلومة عامة من النشرة للبالغين في مثال وهمي لحرارة أو وجع خفيف. منفصلة عن ترتيب الأنماط ومش تعليمات إنك تاخد حاجة.',
          ),
        ),
        TextButton(
          key: const Key('relief-toggle'),
          onPressed: () => setState(() => _showRelief = !_showRelief),
          child: Text(
            _showRelief
                ? tr(
                    'Hide ingredient information',
                    'اخفي معلومات المادة الفعالة',
                  )
                : tr(
                    'Show ingredient information',
                    'اعرض معلومات المادة الفعالة',
                  ),
          ),
        ),
        if (_showRelief) ...[
          _header(tr('Paracetamol', 'باراسيتامول')),
          _body(
            tr(
              'Used for symptom relief, not to treat the cause. Do not use it if allergic to paracetamol or another ingredient, and do not combine it with other products containing paracetamol. Ask a pharmacist before use if you have liver or kidney problems or are unsure. Always read and follow your own pack and leaflet. No dose is shown here.',
              'بيخفف العَرَض ومش بيعالج السبب. متستخدموش لو عندك حساسية من الباراسيتامول أو أي مكوّن تاني، ومتجمعوش مع أي منتج تاني فيه باراسيتامول. اسأل الصيدلي قبل الاستخدام لو عندك مشكلة في الكبد أو الكلى أو مش متأكد. اقرأ واتبع تعليمات عبوتك ونشرتك. مفيش جرعة معروضة هنا.',
            ),
          ),
          _body(
            tr(
              'If symptoms worsen or do not improve within about 48 hours, stop self-treating and seek medical advice. Do not wait if you are worried or have a warning sign.',
              'لو الأعراض زادت أو ما اتحسّنتش في حوالي ٤٨ ساعة، وقف العلاج الذاتي واسأل دكتور. متستناش لو قلقان أو ظهرت علامة خطر.',
            ),
          ),
          const SizedBox(height: 8),
          SelectableText(
            tr(
              'Warning source: UK product leaflet (not the dose or leaflet for your Egyptian pack): https://www.medicines.org.uk/emc/files/pil.6512.pdf . Egypt OTC status: Egyptian Drug Authority list, see README.',
              'مصدر التحذيرات: نشرة المنتج البريطانية، مش جرعة أو نشرة عبوتك في مصر: https://www.medicines.org.uk/emc/files/pil.6512.pdf . وضع البيع بدون وصفة في مصر: قائمة هيئة الدواء المصرية، راجع README.',
            ),
          ),
        ],
      ],
    ),
  );

  Widget _about() => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(tr('Coverage and privacy', 'التغطية والخصوصية')),
          _body(
            tr(
              '${conditions.length} patterns and ${symptoms.length} symptom entries here, adapted from DDXPlus research metadata (49 conditions in the source). $_binaryCount yes/no items contribute to matching or a safety stop; ${symptoms.length - _binaryCount} descriptors are for context only. The source is a synthetic research release, not patient care. Arabic questions and keywords are local translations. Input is not saved or sent.',
              'هنا ${conditions.length} أنماط و${symptoms.length} بند أعراض من بيانات DDXPlus البحثية (المصدر فيه ٤٩ حالة). $_binaryCount بند بنعم أو لا للتشابه أو لإيقاف الأسئلة عند الخطر، و${symptoms.length - _binaryCount} بند للسياق بس. المصدر للتجارب على حالات مُولَّدة، مش للرعاية الطبية. الأسئلة والكلمات بالعربي ترجمة داخل التطبيق. الكلام اللي بتكتبه مش بيتحفظ ولا بيتبعت.',
            ),
          ),
        ],
      ),
    ),
  );
}
