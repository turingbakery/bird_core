typedef Callback<T> = void Function(T);

typedef Transformer<T> = T Function(T);

/// Prefer throwing [WeakTypeSystemError]s instead of
/// Exceptions that say 'Invalid State'.
///
/// This error is meant to mark branches that
/// should never be reached and the type system:
///  - is not capable of encoding that constraint
///  - the author doesn't know how to do that
///  - a type-safe solution would have significant
///    overhead, e.g.
///     • simulated peano arithmetic on the type level
///       to express arbitrary numbers as types
///     • more than two phantom types
///     • simulated higher kinded types
///
/// The way to fix these errors is to carefully
/// inspect the code to see where the constraints
/// that the type system is not capable of enforcing
/// are being broken.
class WeakTypeSystemError implements Error {
  final String? description;
  @override
  final StackTrace? stackTrace;

  WeakTypeSystemError([
    this.description,
  ]) : stackTrace = StackTrace.current;

  @override
  String toString() => 'WeakTypeSystemError{' + (description ?? "") + '}';
}

List<T> prevent_concurrent_modification_error<T>(
  Iterable<T> iterable,
) {
  return iterable.toList();
}

extension IterableOption<T> on Iterable<T> {
  T at(
    int index,
  ) {
    return elementAt(index);
  }

  T? get last_or_null {
    if (this.isEmpty) {
      return null;
    } else {
      return this.last;
    }
  }

  T? get first_or_null {
    if (this.isEmpty) {
      return null;
    } else {
      return this.first;
    }
  }

  // TODO Exception that stops the mapping?
  Iterable<E> map_indexed<E>(
    E Function(int index, T item) f,
  ) sync* {
    var index = 0;
    for (final T item in this) {
      yield f(index, item);
      index = index + 1;
    }
  }

  // TODO Exception that stops the mapping?
  Iterable<E> expand_indexed<E>(
    Iterable<E> Function(int index, T item) f,
  ) sync* {
    var index = 0;
    for (final T item in this) {
      yield* f(index, item);
      index = index + 1;
    }
  }

  // TODO optional bool/Exception that stops the for each?
  void for_each_indexed(
    void Function(int index, T item) f,
  ) {
    var index = 0;
    for (final T item in this) {
      f(index, item);
      index = index + 1;
    }
  }
}

extension MatchNull<T extends Object> on T? {
  // TODO deprecate and remove once i use pattern matching?
  R match_nil<R>({
    required R Function(Null) nil,
    required R Function(T) notnil,
  }) {
    final self = this;
    if (self == null) {
      return nil(null);
    } else {
      return notnil(self);
    }
  }
}

bool Function(T b) safe_identical<T>(
  T a,
) {
  return (b) {
    return identical(a, b);
  };
}

R threeway_comp<R>({
  required int l,
  required int r,
  required R Function() greater,
  required R Function() less,
  required R Function() eq,
}) {
  if (l > r) {
    return greater();
  } else if (l < r) {
    return less();
  } else {
    assert(l == r, "");
    return eq();
  }
}

int distance(
  int a,
  int b,
) => b - a;

List<R> momap<I, M, R>({
  required List<I> list,
  required M start,
  required M Function(M, M) cat,
  required M Function(I) map,
  required R Function({required I value, required M start, required M mid, required M end}) build,
}) {
  final result = <R>[];
  M init = start;
  for (final e in list) {
    final mid = map(e);
    final end = cat(init, mid);
    result.add(build(value: e, start: init, mid: mid, end: end));
    init = end;
  }
  return result;
}
