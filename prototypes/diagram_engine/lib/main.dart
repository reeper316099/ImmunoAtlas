// Prototype shell: both engines side by side with a layer toggle and a three-step animation.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'engines.dart';

/// Loads the shared assets and starts the demo.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final svg = await rootBundle.loadString('assets/scene.svg');
  final scene = jsonDecode(await rootBundle.loadString('assets/scene.json')) as Map<String, Object?>;
  final hotspots = parseHotspots(await rootBundle.loadString('assets/hotspots.json'));
  runApp(MaterialApp(home: Demo(svg, (scene['elements'] as List<Object?>).cast(), hotspots)));
}

/// The comparison screen.
class Demo extends StatefulWidget {
  const Demo(this.svg, this.elements, this.hotspots, {super.key});

  final String svg;
  final List<Map<String, Object?>> elements;
  final List<Hotspot> hotspots;

  /// Creates the screen state.
  @override
  State<Demo> createState() => _DemoState();
}

/// Holds the step, layer toggle and last clicked hotspot.
class _DemoState extends State<Demo> {
  int step = 1;
  bool labels = true;
  String selected = 'nothing';

  /// Builds the controls and both diagrams.
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Step $step of 3 - selected: $selected (simplified prototype)')),
    body: Column(
      children: [
        Row(
          children: [
            TextButton(onPressed: () => setState(() => step = step % 3 + 1), child: const Text('Next step')),
            TextButton(onPressed: () => setState(() => labels = !labels), child: const Text('Toggle labels')),
          ],
        ),
        const Text('(a) SVG + overlay'),
        Expanded(
          child: DiagramView(
            art: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: KeyedSubtree(
                key: ValueKey((step, labels)),
                child: svgArt(widget.svg, step: step, labels: labels),
              ),
            ),
            hotspots: widget.hotspots,
            onSelect: (id) => setState(() => selected = id),
          ),
        ),
        const Text('(b) CustomPainter'),
        Expanded(
          child: DiagramView(
            art: TweenAnimationBuilder<double>(
              tween: Tween(end: step.toDouble()),
              duration: const Duration(milliseconds: 200),
              builder: (context, value, _) => CustomPaint(
                painter: ScenePainter(
                  widget.elements,
                  progress: value,
                  labels: labels,
                  textScaler: MediaQuery.textScalerOf(context),
                ),
              ),
            ),
            hotspots: widget.hotspots,
            onSelect: (id) => setState(() => selected = id),
          ),
        ),
      ],
    ),
  );
}
