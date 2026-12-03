/// Writes an export where the user chooses in the system save dialog.
///
/// The dialog is a few lines of native code in each runner. The usual package for this pulls in `http`,
/// which our offline rule forbids.
library;

import 'dart:io';

import 'package:flutter/services.dart';

/// Largest file we will write, by allowed extension.
const Map<String, int> maxExportBytes = {'png': 10 * 1024 * 1024, 'pdf': 20 * 1024 * 1024, 'csv': 2 * 1024 * 1024};

/// Channel handled by macos/, windows/ and linux/ runner code.
const MethodChannel saveChannel = MethodChannel('immunoatlas/save');

/// Asks where to save; returns a message for the user, or null if they cancelled.
Future<String?> saveWithDialog(Uint8List bytes, String suggestedName) async {
  final extension = suggestedName.split('.').last.toLowerCase();
  final limit = maxExportBytes[extension];
  if (limit == null) return 'That file type cannot be exported.';
  if (bytes.length > limit) return 'The file is too large to save.';
  try {
    final chosen = await saveChannel.invokeMethod<String>('choosePath', suggestedName);
    if (chosen == null) return null;
    final path = chosen.toLowerCase().endsWith('.$extension') ? chosen : '$chosen.$extension';
    await File(path).writeAsBytes(bytes, flush: true);
    return 'Saved to $path';
  } on Exception catch (e) {
    return 'Could not save the file: $e';
  }
}
