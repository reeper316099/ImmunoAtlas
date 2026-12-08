/// Development only: every shared component and state, in both themes. The app never imports this,
/// so it is not in release builds. Run: flutter run -d macos -t lib/dev/component_gallery.dart
library;

import 'package:material_ui/material_ui.dart';

import '../ui/encyclopedia/common.dart';
import '../ui/theme/components.dart';
import '../ui/theme/theme.dart';

/// Starts the gallery on its own.
void main() => runApp(const GalleryApp());

/// The gallery with a theme switch.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key, this.dark = false});

  final bool dark;

  /// Creates the state.
  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

/// Holds the theme choice.
class _GalleryAppState extends State<GalleryApp> {
  late bool _dark = widget.dark;

  /// Builds the page.
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: Builder(builder: (context) => _page(context))),
  );

  /// A titled group.
  Widget _group(String title, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Heading(title),
      Wrap(spacing: Space.m, runSpacing: Space.m, crossAxisAlignment: WrapCrossAlignment.center, children: children),
    ],
  );

  /// Every component.
  Widget _page(BuildContext context) {
    final t = tokensOf(context);
    // Pointer and focus states are forced so they can be seen standing still.
    const states = <String, Set<WidgetState>>{
      'Normal': {},
      'Hover': {WidgetState.hovered},
      'Pressed': {WidgetState.pressed},
      'Focus': {WidgetState.focused},
    };
    List<Widget> row(String kind, Widget Function(String, WidgetStatesController?, VoidCallback?) make) => [
      for (final MapEntry(key: name, value: set) in states.entries)
        make('$kind $name', WidgetStatesController({...set}), () {}),
      make('$kind Disabled', null, null),
    ];
    return ListView(
      padding: const EdgeInsets.all(Space.xxl),
      children: [
        Row(
          children: [
            const Expanded(child: Heading('Components', large: true)),
            OutlinedButton(
              onPressed: () => setState(() => _dark = !_dark),
              child: Text(_dark ? 'Light mode' : 'Dark mode'),
            ),
          ],
        ),
        _group('Primary', row('Primary', (l, c, f) => FilledButton(statesController: c, onPressed: f, child: Text(l)))),
        _group(
          'Secondary',
          row('Secondary', (l, c, f) => OutlinedButton(statesController: c, onPressed: f, child: Text(l))),
        ),
        _group('Ghost', row('Ghost', (l, c, f) => TextButton(statesController: c, onPressed: f, child: Text(l)))),
        _group('Danger', [
          FilledButton(style: dangerFilled(t), onPressed: () {}, child: const Text('Erase')),
          OutlinedButton(style: dangerOutlined(t), onPressed: () {}, child: const Text('Reset progress')),
          OutlinedButton(style: dangerOutlined(t), onPressed: null, child: const Text('Reset disabled')),
        ]),
        _group('Choices', [
          Segmented(
            children: [
              for (final (i, label) in ['Cells', 'Molecules', 'Processes'].indexed)
                ChoiceChip(label: Text(label), selected: i == 0, showCheckmark: false, onSelected: (_) {}),
            ],
          ),
          FilterChip(label: const Text('Layer: shapes'), selected: true, onSelected: (_) {}),
          FilterChip(label: const Text('Layer: labels'), selected: false, onSelected: (_) {}),
          const ChoiceChip(label: Text('Disabled'), selected: false),
          ActionChip(label: const Text('Helper T cell'), onPressed: () {}),
        ]),
        _group('Inputs', [
          const SizedBox(
            width: 220,
            child: TextField(decoration: InputDecoration(hintText: 'Empty')),
          ),
          const SizedBox(
            width: 220,
            child: TextField(decoration: InputDecoration(errorText: 'What is wrong and how to fix it')),
          ),
          const SizedBox(width: 220, child: TextField(enabled: false)),
          DropdownButton<String>(
            hint: const Text('Choose'),
            items: const [DropdownMenuItem(value: 'a', child: Text('Option'))],
            onChanged: (_) {},
          ),
        ]),
        _group('Notices', [
          for (final label in [
            'Draft',
            'Simplified',
            'Sources differ',
            'Educational only',
            'Correct',
            '1 of 3 correct',
          ])
            SizedBox(
              width: 380,
              child: Notice(label: label, text: 'Sample wording for this kind of notice.'),
            ),
        ]),
        _group('Cards, lists and badges', [
          SizedBox(
            width: 260,
            child: LiftCard(
              onTap: () {},
              child: const Padding(padding: EdgeInsets.all(Space.l), child: Text('Clickable card')),
            ),
          ),
          DotBadge(color: t.granulocytes, label: 'Granulocyte'),
          DotBadge(color: t.monocytes, label: 'Monocyte or macrophage'),
          DotBadge(color: t.lymphocytes, label: 'Lymphocyte'),
          DotBadge(color: t.otherCells, label: 'Other'),
          SizedBox(
            width: 220,
            child: FocusRing(
              radius: Radii.medium,
              child: ListTile(title: const Text('Selected row'), selected: true, onTap: () {}),
            ),
          ),
          SizedBox(
            width: 220,
            child: ListTile(
              title: const Text(
                'A very long row title that does not fit',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {},
            ),
          ),
        ]),
        _group('Panel and row card', [
          const SizedBox(width: 380, child: Panel(children: [Text('A panel groups related things.')])),
          SizedBox(
            width: 380,
            child: RowCard(
              icon: Icons.layers_outlined,
              title: const Text('Row that opens something'),
              subtitle: const Text('With a second line'),
              onTap: () {},
            ),
          ),
        ]),
        _group('Progress, tooltip, toast and dialog', [
          const SizedBox(width: 240, child: LinearProgressIndicator(value: 0.4, semanticsLabel: 'Sample')),
          const Tooltip(message: 'Extra detail', child: Text('Hover for a tooltip')),
          OutlinedButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved.'))),
            child: const Text('Show toast'),
          ),
          OutlinedButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (dialog) => AlertDialog(
                title: const Text('Reset progress?'),
                content: const Text('This cannot be undone.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
                  FilledButton(
                    style: dangerFilled(t),
                    onPressed: () => Navigator.pop(dialog),
                    child: const Text('Erase'),
                  ),
                ],
              ),
            ),
            child: const Text('Show dialog'),
          ),
        ]),
        _group('Empty and error states', [
          SizedBox(
            width: 420,
            child: EmptyState(
              icon: Icons.search_off,
              title: 'No results',
              text: 'Try another spelling, or open the glossary.',
              action: OutlinedButton(onPressed: () {}, child: const Text('Open glossary')),
            ),
          ),
          const SizedBox(
            width: 420,
            child: EmptyState(
              icon: Icons.error_outline,
              title: 'Content could not be loaded',
              text: 'Please reinstall the app.',
            ),
          ),
        ]),
      ],
    );
  }
}
