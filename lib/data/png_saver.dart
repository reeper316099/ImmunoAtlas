/// Writes an exported image where the user chooses in the system save dialog.
///
/// The dialog is a few lines of native code in each runner. The usual package for this pulls in `http`,
/// which our offline rule forbids.
library;

import 'dart:io';

import 'package:flutter/services.dart';

/// Largest image we will write.
const int maxPngBytes = 10 * 1024 * 1024;

/// Channel handled by macos/, windows/ and linux/ runner code.
const MethodChannel saveChannel = MethodChannel('immunoatlas/save');

/// Asks where to save; returns a message for the user, or null if they cancelled.
Future<String?> savePngWithDialog(Uint8List bytes, String suggestedName) async {
  if (bytes.length > maxPngBytes) return 'The image is too large to save.';
  try {
    final chosen = await saveChannel.invokeMethod<String>('choosePngPath', suggestedName);
    if (chosen == null) return null;
    final path = chosen.toLowerCase().endsWith('.png') ? chosen : '$chosen.png';
    await File(path).writeAsBytes(bytes, flush: true);
    return 'Saved to $path';
  } on Exception catch (e) {
    return 'Could not save the image: $e';
  }
}
