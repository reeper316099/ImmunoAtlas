/// The topic list and one topic page.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/bundle.dart';
import '../../domain/models/entry.dart';
import '../../domain/models/topic.dart';
import '../diagrams/painter.dart';
import '../encyclopedia/common.dart';
import '../encyclopedia/sources_panel.dart';
import '../theme/theme.dart';

/// All topics in reading order.
class TopicListPage extends StatelessWidget {
  const TopicListPage({super.key, required this.topics, required this.onOpen});

  final List<Topic> topics;
  final ValueChanged<String> onOpen;

  /// Builds one row per topic.
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(Space.xxl),
    children: [
      const Heading('Topics', large: true),
      for (final t in topics)
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(title: Text(t.title), onTap: () => onOpen(t.id)),
        ),
    ],
  );
}

/// Facts, diagrams and links in the order the content file gives.
class TopicPage extends StatelessWidget {
  const TopicPage({
    super.key,
    required this.topic,
    required this.bundle,
    required this.onOpen,
    required this.onOpenDiagram,
    required this.openLink,
  });

  final Topic topic;
  final ContentBundle bundle;
  final ValueChanged<String> onOpen, onOpenDiagram;
  final Future<bool> Function(String url) openLink;

  /// Builds the page; not lazy, so keyboard focus reaches everything.
  @override
  Widget build(BuildContext context) {
    final facts = {
      for (final e in bundle.entries)
        for (final f in e.facts) f.id: (e, f),
    };
    final entries = {for (final e in bundle.entries) e.id: e};
    final diagrams = {for (final d in bundle.diagrams) d.id: d};
    final citations = {for (final c in bundle.citations) c.key: c};
    // The standing banner appears if any fact or link on the page is about disease.
    final disease = topic.blocks.any(
      (b) => b.ids.any((id) {
        final e = facts[id]?.$1 ?? entries[id];
        return e != null && (e.type == EntryType.disorderConcept || e.tags.contains('disease'));
      }),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.xxl),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading(topic.title, large: true),
              const Notice(
                label: 'Draft',
                text: 'Written with AI help from the cited source and not yet checked by a person.',
              ),
              if (disease)
                const Notice(
                  label: 'Educational only',
                  text: 'This is not medical advice and cannot be used to diagnose or treat anything.',
                ),
              for (final b in topic.blocks)
                ...switch (b.kind) {
                  BlockKind.heading => [Heading(b.text)],
                  BlockKind.facts => [
                    for (final id in b.ids)
                      if (facts[id] case (_, final f)?)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(f.statement),
                              if (f.simplified) Notice(label: 'Simplified', text: f.note ?? ''),
                              if (f.differs case final differs?) Notice(label: 'Sources differ', text: differs),
                              Wrap(
                                spacing: 6,
                                children: [
                                  for (final key in f.citations)
                                    if (citations[key] case final c?)
                                      TextButton(
                                        onPressed: () => showSources(context, [c], openLink),
                                        child: Text('Source: ${c.locator}'),
                                      ),
                                ],
                              ),
                            ],
                          ),
                        ),
                  ],
                  BlockKind.diagram => [
                    for (final id in b.ids)
                      if (diagrams[id] case final d?)
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => onOpenDiagram(d.id),
                            child: Padding(
                              padding: const EdgeInsets.all(Space.m),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    label: d.description,
                                    image: true,
                                    child: AspectRatio(
                                      aspectRatio: d.width / d.height,
                                      child: CustomPaint(
                                        painter: DiagramPainter(
                                          diagram: d,
                                          tokens: tokensOf(context),
                                          hidden: const {},
                                          progress: d.steps.length.toDouble(),
                                          textScaler: MediaQuery.textScalerOf(context),
                                          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: Space.s),
                                  Text('Open diagram: ${d.title}'),
                                  Notice(label: 'Simplified', text: d.simplified),
                                ],
                              ),
                            ),
                          ),
                        ),
                  ],
                  BlockKind.entries => [
                    const Heading('Related entries'),
                    Wrap(
                      spacing: Space.s,
                      runSpacing: Space.s,
                      children: [
                        for (final id in b.ids)
                          if (entries[id] case final e?) ActionChip(label: Text(e.title), onPressed: () => onOpen(id)),
                      ],
                    ),
                  ],
                },
            ],
          ),
        ),
      ),
    );
  }
}
