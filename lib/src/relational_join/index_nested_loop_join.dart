/// Same as nested_loop_join, but expects that an
/// index over [R] can provide all matching
/// children given an [L].
///
/// Picking the smaller set as outer will
/// be more efficient.
Iterable<T> Function<T>({
  required bool Function(L, R) match,
  required T Function(L, R) map,
}) index_nested_loop_join<L, R>({
  required Iterable<L> outer,
  required Iterable<R> Function(L) inner,
}) {
  return <T>({
    required bool Function(L, R) match,
    required T Function(L, R) map,
  }) sync* {
    for (final outer_item in outer) {
      for (final inner_item in inner(outer_item)) {
        if (match(outer_item, inner_item)) {
          yield map(outer_item, inner_item);
        }
      }
    }
  };
}
