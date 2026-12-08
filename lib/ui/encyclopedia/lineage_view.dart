/// The cell lineage as a tree, with a text table that says the same thing.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/graph/lineage_layout.dart';
import '../../domain/models/entry.dart';
import '../theme/components.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Shows only cells that take part in a recorded "derives from" link.
class LineageView extends StatelessWidget {
  const LineageView({super.key, required this.cells, required this.onOpen});

  final List<Entry> cells;
  final ValueChanged<String> onOpen;

  /// Builds the notice, the tree and the table.
  @override
  Widget build(BuildContext context) {
    final byId = {for (final c in cells) c.id: c};
    final parents = {
      for (final c in cells)
        c.id: [
          for (final r in c.relations)
            if (r.type == RelationType.derivesFrom && byId.containsKey(r.target)) r.target,
        ],
    };
    final linked = {
      for (final MapEntry(key: id, value: ps) in parents.entries)
        if (ps.isNotEmpty) ...[id, ...ps],
    };
    final tree = layoutLineage({
      for (final MapEntry(key: id, value: ps) in parents.entries)
        if (linked.contains(id)) id: ps,
    });
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final width = 170.0 * scale, height = 64.0 * scale, gapX = 16.0, gapY = 40.0;
    Offset corner(Placed n) => Offset(n.x * (width + gapX), n.depth * (height + gapY));
    final placed = {for (final n in tree.nodes) n.id: n};
    final columns = tree.nodes.fold(0.0, (m, n) => n.x > m ? n.x : m);
    final rows = tree.nodes.fold(0, (m, n) => n.depth > m ? n.depth : m);
    final t = tokensOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Notice(
          label: 'Simplified',
          text:
              'Only the links our current source states are drawn. Intermediate progenitor stages are left out, '
              'and cells whose origin it does not describe are not shown.',
        ),
        const SizedBox(height: Space.m),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: columns * (width + gapX) + width,
            height: rows * (height + gapY) + height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: _Lines([
                        for (final e in tree.treeEdges)
                          if ((placed[e.parent], placed[e.child]) case (final Placed a, final Placed b))
                            (corner(a) + Offset(width / 2, height), corner(b) + Offset(width / 2, 0)),
                      ], t.textMuted),
                    ),
                  ),
                ),
                for (final n in tree.nodes)
                  Positioned(
                    left: corner(n).dx,
                    top: corner(n).dy,
                    width: width,
                    height: height,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: t.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.large)),
                        padding: const EdgeInsets.all(Space.s),
                      ),
                      onPressed: () => onOpen(n.id),
                      child: Text(byId[n.id]?.title ?? n.id, textAlign: TextAlign.center),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const Heading('The same links as a table'),
        ReadingColumn(
          child: Panel(
            children: [
              Table(
                // Lines between rows only; the card is the outer edge.
                border: TableBorder(horizontalInside: BorderSide(color: t.border)),
                children: [
                  TableRow(
                    children: [
                      for (final column in ['Cell', 'Derives from'])
                        Padding(
                          padding: const EdgeInsets.all(Space.s),
                          child: Text(column, style: Theme.of(context).textTheme.titleMedium),
                        ),
                    ],
                  ),
                  for (final MapEntry(key: id, value: ps) in parents.entries)
                    if (ps.isNotEmpty)
                      TableRow(
                        children: [
                          Padding(padding: const EdgeInsets.all(Space.s), child: Text(byId[id]?.title ?? id)),
                          Padding(
                            padding: const EdgeInsets.all(Space.s),
                            child: Text([for (final p in ps) byId[p]?.title ?? p].join(', ')),
                          ),
                        ],
                      ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Draws the parent-to-child connectors.
class _Lines extends CustomPainter {
  _Lines(this.lines, this.color);

  final List<(Offset, Offset)> lines;
  final Color color;

  /// Draws each link as an elbow.
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final (a, b) in lines) {
      final middle = (a.dy + b.dy) / 2;
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(a.dx, middle)
          ..lineTo(b.dx, middle)
          ..lineTo(b.dx, b.dy),
        paint,
      );
    }
  }

  /// Repaints when the links or colour change.
  @override
  bool shouldRepaint(_Lines old) => old.color != color || old.lines.length != lines.length;
}
