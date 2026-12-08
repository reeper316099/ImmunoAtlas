/// Flashcard sessions with SM-2 scheduling.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/bundle.dart';
import '../../domain/models/study.dart';
import '../../domain/progress/progress.dart';
import '../../domain/srs/scheduler.dart';
import '../../domain/study/study.dart';
import '../encyclopedia/sources_panel.dart';
import '../theme/components.dart';
import '../theme/theme.dart';

/// Picks a deck, then runs through its queue.
class FlashcardsView extends StatefulWidget {
  const FlashcardsView({
    super.key,
    required this.decks,
    required this.bundle,
    required this.progress,
    required this.onProgress,
    required this.openLink,
  });

  final List<Deck> decks;
  final ContentBundle bundle;
  final Progress progress;
  final ValueChanged<Progress> onProgress;
  final Future<bool> Function(String url) openLink;

  /// Creates the session state.
  @override
  State<FlashcardsView> createState() => _FlashcardsViewState();
}

/// The queue and whether the front card is flipped.
class _FlashcardsViewState extends State<FlashcardsView> {
  final FocusNode _focus = FocusNode(debugLabel: 'flashcards');
  List<Flashcard>? _queue;
  final Set<String> _repeating = {};
  bool _flipped = false;
  String? _last;

  /// Releases the focus node.
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Starts a session for a deck.
  void _start(Deck deck) {
    setState(() {
      _queue = sessionQueue(deck.cards, widget.progress, dayNumber(DateTime.now()));
      _repeating.clear();
      _flipped = false;
      _last = null;
    });
    _focus.requestFocus();
  }

  /// Shows the answer.
  void _flip() {
    if (_queue?.isNotEmpty ?? false) setState(() => _flipped = true);
  }

  /// Schedules the card. A same-session repeat is shown again but not scheduled twice.
  void _rate(Rating rating) {
    final queue = _queue;
    if (queue == null || queue.isEmpty || !_flipped) return;
    final card = queue.first;
    var again = rating == Rating.again || rating == Rating.hard;
    String message = 'Repeat noted.';
    if (!_repeating.contains(card.id)) {
      final next = widget.progress.record(card.id, rating, dayNumber(DateTime.now()));
      widget.onProgress(next);
      final days = next.cards[card.id]?.intervalDays ?? 1;
      message = 'Next review in $days ${days == 1 ? 'day' : 'days'}.';
      again = review(widget.progress.cards[card.id] ?? const CardState(), rating, 0).repeatThisSession;
    }
    setState(() {
      _queue = [...queue.skip(1), if (again) card];
      if (again) _repeating.add(card.id);
      _flipped = false;
      _last = message;
    });
    _focus.requestFocus();
  }

  /// Opens the sources behind a card.
  void _source(Flashcard card) {
    final keys = {
      for (final e in widget.bundle.entries)
        for (final f in e.facts)
          if (f.id == card.factId) ...f.citations,
    };
    showSources(context, widget.bundle.citations.where((c) => keys.contains(c.key)).toList(), widget.openLink);
  }

  /// Builds the deck list or the current card.
  @override
  Widget build(BuildContext context) {
    final queue = _queue;
    final today = dayNumber(DateTime.now());
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF): _flip,
        for (final (i, key) in [
          LogicalKeyboardKey.digit1,
          LogicalKeyboardKey.digit2,
          LogicalKeyboardKey.digit3,
          LogicalKeyboardKey.digit4,
        ].indexed)
          SingleActivator(key): () => _rate(Rating.values[i]),
      },
      child: Focus(
        focusNode: _focus,
        child: KeyAreaRing(
          node: _focus,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: Space.s,
                runSpacing: Space.s,
                children: [
                  for (final d in widget.decks)
                    OutlinedButton(
                      onPressed: () => _start(d),
                      child: Text('${d.title}: ${sessionQueue(d.cards, widget.progress, today).length} ready'),
                    ),
                ],
              ),
              const SizedBox(height: Space.l),
              if (_last case final last?)
                Semantics(liveRegion: true, child: Text(last, style: Theme.of(context).textTheme.bodySmall)),
              if (queue == null)
                const ReadingColumn(
                  maxWidth: 640,
                  child: EmptyState(
                    icon: Icons.style_outlined,
                    title: 'Choose a deck',
                    text: 'Press F to flip, then 1 to 4 to rate.',
                  ),
                )
              else if (queue.isEmpty)
                const ReadingColumn(
                  maxWidth: 640,
                  child: EmptyState(
                    icon: Icons.task_alt,
                    title: 'All done for today',
                    pop: true,
                    text: 'Nothing left to review in this deck today.',
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${queue.length} left',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                      // Question and answer share one raised card, the focus of the screen.
                      Panel(
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 120),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(queue.first.front, style: Theme.of(context).textTheme.titleLarge),
                                if (_flipped)
                                  Appear(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Divider(height: Space.xxl),
                                        Semantics(
                                          liveRegion: true,
                                          child: Text(queue.first.back, style: Theme.of(context).textTheme.bodyLarge),
                                        ),
                                        TextButton(
                                          onPressed: () => _source(queue.first),
                                          child: const Text('Show source'),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.m),
                      if (!_flipped)
                        FilledButton(onPressed: _flip, child: const Text('Show answer (F)'))
                      else
                        // All four look the same, so none is nudged as the answer to pick.
                        Wrap(
                          spacing: Space.s,
                          runSpacing: Space.s,
                          children: [
                            for (final (i, r) in Rating.values.indexed)
                              OutlinedButton(
                                onPressed: () => _rate(r),
                                child: Text('${i + 1} ${r.name[0].toUpperCase()}${r.name.substring(1)}'),
                              ),
                          ],
                        ),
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
