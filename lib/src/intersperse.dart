extension IntersperseExtension<T> on Iterable<T> {
  /// Puts [element] between every element in list.
  ///
  /// Example:
  ///     final list1 = intersperse(2, <int>[]); // [];
  ///     final list2 = intersperse(2, [0]); // [0];
  ///     final list3 = intersperse(2, [0, 0]); // [0, 2, 0];
  ///
  /// Many:    x
  /// After:   x
  /// Next:    x
  /// Map:     x
  Iterable<T> intersperse(
    T element,
  ) sync* {
    final iterator = this.iterator;
    if (iterator.moveNext()) {
      yield iterator.current;
      while (iterator.moveNext()) {
        yield element;
        yield iterator.current;
      }
    }
  }

  /// Many:    o
  /// After:   x
  /// Next:    x
  /// Map:     x
  Iterable<T> intersperse_many(
    Iterable<T> element,
  ) sync* {
    final iterator = this.iterator;
    if (iterator.moveNext()) {
      yield iterator.current;
      while (iterator.moveNext()) {
        yield* element;
        yield iterator.current;
      }
    }
  }

  /// Many:    o
  /// After:   o
  /// Next:    x
  /// Map:     x
  Iterable<T> intersperse_many_after(
    Iterable<T> Function(T previous) element,
  ) sync* {
    final iterator = this.iterator;
    if (iterator.moveNext()) {
      T previous = iterator.current;
      yield previous;
      while (iterator.moveNext()) {
        yield* element(previous);
        previous = iterator.current;
        yield previous;
      }
    }
  }

  /// Many:    o
  /// After:   o
  /// Next:    x
  /// Map:     o
  Iterable<R> intersperse_many_after_map<R>(
    Iterable<R> Function(T previous) element,
    Iterable<R> Function(T) map,
  ) sync* {
    final iterator = this.iterator;
    if (iterator.moveNext()) {
      T previous = iterator.current;
      yield* map(previous);
      while (iterator.moveNext()) {
        yield* element(previous);
        previous = iterator.current;
        yield* map(previous);
      }
    }
  }

  /// Many:    o
  /// After:   o
  /// Next:    o
  /// Map:     o
  Iterable<R> intersperse_many_between_map<R>(
    Iterable<R> Function(T previous, T next) element,
    Iterable<R> Function(T) map,
  ) sync* {
    final iterator = this.iterator;
    if (iterator.moveNext()) {
      T last = iterator.current;
      yield* map(last);
      while (iterator.moveNext()) {
        final next = iterator.current;
        yield* element(last, next);
        last = next;
        yield* map(last);
      }
    }
  }

  /// Many:    x
  /// After:   x
  /// Map:     o
  Iterable<R> intersperse_map<R>(
    R element,
    R Function(T) map,
  ) sync* {
    final iterator = this.iterator;
    if (iterator.moveNext()) {
      T last = iterator.current;
      yield map(last);
      while (iterator.moveNext()) {
        yield element;
        last = iterator.current;
        yield map(last);
      }
    }
  }

  /// Many:    o
  /// After:   x
  /// Map:     o
  Iterable<R> intersperse_map_many<R>(
    R element,
    Iterable<R> Function(T) map,
  ) sync* {
    final iterator = this.iterator;
    if (iterator.moveNext()) {
      T last = iterator.current;
      yield* map(last);
      while (iterator.moveNext()) {
        yield element;
        last = iterator.current;
        yield* map(last);
      }
    }
  }

  /// Puts [element] between every element in list and at the bounds of list.
  ///
  /// Example:
  ///     final list1 = intersperseOuter(2, <int>[]); // [];
  ///     final list2 = intersperseOuter(2, [0]); // [2, 0, 2];
  ///     final list3 = intersperseOuter(2, [0, 0]); // [2, 0, 2, 0, 2];
  Iterable<T> intersperse_outer(
    T element,
  ) sync* {
    final iterator = this.iterator;
    if (this.isNotEmpty) {
      yield element;
    }
    while (iterator.moveNext()) {
      yield iterator.current;
      yield element;
    }
  }

  /// Same as intersperseOuter, but adds an item only to the end.
  Iterable<T> intersperse_outer_right(
    T element,
  ) sync* {
    final iterator = this.iterator;
    while (iterator.moveNext()) {
      yield iterator.current;
      yield element;
    }
  }

  /// Same as intersperseOuter, but adds an item only to the front.
  Iterable<T> intersperse_outer_left(
    T element,
  ) sync* {
    final iterator = this.iterator;
    while (iterator.moveNext()) {
      yield element;
      yield iterator.current;
    }
  }
}

class Intersperse<T> {
  final Iterable<T> sequence;

  const Intersperse({
    required this.sequence,
  });

  Iterable<T> call(
    T value,
  ) {
    return sequence.intersperse(value);
  }
}
