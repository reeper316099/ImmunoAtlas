/// One entry: text, cited facts, relations, ontology quote and review status.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/bundle.dart';
import '../../domain/models/entry.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'sources_panel.dart';

/// The entry page.
class EntryPage extends StatelessWidget {
  const EntryPage({
    super.key,
    required this.entry,
    required this.bundle,
    required this.onOpen,
    required this.onOpenDiagram,
    required this.openLink,
  });

  final Entry entry;
  final ContentBundle bundle;
  final ValueChanged<String> onOpen, onOpenDiagram;
  final Future<bool> Function(String url) openLink;

  /// Builds the page top to bottom.
  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final byId = {for (final e in bundle.entries) e.id: e};
    final citations = {for (final c in bundle.citations) c.key: c};
    final disease = entry.type == EntryType.disorderConcept || entry.tags.contains('disease');
    final term = bundle.ontology.where((t) => t.id == entry.ontologyId).firstOrNull;
    final definition = term?.definition;
    final diagrams = bundle.diagrams.where((d) => d.hotspots.any((h) => h.entryId == entry.id)).toList();
    final relations = <(String, String)>{
      for (final r in entry.relations) (relationName(r.type, incoming: false), r.target),
      for (final other in bundle.entries)
        for (final r in other.relations)
          if (r.target == entry.id) (relationName(r.type, incoming: true), other.id),
    }.toList();

    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.all(Space.xxl),
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Heading(entry.title, large: true),
                  Text(
                    [
                      typeName(entry.type),
                      if (entry.aliases.isNotEmpty) 'also: ${entry.aliases.join(', ')}',
                    ].join(' · '),
                    style: styles.bodySmall,
                  ),
                  const SizedBox(height: Space.s),
                  Text(entry.oneLine.text, style: styles.bodyLarge?.copyWith(fontSize: 18)),
                  const SizedBox(height: Space.s),
                  if (entry.status == EntryStatus.draft)
                    const Notice(
                      label: 'Draft',
                      text: 'Written with AI help from the cited source and not yet checked by a person.',
                    )
                  else
                    Text('Last reviewed ${entry.lastReviewed} by ${entry.reviewedBy}', style: styles.bodySmall),
                  if (disease)
                    const Notice(
                      label: 'Educational only',
                      text: 'This is not medical advice and cannot be used to diagnose or treat anything.',
                    ),
                  const SizedBox(height: Space.s),
                  Text(entry.summary.text, style: styles.bodyLarge),
                  for (final s in entry.sections) ...[Heading(s.heading), Text(s.body.text)],
                  const Heading('Facts and sources'),
                  for (final f in entry.facts)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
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
                                    SelectionContainer.disabled(
                                      child: ActionChip(
                                        label: Text('Source: ${c.locator}'),
                                        onPressed: () => showSources(context, [c], openLink),
                                      ),
                                    ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (relations.isNotEmpty) ...[
                    const Heading('Connections'),
                    Wrap(
                      spacing: Space.s,
                      runSpacing: Space.s,
                      children: [
                        for (final (label, id) in relations)
                          if (byId[id] case final other?)
                            SelectionContainer.disabled(
                              child: ActionChip(label: Text('$label: ${other.title}'), onPressed: () => onOpen(id)),
                            ),
                      ],
                    ),
                  ],
                  if (diagrams.isNotEmpty) ...[
                    const Heading('Diagrams'),
                    Wrap(
                      spacing: Space.s,
                      runSpacing: Space.s,
                      children: [
                        for (final d in diagrams)
                          SelectionContainer.disabled(
                            child: OutlinedButton(onPressed: () => onOpenDiagram(d.id), child: Text(d.title)),
                          ),
                      ],
                    ),
                  ],
                  if (term != null && definition != null) ...[
                    const Heading('Cell Ontology definition (quoted)'),
                    Container(
                      padding: const EdgeInsets.only(left: Space.m),
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: tokensOf(context).secondary, width: 4)),
                      ),
                      child: Text('“$definition”'),
                    ),
                    Text('${term.label}, ${term.id}. Cell Ontology, CC BY 4.0.', style: styles.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
