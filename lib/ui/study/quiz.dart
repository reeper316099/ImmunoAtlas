/// Quizzes: pick a deck, answer, read the feedback, retry what was missed.
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/models/bundle.dart';
import '../../domain/models/diagram.dart';
import '../../domain/models/study.dart';
import '../../domain/quiz/grader.dart';
import '../../domain/study/study.dart';
import '../diagrams/painter.dart';
import '../encyclopedia/common.dart';
import '../theme/components.dart';
import '../theme/theme.dart';

/// Questions per quiz.
const int quizLength = 10;

/// Runs one quiz at a time.
class QuizView extends StatefulWidget {
  const QuizView({super.key, required this.decks, required this.bundle, required this.onOpenEntry});

  final List<Deck> decks;
  final ContentBundle bundle;
  final ValueChanged<String> onOpenEntry;

  /// Creates the quiz state.
  @override
  State<QuizView> createState() => _QuizViewState();
}

/// The question list, position, current choices and misses.
class _QuizViewState extends State<QuizView> {
  final Random _random = Random();
  List<Question> _questions = const [];
  final List<Question> _missed = [];
  final Map<String, String> _pairs = {};
  List<String> _choices = const [];
  int _at = 0;
  Grade? _grade;

  /// Starts a quiz over these questions in the given order.
  void _start(List<Question> questions) => setState(() {
    _questions = questions;
    _missed.clear();
    _at = 0;
    _prepare();
  });

  /// Clears the answer and shuffles the drop-down choices once per question.
  void _prepare() {
    _grade = null;
    _pairs.clear();
    _choices = const [];
    if (_at >= _questions.length) return;
    _choices = switch (_questions[_at].body) {
      Match(:final pairs) => [for (final p in pairs) p.$2]..shuffle(_random),
      LabelDiagram(:final diagramId) => [for (final h in _diagram(diagramId).hotspots) h.label]..shuffle(_random),
      _ => const [],
    };
  }

  /// Looks up a diagram.
  Diagram _diagram(String id) => widget.bundle.diagrams.firstWhere((d) => d.id == id);

  /// Grades the answer and records a miss.
  void _answer(Answer answer) {
    final q = _questions[_at];
    final labels = switch (q.body) {
      LabelDiagram(:final diagramId) => {for (final h in _diagram(diagramId).hotspots) h.elementId: h.label},
      _ => const <String, String>{},
    };
    setState(() {
      final result = grade(q, answer, labels: labels);
      _grade = result;
      if (result.correct < result.total) _missed.add(q);
    });
  }

  /// A labelled drop-down for matching and labelling. It takes the full width, so long choices
  /// wrap instead of running off the edge.
  Widget _picker(String key, String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        FocusRing(
          radius: Radii.small,
          child: DropdownButton<String>(
            key: ValueKey('pick-$key'),
            isExpanded: true,
            itemHeight: null,
            value: _pairs[key],
            hint: const Text('Choose'),
            items: [for (final c in _choices) DropdownMenuItem(value: c, child: Text(c))],
            onChanged: _grade != null ? null : (v) => setState(() => v == null ? _pairs.remove(key) : _pairs[key] = v),
          ),
        ),
      ],
    ),
  );

  /// The drawing with its text labels hidden and the parts numbered.
  Widget _numbered(Diagram d) {
    final elements = {for (final e in d.elements) e.id: e};
    return Semantics(
      image: true,
      label: 'Diagram with ${d.hotspots.length} numbered parts',
      child: AspectRatio(
        aspectRatio: d.width / d.height,
        child: LayoutBuilder(
          builder: (context, box) {
            final scale = box.maxWidth / d.width;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: DiagramPainter(
                      diagram: d,
                      tokens: tokensOf(context),
                      hidden: const {'labels'},
                      progress: d.steps.length.toDouble(),
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
                for (final (i, h) in d.hotspots.indexed)
                  if (elements[h.elementId] case final e?)
                    Positioned(
                      left: rectOf(e).center.dx * scale - 12,
                      top: rectOf(e).center.dy * scale - 12,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: tokensOf(context).primary,
                        foregroundColor: tokensOf(context).onPrimary,
                        child: Text('${i + 1}'),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Answer controls for the question's type.
  List<Widget> _controls(Question q) {
    Widget submit(int needed) => FilledButton(
      onPressed: _grade == null && _pairs.length == needed ? () => _answer(Pairing({..._pairs})) : null,
      child: const Text('Check answer'),
    );
    // Answers are full-width rows with the text on the left, easier to scan than loose pills.
    Widget option(String text, Answer answer) => Padding(
      padding: const EdgeInsets.only(bottom: Space.s),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.medium)),
          ),
          onPressed: _grade == null ? () => _answer(answer) : null,
          child: Text(text),
        ),
      ),
    );
    switch (q.body) {
      case MultipleChoice(:final options):
        return [for (final (i, o) in options.indexed) option(o, Choice(i))];
      case TrueFalse():
        return [option('True', const Verdict(true)), option('False', const Verdict(false))];
      case Match(:final pairs):
        return [for (final p in pairs) _picker(p.$1, p.$1), submit(pairs.length)];
      case LabelDiagram(:final diagramId):
        final d = _diagram(diagramId);
        return [
          _numbered(d),
          for (final (i, h) in d.hotspots.indexed) _picker(h.elementId, 'Part ${i + 1}'),
          submit(d.hotspots.length),
        ];
    }
  }

  /// The right answer in words.
  String _solution(Question q) => switch (q.body) {
    MultipleChoice(:final options, :final answer) => options[answer],
    TrueFalse(:final answer) => answer ? 'True' : 'False',
    Match(:final pairs) => pairs.map((p) => '${p.$1}: ${p.$2}').join('; '),
    LabelDiagram(:final diagramId) => [
      for (final (i, h) in _diagram(diagramId).hotspots.indexed) '${i + 1}: ${h.label}',
    ].join('; '),
  };

  /// Builds the deck list, a question, or the summary.
  @override
  Widget build(BuildContext context) {
    final entries = {for (final e in widget.bundle.entries) e.id: e};
    final done = _questions.isNotEmpty && _at >= _questions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final d in widget.decks)
              OutlinedButton(
                onPressed: () => _start(([...d.questions]..shuffle(_random)).take(quizLength).toList()),
                child: Text('Quiz: ${d.title}'),
              ),
          ],
        ),
        const SizedBox(height: Space.l),
        if (_questions.isEmpty)
          const ReadingColumn(
            maxWidth: 640,
            child: EmptyState(icon: Icons.quiz_outlined, title: 'Choose a topic', text: 'Quiz results are not saved.'),
          )
        else
          ReadingColumn(
            maxWidth: 640,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (done) ...[
                  Heading('Finished: ${_questions.length - _missed.length} of ${_questions.length} fully correct'),
                  for (final q in _missed) Text('Missed: ${q.stem}'),
                  const SizedBox(height: Space.m),
                  if (_missed.isNotEmpty)
                    FilledButton(onPressed: () => _start([..._missed]), child: const Text('Retry missed')),
                ] else ...[
                  Text('Question ${_at + 1} of ${_questions.length}', style: Theme.of(context).textTheme.bodySmall),
                  Panel(
                    children: [
                      Semantics(
                        header: true,
                        child: Text(_questions[_at].stem, style: Theme.of(context).textTheme.titleLarge),
                      ),
                      const SizedBox(height: Space.m),
                      ..._controls(_questions[_at]),
                    ],
                  ),
                  if (_grade case final result?) ...[
                    Appear(
                      child: Semantics(
                        liveRegion: true,
                        child: Notice(
                          label: result.correct == result.total
                              ? 'Correct'
                              : '${result.correct} of ${result.total} correct',
                          text: 'Answer: ${_solution(_questions[_at])}. ${_questions[_at].explanation}',
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.s),
                    Wrap(
                      spacing: Space.s,
                      runSpacing: Space.s,
                      children: [
                        for (final id in _questions[_at].entryIds)
                          if (entries[id] case final e?)
                            ActionChip(label: Text(e.title), onPressed: () => widget.onOpenEntry(e.id)),
                      ],
                    ),
                    const SizedBox(height: Space.m),
                    FilledButton(
                      onPressed: () => setState(() {
                        _at++;
                        _prepare();
                      }),
                      child: Text(_at + 1 == _questions.length ? 'See summary' : 'Next question'),
                    ),
                  ],
                ],
              ],
            ),
          ),
      ],
    );
  }
}
