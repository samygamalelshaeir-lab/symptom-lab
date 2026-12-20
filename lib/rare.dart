// Rare-disease search reference, built from the HPO annotation release.
//
// This is a separate mode with a separate claim: it looks up which rare diseases
// are annotated with a phenotype term. It does not rank a person's case, it does
// not diagnose, and there is no patient-level test set, so it carries no accuracy
// number at all. The common-symptom interview keeps its own benchmark and never
// mixes with this screen.

import 'dart:convert';

// Keep the Flutter SDK Material import for compatibility with earlier Flutter 3 builds.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'engine.dart' show normalize;

class RareTerm {
  const RareTerm(this.id, this.en, this.ar, this.lay);
  final String id, en, ar;
  final List<String> lay;
}

class RareIndex {
  const RareIndex(this.meta, this.terms, this.diseaseIds, this.diseaseNames,
      this.links);
  final Map<String, dynamic> meta;
  final List<RareTerm> terms;
  final List<String> diseaseIds, diseaseNames;
  final Map<String, List<List<int>>> links;

  static Future<RareIndex>? _cached;

  /// Parsed once per app run; the asset is a few megabytes.
  static Future<RareIndex> load() => _cached ??= _parse();

  static Future<RareIndex> _parse() async {
    final raw = await rootBundle.loadString('assets/rare_hpo.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final terms = [
      for (final t in (map['terms'] as List))
        RareTerm(
          t['id'] as String,
          t['en'] as String,
          (t['ar'] as String?) ?? '',
          [for (final s in (t['lay'] as List? ?? const [])) s as String],
        ),
    ];
    final diseases = [for (final d in (map['diseases'] as List)) d as Map];
    final links = {
      for (final e in (map['links'] as Map).entries)
        e.key as String: [
          for (final pair in (e.value as List))
            [pair[0] as int, pair[1] as int],
        ],
    };
    return RareIndex(
      map['meta'] as Map<String, dynamic>,
      terms,
      [for (final d in diseases) d['id'] as String],
      [for (final d in diseases) d['name'] as String],
      links,
    );
  }

  /// Lay term, then Arabic label, then the clinical English term.
  String title(RareTerm t) => t.lay.isNotEmpty
      ? t.lay.first
      : t.ar.isNotEmpty
      ? t.ar
      : t.en;

  List<RareTerm> search(String query, {int limit = 40}) {
    final q = normalize(query);
    if (q.length < 2) return const [];
    final scored = <(int, int, RareTerm)>[];
    for (final t in terms) {
      final fields = [t.en, t.ar, ...t.lay];
      var best = 9;
      for (final f in fields) {
        final n = normalize(f);
        if (n.isEmpty) continue;
        if (n == q) {
          best = 0;
          break;
        }
        if (n.startsWith(q)) best = best > 1 ? 1 : best;
        if (best > 2 && n.contains(q)) best = 2;
      }
      if (best < 9) scored.add((best, t.en.length, t));
    }
    scored.sort((a, b) {
      final byScore = a.$1.compareTo(b.$1);
      return byScore != 0 ? byScore : a.$2.compareTo(b.$2);
    });
    return [for (final s in scored.take(limit)) s.$3];
  }

  /// (disease index, frequency code), most frequent first.
  List<List<int>> diseasesFor(String termId) {
    final rows = [...?links[termId]];
    rows.sort((a, b) => _freqRank(a[1]).compareTo(_freqRank(b[1])));
    return rows;
  }

  static double _freqRank(int code) => switch (code) {
    101 => 0,
    102 => 1,
    103 => 2,
    104 => 3,
    105 => 4,
    0 => 9,
    _ => 5 + (100 - code) / 100,
  };
}

String freqEn(int code) => switch (code) {
  0 => 'frequency not given',
  101 => 'obligate (always present)',
  102 => 'very frequent (80-99%)',
  103 => 'frequent (30-79%)',
  104 => 'occasional (5-29%)',
  105 => 'very rare (1-4%)',
  _ => 'about $code%',
};

String freqAr(int code) => switch (code) {
  0 => 'التكرار غير مذكور',
  101 => 'دائمًا (إجباري)',
  102 => 'متكرر جدًا (٨٠-٩٩٪)',
  103 => 'متكرر (٣٠-٧٩٪)',
  104 => 'أحيانًا (٥-٢٩٪)',
  105 => 'نادر جدًا (١-٤٪)',
  _ => 'حوالي $code٪',
};

class RareScreen extends StatefulWidget {
  const RareScreen({super.key, required this.ar});
  final bool ar;
  @override
  State<RareScreen> createState() => _RareScreenState();
}

class _RareScreenState extends State<RareScreen> {
  late final Future<RareIndex> _index = RareIndex.load();
  final _query = TextEditingController();
  List<RareTerm> _results = const [];
  RareTerm? _selected;

  bool get _ar => widget.ar;
  String tr(String en, String ar) => _ar ? ar : en;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('Rare diseases (HPO)', 'أمراض نادرة (HPO)')),
          backgroundColor: Colors.white,
        ),
        body: SafeArea(
          child: FutureBuilder<RareIndex>(
            future: _index,
            builder: (context, snap) {
              if (!snap.hasData) {
                return Center(
                  child: snap.hasError
                      ? Text(tr('The rare-disease data did not load.',
                                'بيانات الأمراض النادرة مش اتلقت.'))
                      : const CircularProgressIndicator(),
                );
              }
              return _body(snap.data!);
            },
          ),
        ),
      ),
    );
  }

  Widget _body(RareIndex index) {
    final meta = index.meta;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _notice(),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        tr(
                          'Type a symptom or finding',
                          'اكتب عَرَض أو علامة',
                        ),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key('rare-search'),
                        controller: _query,
                        onChanged: (v) => setState(() {
                          _selected = null;
                          _results = index.search(v);
                        }),
                        decoration: InputDecoration(
                          labelText: tr('For example: seizures', 'مثال: تشنجات'),
                          prefixIcon: const Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(
                          '${meta['diseases']} rare diseases, ${meta['terms']} phenotype terms, ${meta['annotations']} annotations. ${meta['lay_terms']} terms have a lay synonym; Arabic labels are official HPO translations where they exist (${meta['arabic_labels']}).',
                          '${meta['diseases']} مرض نادر، ${meta['terms']} مصطلح وصفي، ${meta['annotations']} ربط. ${meta['lay_terms']} مصطلح له مرادف دارج، والترجمة العربية رسمية من HPO حيث تتوفر (${meta['arabic_labels']}).',
                        ),
                        style: const TextStyle(fontSize: 12, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (_selected != null)
                _diseaseList(index, _selected!)
              else if (_results.isNotEmpty)
                _termList(index)
              else if (normalize(_query.text).length >= 2)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    tr(
                      'No term matches that search.',
                      'مفيش مصطلح بيطابق البحث ده.',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notice() => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xffeef4f2),
      border: Border.all(color: const Color(0xffb7cdc6)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('A search reference, not a diagnosis',
                'مرجع بحث، مش تشخيص'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'These are rare, mostly inherited conditions. This screen only lists the diseases that the HPO release annotates with a term; it does not weigh your case, and it cannot tell you what you have. No accuracy figure exists for this mode, because there is no patient-level test set to measure it on.',
              'دي أمراض نادرة، وأغلبها وراثي. الشاشة دي بتعرض بس الأمراض المسجلة بالمصطلح ده في HPO؛ مش بتقيّم حالتك ومش هتقولك عندك إيه. ومفيش رقم دقة للوضع ده أصلًا، لأن مفيش مجموعة حالات مرضى نقيس عليها.',
            ),
            style: const TextStyle(height: 1.6),
          ),
        ],
      ),
    ),
  );

  Widget _termList(RareIndex index) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        tr('Phenotype terms', 'المصطلحات الوصفية'),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      for (final t in _results)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(index.title(t)),
            subtitle: Text(
              [
                if (t.lay.isNotEmpty) t.en,
                if (t.ar.isNotEmpty && _ar) t.ar,
                t.id,
              ].join(' · '),
            ),
            trailing: Text(
              _ar ? '${index.links[t.id]!.length} مرض' : '${index.links[t.id]!.length} diseases',
              style: const TextStyle(fontSize: 12),
            ),
            onTap: () => setState(() => _selected = t),
          ),
        ),
    ],
  );

  Widget _diseaseList(RareIndex index, RareTerm term) {
    final rows = index.diseasesFor(term.id);
    const cap = 300;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          key: const Key('rare-back'),
          onPressed: () => setState(() => _selected = null),
          icon: const Icon(Icons.arrow_back),
          label: Text(tr('Back to terms', 'رجوع للمصطلحات')),
        ),
        Text(
          index.title(term),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          [term.en, if (term.ar.isNotEmpty) term.ar, term.id].join(' · '),
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          tr(
            '${rows.length} rare diseases are annotated with this term.',
            '${rows.length} مرض نادر مسجل بالمصطلح ده.',
          ),
        ),
        const SizedBox(height: 10),
        for (final row in rows.take(cap))
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              dense: true,
              title: Text(index.diseaseNames[row[0]]),
              subtitle: Text(index.diseaseIds[row[0]]),
              trailing: Text(
                _ar ? freqAr(row[1]) : freqEn(row[1]),
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        if (rows.length > cap)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              tr(
                'Showing the first $cap of ${rows.length}, most frequent first.',
                'بيتم عرض أول $cap من ${rows.length}، الأكثر تكرارًا الأول.',
              ),
            ),
          ),
      ],
    );
  }
}
