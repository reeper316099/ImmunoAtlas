/// Browser-style back and forward history.
library;

/// A visited list with a cursor.
class History<T> {
  History(T first) : _items = [first];

  final List<T> _items;
  int _at = 0;

  T get current => _items[_at];
  bool get canGoBack => _at > 0;
  bool get canGoForward => _at < _items.length - 1;

  /// Visits a new place, discarding anything ahead of the cursor.
  void go(T item) {
    if (item == current) return;
    _items
      ..removeRange(_at + 1, _items.length)
      ..add(item);
    _at++;
  }

  /// Moves one step back if possible.
  void back() {
    if (canGoBack) _at--;
  }

  /// Moves one step forward if possible.
  void forward() {
    if (canGoForward) _at++;
  }
}
