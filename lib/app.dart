/// Root widget: theme choice and its persistence.
library;

import 'package:material_ui/material_ui.dart';

import 'data/content_loader.dart';
import 'data/file_saver.dart';
import 'data/link_opener.dart';
import 'data/progress_store.dart';
import 'domain/progress/progress.dart';
import 'ui/diagrams/viewer_page.dart';
import 'ui/shell/shell.dart';
import 'ui/theme/motion_preference.dart';
import 'ui/theme/theme.dart';

/// The application. Theme follows the system until the user toggles it, then the choice is saved.
class ImmunoAtlasApp extends StatefulWidget {
  const ImmunoAtlasApp({
    super.key,
    required this.content,
    this.store,
    this.progress = const Progress(),
    this.openLink = openExternalLink,
    this.savePng = saveWithDialog,
    this.startupNotice,
  });

  final ContentState content;
  final ProgressStore? store;
  final Progress progress;
  final Future<bool> Function(String url) openLink;
  final String? startupNotice;
  final SavePng savePng;

  /// Creates the root state.
  @override
  State<ImmunoAtlasApp> createState() => _ImmunoAtlasAppState();
}

/// Owns the progress value.
class _ImmunoAtlasAppState extends State<ImmunoAtlasApp> {
  late final ValueNotifier<Progress> _progress = ValueNotifier(widget.progress);

  /// Releases the notifier.
  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  /// Replaces progress and saves it. A failed save only means it is not remembered.
  Future<void> _update(Progress next) async {
    _progress.value = next;
    try {
      await widget.store?.save(_progress.value);
    } on Exception catch (e) {
      debugPrint('could not save progress: $e');
    }
  }

  /// Flips the theme.
  Future<void> _toggleDark(bool currentlyDark) {
    final p = _progress.value;
    return _update(Progress(cards: p.cards, history: p.history, darkMode: !currentlyDark));
  }

  /// Rebuilds when settings change.
  @override
  Widget build(BuildContext context) => MotionPreference(
    child: ValueListenableBuilder(
      valueListenable: _progress,
      builder: (context, progress, _) => MaterialApp(
        title: 'ImmunoAtlas',
        debugShowCheckedModeBanner: false,
        themeAnimationDuration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? Duration.zero : Motion.base,
        themeAnimationCurve: Motion.ease,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: switch (progress.darkMode) {
          null => ThemeMode.system,
          true => ThemeMode.dark,
          false => ThemeMode.light,
        },
        home: Builder(
          builder: (context) => Shell(
            content: widget.content,
            progress: progress,
            onProgress: _update,
            openLink: widget.openLink,
            savePng: widget.savePng,
            startupNotice: widget.startupNotice,
            onToggleDark: () => _toggleDark(Theme.of(context).brightness == Brightness.dark),
          ),
        ),
      ),
    ),
  );
}
