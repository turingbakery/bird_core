import 'dart:collection';

Iterable<T> bfs_traversal<T>({
  required T value,
  required Iterable<T> Function(T) children,
}) sync* {
  // Start with the root.
  Iterable<T> _nodes = [value];
  // While there are nodes left.
  while (_nodes.isNotEmpty) {
    // Yield current 'level' of nodes.
    yield* _nodes;
    // Expand each nodes children.
    _nodes = _nodes.expand(children);
  }
}

// TODO make this stack safe.
Iterable<T> pre_order_n_traversal<T>(
  T self,
  Iterable<T> Function(T) children,
) sync* {
  yield self;
  for (final child in children(self)) {
    yield* pre_order_n_traversal(child, children);
  }
}

// TODO make this stack safe.
Iterable<U> pre_order_n_map_traversal<U, T>(
  T self,
  Iterable<T> Function(T) children,
  U Function(T) map,
) sync* {
  yield map(self);
  for (final child in children(self)) {
    yield* pre_order_n_map_traversal<U, T>(child, children, map);
  }
}

// TODO add an inOrderMap version for types that have n children.
Iterable<T> in_order_traversal<T>(
  T self,
  T? Function(T) left,
  T? Function(T) right,
) sync* {
  // Keep an explicit stack.
  final stack = ListQueue.of(<T>[]);
  // Current cursor.
  T? current = self;
  // While the cursor exists and there are elements left.
  while (current != null || stack.isNotEmpty) {
    // As long as the cursor exists, move to the leftmost item.
    while (current != null) {
      // Add the cursor to the stack.
      stack.add(current);
      // Move to the left.
      current = left(current);
    }
    // Take an element from the stack.
    final _temp = stack.removeLast();
    // Visit that element.
    yield _temp;
    // Move to right.
    current = right(_temp);
  }
}

// TODO move this to tree base
// TODO add an inOrderNMap version for types that have n children.
Iterable<U> in_order_map_traversal<U, T>(
  T self,
  T? Function(T) left,
  T? Function(T) right,
  U Function(T) map,
) sync* {
  final stack = ListQueue.of(<T>[]);
  T? current = self;
  while (current != null || stack.isNotEmpty) {
    while (current != null) {
      stack.add(current);
      current = left(current);
    }
    final _temp = stack.removeLast();
    yield map(_temp);
    current = right(_temp);
  }
}

/// Same as [bfs_traversal], but each level also comes with an annotation of what level it is.
/// [depth] denotes the starting level.
Iterable<MapEntry<int, Iterable<T>>> level_bundled_bfs_traversal<T>(
  T self,
  Iterable<T> Function(T) selector, [
  int depth = 0,
]) sync* {
  MapEntry<int, Iterable<T>> _nodes = MapEntry(depth, [self]);
  while (_nodes.value.isNotEmpty) {
    yield _nodes;
    _nodes = MapEntry(_nodes.key + 1, _nodes.value.expand(selector));
  }
}

/// Same as [bfs_traversal], but levels are bundled up into iterables.
Iterable<Iterable<T>> bundled_bfs_traversal<T>(
  T self,
  Iterable<T> Function(T) selector,
) sync* {
  Iterable<T> _nodes = [self];
  while (_nodes.isNotEmpty) {
    yield _nodes;
    _nodes = _nodes.expand(selector);
  }
}

/// Same as [bfs_traversal], but each level also comes with an annotation of what level it is.
/// [depth] denotes the starting depth which defaults to 0.
Iterable<MapEntry<int, Iterable<U>>> bundled_bfs2_traversal<U, T extends U>(
  T self,
  Iterable<U> Function(U) selector, [
  int depth = 0,
]) sync* {
  MapEntry<int, Iterable<U>> _nodes = MapEntry(depth, [self]);
  while (_nodes.value.isNotEmpty) {
    yield _nodes;
    _nodes = MapEntry(_nodes.key + 1, _nodes.value.expand((c) => selector(c)));
  }
}
