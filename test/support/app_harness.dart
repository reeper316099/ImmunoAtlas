/// Starts the whole app on the real compiled content.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/app.dart';
import 'package:immunoatlas/data/content_loader.dart';
import 'package:immunoatlas/domain/models/bundle.dart';
import 'package:immunoatlas/domain/progress/progress.dart';
import 'package:material_ui/material_ui.dart';

/// The shipped content.
ContentBundle realContent() => ContentBundle.fromJson(jsonDecode(File('assets/data/content.json').readAsStringSync()));

/// Pumps the app at a window size and text scale, recording links it tries to open.
Future<List<String>> pumpApp(
  WidgetTester tester, {
  Size size = const Size(1100, 720),
  double textScale = 1,
  bool? dark,
  Future<String?> Function(Uint8List, String)? savePng,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final opened = <String>[];
  await tester.pumpWidget(
    ImmunoAtlasApp(
      content: ContentReady(realContent()),
      progress: Progress(darkMode: dark),
      savePng: savePng ?? (_, _) async => null,
      openLink: (url) async {
        opened.add(url);
        return true;
      },
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

/// Presses a key while holding a modifier.
Future<void> chord(WidgetTester tester, LogicalKeyboardKey modifier, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

/// The left navigation item with this title.
Finder nav(String title) => find.widgetWithText(ListTile, title);

/// Types into the search box.
Future<void> searchFor(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pumpAndSettle();
}
