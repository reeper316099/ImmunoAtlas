/// Saving, reloading and recovering the progress file.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/data/progress_store.dart';
import 'package:immunoatlas/domain/progress/progress.dart';
import 'package:immunoatlas/domain/srs/scheduler.dart';

/// Runs store tests.
void main() {
  late Directory dir;
  late ProgressStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('immunoatlas_progress');
    store = ProgressStore(Directory('${dir.path}/nested'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  File file() => File('${dir.path}/nested/progress.json');

  test('starts empty and round-trips', () async {
    expect((await store.load()).progress.cards, isEmpty);
    await store.save(const Progress(darkMode: true).record('card1', Rating.easy, 10));
    final loaded = await store.load();
    expect(loaded, isA<Loaded>());
    expect(loaded.progress.darkMode, isTrue);
    expect(loaded.progress.cards['card1']?.dueDay, 11);
    expect(loaded.progress.history.single, (cardId: 'card1', day: 10, rating: Rating.easy));
  });

  test('overlapping saves finish in order and leave no temporary file', () async {
    var progress = const Progress();
    final saves = <Future<void>>[];
    for (var i = 0; i < 25; i++) {
      progress = progress.record('c$i', Rating.good, i);
      saves.add(store.save(progress));
    }
    await Future.wait(saves);
    expect((await store.load()).progress.cards, hasLength(25));
    expect(File('${file().path}.tmp').existsSync(), isFalse);
  });

  final damaged = <String, List<int>>{
    'truncated JSON': '{"version":1,"cards":['.codeUnits,
    'wrong shape': '[1,2,3]'.codeUnits,
    'unknown version': '{"version":99}'.codeUnits,
    'not UTF-8': [0xff, 0xfe, 0x00, 0x81],
    'empty': <int>[],
  };
  for (final MapEntry(key: name, value: bytes) in damaged.entries) {
    test('sets aside a damaged file: $name', () async {
      file()
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes);
      final result = await store.load();
      expect(result, isA<Recovered>());
      if (result is Recovered) expect(File(result.setAside).readAsBytesSync(), bytes);
      expect(file().existsSync(), isFalse);
      await store.save(const Progress());
      expect(await store.load(), isA<Loaded>());
    });
  }

  test('a failed save reports the error and does not block the next one', () async {
    final blocker = File('${dir.path}/nested')..writeAsStringSync('a file where the folder should be');
    await expectLater(store.save(const Progress()), throwsA(isA<FileSystemException>()));
    blocker.deleteSync();
    await store.save(const Progress(darkMode: false));
    expect((await store.load()).progress.darkMode, isFalse);
  });
}
