// Renders both prototypes to PNG and checks hotspots, layers, steps and text scaling.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:diagram_engine/engines.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Runs the comparison for both engines.
void main() {
  final svg = File('assets/scene.svg').readAsStringSync();
  final elements =
      ((jsonDecode(File('assets/scene.json').readAsStringSync()) as Map<String, Object?>)['elements'] as List<Object?>)
          .cast<Map<String, Object?>>();
  final hotspots = parseHotspots(File('assets/hotspots.json').readAsStringSync());

  setUpAll(() async {
    final bytes = File('/System/Library/Fonts/Supplemental/Arial.ttf').readAsBytesSync();
    await (FontLoader('Arial')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  });

  for (final engine in ['svg', 'painter']) {
    for (final v in [
      (name: 'step1', step: 1, labels: true, scale: 1.0),
      (name: 'step3', step: 3, labels: true, scale: 1.0),
      (name: 'nolabels', step: 3, labels: false, scale: 1.0),
      (name: 'text150', step: 3, labels: true, scale: 1.5),
    ]) {
      testWidgets('$engine ${v.name}', (tester) async {
        tester.view.physicalSize = sceneSize;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        final tapped = <String>[];
        final art = engine == 'svg'
            ? svgArt(svg, step: v.step, labels: v.labels)
            : CustomPaint(
                painter: ScenePainter(
                  elements,
                  progress: v.step.toDouble(),
                  labels: v.labels,
                  textScaler: TextScaler.linear(v.scale),
                ),
              );
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(v.scale)),
              child: child ?? const SizedBox(),
            ),
            home: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: Colors.white,
                child: DiagramView(art: art, hotspots: hotspots, onSelect: tapped.add),
              ),
            ),
          ),
        );
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pumpAndSettle();
        for (final h in hotspots) {
          await tester.tap(find.byKey(ValueKey(h.id)));
        }
        expect(tapped, ['mhc1', 'mhc2', 'tcell']);
        expect(find.bySemanticsLabel('MHC class II'), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final boundary = key.currentContext?.findRenderObject();
          if (boundary is! RenderRepaintBoundary) fail('no boundary');
          final image = await boundary.toImage();
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          if (data == null) fail('no png');
          File('shots/${engine}_${v.name}.png').writeAsBytesSync(data.buffer.asUint8List());
        });
      });
    }
  }

  test('rough cost of preparing one frame', () {
    final a = Stopwatch()..start();
    for (var i = 0; i < 1000; i++) {
      filterSvg(svg, step: 2, labels: true);
    }
    a.stop();
    final b = Stopwatch()..start();
    for (var i = 0; i < 1000; i++) {
      final recorder = ui.PictureRecorder();
      ScenePainter(
        elements,
        progress: 2,
        labels: true,
        textScaler: TextScaler.noScaling,
      ).paint(Canvas(recorder), sceneSize);
      recorder.endRecording().dispose();
    }
    b.stop();
    // ignore: avoid_print
    print(
      'svg XML filtering only: ${a.elapsedMicroseconds / 1000} us; painter record: ${b.elapsedMicroseconds / 1000} us (debug JIT)',
    );
  });
}
