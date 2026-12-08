/// The list of diagrams with small previews.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/diagram.dart';
import '../encyclopedia/common.dart';
import '../theme/components.dart';
import '../theme/theme.dart';
import 'painter.dart';

/// The gallery.
class DiagramGalleryPage extends StatelessWidget {
  const DiagramGalleryPage({super.key, required this.diagrams, required this.onOpen});

  final List<Diagram> diagrams;
  final ValueChanged<String> onOpen;

  /// Builds one card per diagram.
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(Space.xxl),
    children: [
      const Heading('Diagrams', large: true),
      if (diagrams.isEmpty)
        const EmptyState(
          icon: Icons.schema_outlined,
          title: 'No diagrams yet',
          text: 'Diagrams appear here once added.',
        ),
      Wrap(
        spacing: Space.m,
        runSpacing: Space.m,
        children: [
          for (final d in diagrams)
            SizedBox(
              width: 380,
              child: LiftCard(
                onTap: () => onOpen(d.id),
                child: Padding(
                  padding: const EdgeInsets.all(Space.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: AspectRatio(
                          aspectRatio: d.width / d.height,
                          child: CustomPaint(
                            painter: DiagramPainter(
                              diagram: d,
                              tokens: tokensOf(context),
                              hidden: const {},
                              progress: d.steps.length.toDouble(),
                              textScaler: TextScaler.noScaling,
                              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.s),
                      Text(d.title, style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}
