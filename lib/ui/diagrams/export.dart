/// Renders a diagram to PNG with its title and "Simplified" note, so the caveat travels with the image.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/diagram.dart';
import '../theme/theme.dart';
import 'painter.dart';

/// Always uses the light theme and normal text size, at twice the diagram's size.
Future<Uint8List> renderPng(Diagram d, {required Set<String> hidden, required int step, String? fontFamily}) async {
  const scale = 2.0, margin = 24.0;
  TextPainter text(String value, double size, FontWeight weight) => TextPainter(
    text: TextSpan(
      text: value,
      style: TextStyle(fontSize: size, fontWeight: weight, color: Tokens.light.text, fontFamily: fontFamily),
    ),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: d.width - 2 * margin);

  final title = text(d.title, 26, FontWeight.bold);
  final note = text('Simplified: ${d.simplified}  (ImmunoAtlas, schematic, not to scale)', 15, FontWeight.normal);
  final top = margin + title.height + 8;
  final height = top + d.height + 8 + note.height + margin;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(scale)
    ..drawRect(Rect.fromLTWH(0, 0, d.width, height), Paint()..color = Tokens.light.surface);
  title.paint(canvas, const Offset(margin, margin));
  canvas
    ..save()
    ..translate(0, top);
  DiagramPainter(
    diagram: d,
    tokens: Tokens.light,
    hidden: hidden,
    progress: step.toDouble(),
    textScaler: TextScaler.noScaling,
    fontFamily: fontFamily,
  ).paint(canvas, Size(d.width, d.height));
  canvas.restore();
  note.paint(canvas, Offset(margin, top + d.height + 8));

  final picture = recorder.endRecording();
  final image = await picture.toImage((d.width * scale).round(), (height * scale).round());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  title.dispose();
  note.dispose();
  if (data == null) throw StateError('could not encode the image');
  return data.buffer.asUint8List();
}
