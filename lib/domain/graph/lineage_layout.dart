/// Lays out "where cells come from" as a tree, top to bottom.
///
/// Idea: leaves take consecutive columns from left to right and each parent sits midway between its first
/// and last child. Subtrees therefore own separate column ranges, so two nodes never overlap.
library;

/// A placed node. [x] is in columns, [depth] in rows.
typedef Placed = ({String id, double x, int depth});

/// A parent-to-child link.
typedef Edge = ({String parent, String child});

/// The finished layout.
class Lineage {
  const Lineage({required this.nodes, required this.treeEdges, required this.extraEdges});

  final List<Placed> nodes;
  final List<Edge> treeEdges;

  /// Further parents of a node. Real lineage is not a strict tree; these are drawn differently.
  final List<Edge> extraEdges;
}

/// [parents] maps each id to its parent ids, primary parent first. Unknown parents are ignored.
Lineage layoutLineage(Map<String, List<String>> parents) {
  final ids = parents.keys.toList()..sort();
  final children = <String, List<String>>{};
  final roots = <String>[];
  final treeEdges = <Edge>[];
  final extraEdges = <Edge>[];
  for (final id in ids) {
    final known = [
      for (final p in parents[id] ?? const <String>[])
        if (parents.containsKey(p)) p,
    ];
    if (known.isEmpty) {
      roots.add(id);
      continue;
    }
    children.putIfAbsent(known.first, () => []).add(id);
    treeEdges.add((parent: known.first, child: id));
    extraEdges.addAll([for (final p in known.skip(1)) (parent: p, child: id)]);
  }

  final nodes = <Placed>[];
  var column = 0;

  /// Places a subtree and returns the x of its root.
  double place(String id, int depth) {
    final xs = [for (final child in children[id] ?? const <String>[]) place(child, depth + 1)];
    final x = xs.isEmpty ? (column++).toDouble() : (xs.first + xs.last) / 2;
    nodes.add((id: id, x: x, depth: depth));
    return x;
  }

  for (final root in roots) {
    place(root, 0);
  }
  // Nodes in a loop are never reached from a root.
  if (nodes.length != ids.length) throw ArgumentError('lineage contains a loop');
  nodes.sort((a, b) => a.depth != b.depth ? a.depth.compareTo(b.depth) : a.x.compareTo(b.x));
  return Lineage(nodes: nodes, treeEdges: treeEdges, extraEdges: extraEdges);
}
