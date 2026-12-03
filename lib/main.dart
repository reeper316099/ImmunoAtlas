/// Entry point: load content and saved settings, then start the app.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/content_loader.dart';
import 'data/progress_store.dart';
import 'domain/progress/progress.dart';

/// Loads everything before the first frame. The app still starts if settings cannot be read.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await loadContent(rootBundle);
  ProgressStore? store;
  var progress = const Progress();
  String? notice;
  try {
    store = ProgressStore(Directory((await getApplicationSupportDirectory()).path));
    final loaded = await store.load();
    progress = loaded.progress;
    if (loaded case Recovered(:final setAside)) {
      notice = 'Your saved progress was damaged, so it was set aside as $setAside and a new file was started.';
    }
  } on Exception {
    store = null;
    notice = 'Saved progress is not available, so settings will not be remembered this time.';
  }
  runApp(ImmunoAtlasApp(content: content, store: store, progress: progress, startupNotice: notice));
}
