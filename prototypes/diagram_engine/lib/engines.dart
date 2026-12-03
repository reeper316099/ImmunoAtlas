// Throwaway Phase 1 prototypes: (a) SVG plus hotspot overlay, (b) JSON scene drawn by CustomPainter.
import 'dart:convert';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:xml/xml.dart';

const Size sceneSize = Size(800, 420);

/// A clickable region shared by both engines.
typedef Hotspot = ({String id, String label, Rect rect});

/// Turns a four-number JSON list into a Rect.
Rect _rect(Object? v) {
  final n = (v as List<Object?>).cast<num>();
  return Rect.fromLTWH(n[0].toDouble(), n[1].toDouble(), n[2].toDouble(), n[3].toDouble());
}

/// Reads the hotspot file.
List<Hotspot> parseHotspots(String source) {
  final root = jsonDecode(source) as Map<String, Object?>;
  return [
    for (final h in (root['hotspots'] as List<Object?>).cast<Map<String, Object?>>())
      (id: h['id'] as String, label: h['label'] as String, rect: _rect(h['rect'])),
  ];
}

/// Engine (a): hides groups by id by editing the XML before it is rendered.
String filterSvg(String svg, {required int step, required bool labels}) {
  final doc = XmlDocument.parse(svg);
  for (final g in doc.findAllElements('g').toList()) {
    final id = g.getAttribute('id') ?? '';
    final hiddenStep = id.startsWith('step') && int.parse(id.substring(4)) > step;
    if (hiddenStep || (id == 'labels' && !labels)) g.remove();
  }
  return doc.toXmlString();
}

/// Engine (b): paints each element, fading in the ones belonging to the current step.
class ScenePainter extends CustomPainter {
  ScenePainter(this.elements, {required this.progress, required this.labels, required this.textScaler});

  final List<Map<String, Object?>> elements;
  final double progress; // 0..3, fractional while animating
  final bool labels;
  final TextScaler textScaler;

  /// Converts "#RRGGBB" to an opaque color with the given alpha.
  Color _color(Object? hex, double alpha) =>
      Color(0xFF000000 | int.parse((hex as String).substring(1), radix: 16)).withValues(alpha: alpha);

  /// Converts a two-number JSON list into a point.
  Offset _point(Object? v) {
    final n = (v as List<Object?>).cast<num>();
    return Offset(n[0].toDouble(), n[1].toDouble());
  }

  /// Draws the visible elements in file order.
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / sceneSize.width);
    for (final e in elements) {
      if (e['layer'] == 'labels' && !labels) continue;
      final step = e['step'] as int;
      final alpha = step == 0 ? 1.0 : (progress - step + 1).clamp(0.0, 1.0);
      if (alpha == 0) continue;
      if (e['kind'] == 'text') {
        final painter = TextPainter(
          text: TextSpan(
            text: e['text'] as String,
            style: TextStyle(fontFamily: 'Arial', fontSize: 18, color: _color('#111827', alpha)),
          ),
          textDirection: TextDirection.ltr,
          textScaler: textScaler,
        )..layout();
        painter.paint(canvas, _point(e['center']) - Offset(painter.width / 2, painter.height / 2));
        painter.dispose();
        continue;
      }
      final path = Path();
      switch (e['kind']) {
        case 'rrect':
          path.addRRect(RRect.fromRectAndRadius(_rect(e['rect']), Radius.circular((e['radius'] as num).toDouble())));
        case 'circle':
          path.addOval(Rect.fromCircle(center: _point(e['center']), radius: (e['radius'] as num).toDouble()));
        default:
          path.addPolygon([for (final p in e['d'] as List<Object?>) _point(p)], true);
      }
      canvas.drawPath(path, Paint()..color = _color(e['fill'], alpha));
      if (e['stroke'] != null) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = _color(e['stroke'], alpha),
        );
      }
    }
  }

  /// Repaints only when something visible changed.
  @override
  bool shouldRepaint(ScenePainter old) =>
      old.progress != progress || old.labels != labels || old.textScaler != textScaler;
}

/// Lays focusable, labelled hotspots over either engine's artwork.
class DiagramView extends StatelessWidget {
  const DiagramView({super.key, required this.art, required this.hotspots, required this.onSelect});

  final Widget art;
  final List<Hotspot> hotspots;
  final ValueChanged<String> onSelect;

  /// Stacks the art and the hotspot buttons in scene coordinates.
  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox.fromSize(
      size: sceneSize,
      child: Stack(
        children: [
          Positioned.fill(child: art),
          for (final h in hotspots)
            Positioned.fromRect(
              rect: h.rect,
              child: Semantics(
                button: true,
                label: h.label,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(key: ValueKey(h.id), onTap: () => onSelect(h.id), focusColor: const Color(0x55F43F5E)),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Builds the artwork for engine (a).
Widget svgArt(String svg, {required int step, required bool labels}) => SvgPicture.string(
  filterSvg(svg, step: step, labels: labels),
  width: sceneSize.width,
  height: sceneSize.height,
);
