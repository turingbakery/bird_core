/// Iterates over both iterables and returns
/// matching results.
///
/// Picking the smaller set as outer will
/// be more efficient.
Iterable<T> Function<T>({
  required bool Function(L, R) match,
  required T Function(L, R) map,
}) nested_loop_join<L, R>({
  required Iterable<L> outer,
  required Iterable<R> inner,
}) {
  return <T>({
    required bool Function(L, R) match,
    required T Function(L, R) map,
  }) sync* {
    for (final outer_item in outer) {
      for (final inner_item in inner) {
        if (match(outer_item, inner_item)) {
          yield map(outer_item, inner_item);
        }
      }
    }
  };
}
