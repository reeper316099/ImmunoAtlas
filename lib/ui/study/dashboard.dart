/// Progress from saved flashcard reviews.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/progress/progress.dart';
import '../../domain/study/study.dart';
import '../encyclopedia/common.dart';
import '../theme/components.dart';
import '../theme/theme.dart';

/// Streak, mastery per topic, weak areas and reset.
class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.decks,
    required this.progress,
    required this.today,
    required this.onProgress,
  });

  final List<Deck> decks;
  final Progress progress;
  final int today;
  final ValueChanged<Progress> onProgress;

  /// Clears reviews after a confirmation; the theme choice is kept.
  Future<void> _reset(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text('This erases every review and schedule. It cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: dangerFilled(tokensOf(context)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Erase'),
          ),
        ],
      ),
    );
    if (sure ?? false) onProgress(Progress(darkMode: progress.darkMode));
  }

  /// Builds the figures.
  @override
  Widget build(BuildContext context) {
    final stats = [for (final d in decks) (d, statsFor(d.cards, progress))];
    // Weakest first: the share of reviews rated again or hard.
    final weak = stats.where((s) => s.$2.hard > 0).toList()
      ..sort((a, b) => (b.$2.hard / b.$2.reviews).compareTo(a.$2.hard / a.$2.reviews));
    final days = streak(progress, today);
    const tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Streak: $days ${days == 1 ? 'day' : 'days'}. Reviews in total: ${progress.history.length}.'),
        const Heading('Mastery by topic'),
        Text(
          'Mastered means the next review is at least $masteredIntervalDays days away. A card can be in two topics.',
        ),
        for (final (d, s) in stats)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${d.title}: ${s.mastered} of ${s.total} mastered, ${s.seen} seen, ${s.reviews} reviews',
                  style: tabular,
                ),
                SizedBox(
                  width: 480,
                  child: LinearProgressIndicator(
                    value: s.total == 0 ? 0 : s.mastered / s.total,
                    semanticsLabel: '${d.title} mastery',
                  ),
                ),
              ],
            ),
          ),
        const Heading('Weak areas'),
        if (weak.isEmpty) const Text('Nothing rated Again or Hard yet.'),
        for (final (d, s) in weak.take(3)) Text('${d.title}: ${s.hard} of ${s.reviews} reviews were Again or Hard'),
        const SizedBox(height: Space.l),
        OutlinedButton(
          style: dangerOutlined(tokensOf(context)),
          onPressed: progress.history.isEmpty ? null : () => _reset(context),
          child: const Text('Reset progress'),
        ),
      ],
    );
  }
}
