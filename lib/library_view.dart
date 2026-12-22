// The condition library: MedlinePlus health topics in Arabic, searchable.
//
// This is deliberately a separate screen with its own title and its own visual
// language from the checker, so a library page cannot be mistaken for a triage
// result. Every topic page shows its English source link and says the Arabic is
// machine-assisted and not yet reviewed by a medical reviewer.

import 'package:flutter/material.dart';

import 'catalog.dart';
import 'library_data.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.ar});
  final bool ar;
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late bool _ar = widget.ar;
  final _search = TextEditingController();

  String tr(String en, String ar) => _ar ? ar : en;

  List<LibraryTopic> get _matches {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return libraryTopics;
    return [
      for (final t in libraryTopics)
        if (t.title.ar.toLowerCase().contains(q) ||
            t.title.en.toLowerCase().contains(q))
          t,
    ];
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: _ar ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Condition library', 'مكتبة الأمراض'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        actions: [
          TextButton(
            key: const Key('library-language'),
            onPressed: () => setState(() => _ar = !_ar),
            child: Text(tr('عربي', 'English')),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: TextField(
                    key: const Key('library-search'),
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: tr(
                        'Search the library',
                        'دوّر في المكتبة',
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                  child: Text(
                    tr(
                      'Topics summarised from MedlinePlus (U.S. National Library of Medicine). This is reference material, not a diagnosis and not advice for your own case.',
                      'موضوعات ملخّصة من MedlinePlus (المكتبة الوطنية للطب في أمريكا). دي مادة مرجعية، مش تشخيص ومش نصيحة لحالتك إنت.',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Color(0xff5b6b68),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: _matches.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final t = _matches[i];
                      return ListTile(
                        key: Key('library-topic-${t.id}'),
                        title: Text(
                          t.title.of(_ar),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          t.title.of(!_ar),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 18),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LibraryTopicScreen(topic: t, ar: _ar),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class LibraryTopicScreen extends StatelessWidget {
  const LibraryTopicScreen({
    super.key,
    required this.topic,
    required this.ar,
  });
  final LibraryTopic topic;
  final bool ar;

  String tr(String en, String ar) => this.ar ? ar : en;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          topic.title.of(ar),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xffeef4f2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    tr(
                      'Library reference. Not a diagnosis, and not advice for your own case. If something is urgent, contact emergency services.',
                      'مادة مرجعية من المكتبة. مش تشخيص، ومش نصيحة لحالتك إنت. لو فيه حاجة عاجلة، اتصل بالإسعاف.',
                    ),
                    style: const TextStyle(fontSize: 12.5, height: 1.5),
                  ),
                ),
                const SizedBox(height: 14),
                for (final s in topic.sections) ...[
                  Text(
                    s.heading.of(ar),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final p in s.paras)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        p.of(ar),
                        style: const TextStyle(height: 1.65),
                      ),
                    ),
                  for (final b in s.bullets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• ${b.of(ar)}',
                        style: const TextStyle(height: 1.6),
                      ),
                    ),
                  const SizedBox(height: 14),
                ],
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  tr('Source', 'المصدر'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  'MedlinePlus, U.S. National Library of Medicine — ${topic.url}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xff5b6b68),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  topic.reviewed
                      ? tr(
                          'Arabic reviewed by a native medical reviewer.',
                          'الترجمة العربية مراجَعة من مراجع طبي.',
                        )
                      : tr(
                          'Arabic translation is machine-assisted and checked against the English section by section, but has not been reviewed by a native medical reviewer yet.',
                          'الترجمة العربية بمساعدة الآلة ومراجَعة قسم بقسم مقابل الإنجليزي، لكنها لسه ما اتراجعتش من مراجع طبي.',
                        ),
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: Color(0xff8e261d),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
