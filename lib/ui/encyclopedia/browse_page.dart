/// Browse entries by type and tag, as cards or a list, or see where cells come from.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/entry.dart';
import 'common.dart';
import 'lineage_view.dart';
import '../theme/theme.dart';

/// Filter choices kept while the user moves around.
class BrowseFilters {
  EntryType type = EntryType.cell;
  String? tag;
  bool grid = true;
  bool lineage = false;
}

/// The encyclopedia front page.
class BrowsePage extends StatefulWidget {
  const BrowsePage({
    super.key,
    required this.entries,
    required this.filters,
    required this.onOpen,
    required this.onGlossary,
  });

  final List<Entry> entries;
  final BrowseFilters filters;
  final ValueChanged<String> onOpen;
  final VoidCallback onGlossary;

  /// Creates the page state.
  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

/// Rebuilds when a filter changes.
class _BrowsePageState extends State<BrowsePage> {
  /// A selectable chip.
  Widget _chip(String label, bool selected, VoidCallback onPick) =>
      ChoiceChip(label: Text(label), selected: selected, showCheckmark: false, onSelected: (_) => setState(onPick));

  /// Builds filters and results.
  @override
  Widget build(BuildContext context) {
    final f = widget.filters;
    final ofType = widget.entries.where((e) => e.type == f.type).toList()..sort((a, b) => a.title.compareTo(b.title));
    final tags = {for (final e in ofType) ...e.tags}.toList()..sort();
    final shown = ofType.where((e) => f.tag == null || e.tags.contains(f.tag)).toList();
    final lineage = f.lineage && f.type == EntryType.cell;
    return ListView(
      padding: const EdgeInsets.all(Space.xxl),
      children: [
        const Heading('Encyclopedia', large: true),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final t in EntryType.values)
              _chip(typeName(t), f.type == t, () {
                f.type = t;
                f.tag = null;
              }),
          ],
        ),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton(onPressed: widget.onGlossary, child: const Text('Glossary')),
            OutlinedButton(
              onPressed: () => setState(() => f.grid = !f.grid),
              child: Text(f.grid ? 'Show as list' : 'Show as grid'),
            ),
            if (f.type == EntryType.cell)
              OutlinedButton(
                onPressed: () => setState(() => f.lineage = !f.lineage),
                child: Text(f.lineage ? 'Hide lineage' : 'Show lineage'),
              ),
          ],
        ),
        if (!lineage && tags.isNotEmpty) ...[
          const SizedBox(height: Space.s),
          Wrap(
            spacing: Space.s,
            runSpacing: Space.s,
            children: [
              _chip('All tags', f.tag == null, () => f.tag = null),
              for (final tag in tags) _chip(tag, f.tag == tag, () => f.tag = tag),
            ],
          ),
        ],
        const SizedBox(height: Space.l),
        if (lineage)
          LineageView(cells: ofType, onOpen: widget.onOpen)
        else if (shown.isEmpty)
          const Text('No entries in this category yet.')
        else ...[
          Text('${shown.length} ${shown.length == 1 ? 'entry' : 'entries'}'),
          const SizedBox(height: Space.s),
          if (f.grid)
            LayoutBuilder(
              builder: (context, box) {
                final columns = (box.maxWidth / 300).floor().clamp(1, 4);
                final width = (box.maxWidth - (columns - 1) * 8) / columns;
                return Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final e in shown)
                      SizedBox(
                        width: width,
                        child: EntryCard(entry: e, onOpen: () => widget.onOpen(e.id)),
                      ),
                  ],
                );
              },
            )
          else
            for (final e in shown)
              ListTile(title: Text(e.title), subtitle: Text(e.oneLine.text), onTap: () => widget.onOpen(e.id)),
        ],
      ],
    );
  }
}
