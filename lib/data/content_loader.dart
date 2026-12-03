/// Loads the bundled content and validates it before the UI sees it.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models/bundle.dart';
import '../domain/models/reader.dart';
import '../domain/validation/content_validator.dart';

/// Outcome of loading content.
sealed class ContentState {
  const ContentState();
}

/// Content loaded and passed validation.
final class ContentReady extends ContentState {
  const ContentReady(this.bundle);

  final ContentBundle bundle;
}

/// Content could not be used; [details] is for developers.
final class ContentFailed extends ContentState {
  const ContentFailed(this.details);

  final String details;
}

/// Reads, parses and validates the compiled content asset.
Future<ContentState> loadContent(AssetBundle assets) async {
  try {
    final bundle = ContentBundle.fromJson(jsonDecode(await assets.loadString('assets/data/content.json')));
    final errors = validateContent(bundle);
    return errors.isEmpty ? ContentReady(bundle) : ContentFailed(errors.join('\n'));
  } on ContentFormatException catch (e) {
    return ContentFailed(e.message);
  } on FormatException catch (e) {
    return ContentFailed(e.message);
  } on Exception catch (e) {
    return ContentFailed(e.toString());
  }
}
