import 'dart:collection';

import 'package:bird_core/eq.dart';

// TODO • this is not the same as unorderedequality based set equality in collection. why?
class EqHashSet<E> extends EqHashBase<Set<E>> {
  static bool ceq<E>(
    Set<E> a,
    Set<E> b,
  ) => a.length == b.length && a.containsAll(b);

  static int chash<E>(
    Set<E> a,
  ) {
    /// Slow.
    // return Object.hashAll(
    //   a.map((final E e) => e.hashCode).toList()..sort(),
    // );
    /// Incorrect.
    // return Object.hashAll(a);
    /// Correct and Fast?
    const _HASH_MASK = 0x7fffffff;
    var hash = 0;
    for (final element in a) {
      final c = element.hashCode;
      hash = (hash + c) & _HASH_MASK;
    }
    hash = (hash + (hash << 3)) & _HASH_MASK;
    hash ^= hash >> 11;
    hash = (hash + (hash << 15)) & _HASH_MASK;
    return hash;
  }

  const EqHashSet()
      : super(
          ceq,
          chash,
        );
}

class EqHashSetCustom<E> extends EqHashBase<Set<E>> {
  static bool ceq<E>(
    Set<E> a,
    Set<E> b,
  ) => a.length == b.length && a.containsAll(b);

  static int chash<E>(
    EqHash<E> eqhash,
    Set<E> a,
  ) {
    /// Slow.
    // return Object.hashAll(
    //   a.map((final E e) => e.hashCode).toList()..sort(),
    // );
    /// Incorrect.
    // return Object.hashAll(a);
    /// Correct and Fast?
    const _HASH_MASK = 0x7fffffff;
    var hash = 0;
    for (final element in a) {
      final c = eqhash.hash(element);
      hash = (hash + c) & _HASH_MASK;
    }
    hash = (hash + (hash << 3)) & _HASH_MASK;
    hash ^= hash >> 11;
    hash = (hash + (hash << 15)) & _HASH_MASK;
    return hash;
  }

  EqHashSetCustom(
    EqHash<E> eqhash,
  ) : super(
    ceq,
    (a) => chash(eqhash, a),
  );
}

class EqHashLinkedHashSet<E> extends EqHashBase<LinkedHashSet<E>> {
  static bool ceq<E>(
    Set<E> a,
    Set<E> b,
  ) => a.length == b.length && a.containsAll(b);

  static int chash<E>(
    Set<E> a,
  ) {
    /// Slow.
    // return Object.hashAll(
    //   a.map((final E e) => e.hashCode).toList()..sort(),
    // );
    /// Incorrect.
    // return Object.hashAll(a);
    /// Correct and Fast?
    const _HASH_MASK = 0x7fffffff;
    var hash = 0;
    for (final element in a) {
      final c = element.hashCode;
      hash = (hash + c) & _HASH_MASK;
    }
    hash = (hash + (hash << 3)) & _HASH_MASK;
    hash ^= hash >> 11;
    hash = (hash + (hash << 15)) & _HASH_MASK;
    return hash;
  }

  const EqHashLinkedHashSet()
      : super(
          ceq,
          chash,
        );
}

class EqHashBigInt extends EqHashBase<BigInt> {
  static bool ceq(
    BigInt a,
    BigInt b,
  ) {
    return a == b;
  }

  static int chash(
    BigInt a,
  ) {
    return a.hashCode;
  }

  const EqHashBigInt()
      : super(
          ceq,
          chash,
        );
}

class EqHashEqHashSeetSet<E> extends EqHashBase<EqHashSeet<E>> {
  static bool ceq<E>(
    EqHashSeet<E> a,
    EqHashSeet<E> b,
  ) {
    return a.length == b.length && a.containsAll(b);
  }

  static int chash<E>(
    EqHashSeet<E> a,
  ) {
    return Object.hashAll(
      a
          .map(
            (dynamic e) => e.hashCode,
          )
          .toList()
        ..sort(),
    );
  }

  const EqHashEqHashSeetSet()
      : super(
          ceq,
          chash,
        );
}

class EqHashEqHashLinkedHashSeetSet<E> extends EqHashBase<EqHashLinkedHashSeet<E>> {
  static bool ceq<E>(
    EqHashSeet<E> a,
    EqHashSeet<E> b,
  ) {
    return a.length == b.length && a.containsAll(b);
  }

  static int chash<E>(
    EqHashSeet<E> a,
  ) {
    return Object.hashAll(
      a
          .map(
            (dynamic e) => e.hashCode,
          )
          .toList()
        ..sort(),
    );
  }

  const EqHashEqHashLinkedHashSeetSet()
      : super(
          ceq,
          chash,
        );
}
