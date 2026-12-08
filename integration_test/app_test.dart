/// The main journeys in a real desktop window, with progress on a real (temporary) disk.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/app.dart';
import 'package:immunoatlas/data/content_loader.dart';
import 'package:immunoatlas/data/progress_store.dart';
import 'package:immunoatlas/domain/models/bundle.dart';
import 'package:immunoatlas/domain/progress/progress.dart';
import 'package:immunoatlas/ui/theme/motion_preference.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolls to a control and taps it.
Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The left navigation item with this title.
Finder nav(String title) => find.widgetWithText(ListTile, title);

/// Waits for real file or drawing work to finish.
Future<void> until(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await tester.pump();
  }
  expect(done(), isTrue);
}

/// The number on the "Reviews in total" card.
Finder reviewsInTotal(String count) =>
    find.descendant(of: find.byKey(const ValueKey('stat-reviews')), matching: find.text(count));

/// Runs the journeys.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the macOS runner answers the motion setting', (tester) async {
    expect(await reduceMotionChannel.invokeMethod<bool>('get'), isNotNull);
  }, skip: !Platform.isMacOS);

  testWidgets('search, diagram, walkthrough, study, export, restart, damaged file', (tester) async {
    final dir = Directory.systemTemp.createTempSync('immunoatlas_it');
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = ProgressStore(dir);
    final state = await loadContent(rootBundle);
    expect(state, isA<ContentReady>());
    final ContentBundle content = (state as ContentReady).bundle;
    final saved = <String, int>{};

    /// Starts the app the way main() does, from whatever is on disk.
    Future<void> launch() async {
      final loaded = await store.load();
      await tester.pumpWidget(
        ImmunoAtlasApp(
          key: UniqueKey(),
          content: state,
          store: store,
          progress: loaded.progress,
          savePng: (bytes, name) async {
            saved[name] = bytes.length;
            return null;
          },
        ),
      );
      await tester.pumpAndSettle();
    }

    await launch();

    // Search, then open an entry.
    await tester.enterText(find.byType(TextField), 'macrophage');
    await tester.pumpAndSettle();
    await press(tester, find.descendant(of: find.byType(Card), matching: find.byType(ListTile)).first);
    expect(find.textContaining('not yet checked by a person'), findsOneWidget);

    // Diagram hotspot opens a panel; PNG export produces bytes.
    final diagram = content.diagrams.first;
    await press(tester, nav('Diagrams'));
    await press(tester, find.text(diagram.title));
    await press(tester, find.byKey(ValueKey('hotspot-${diagram.hotspots.first.elementId}')));
    expect(find.text('Close panel'), findsOneWidget);
    await press(tester, find.text('Close panel'));
    await press(tester, find.text('Export PNG'));
    await until(tester, () => (saved['${diagram.id}.png'] ?? 0) > 1000);

    // Walkthrough to the last step.
    final walk = content.walkthroughs.first;
    await press(tester, nav('Walkthroughs'));
    await press(tester, find.text(walk.title));
    for (var i = 1; i < walk.steps.length; i++) {
      await press(tester, find.text('Next'));
    }
    expect(find.textContaining('Step ${walk.steps.length} of'), findsOneWidget);

    // One flashcard, one quiz answer screen, one CSV export.
    await press(tester, nav('Study'));
    await press(tester, find.textContaining(content.topics.first.title).first);
    await press(tester, find.text('Show answer (F)'));
    await press(tester, find.text('3 Good'));
    await press(tester, find.widgetWithText(ChoiceChip, 'Quiz'));
    await press(tester, find.text('Quiz: ${content.topics.first.title}'));
    expect(find.textContaining('Question 1', findRichText: true), findsWidgets);
    await press(tester, find.widgetWithText(ChoiceChip, 'Exports'));
    await press(tester, find.text('Export all flashcards (CSV)'));
    await until(tester, () => (saved['immunoatlas-flashcards.csv'] ?? 0) > 1000);

    // Dark mode and progress survive a restart.
    final wasDark = Theme.of(tester.element(find.byType(Scaffold))).brightness == Brightness.dark;
    await press(tester, find.text(wasDark ? 'Light mode' : 'Dark mode'));
    final file = File('${dir.path}/progress.json');
    await until(tester, () => file.existsSync() && file.readAsStringSync().contains('"darkMode":${!wasDark}'));
    await launch();
    expect(Theme.of(tester.element(find.byType(Scaffold))).brightness, wasDark ? Brightness.light : Brightness.dark);
    await press(tester, nav('Study'));
    await press(tester, find.widgetWithText(ChoiceChip, 'Progress'));
    expect(reviewsInTotal('1'), findsOneWidget);

    // A damaged file is set aside and the app starts fresh.
    file.writeAsStringSync('{not json');
    final recovered = await store.load();
    expect(recovered, isA<Recovered>());
    expect(File((recovered as Recovered).setAside).readAsStringSync(), '{not json');
    expect(recovered.progress.history, const Progress().history);
    await launch();
    expect(tester.takeException(), isNull);
  });
}
