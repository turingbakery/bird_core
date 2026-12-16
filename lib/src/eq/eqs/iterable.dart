import 'package:bird_core/eq.dart';

/// Equality on iterables.
///
/// Two iterables are equal if they have the same elements in the same order.
///
/// The [equals] and [hash] methods accepts `null` values,
/// even if the isValidKey returns `false` for `null`.
/// The [hash] of `null` is `null.hashCode`.
class IterableEqHash<T> extends EqHashBase<Iterable<T>> {
  IterableEqHash(
    IterableEq<T> eq,
    IterableHash<T> hash,
  ) : super(eq.call, hash.call);
}

class IterableEq<E> {
  final bool Function(E, E) _elementEquality;

  const IterableEq(
    this._elementEquality,
  );

  bool call(Iterable<E> elements1, Iterable<E> elements2) {
    if (identical(elements1, elements2)) {
      return true;
    }
    final it1 = elements1.iterator;
    final it2 = elements2.iterator;
    for (;;) {
      final hasNext = it1.moveNext();
      if (hasNext != it2.moveNext()) {
        return false;
      }
      if (!hasNext) {
        return true;
      }
      if (!_elementEquality(it1.current, it2.current)) {
        return false;
      }
    }
  }
}

class IterableHash<E> {
  static const int _HASH_MASK = 0x7fffffff;

  final int Function(E) _elementHash;

  const IterableHash(
    this._elementHash,
  );

  int call(
    Iterable<E> elements,
  ) {
    // Jenkins's one-at-a-time hash function.
    var hash = 0;
    for (final element in elements) {
      final c = _elementHash(element);
      hash = (hash + c) & _HASH_MASK;
      hash = (hash + (hash << 10)) & _HASH_MASK;
      hash ^= hash >> 6;
    }
    hash = (hash + (hash << 3)) & _HASH_MASK;
    hash ^= hash >> 11;
    hash = (hash + (hash << 15)) & _HASH_MASK;
    return hash;
  }
}
