// Drives the app's REAL ranking code (lib/engine.dart) over DDXPlus records.
//
// This exists so the 10,000-case numbers in docs/BENCHMARK-10K.md are produced
// by the shipped Dart engine itself, not only by the Python port. The Python
// harness (../benchmark.py) stays as the reproducible/reportable one; this one
// is the cross-check that the port did not flatter the result.
//
//   dart run benchmark/dart/run_engine.dart <release_test_patients> <sample_indices.txt> <rules> <scheme> <out.csv>
//
// rules:  old | warn | singles      (warn = shipped: only combinations stop)
// scheme: full | interview          (full = all 97 binary items answered;
//                                    interview = checklist + up to 5 nextQuestion)
//
// The sample (record indices, 0-based, one per line, in order) is produced by
// ../benchmark.py, so both harnesses score exactly the same records.
import 'dart:io';

import '../../lib/catalog.dart';
import '../../lib/engine.dart' as app;

/// The 16 concern items of the rule the app shipped before the banner change.
const oldConcernIds = [
  'E_14', 'E_39', 'E_43', 'E_45', 'E_63', 'E_65', 'E_66', 'E_75',
  'E_128', 'E_140', 'E_156', 'E_159', 'E_176', 'E_179', 'E_194', 'E_210',
];

/// Rejected variant: these five single findings stop on their own.
const singleStopSignals = [
  'breathing', 'bleeding', 'collapse', 'one-sided', 'speech',
];

List<String> parseCsvLine(String line) {
  final out = <String>[];
  final buf = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        buf.write(ch);
      }
    } else if (ch == '"') {
      inQuotes = true;
    } else if (ch == ',') {
      out.add(buf.toString());
      buf.clear();
    } else {
      buf.write(ch);
    }
  }
  out.add(buf.toString());
  return out;
}

String? stopOf(Map<String, app.Answer> ans, String rules) {
  switch (rules) {
    case 'old':
      for (final id in oldConcernIds) {
        if (ans[id] == app.Answer.yes) return id;
      }
      return null;
    case 'singles':
      final signals = app.dangerSignals(ans);
      for (final s in singleStopSignals) {
        if (signals.contains(s)) return s;
      }
      return app.stopDecision(ans)?.id;
    case 'warn':
    default:
      return app.stopDecision(ans)?.id;
  }
}

void main(List<String> args) {
  if (args.length != 5) {
    stderr.writeln('usage: run_engine.dart <records> <sample_indices> <rules> <scheme> <out>');
    exit(2);
  }
  final recordsPath = args[0];
  final samplePath = args[1];
  final rules = args[2];
  final scheme = args[3];
  final outPath = args[4];

  final binary = [for (final s in symptoms) if (s.binary) s.id];
  final binarySet = binary.toSet();

  // Parse the records file once, keeping only the two fields we need.
  final rows = <List<String>>[];
  final lines = File(recordsPath).readAsLinesSync();
  for (var i = 1; i < lines.length; i++) {
    if (lines[i].isEmpty) continue;
    final f = parseCsvLine(lines[i]);
    if (f.length < 5) continue;
    rows.add([f[3], f[4]]);
  }

  final sample = File(samplePath)
      .readAsLinesSync()
      .where((l) => l.trim().isNotEmpty)
      .map((l) => int.parse(l.trim()))
      .toList();

  final out = StringBuffer()
    ..writeln('case,record_index,true_condition,rank_of_true,stopped,stop_item,'
        'warned,top1,top2,top3,top4,top5');

  var caseNo = 0;
  for (final idx in sample) {
    caseNo++;
    final truth = rows[idx][0];
    final evidences = rows[idx][1];
    final present = <String>{};
    final inner = evidences.trim();
    for (final raw in inner.replaceAll('[', '').replaceAll(']', '').split(',')) {
      final tok = raw.trim().replaceAll("'", '').replaceAll('"', '');
      if (tok.isEmpty) continue;
      present.add(tok.split('_@_').first);
    }

    final ans = <String, app.Answer>{};
    if (scheme == 'full') {
      for (final s in binary) {
        ans[s] = present.contains(s) ? app.Answer.yes : app.Answer.no;
      }
    } else {
      for (final s in binary) {
        if (present.contains(s)) ans[s] = app.Answer.yes;
      }
      for (var step = 0; step < 5; step++) {
        final nxt = app.nextQuestion(ans);
        if (nxt == null || !ans.values.contains(app.Answer.yes)) break;
        ans[nxt] = present.contains(nxt) ? app.Answer.yes : app.Answer.no;
        if (stopOf(ans, rules) != null) break;
      }
    }

    final stop = stopOf(ans, rules);
    final order = stop == null
        ? app.ranking(ans).map((m) => m.condition.upstreamName).toList()
        : <String>[];
    final rank = order.indexOf(truth) + 1; // 0 when absent
    final top = [...order.take(5)];
    while (top.length < 5) {
      top.add('');
    }
    out.writeln('$caseNo,$idx,"$truth",$rank,${stop == null ? 0 : 1},'
        '"${stop ?? ''}",${app.hasDangerSignal(ans) ? 1 : 0},'
        '${top.map((t) => '"$t"').join(',')}');
    if (caseNo % 1000 == 0) stderr.writeln('$caseNo');
  }
  File(outPath).writeAsStringSync(out.toString());
  stdout.writeln('wrote $outPath ($caseNo cases)');
}
