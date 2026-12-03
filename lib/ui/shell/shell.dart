/// The desktop frame: left navigation, top search field, main area and keyboard shortcuts.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/content_loader.dart';
import '../../domain/navigation/history.dart';

/// Top-level destinations.
enum Destination {
  encyclopedia('Encyclopedia'),
  diagrams('Diagrams'),
  walkthroughs('Walkthroughs'),
  study('Study'),
  about('About');

  const Destination(this.title);

  final String title;
}

/// Hosts the current destination.
class Shell extends StatefulWidget {
  const Shell({super.key, required this.content, required this.onToggleDark});

  final ContentState content;
  final VoidCallback onToggleDark;

  /// Creates the shell state.
  @override
  State<Shell> createState() => _ShellState();
}

/// Tracks navigation history and search focus.
class _ShellState extends State<Shell> {
  final History<Destination> _history = History(Destination.encyclopedia);
  final FocusNode _search = FocusNode(debugLabel: 'search');

  /// Releases the focus node.
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Cmd on macOS, Ctrl elsewhere.
  SingleActivator _command(LogicalKeyboardKey key) {
    final mac = defaultTargetPlatform == TargetPlatform.macOS;
    return SingleActivator(key, meta: mac, control: !mac);
  }

  /// Builds the frame around the current page.
  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      _command(LogicalKeyboardKey.keyK): _search.requestFocus,
      _command(LogicalKeyboardKey.keyD): widget.onToggleDark,
      const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): () => setState(_history.back),
      const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): () => setState(_history.forward),
    },
    child: Focus(
      autofocus: true,
      child: Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 200,
              child: ListView(
                padding: const EdgeInsets.all(8),
                children: [
                  for (final d in Destination.values)
                    ListTile(
                      title: Text(d.title),
                      selected: d == _history.current,
                      onTap: () => setState(() => _history.go(d)),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      focusNode: _search,
                      decoration: const InputDecoration(
                        labelText: 'Search (not available yet)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  Expanded(child: _page(context, _history.current)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// Shows the content status for the selected destination.
  Widget _page(BuildContext context, Destination destination) {
    final message = switch (widget.content) {
      ContentReady(:final bundle) =>
        '${bundle.entries.length} entries and ${bundle.diagrams.length} diagrams are loaded. '
            'This section has not been built yet.',
      ContentFailed(:final details) =>
        kDebugMode
            ? 'Content failed to load:\n$details'
            : 'ImmunoAtlas could not load its content. Please reinstall the app.',
    };
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(destination.title, key: const ValueKey('page-heading'), style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(message),
      ],
    );
  }
}
