Iterable<T> Function<T>({
  required bool Function(L, R) match,
  required T Function(L, R) map,
}) smaller_nested_loop_join<L, R>({
  required Iterable<L> outer,
  required Iterable<R> inner,
}) {
  return <T>({
    required bool Function(L, R) match,
    required T Function(L, R) map,
  }) sync* {
    if (outer.length <= inner.length) {
      for (final o in outer) {
        for (final i in inner) {
          if (match(o, i)) {
            yield map(o, i);
          }
        }
      }
    } else {
      for (final i in inner) {
        for (final o in outer) {
          if (match(o, i)) {
            yield map(o, i);
          }
        }
      }
    }
  };
}
