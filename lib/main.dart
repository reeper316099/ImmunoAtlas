/// Entry point: load the bundled content, then start the app.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/content_loader.dart';

/// Loads content before the first frame so the UI never sees a half-loaded state.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ImmunoAtlasApp(content: await loadContent(rootBundle)));
}
