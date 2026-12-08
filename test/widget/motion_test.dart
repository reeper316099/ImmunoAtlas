/// Entrance motion: short, once, off when the system asks for less, and it never costs page state.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/progress/progress.dart';
import 'package:immunoatlas/domain/srs/scheduler.dart';
import 'package:immunoatlas/domain/study/study.dart';
import 'package:immunoatlas/ui/study/dashboard.dart';
import 'package:immunoatlas/ui/theme/components.dart';
import 'package:immunoatlas/ui/theme/motion_preference.dart';
import 'package:immunoatlas/ui/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// How visible the newest entrance is, from 0 to 1.
double opacity(WidgetTester tester, {bool page = false}) {
  final all = find.byType(Appear);
  return tester
      .widget<Opacity>(find.descendant(of: page ? all.first : all.last, matching: find.byType(Opacity)).first)
      .opacity;
}

/// Taps and draws a single frame, without waiting for motion to finish.
Future<void> tapOnce(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

/// Turns on the system's "less motion" request for one test.
void lessMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Runs the motion tests.
void main() {
  final content = realContent();

  testWidgets('a new page and a flashcard answer fade in within 220 ms', (tester) async {
    await pumpApp(tester);
    await tapOnce(tester, nav('Study'));
    expect(opacity(tester, page: true), lessThan(1));
    await tester.pump(const Duration(milliseconds: 220));
    expect(opacity(tester, page: true), 1);

    await tester.pumpAndSettle();
    await tapOnce(tester, find.textContaining(content.topics.first.title).first);
    await tester.pumpAndSettle();
    await tapOnce(tester, find.text('Show answer (F)'));
    expect(opacity(tester), lessThan(1));
    await tester.pump(const Duration(milliseconds: 220));
    expect(opacity(tester), 1);
  });

  testWidgets('with less motion everything is there on the first frame', (tester) async {
    lessMotion(tester);
    await pumpApp(tester);
    await tapOnce(tester, nav('Study'));
    expect(opacity(tester, page: true), 1);
    await tester.pumpAndSettle();
    await tapOnce(tester, find.textContaining(content.topics.first.title).first);
    await tester.pumpAndSettle();
    await tapOnce(tester, find.text('Show answer (F)'));
    expect(opacity(tester), 1);
  });

  testWidgets('the macOS setting stills the app, at start and when it changes', (tester) async {
    var reduce = true;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(reduceMotionChannel, (call) async => call.method == 'get' ? reduce : null);
    addTearDown(() => messenger.setMockMethodCallHandler(reduceMotionChannel, null));
    await pumpApp(tester);
    await tapOnce(tester, nav('Study'));
    expect(opacity(tester, page: true), 1);

    Future<void> systemChanges(bool value) async {
      reduce = value;
      await messenger.handlePlatformMessage(
        reduceMotionChannel.name,
        const StandardMethodCodec().encodeMethodCall(MethodCall('changed', value)),
        (_) {},
      );
      await tester.pumpAndSettle();
    }

    await systemChanges(false);
    await tapOnce(tester, nav('Topics'));
    expect(opacity(tester, page: true), lessThan(1));
    await tester.pumpAndSettle();
    await systemChanges(true);
    await tapOnce(tester, nav('About'));
    expect(opacity(tester, page: true), 1);
  });

  testWidgets('choosing the page you are on, or typing more of a search, restarts nothing', (tester) async {
    await pumpApp(tester);
    await tapOnce(tester, nav('Study'));
    await tester.pumpAndSettle();
    await tapOnce(tester, find.widgetWithText(ChoiceChip, 'Progress'));
    await tester.pumpAndSettle();
    await tapOnce(tester, nav('Study'));
    expect(opacity(tester, page: true), 1);
    expect(find.text('Mastery by topic'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'mac');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'macro');
    await tester.pump();
    expect(opacity(tester, page: true), 1);
  });

  for (final still in [false, true]) {
    testWidgets('a mastery bar fills to its value, still=$still', (tester) async {
      if (still) lessMotion(tester);
      final deck = decksOf(content).first;
      var progress = const Progress();
      for (var i = 0; i < 3; i++) {
        progress = progress.record(deck.cards.first.id, Rating.easy, 100 + i * 30);
      }
      final target = 1 / statsFor(deck.cards, progress).total;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              child: DashboardView(decks: [deck], progress: progress, today: 160, onProgress: (_) {}),
            ),
          ),
        ),
      );
      double? bar() => tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value;
      expect(bar(), still ? closeTo(target, 1e-9) : 0);
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpAndSettle();
      expect(bar(), closeTo(target, 1e-9));
    });
  }

  testWidgets('finishing a deck pops a check, which less motion keeps still', (tester) async {
    for (final still in [false, true]) {
      if (still) lessMotion(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const Scaffold(
            body: EmptyState(icon: Icons.task_alt, title: 'Done', text: 'Nothing left.', pop: true),
          ),
        ),
      );
      final size = tester.widget<Transform>(find.descendant(of: find.byType(Pop), matching: find.byType(Transform)));
      expect(size.transform.entry(0, 0), still ? 1 : closeTo(0.6, 1e-9));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    }
  });
}
