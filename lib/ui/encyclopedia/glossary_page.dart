/// Every title and alias in alphabetical order.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/glossary.dart';
import '../../domain/models/entry.dart';
import '../../domain/search/tokenizer.dart';
import '../theme/components.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The glossary page.
class GlossaryPage extends StatelessWidget {
  const GlossaryPage({super.key, required this.entries, required this.onOpen});

  final List<Entry> entries;
  final ValueChanged<String> onOpen;

  /// Builds one card per first letter. The list stays lazy, so only visible letters are built.
  @override
  Widget build(BuildContext context) {
    String letter(String term) => fold(term).substring(0, 1).toUpperCase();
    final groups = <String, List<GlossaryTerm>>{};
    for (final t in buildGlossary(entries)) {
      groups.putIfAbsent(letter(t.term), () => []).add(t);
    }
    return ListView(
      padding: const EdgeInsets.all(Space.xxl),
      children: [
        const Heading('Glossary', large: true),
        if (groups.isEmpty)
          const EmptyState(icon: Icons.abc, title: 'No terms yet', text: 'Terms appear here once entries are added.'),
        for (final MapEntry(key: first, value: terms) in groups.entries)
          ReadingColumn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Heading(first),
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (i, t) in terms.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        FocusRing(
                          radius: Radii.medium,
                          child: ListTile(
                            title: Text(t.term),
                            subtitle: Text(t.isAlias ? 'See ${t.entry.title}' : t.entry.oneLine.text),
                            onTap: () => onOpen(t.entry.id),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
