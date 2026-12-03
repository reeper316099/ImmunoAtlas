/// Saves progress to one local JSON file without ever leaving it half written.
library;

import 'dart:convert';
import 'dart:io';

import '../domain/models/reader.dart';
import '../domain/progress/progress.dart';

/// Outcome of loading progress.
sealed class LoadResult {
  const LoadResult(this.progress);

  final Progress progress;
}

/// Loaded normally, or there was nothing saved yet.
final class Loaded extends LoadResult {
  const Loaded(super.progress);
}

/// The file was unreadable; it was kept at [setAside] and progress starts fresh.
final class Recovered extends LoadResult {
  const Recovered(this.setAside) : super(const Progress());

  final String setAside;
}

/// Reads and writes `progress.json` inside [directory].
class ProgressStore {
  ProgressStore(this.directory);

  final Directory directory;
  Future<void> _lastWrite = Future.value();

  File get _file => File('${directory.path}/progress.json');

  /// Loads saved progress; a damaged file is renamed rather than deleted. Never throws for bad content.
  Future<LoadResult> load() async {
    if (!await _file.exists()) return const Loaded(Progress());
    try {
      return Loaded(Progress.fromJson(jsonDecode(await _file.readAsString())));
    } on ContentFormatException {
      return _setAside();
    } on FormatException {
      return _setAside();
    } on FileSystemException {
      // Also covers bytes that are not valid UTF-8.
      return _setAside();
    }
  }

  /// Moves the damaged file out of the way.
  Future<Recovered> _setAside() async {
    final target = '${_file.path}.corrupt-${DateTime.now().microsecondsSinceEpoch}';
    await _file.rename(target);
    return Recovered(target);
  }

  /// Writes to a temporary file, then renames it over the old one. Saves run one at a time, in call order.
  Future<void> save(Progress progress) {
    final text = jsonEncode(progress.toJson());
    final write = _lastWrite.then((_) async {
      await directory.create(recursive: true);
      final temporary = File('${_file.path}.tmp');
      await temporary.writeAsString(text, flush: true);
      await temporary.rename(_file.path);
    });
    // A failed save must not block later ones; the caller still receives the error.
    _lastWrite = write.catchError((Object _) {});
    return write;
  }
}
