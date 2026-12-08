/// Every title and alias in alphabetical order.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/glossary.dart';
import '../../domain/models/entry.dart';
import '../../domain/search/tokenizer.dart';
import 'common.dart';
import '../theme/theme.dart';

/// The glossary page.
class GlossaryPage extends StatelessWidget {
  const GlossaryPage({super.key, required this.entries, required this.onOpen});

  final List<Entry> entries;
  final ValueChanged<String> onOpen;

  /// Builds the list with a heading for each first letter.
  @override
  Widget build(BuildContext context) {
    final terms = buildGlossary(entries);
    String letter(String term) => fold(term).substring(0, 1).toUpperCase();
    return ListView(
      padding: const EdgeInsets.all(Space.xxl),
      children: [
        const Heading('Glossary', large: true),
        if (terms.isEmpty) const Text('No terms yet.'),
        for (final (i, t) in terms.indexed) ...[
          if (i == 0 || letter(terms[i - 1].term) != letter(t.term)) Heading(letter(t.term)),
          ListTile(
            title: Text(t.term),
            subtitle: Text(t.isAlias ? 'See ${t.entry.title}' : t.entry.oneLine.text),
            onTap: () => onOpen(t.entry.id),
          ),
        ],
      ],
    );
  }
}
