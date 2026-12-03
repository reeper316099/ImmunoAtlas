/// Draws the diagram description format. The look is defined in docs/DIAGRAM-STYLE.md.
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/diagram.dart';
import '../theme/theme.dart';

/// Turns a colour role into a colour for the current theme.
Color roleColor(ColorRole role, Tokens t) {
  final dark = t.bg.computeLuminance() < 0.2;
  return switch (role) {
    ColorRole.surface => t.surface,
    ColorRole.primary => t.primary,
    ColorRole.primarySoft => dark ? const Color(0xFF262A5E) : const Color(0xFFE0E7FF),
    ColorRole.secondary => t.secondary,
    ColorRole.secondarySoft => dark ? const Color(0xFF10403C) : const Color(0xFFCCFBF1),
    ColorRole.accent => t.accent,
    ColorRole.accentSoft => t.accentFill,
    ColorRole.ink => t.text,
    ColorRole.muted => t.textMuted,
  };
}

/// An element's bounds as a Rect.
Rect rectOf(DiagramElement e) {
  final (left, top, width, height) = boundsOf(e);
  return Rect.fromLTWH(left, top, width, height);
}

/// Lays out a label in its box at the user's text size, shrinking only as far as needed to fit.
({TextPainter painter, double scale}) fitLabel(DiagramElement e, Color color, TextScaler scaler, String? family) {
  final box = rectOf(e);
  var size = scaler.scale(e.size ?? 18);
  final wanted = size;
  while (true) {
    final painter = TextPainter(
      text: TextSpan(
        text: e.text,
        style: TextStyle(fontSize: size, color: color, fontFamily: family, height: 1.2),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: box.width, maxWidth: box.width);
    final broken = painter.computeLineMetrics().any((line) => line.width > box.width + 0.5);
    if ((painter.height <= box.height && !broken) || size <= 8) return (painter: painter, scale: size / wanted);
    painter.dispose();
    size -= 0.5;
  }
}

/// Paints the visible layers up to [progress] steps, fading in the step being reached.
class DiagramPainter extends CustomPainter {
  DiagramPainter({
    required this.diagram,
    required this.tokens,
    required this.hidden,
    required this.progress,
    required this.textScaler,
    this.fontFamily,
    this.highlight = const {},
  });

  final Diagram diagram;
  final Tokens tokens;
  final Set<String> hidden;
  final double progress;
  final TextScaler textScaler;
  final String? fontFamily;

  /// Elements to ring, for hover, focus, selection and walkthrough steps.
  final Set<String> highlight;

  /// Draws elements in file order, scaled from diagram units to the canvas.
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / diagram.width);
    for (final e in diagram.elements) {
      if (hidden.contains(e.layer)) continue;
      final alpha = e.step == 0 ? 1.0 : (progress - e.step + 1).clamp(0.0, 1.0);
      if (alpha == 0) continue;
      _draw(canvas, e, alpha);
    }
    for (final e in diagram.elements) {
      if (!highlight.contains(e.id)) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rectOf(e).inflate(6), const Radius.circular(12)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = tokens.accent,
      );
    }
  }

  /// Draws one element.
  void _draw(Canvas canvas, DiagramElement e, double alpha) {
    Paint paintFor(ColorRole role, {double? stroke}) {
      final color = roleColor(role, tokens);
      return Paint()
        ..color = color.withValues(alpha: color.a * alpha)
        ..style = stroke == null ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = stroke ?? 0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }

    final p = e.points;
    final fill = e.fill, stroke = e.stroke;
    if (e.kind == ShapeKind.text) {
      final color = roleColor(fill ?? ColorRole.ink, tokens);
      final label = fitLabel(e, color.withValues(alpha: alpha), textScaler, fontFamily).painter;
      label.paint(canvas, Offset(p[0] - label.width / 2, p[1] - label.height / 2));
      label.dispose();
      return;
    }
    if (e.kind == ShapeKind.arrow) {
      final from = Offset(p[0], p[1]), to = Offset(p[2], p[3]);
      final angle = (to - from).direction;
      final line = paintFor(stroke ?? ColorRole.muted, stroke: 3);
      Offset barb(double turn) => to - Offset(cos(angle + turn), sin(angle + turn)) * 12;
      canvas
        ..drawLine(from, to, line)
        ..drawLine(to, barb(0.5), line)
        ..drawLine(to, barb(-0.5), line);
      return;
    }
    final path = ui.Path();
    switch (e.kind) {
      case ShapeKind.rrect:
        path.addRRect(RRect.fromRectAndRadius(rectOf(e), Radius.circular(p[4])));
      case ShapeKind.circle:
        path.addOval(rectOf(e));
      case ShapeKind.polygon:
        path.addPolygon([for (var i = 0; i < p.length; i += 2) Offset(p[i], p[i + 1])], true);
      case ShapeKind.arrow || ShapeKind.text:
        break;
    }
    if (fill != null) canvas.drawPath(path, paintFor(fill));
    if (stroke != null) canvas.drawPath(path, paintFor(stroke, stroke: 3));
  }

  /// Repaints when anything visible changes.
  @override
  bool shouldRepaint(DiagramPainter old) =>
      old.diagram != diagram ||
      old.tokens != tokens ||
      old.progress != progress ||
      old.highlight.length != highlight.length ||
      !old.highlight.containsAll(highlight) ||
      old.textScaler != textScaler ||
      !old.hidden.containsAll(hidden) ||
      !hidden.containsAll(old.hidden);
}
