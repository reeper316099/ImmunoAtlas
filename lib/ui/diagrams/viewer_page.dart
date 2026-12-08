/// Interactive diagram: zoom, hotspots with a side panel, layers, steps, legend, text version and export.
library;

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../domain/models/bundle.dart';
import '../../domain/models/diagram.dart';
import '../../domain/models/entry.dart';
import '../encyclopedia/common.dart';
import '../theme/components.dart';
import '../theme/theme.dart';
import 'export.dart';
import 'painter.dart';

/// Saves image bytes; returns a message to show, or null if cancelled.
typedef SavePng = Future<String?> Function(Uint8List bytes, String suggestedName);

/// The viewer.
class DiagramViewerPage extends StatefulWidget {
  const DiagramViewerPage({
    super.key,
    required this.diagram,
    required this.bundle,
    required this.onOpenEntry,
    required this.savePng,
  });

  final Diagram diagram;
  final ContentBundle bundle;
  final ValueChanged<String> onOpenEntry;
  final SavePng savePng;

  /// Creates the viewer state.
  @override
  State<DiagramViewerPage> createState() => _DiagramViewerPageState();
}

/// Holds layers, step, selection and zoom.
class _DiagramViewerPageState extends State<DiagramViewerPage> {
  final Set<String> _hidden = {};
  final TransformationController _zoom = TransformationController();
  late int _step = widget.diagram.steps.length;
  bool _showText = false;
  String? _selected, _focused, _hovered;

  /// Releases the zoom controller.
  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  /// Multiplies the zoom, keeping it between 1x and 4x.
  void _scaleBy(double factor) {
    final current = _zoom.value.getMaxScaleOnAxis();
    final next = (current * factor).clamp(1.0, 4.0);
    _zoom.value = Matrix4.diagonal3Values(next, next, 1);
  }

  /// Exports what is currently shown.
  Future<void> _export() async {
    final messenger = ScaffoldMessenger.of(context);
    final family = Theme.of(context).textTheme.bodyMedium?.fontFamily;
    final bytes = await renderPng(widget.diagram, hidden: _hidden, step: _step, fontFamily: family);
    final message = await widget.savePng(bytes, '${widget.diagram.id}.png');
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Whether a hotspot's element is currently drawn.
  bool _visible(DiagramElement e) => !_hidden.contains(e.layer) && (e.step == 0 || e.step <= _step);

  /// Builds the page, with the entry panel on the right when a part is selected.
  @override
  Widget build(BuildContext context) {
    final d = widget.diagram;
    final selected = d.hotspots.where((h) => h.elementId == _selected).firstOrNull;
    final entry = widget.bundle.entries.where((e) => e.id == selected?.entryId).firstOrNull;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _main(context)),
        if (selected != null && entry != null) _panel(context, selected, entry),
      ],
    );
  }

  /// Title, controls, drawing, legend and text.
  Widget _main(BuildContext context) {
    final d = widget.diagram;
    final facts = {
      for (final e in widget.bundle.entries)
        for (final f in e.facts) f.id: f,
    };
    // Not a lazy list: every control and hotspot must exist for keyboard and screen-reader order.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading(d.title, large: true),
          Notice(label: 'Simplified', text: d.simplified),
          // Controls sit in groups: layers, steps, view, then text and export.
          Wrap(
            spacing: Space.xxl,
            runSpacing: Space.m,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _group([
                for (final layer in d.layers)
                  FilterChip(
                    label: Text('Layer: $layer'),
                    selected: !_hidden.contains(layer),
                    onSelected: (on) => setState(() => on ? _hidden.remove(layer) : _hidden.add(layer)),
                  ),
              ]),
              if (d.steps.isNotEmpty)
                _group([
                  OutlinedButton(
                    onPressed: _step > 1 ? () => setState(() => _step--) : null,
                    child: const Text('Previous step'),
                  ),
                  OutlinedButton(
                    onPressed: _step < d.steps.length ? () => setState(() => _step++) : null,
                    child: const Text('Next step'),
                  ),
                ]),
              _group([
                TextButton.icon(
                  icon: const Icon(Icons.zoom_in),
                  onPressed: () => _scaleBy(1.25),
                  label: const Text('Zoom in'),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.zoom_out),
                  onPressed: () => _scaleBy(0.8),
                  label: const Text('Zoom out'),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.restart_alt),
                  onPressed: () => _zoom.value = Matrix4.identity(),
                  label: const Text('Reset view'),
                ),
              ]),
              _group([
                OutlinedButton(
                  onPressed: () => setState(() => _showText = !_showText),
                  child: Text(_showText ? 'Hide text description' : 'Show text description'),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.image_outlined),
                  onPressed: _export,
                  label: const Text('Export PNG'),
                ),
              ]),
            ],
          ),
          if (d.steps.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Semantics(
                liveRegion: true,
                child: Text('Step $_step of ${d.steps.length}: ${d.steps[_step - 1]}'),
              ),
            ),
          if (_showText) ...[
            const Heading('Text description'),
            Text(d.description),
            const SizedBox(height: Space.s),
            const Text('Facts shown:'),
            for (final id in d.descriptionFactIds)
              if (facts[id] case final f?) Text('• ${f.statement}'),
          ],
          const SizedBox(height: Space.m),
          // On a very large window the whole drawing still fits on screen.
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1200), child: _canvas(context)),
          const Heading('Legend'),
          Panel(children: [for (final line in d.legend) Text('• $line')]),
          const SizedBox(height: Space.s),
          Text(
            'Original schematic drawn for ImmunoAtlas with AI help. Draft: not yet checked by a person. '
            'Shapes, sizes and movement are not literal.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  /// Controls that belong together.
  Widget _group(List<Widget> children) =>
      Wrap(spacing: Space.s, runSpacing: Space.s, crossAxisAlignment: WrapCrossAlignment.center, children: children);

  /// The zoomable drawing with hotspot buttons laid over it in reading order.
  Widget _canvas(BuildContext context) {
    final d = widget.diagram;
    final elements = {for (final e in d.elements) e.id: e};
    final still = MediaQuery.disableAnimationsOf(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: d.width / d.height,
        child: InteractiveViewer(
          transformationController: _zoom,
          maxScale: 4,
          child: LayoutBuilder(
            builder: (context, box) {
              final scale = box.maxWidth / d.width;
              return Stack(
                children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: _step.toDouble()),
                        duration: still ? Duration.zero : Motion.base,
                        builder: (context, progress, _) => CustomPaint(
                          painter: DiagramPainter(
                            diagram: d,
                            tokens: tokensOf(context),
                            hidden: {..._hidden},
                            progress: progress,
                            textScaler: MediaQuery.textScalerOf(context),
                            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                            highlight: {?_hovered ?? _focused ?? _selected},
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final h in d.hotspots)
                    if (elements[h.elementId] case final e? when _visible(e))
                      Positioned.fromRect(
                        rect: Rect.fromPoints(rectOf(e).topLeft * scale, rectOf(e).bottomRight * scale),
                        child: Semantics(
                          button: true,
                          label: h.label,
                          child: InkWell(
                            key: ValueKey('hotspot-${h.elementId}'),
                            hoverColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            onHover: (on) => setState(() => _hovered = on ? h.elementId : null),
                            onFocusChange: (on) => setState(() => _focused = on ? h.elementId : null),
                            onTap: () => setState(() => _selected = h.elementId),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// A short view of the entry behind the selected part.
  Widget _panel(BuildContext context, Hotspot h, Entry entry) => Container(
    width: 280,
    decoration: BoxDecoration(
      color: tokensOf(context).surface,
      border: Border(left: BorderSide(color: tokensOf(context).border)),
    ),
    child: ListView(
      padding: const EdgeInsets.all(Space.l),
      children: [
        Text(h.label, style: Theme.of(context).textTheme.bodySmall),
        Heading(entry.title),
        Text(entry.oneLine.text),
        const SizedBox(height: Space.s),
        Text(entry.summary.text),
        const SizedBox(height: Space.m),
        OutlinedButton(onPressed: () => widget.onOpenEntry(entry.id), child: const Text('Open entry')),
        TextButton(onPressed: () => setState(() => _selected = null), child: const Text('Close panel')),
      ],
    ),
  );
}
