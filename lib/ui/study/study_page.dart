/// The study area: flashcards, quiz, progress and exports.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../data/study_sheet.dart';
import '../../domain/models/bundle.dart';
import '../../domain/progress/progress.dart';
import '../../domain/srs/scheduler.dart';
import '../../domain/study/study.dart';
import '../diagrams/viewer_page.dart';
import '../encyclopedia/common.dart';
import 'dashboard.dart';
import 'flashcards.dart';
import 'quiz.dart';
import '../theme/components.dart';
import '../theme/theme.dart';

enum StudyTab {
  flashcards('Flashcards'),
  quiz('Quiz'),
  progress('Progress'),
  exports('Exports');

  const StudyTab(this.title);

  final String title;
}

/// Switches between the four study tools.
class StudyPage extends StatefulWidget {
  const StudyPage({
    super.key,
    required this.bundle,
    required this.progress,
    required this.onProgress,
    required this.onOpenEntry,
    required this.openLink,
    required this.save,
  });

  final ContentBundle bundle;
  final Progress progress;
  final ValueChanged<Progress> onProgress;
  final ValueChanged<String> onOpenEntry;
  final Future<bool> Function(String url) openLink;
  final SavePng save;

  /// Creates the page state.
  @override
  State<StudyPage> createState() => _StudyPageState();
}

/// Remembers the chosen tab.
class _StudyPageState extends State<StudyPage> {
  StudyTab _tab = StudyTab.flashcards;

  /// Saves an export and reports the result.
  Future<void> _export(Future<Uint8List> Function() build, String name) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await widget.save(await build(), name);
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Builds the tab bar and the chosen tool.
  @override
  Widget build(BuildContext context) {
    final decks = decksOf(widget.bundle);
    final today = dayNumber(DateTime.now());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Heading('Study', large: true),
          Segmented(
            children: [
              for (final t in StudyTab.values)
                ChoiceChip(
                  label: Text(t.title),
                  selected: _tab == t,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _tab = t),
                ),
            ],
          ),
          const SizedBox(height: Space.l),
          switch (_tab) {
            StudyTab.flashcards => FlashcardsView(
              decks: decks,
              bundle: widget.bundle,
              progress: widget.progress,
              onProgress: widget.onProgress,
              openLink: widget.openLink,
            ),
            StudyTab.quiz => QuizView(decks: decks, bundle: widget.bundle, onOpenEntry: widget.onOpenEntry),
            StudyTab.progress => DashboardView(
              decks: decks,
              progress: widget.progress,
              today: today,
              onProgress: widget.onProgress,
            ),
            StudyTab.exports => ReadingColumn(
              child: Column(
                children: [
                  Panel(
                    children: [
                      Text('Flashcards', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: Space.m),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.table_chart_outlined),
                        onPressed: () => _export(
                          () async => Uint8List.fromList(utf8.encode(flashcardCsv(widget.bundle, DateTime.now()))),
                          'immunoatlas-flashcards.csv',
                        ),
                        label: const Text('Export all flashcards (CSV)'),
                      ),
                    ],
                  ),
                  Panel(
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Study sheets (PDF)', style: Theme.of(context).textTheme.titleMedium),
                      ),
                      const SizedBox(height: Space.m),
                      for (final t in widget.bundle.topics)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Space.s),
                          child: OutlinedButton(
                            onPressed: () {
                              final family = Theme.of(context).textTheme.bodyMedium?.fontFamily;
                              _export(
                                () => studySheetPdf(widget.bundle, t, DateTime.now(), fontFamily: family),
                                'study-sheet-${t.id}.pdf',
                              );
                            },
                            child: Text(t.title),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          },
        ],
      ),
    );
  }
}
