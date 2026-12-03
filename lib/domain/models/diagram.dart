/// The diagram description format drawn by CustomPainter. It has no way to express images, links or scripts.
library;

import 'reader.dart';

enum ShapeKind { rrect, circle, polygon, arrow, text }

/// Colour roles resolved by the theme, so diagrams follow light and dark mode.
enum ColorRole { surface, primary, primarySoft, secondary, secondarySoft, accent, accentSoft, ink, muted }

/// One drawable shape.
class DiagramElement {
  const DiagramElement({
    required this.id,
    required this.kind,
    required this.layer,
    required this.step,
    required this.points,
    this.size,
    this.text,
    this.fill,
    this.stroke,
  });

  final String id, layer;
  final ShapeKind kind;

  /// First step at which the element is visible; 0 means always.
  final int step;

  /// rrect: [x, y, w, h, radius]. circle: [cx, cy, r]. polygon: x,y pairs. arrow: [x1, y1, x2, y2].
  /// text: [cx, cy, w, h], the box the label is centred in and wraps to.
  final List<double> points;
  final double? size;
  final String? text;
  final ColorRole? fill, stroke;

  /// Parses a shape and checks that it has the numbers its kind needs.
  factory DiagramElement.read(Reader r) {
    final kind = r.oneOf('kind', ShapeKind.values);
    final raw = r.list('points');
    final points = [
      for (final n in raw)
        if (n is num) n.toDouble() else throw ContentFormatException('${r.where}.points: expected numbers'),
    ];
    final ok = switch (kind) {
      ShapeKind.rrect => points.length == 5,
      ShapeKind.circle => points.length == 3,
      ShapeKind.polygon => points.length >= 6 && points.length.isEven,
      ShapeKind.arrow => points.length == 4,
      ShapeKind.text => points.length == 4,
    };
    if (!ok) throw ContentFormatException('${r.where}.points: wrong count for ${kind.name}');
    return DiagramElement(
      id: r.string('id'),
      kind: kind,
      layer: r.string('layer'),
      step: r.integer('step'),
      points: points,
      text: kind == ShapeKind.text ? r.string('text') : null,
      size: kind == ShapeKind.text ? r.integer('size').toDouble() : null,
      fill: r.raw('fill') == null ? null : r.oneOf('fill', ColorRole.values),
      stroke: r.raw('stroke') == null ? null : r.oneOf('stroke', ColorRole.values),
    );
  }
}

/// The rectangle an element covers, as (left, top, width, height).
(double, double, double, double) boundsOf(DiagramElement e) {
  final p = e.points;
  switch (e.kind) {
    case ShapeKind.rrect:
      return (p[0], p[1], p[2], p[3]);
    case ShapeKind.circle:
      return (p[0] - p[2], p[1] - p[2], 2 * p[2], 2 * p[2]);
    case ShapeKind.text:
      return (p[0] - p[2] / 2, p[1] - p[3] / 2, p[2], p[3]);
    case ShapeKind.polygon || ShapeKind.arrow:
      var left = p[0], right = p[0], top = p[1], bottom = p[1];
      for (var i = 0; i < p.length; i += 2) {
        left = p[i] < left ? p[i] : left;
        right = p[i] > right ? p[i] : right;
        top = p[i + 1] < top ? p[i + 1] : top;
        bottom = p[i + 1] > bottom ? p[i + 1] : bottom;
      }
      return (left, top, right - left, bottom - top);
  }
}

/// A clickable, focusable region that opens an entry.
class Hotspot {
  const Hotspot({required this.elementId, required this.entryId, required this.label});

  final String elementId, entryId, label;

  /// Parses one hotspot.
  factory Hotspot.read(Reader r) =>
      Hotspot(elementId: r.string('elementId'), entryId: r.string('entryId'), label: r.string('label'));
}

/// A whole diagram with its text alternative.
class Diagram {
  const Diagram({
    required this.id,
    required this.title,
    required this.description,
    required this.descriptionFactIds,
    required this.simplified,
    required this.width,
    required this.height,
    required this.legend,
    required this.layers,
    required this.steps,
    required this.elements,
    required this.hotspots,
  });

  final String id, title, description, simplified;
  final List<String> descriptionFactIds, legend, layers, steps;
  final double width, height;
  final List<DiagramElement> elements;
  final List<Hotspot> hotspots;

  /// Parses one diagram file.
  factory Diagram.read(Reader r) {
    final size = r.numbers('size', 2);
    return Diagram(
      id: r.string('id'),
      title: r.string('title'),
      description: r.string('description'),
      descriptionFactIds: r.strings('descriptionFactIds'),
      simplified: r.string('simplified'),
      width: size[0],
      height: size[1],
      legend: r.strings('legend'),
      layers: r.strings('layers'),
      steps: r.strings('steps'),
      elements: r.objects('elements', DiagramElement.read),
      hotspots: r.objects('hotspots', Hotspot.read),
    );
  }
}
