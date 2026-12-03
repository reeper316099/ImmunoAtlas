/// Saving with the native dialog replaced by a stand-in.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/data/png_saver.dart';

/// Runs saver tests.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Makes the fake dialog return [answer].
  void dialogReturns(String? answer) => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(saveChannel, (call) async => answer);

  test('writes to the chosen path and adds the extension', () async {
    final dir = Directory.systemTemp.createTempSync('immunoatlas_png');
    addTearDown(() => dir.deleteSync(recursive: true));
    dialogReturns('${dir.path}/picture');
    final message = await savePngWithDialog(Uint8List.fromList([1, 2, 3]), 'x.png');
    expect(message, contains('picture.png'));
    expect(File('${dir.path}/picture.png').readAsBytesSync(), [1, 2, 3]);
  });

  test('cancel is silent; oversize is refused; a bad path reports an error', () async {
    dialogReturns(null);
    expect(await savePngWithDialog(Uint8List(1), 'x.png'), isNull);
    expect(await savePngWithDialog(Uint8List(maxPngBytes + 1), 'x.png'), contains('too large'));
    dialogReturns('/no/such/folder/x.png');
    expect(await savePngWithDialog(Uint8List(1), 'x.png'), contains('Could not save'));
  });
}
