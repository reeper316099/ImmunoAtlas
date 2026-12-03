/// Strict access to decoded JSON: every field is type-checked and unknown fields are rejected.
library;

/// A content file did not match the expected shape.
class ContentFormatException implements Exception {
  ContentFormatException(this.message);

  final String message;

  /// Returns the message so errors read cleanly in tool output.
  @override
  String toString() => message;
}

/// Wraps one JSON object and remembers its location for error messages.
class Reader {
  Reader._(this.where, this._map);

  final String where;
  final Map<String, Object?> _map;
  final Set<String> _used = {};

  /// Checks that [value] is a JSON object, runs [read] on it, then rejects any field that was not read.
  static T object<T>(Object? value, String where, T Function(Reader r) read) {
    if (value is! Map<String, Object?>) throw ContentFormatException('$where: expected an object');
    final reader = Reader._(where, value);
    final result = read(reader);
    final unknown = value.keys.toSet().difference(reader._used);
    if (unknown.isNotEmpty) throw ContentFormatException('$where: unknown field(s) ${unknown.join(', ')}');
    return result;
  }

  /// Marks a field as read and returns its raw value.
  Object? raw(String key) {
    _used.add(key);
    return _map[key];
  }

  /// Fails with the field's location.
  Never _fail(String key, String expected) => throw ContentFormatException('$where.$key: expected $expected');

  /// A required, non-blank string.
  String string(String key) {
    final v = raw(key);
    return v is String && v.trim().isNotEmpty ? v : _fail(key, 'a non-empty string');
  }

  /// A string that may be absent.
  String? optionalString(String key) => raw(key) == null ? null : string(key);

  /// A required boolean.
  bool boolean(String key) {
    final v = raw(key);
    return v is bool ? v : _fail(key, 'true or false');
  }

  /// A required whole number.
  int integer(String key) {
    final v = raw(key);
    return v is int ? v : _fail(key, 'a whole number');
  }

  /// A required list.
  List<Object?> list(String key) {
    final v = raw(key);
    return v is List<Object?> ? v : _fail(key, 'a list');
  }

  /// A list of strings; absent means empty.
  List<String> strings(String key) {
    if (raw(key) == null) return const [];
    return [for (final v in list(key)) v is String && v.isNotEmpty ? v : _fail(key, 'a list of strings')];
  }

  /// A list of numbers with an exact length.
  List<double> numbers(String key, int length) {
    final v = list(key);
    if (v.length != length) _fail(key, '$length numbers');
    return [for (final n in v) n is num ? n.toDouble() : _fail(key, '$length numbers')];
  }

  /// A list of objects, each parsed by [read]; absent means empty.
  List<T> objects<T>(String key, T Function(Reader r) read) {
    if (raw(key) == null) return const [];
    return [for (final (i, v) in list(key).indexed) Reader.object(v, '$where.$key[$i]', read)];
  }

  /// A string that must name one value of an enum.
  T oneOf<T extends Enum>(String key, List<T> values) {
    final name = string(key);
    for (final v in values) {
      if (v.name == name) return v;
    }
    _fail(key, 'one of ${values.map((v) => v.name).join(', ')}');
  }
}
