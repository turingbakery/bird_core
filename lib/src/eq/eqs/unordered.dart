import 'dart:collection';

import 'package:bird_core/eq.dart';

class UnorderedEqHash<E, T extends Iterable<E>> extends EqHashBase<T> {
  UnorderedEqHash(
    EqHash<E> elementEq,
  ) : super(
          UnorderedEq<E, T>(elementEq.equals, elementEq.hash).call,
          UnorderedHash<E, T>(elementEq.hash, elementEq.equals).call,
        );
}

class UnorderedEq<E, T extends Iterable<E>> implements Eq<T> {
  final int Function(E) hash;
  final bool Function(E, E) eq;

  const UnorderedEq(
    this.eq,
    this.hash,
  );

  bool call(
    T elements1,
    T elements2,
  ) {
    if (identical(elements1, elements2)) {
      return true;
    } else {
      final counts = HashMap<E, int>(equals: eq, hashCode: hash);
      var length = 0;
      for (final e in elements1) {
        final count = counts[e] ?? 0;
        counts[e] = count + 1;
        length++;
      }
      for (final e in elements2) {
        final count = counts[e];
        if (count == null || count == 0) {
          return false;
        }
        counts[e] = count - 1;
        length--;
      }
      return length == 0;
    }
  }

  @override
  bool Function(T e1, T e2) get equals => call;
}

class UnorderedHash<E, T extends Iterable<E>?> implements Hash<T> {
  static const int _HASH_MASK = 0x7fffffff;

  final int Function(E) hash_;
  final bool Function(E, E) eq;

  const UnorderedHash(
    this.hash_,
    this.eq,
  );

  int call(T elements) {
    if (elements == null) {
      return null.hashCode;
    } else {
      var hash = 0;
      for (final element in elements) {
        final c = hash_(element);
        hash = (hash + c) & _HASH_MASK;
      }
      hash = (hash + (hash << 3)) & _HASH_MASK;
      hash ^= hash >> 11;
      hash = (hash + (hash << 15)) & _HASH_MASK;
      return hash;
    }
  }

  @override
  int Function(T e) get hash => call;
}
