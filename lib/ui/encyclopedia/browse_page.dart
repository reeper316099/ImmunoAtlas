/// Browse entries by type and tag, as cards or a list, or see where cells come from.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/entry.dart';
import 'common.dart';
import 'lineage_view.dart';
import '../theme/components.dart';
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
        // Align keeps the tray only as wide as its chips.
        Align(
          alignment: Alignment.centerLeft,
          child: Segmented(
            children: [
              for (final t in EntryType.values)
                _chip(typeName(t), f.type == t, () {
                  f.type = t;
                  f.tag = null;
                }),
            ],
          ),
        ),
        const SizedBox(height: Space.s),
        // The count on the left and the view actions on the right.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.m,
            runSpacing: Space.s,
            children: [
              Text(
                lineage || shown.isEmpty ? '' : '${shown.length} ${shown.length == 1 ? 'entry' : 'entries'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  TextButton.icon(
                    onPressed: widget.onGlossary,
                    icon: const Icon(Icons.translate, size: 18),
                    label: const Text('Glossary'),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => f.grid = !f.grid),
                    icon: Icon(f.grid ? Icons.view_list_outlined : Icons.grid_view, size: 18),
                    label: Text(f.grid ? 'Show as list' : 'Show as grid'),
                  ),
                  if (f.type == EntryType.cell)
                    TextButton.icon(
                      onPressed: () => setState(() => f.lineage = !f.lineage),
                      icon: const Icon(Icons.account_tree_outlined, size: 18),
                      label: Text(f.lineage ? 'Hide lineage' : 'Show lineage'),
                    ),
                ],
              ),
            ],
          ),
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
        const SizedBox(height: Space.s),
        if (lineage)
          LineageView(cells: ofType, onOpen: widget.onOpen)
        else if (shown.isEmpty)
          const EmptyState(
            icon: Icons.menu_book_outlined,
            title: 'Nothing here yet',
            text: 'No entries in this category yet.',
          )
        else if (f.grid)
          LayoutBuilder(
            builder: (context, box) {
              final columns = (box.maxWidth / 300).floor().clamp(1, 4);
              // Row by row, so cards in a row share one height.
              return Column(
                children: [
                  for (var start = 0; start < shown.length; start += columns)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.s),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = start; i < start + columns; i++) ...[
                              if (i > start) const SizedBox(width: Space.s),
                              Expanded(
                                child: i < shown.length
                                    ? EntryCard(entry: shown[i], onOpen: () => widget.onOpen(shown[i].id))
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          )
        else
          for (final e in shown)
            FocusRing(
              radius: Radii.medium,
              child: ListTile(title: Text(e.title), subtitle: Text(e.oneLine.text), onTap: () => widget.onOpen(e.id)),
            ),
      ],
    );
  }
}
