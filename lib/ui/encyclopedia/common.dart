/// Small pieces shared by the encyclopedia screens.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/entry.dart';
import '../theme/components.dart';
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
        padding: EdgeInsets.only(top: large ? 0 : Space.xl, bottom: Space.s),
        child: Text(text, style: large ? styles.headlineMedium : styles.titleLarge),
      ),
    );
  }
}

/// The icon and tone for a notice label.
(IconData, Color) noticeStyle(String label, Tokens t) => switch (label) {
  'Draft' || 'Review status' => (Icons.edit_note, t.warning),
  'Limitations' => (Icons.warning_amber, t.warning),
  'Sources differ' => (Icons.call_split, t.danger),
  'Educational only' || 'Educational use' => (Icons.health_and_safety_outlined, t.secondary),
  'Offline' => (Icons.cloud_off, t.secondary),
  'Correct' => (Icons.check_circle_outline, t.success),
  _ when label.endsWith(' correct') => (Icons.cancel_outlined, t.danger),
  _ => (Icons.info_outline, t.primary),
};

/// A tinted note box with an icon and a bold label, used for draft, simplified and disease notices.
class Notice extends StatelessWidget {
  const Notice({super.key, required this.label, required this.text});

  final String label, text;

  /// Builds the box.
  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final (icon, tone) = noticeStyle(label, t);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      padding: const EdgeInsets.all(Space.m),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(Radii.medium)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: tone),
          const SizedBox(width: Space.s),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: TextStyle(fontWeight: FontWeight.bold, color: tone),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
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
    return LiftCard(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(entry.title, style: Theme.of(context).textTheme.titleMedium),
            subtitle ?? Text(entry.oneLine.text),
            if (family case (final name, final color))
              Padding(
                padding: const EdgeInsets.only(top: Space.s),
                child: DotBadge(color: color, label: name),
              ),
          ],
        ),
      ),
    );
  }
}
