/// A one-topic study sheet as PDF: cited facts, diagram thumbnails and the sources used.
library;

import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../domain/models/bundle.dart';
import '../domain/models/topic.dart';
import '../domain/study/study.dart';
import '../ui/diagrams/export.dart';

/// The built-in PDF fonts only cover Latin-1, so typographic characters become plain ones.
String latin1Safe(String text) => text
    .replaceAll(RegExp('[‘’]'), "'")
    .replaceAll(RegExp('[“”]'), '"')
    .replaceAll(RegExp('[–—]'), '-')
    .replaceAll(RegExp(r'[^\x00-\xFF]'), '?');

/// Builds the sheet. Rendering the thumbnails needs a running Flutter engine.
Future<Uint8List> studySheetPdf(ContentBundle bundle, Topic topic, DateTime date, {String? fontFamily}) async {
  final facts = {
    for (final e in bundle.entries)
      for (final f in e.facts) f.id: f,
  };
  final images = <String, pw.MemoryImage>{};
  for (final id in [
    for (final b in topic.blocks)
      if (b.kind == BlockKind.diagram) ...b.ids,
  ]) {
    final d = bundle.diagrams.firstWhere((d) => d.id == id);
    images[id] = pw.MemoryImage(await renderPng(d, hidden: const {}, step: d.steps.length, fontFamily: fontFamily));
  }
  final used = <String>{
    for (final b in topic.blocks)
      if (b.kind == BlockKind.facts)
        for (final id in b.ids) ...?facts[id]?.citations,
  };
  final document = pw.Document(title: latin1Safe(topic.title), creator: 'ImmunoAtlas $appVersion');
  pw.Widget line(String text, {double size = 10}) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 3),
    child: pw.Text(latin1Safe(text), style: pw.TextStyle(fontSize: size)),
  );
  document.addPage(
    pw.MultiPage(
      maxPages: 20,
      footer: (context) => pw.Text(
        'ImmunoAtlas $appVersion, ${date.toIso8601String().substring(0, 10)}. Draft, written with AI help and not '
        'checked by a person. Educational only, not medical advice. Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 7),
      ),
      build: (context) => [
        line(topic.title, size: 18),
        for (final b in topic.blocks)
          ...switch (b.kind) {
            BlockKind.heading => [pw.SizedBox(height: 6), line(b.text, size: 13)],
            BlockKind.facts => [
              for (final id in b.ids)
                if (facts[id] case final f?) line('- ${f.statement}${f.simplified ? ' (Simplified: ${f.note})' : ''}'),
            ],
            BlockKind.diagram => [
              for (final id in b.ids)
                if (images[id] case final image?)
                  pw.Center(child: pw.Image(image, width: 300, height: 200, fit: pw.BoxFit.contain)),
            ],
            BlockKind.entries => const <pw.Widget>[],
          },
        pw.SizedBox(height: 8),
        line('Sources', size: 13),
        for (final c in bundle.citations)
          if (used.contains(c.key)) line('${c.source}. ${c.locator}. ${c.license}. ${c.url}', size: 8),
      ],
    ),
  );
  return document.save();
}
