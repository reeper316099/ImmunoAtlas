/// App-wide theme and root widget.
library;

import 'package:material_ui/material_ui.dart';

import 'data/content_loader.dart';
import 'ui/shell/shell.dart';

/// Root widget. Theme follows the system until the user toggles it.
class ImmunoAtlasApp extends StatefulWidget {
  const ImmunoAtlasApp({super.key, required this.content});

  final ContentState content;

  /// Creates the root state.
  @override
  State<ImmunoAtlasApp> createState() => _ImmunoAtlasAppState();
}

/// Owns the theme mode.
class _ImmunoAtlasAppState extends State<ImmunoAtlasApp> {
  final ValueNotifier<ThemeMode> _mode = ValueNotifier(ThemeMode.system);

  /// Releases the notifier.
  @override
  void dispose() {
    _mode.dispose();
    super.dispose();
  }

  /// Builds a light or dark theme from the primary indigo.
  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3730A3), brightness: brightness),
  );

  /// Rebuilds the app when the theme mode changes.
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _mode,
    builder: (context, mode, _) => MaterialApp(
      title: 'ImmunoAtlas',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: mode,
      home: Builder(
        builder: (context) => Shell(
          content: widget.content,
          onToggleDark: () =>
              _mode.value = Theme.of(context).brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
        ),
      ),
    ),
  );
}
