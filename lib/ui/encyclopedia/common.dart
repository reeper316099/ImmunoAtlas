/// Small pieces shared by the encyclopedia screens.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/entry.dart';
import '../theme/theme.dart';

/// Display names for entry types.
String typeName(EntryType type) => switch (type) {
  EntryType.cell => 'Cells',
  EntryType.organ => 'Organs and tissues',
  EntryType.molecule => 'Molecules',
  EntryType.process => 'Processes',
  EntryType.concept => 'Concepts',
  EntryType.disorderConcept => 'Disorder concepts',
};

/// Wording for a relation, from the entry that records it or from its target.
String relationName(RelationType type, {required bool incoming}) => switch (type) {
  RelationType.derivesFrom => incoming ? 'Gives rise to' : 'Derives from',
  RelationType.produces => incoming ? 'Produced by' : 'Produces',
  RelationType.recognizes => incoming ? 'Recognized by' : 'Recognizes',
  RelationType.presentsTo => incoming ? 'Is presented antigen by' : 'Presents antigen to',
  RelationType.activates => incoming ? 'Activated by' : 'Activates',
  RelationType.locatedIn => incoming ? 'Location of' : 'Found in',
  RelationType.partOf => incoming ? 'Includes' : 'Part of',
};

/// The family of a cell, from its tags: a name and a colour. The name is always shown with the colour.
(String, Color)? cellFamily(Entry e, Tokens t) {
  if (e.type != EntryType.cell) return null;
  if (e.tags.contains('granulocyte')) return ('Granulocyte', t.granulocytes);
  if (e.id == 'macrophage' || e.tags.contains('monocyte')) return ('Monocyte or macrophage', t.monocytes);
  if (e.tags.contains('lymphocyte')) return ('Lymphocyte', t.lymphocytes);
  return ('Other', t.otherCells);
}

/// A page title or section heading that screen readers announce as a header.
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.large = false});

  final String text;
  final bool large;

  /// Builds the heading.
  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsets.only(top: large ? 0 : 20, bottom: Space.s),
        child: Text(text, style: large ? styles.headlineMedium : styles.titleLarge),
      ),
    );
  }
}

/// A tinted note box with a bold label, used for draft, simplified and disease notices.
class Notice extends StatelessWidget {
  const Notice({super.key, required this.label, required this.text});

  final String label, text;

  /// Builds the box.
  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      padding: const EdgeInsets.all(Space.m),
      decoration: BoxDecoration(
        color: t.surface2,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(Radii.large),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}

/// A whole-card button for one entry.
class EntryCard extends StatelessWidget {
  const EntryCard({super.key, required this.entry, required this.onOpen, this.subtitle});

  final Entry entry;
  final VoidCallback onOpen;
  final Widget? subtitle;

  /// Builds the card with the family label if the entry is a cell.
  @override
  Widget build(BuildContext context) {
    final family = cellFamily(entry, tokensOf(context));
    final small = Theme.of(context).textTheme.bodySmall;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(entry.title, style: Theme.of(context).textTheme.titleMedium),
              subtitle ?? Text(entry.oneLine.text),
              if (family case (final name, final color))
                Padding(
                  padding: const EdgeInsets.only(top: Space.s),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Flexible(child: Text(name, style: small)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
