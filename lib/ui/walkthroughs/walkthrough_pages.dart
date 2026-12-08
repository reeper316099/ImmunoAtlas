/// The walkthrough list and the player.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/models/bundle.dart';
import '../../domain/models/entry.dart';
import '../../domain/models/study.dart';
import '../../domain/walkthrough/timeline.dart';
import '../diagrams/painter.dart';
import '../encyclopedia/common.dart';
import '../encyclopedia/sources_panel.dart';
import '../theme/components.dart';
import '../theme/theme.dart';

/// All walkthroughs.
class WalkthroughListPage extends StatelessWidget {
  const WalkthroughListPage({super.key, required this.walkthroughs, required this.onOpen});

  final List<Walkthrough> walkthroughs;
  final ValueChanged<String> onOpen;

  /// Builds one row per walkthrough.
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(Space.xxl),
    children: [
      const Heading('Walkthroughs', large: true),
      if (walkthroughs.isEmpty)
        const EmptyState(
          icon: Icons.play_circle_outline,
          title: 'No walkthroughs yet',
          text: 'Walkthroughs appear here once added.',
        ),
      for (final w in walkthroughs)
        ReadingColumn(
          child: RowCard(
            icon: Icons.play_circle_outline,
            title: Text(w.title),
            subtitle: Text('${w.steps.length} steps'),
            onTap: () => onOpen(w.id),
          ),
        ),
    ],
  );
}

/// Plays one walkthrough over its diagrams.
class WalkthroughPlayerPage extends StatefulWidget {
  const WalkthroughPlayerPage({super.key, required this.walkthrough, required this.bundle, required this.openLink});

  final Walkthrough walkthrough;
  final ContentBundle bundle;
  final Future<bool> Function(String url) openLink;

  /// Creates the player state.
  @override
  State<WalkthroughPlayerPage> createState() => _WalkthroughPlayerPageState();
}

/// Feeds a fixed tick into the timeline while playing.
class _WalkthroughPlayerPageState extends State<WalkthroughPlayerPage> {
  static const Duration _tick = Duration(milliseconds: 100);

  TimelineState _state = const TimelineState();
  Timer? _timer;
  bool _transcript = false;

  /// Stops the clock.
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Applies a new state and runs the clock only while it is playing.
  void _set(TimelineState next, Timeline timeline) {
    setState(() => _state = next);
    if (!next.playing) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(_tick, (_) => _set(timeline.advance(_state, _tick), timeline));
    }
  }

  /// Builds controls, drawing, text, caveat and sources.
  @override
  Widget build(BuildContext context) {
    final w = widget.walkthrough;
    final still = MediaQuery.disableAnimationsOf(context);
    final timeline = Timeline([for (final s in w.steps) Duration(seconds: s.seconds)], reducedMotion: still);
    final step = w.steps[_state.step];
    final diagram = widget.bundle.diagrams.firstWhere((d) => d.id == step.diagramId);
    final owners = {
      for (final e in widget.bundle.entries)
        for (final f in e.facts) f.id: (e, f),
    };
    final citations = {for (final c in widget.bundle.citations) c.key: c};
    final disease = w.steps
        .expand((s) => s.factIds)
        .any(
          (id) => switch (owners[id]?.$1) {
            final e? => e.type == EntryType.disorderConcept || e.tags.contains('disease'),
            null => false,
          },
        );
    final sources = {
      for (final id in step.factIds)
        for (final key in owners[id]?.$2.citations ?? const <String>[]) ?citations[key],
    }.toList();
    final highlighted = [
      for (final h in diagram.hotspots)
        if (step.highlight.contains(h.elementId)) h.label,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.xxl),
      child: ReadingColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Heading(w.title, large: true),
            const Notice(label: 'Schematic', text: 'Shapes, timing and movement are not literal. Draft content.'),
            if (disease)
              const Notice(
                label: 'Educational only',
                text: 'This is not medical advice and cannot be used to diagnose or treat anything.',
              ),
            Wrap(
              spacing: Space.s,
              runSpacing: Space.s,
              children: [
                if (!still)
                  FilledButton(
                    onPressed: () => _set(_state.playing ? timeline.pause(_state) : timeline.play(_state), timeline),
                    child: Text(_state.playing ? 'Pause' : 'Play'),
                  ),
                OutlinedButton(
                  onPressed: _state.step > 0 ? () => _set(timeline.previous(_state), timeline) : null,
                  child: const Text('Previous'),
                ),
                OutlinedButton(
                  onPressed: _state.step < w.steps.length - 1 ? () => _set(timeline.next(_state), timeline) : null,
                  child: const Text('Next'),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => _transcript = !_transcript),
                  child: Text(_transcript ? 'Hide transcript' : 'Show transcript'),
                ),
              ],
            ),
            if (still) const Text('Reduced motion is on, so you step through by hand.'),
            const SizedBox(height: Space.s),
            LinearProgressIndicator(value: timeline.progress(_state), semanticsLabel: 'Walkthrough progress'),
            const SizedBox(height: Space.s),
            Semantics(
              liveRegion: true,
              child: Text(
                'Step ${_state.step + 1} of ${w.steps.length}: ${step.text}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (highlighted.isNotEmpty)
              Text('Highlighted: ${highlighted.join(', ')}', style: Theme.of(context).textTheme.bodySmall),
            ConstrainedBox(
              // Keeps the whole drawing close to the controls on a small window.
              constraints: const BoxConstraints(maxWidth: 640),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  image: true,
                  label: diagram.description,
                  child: AspectRatio(
                    aspectRatio: diagram.width / diagram.height,
                    child: CustomPaint(
                      painter: DiagramPainter(
                        diagram: diagram,
                        tokens: tokensOf(context),
                        hidden: const {},
                        progress: diagram.steps.length.toDouble(),
                        textScaler: MediaQuery.textScalerOf(context),
                        fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                        highlight: step.highlight.toSet(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Notice(label: 'What is simplified here', text: step.simplified),
            TextButton(
              onPressed: () => showSources(context, sources, widget.openLink),
              child: const Text('Show source'),
            ),
            if (_transcript) ...[
              const Heading('Transcript'),
              for (final (i, s) in w.steps.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.s),
                  child: Text('${i + 1}. ${s.text}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
