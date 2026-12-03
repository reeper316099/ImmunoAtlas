/// Graph walks over entry relations.
library;

/// Every node reachable from [start] by following [parents] one or more times. Safe on loops.
Set<String> ancestors(String start, Map<String, List<String>> parents) {
  final seen = <String>{};
  final queue = [...?parents[start]];
  while (queue.isNotEmpty) {
    final next = queue.removeLast();
    if (seen.add(next)) queue.addAll(parents[next] ?? const []);
  }
  return seen;
}
