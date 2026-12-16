import 'dart:collection' show HashSet, LinkedHashSet, SplayTreeSet;

import 'eq.dart';
import 'eqs/default.dart';

// region simple
@pragma('vm:prefer-inline')
LinkedHashSet<T> ehlhs0<T>(
  EqHash<T> eqhash,
) => eqhash is EqHashDeflt<T>
  ? LinkedHashSet<T>()
  : LinkedHashSet(
      equals: eqhash.equals,
      hashCode: eqhash.hash,
      isValidKey: _any_valid_key,
    );

@pragma('vm:prefer-inline')
HashSet<T> ehhs0<T>(
  EqHash<T> eqhash,
) => eqhash is EqHashDeflt<T>
  ? HashSet<T>()
  : HashSet(
      equals: eqhash.equals,
      hashCode: eqhash.hash,
      isValidKey: _any_valid_key,
    );
// endregion

const EqHashSeetFactoryFactoryImpl EqHashSeets = EqHashSeetFactoryFactoryImpl();

abstract class EqHashSeetFactoryFactory {
  EqHashLinkedHashSeetFactory<T> linked<T>();

  EqHashHashSeetFactory<T> unlinked<T>();

  EqHashOrderedSeetFactory<T> ordered<T>({
    required int Function(T, T) order,
  });
}

class EqHashSeetFactoryFactoryImpl implements EqHashSeetFactoryFactory {
  const EqHashSeetFactoryFactoryImpl();

  @override
  EqHashLinkedHashSeetFactoryImpl<T> linked<T>() {
    return EqHashLinkedHashSeetFactoryImpl<T>();
  }

  @override
  EqHashHashSeetFactoryImpl<T> unlinked<T>() {
    return EqHashHashSeetFactoryImpl<T>();
  }

  @override
  EqHashOrderedSeetFactoryImpl<T> ordered<T>({
    required Comparator<T> order,
  }) {
    return EqHashOrderedSeetFactoryImpl<T>(
      order: order,
    );
  }
}

/// The type of the actual type constructor.
abstract class EqHashSeetKind {}

abstract class EqHashOrderedSeetKind implements EqHashSeetKind {}

abstract class EqHashHashSeetKind implements EqHashSeetKind {}

abstract class EqHashLinkedHashSeetKind implements EqHashSeetKind {}

/// A way to abstract over the type constructor of an eq hash map.
abstract class SetKind<TYPE extends EqHashSeetKind, T> {}

// TODO readonly interface like with map.
/// Base class for maps.
abstract class EqHashRawSeet<KIND extends EqHashSeetKind, T>
    implements Set<T>, SetKind<KIND, T> {
  EqHashRawSeet<KIND, T> clone();
}

typedef EqHashHashSeetFactory<S> = EqHashSeetFactory<EqHashHashSeetKind, S>;

typedef EqHashLinkedHashSeetFactory<S> = EqHashSeetFactory<EqHashLinkedHashSeetKind, S>;

typedef EqHashOrderedSeetFactory<S> = EqHashSeetFactory<EqHashOrderedSeetKind, S>;

abstract class EqHashSeetFactory<KIND extends EqHashSeetKind, T> {
  EqHashRawSeet<KIND, T> init({
    required EqHash<T> eq_hash,
  });

  // TODO named
  EqHashRawSeet<KIND, T> eqOf(
    EqHash<T> eq,
    Iterable<T> other,
  );
}

mixin EqHashSeetFactoryMixin<KIND extends EqHashSeetKind, T>
    implements EqHashSeetFactory<KIND, T> {
  @override
  EqHashRawSeet<KIND, T> eqOf(
    EqHash<T> eq,
    Iterable<T> other,
  ) {
    return init(eq_hash: eq)..addAll(other);
  }
}

class EqHashHashSeetFactoryImpl<T>
    with EqHashSeetFactoryMixin<EqHashHashSeetKind, T> {
  const EqHashHashSeetFactoryImpl();

  @override
  EqHashHashSeetImpl<T> init({
    required EqHash<T> eq_hash,
  }) {
    return EqHashHashSeetImpl._(
      e: eq_hash,
    );
  }
}

class EqHashLinkedHashSeetFactoryImpl<T> with EqHashSeetFactoryMixin<EqHashLinkedHashSeetKind, T> {
  const EqHashLinkedHashSeetFactoryImpl();

  @override
  EqHashLinkedHashSeetImpl<T> init({
    required EqHash<T> eq_hash,
  }) {
    return EqHashLinkedHashSeetImpl._(
      e: eq_hash,
    );
  }
}

class EqHashOrderedSeetFactoryImpl<T>
    with EqHashSeetFactoryMixin<EqHashOrderedSeetKind, T> {
  final Comparator<T> order;

  const EqHashOrderedSeetFactoryImpl({
    required this.order,
  });

  @override
  EqHashOrderedSeetImpl<T> init({
    required EqHash<T> eq_hash,
  }) {
    return EqHashOrderedSeetImpl._(
      e: eq_hash,
      order: order,
    );
  }
}

typedef EqHashSeet<S> = EqHashRawSeet<EqHashSeetKind, S>;

typedef EqHashHashSeet<S> = EqHashRawSeet<EqHashHashSeetKind, S>;

typedef EqHashLinkedHashSeet<S> = EqHashRawSeet<EqHashLinkedHashSeetKind, S>;

typedef EqHashOrderedSeet<S> = EqHashRawSeet<EqHashOrderedSeetKind, S>;

class EqHashHashSeetImpl<S>
    with DelegatingIterableMixin<S>, _DelegatingSet<S>
    implements EqHashRawSeet<EqHashHashSeetKind, S> {
  final EqHash<S> e;

  @override
  late final HashSet<S> base = e is EqHashDeflt<S>
    ? HashSet<S>()
    : HashSet(
        equals: e.equals,
        hashCode: e.hash,
        isValidKey: _any_valid_key,
      );

  EqHashHashSeetImpl._({
    required this.e,
  });

  @override
  EqHashHashSeetImpl<S> clone() {
    return EqHashHashSeetImpl._(
      e: e,
    )..addAll(this);
  }
}

class EqHashLinkedHashSeetImpl<S>
    with DelegatingIterableMixin<S>, _DelegatingSet<S>
    implements EqHashRawSeet<EqHashLinkedHashSeetKind, S> {
  final EqHash<S> e;

  @override
  late final LinkedHashSet<S> base = e is EqHashDeflt<S>
    ? LinkedHashSet<S>()
    : LinkedHashSet(
        equals: e.equals,
        hashCode: e.hash,
        isValidKey: _any_valid_key,
      );

  EqHashLinkedHashSeetImpl._({
    required this.e,
  });

  @override
  EqHashLinkedHashSeetImpl<S> clone() {
    return EqHashLinkedHashSeetImpl._(
      e: e,
    )..addAll(this);
  }
}

// TODO bad, equality is not respected, have a new ordered map that respects equality and its hashCode.
class EqHashOrderedSeetImpl<S>
    with DelegatingIterableMixin<S>, _DelegatingSet<S>
    implements EqHashRawSeet<EqHashOrderedSeetKind, S> {
  final EqHash<S> e;
  final int Function(S key1, S key2) order;
  @override
  late final SplayTreeSet<S> base = SplayTreeSet(
    order,
    _any_valid_key,
  );

  EqHashOrderedSeetImpl._({
    required this.e,
    required this.order,
  });

  @override
  EqHashOrderedSeetImpl<S> clone() {
    return EqHashOrderedSeetImpl._(
      e: e,
      order: order,
    )..addAll(this);
  }
}

/// A [Set] that delegates all operations to a base set.
mixin _DelegatingSet<E> implements Set<E> {
  Set<E> get base;

  @override
  bool add(
    E value,
  ) {
    return base.add(value);
  }

  @override
  void addAll(
    Iterable<E> elements,
  ) {
    base.addAll(elements);
  }

  @override
  Set<T> cast<T>() {
    return base.cast<T>();
  }

  @override
  void clear() {
    base.clear();
  }

  @override
  bool containsAll(
    Iterable<Object?> other,
  ) {
    return base.containsAll(other);
  }

  @override
  Set<E> difference(
    Set<Object?> other,
  ) {
    return base.difference(other);
  }

  @override
  Set<E> intersection(
    Set<Object?> other,
  ) {
    return base.intersection(other);
  }

  @override
  E? lookup(
    Object? element,
  ) {
    return base.lookup(element);
  }

  @override
  bool remove(
    Object? value,
  ) {
    return base.remove(value);
  }

  @override
  void removeAll(
    Iterable<Object?> elements,
  ) {
    base.removeAll(elements);
  }

  @override
  void removeWhere(
    bool Function(E) test,
  ) {
    base.removeWhere(test);
  }

  @override
  void retainAll(
    Iterable<Object?> elements,
  ) {
    base.retainAll(elements);
  }

  @override
  void retainWhere(
    bool Function(E) test,
  ) {
    base.retainWhere(test);
  }

  @override
  Set<E> union(
    Set<E> other,
  ) {
    return base.union(other);
  }

  @override
  Set<E> toSet() {
    return base.toSet();
  }
}

/// A base class for delegating iterables.
///
/// Subclasses can provide a [base] that should be delegated to. Unlike
/// DelegatingIterable, this allows the base to be created on demand.
mixin DelegatingIterableMixin<E> implements Iterable<E> {
  Iterable<E> get base;

  @override
  bool any(
    bool Function(E) test,
  ) =>
      base.any(test);

  @override
  Iterable<T> cast<T>() => base.cast<T>();

  @override
  bool contains(
    Object? element,
  ) =>
      base.contains(element);

  @override
  E elementAt(
    int index,
  ) =>
      base.elementAt(index);

  @override
  bool every(
    bool Function(E) test,
  ) =>
      base.every(test);

  @override
  Iterable<T> expand<T>(
    Iterable<T> Function(E) f,
  ) =>
      base.expand(f);

  @override
  E get first => base.first;

  @override
  E firstWhere(
    bool Function(E) test, {
    E Function()? orElse,
  }) =>
      base.firstWhere(
        test,
        orElse: orElse,
      );

  @override
  T fold<T>(
    T initialValue,
    T Function(T previousValue, E element) combine,
  ) =>
      base.fold(initialValue, combine);

  @override
  Iterable<E> followedBy(
    Iterable<E> other,
  ) =>
      base.followedBy(other);

  @override
  void forEach(
    void Function(E) f,
  ) =>
      base.forEach(f);

  @override
  bool get isEmpty => base.isEmpty;

  @override
  bool get isNotEmpty => base.isNotEmpty;

  @override
  Iterator<E> get iterator => base.iterator;

  @override
  String join([
    String separator = '',
  ]) =>
      base.join(separator);

  @override
  E get last => base.last;

  @override
  E lastWhere(
    bool Function(E) test, {
    E Function()? orElse,
  }) =>
      base.lastWhere(
        test,
        orElse: orElse,
      );

  @override
  int get length => base.length;

  @override
  Iterable<T> map<T>(
    T Function(E) f,
  ) =>
      base.map(f);

  @override
  E reduce(
    E Function(E value, E element) combine,
  ) =>
      base.reduce(combine);

  @override
  E get single => base.single;

  @override
  E singleWhere(
    bool Function(E) test, {
    E Function()? orElse,
  }) =>
      base.singleWhere(
        test,
        orElse: orElse,
      );

  @override
  Iterable<E> skip(
    int n,
  ) =>
      base.skip(n);

  @override
  Iterable<E> skipWhile(
    bool Function(E) test,
  ) =>
      base.skipWhile(test);

  @override
  Iterable<E> take(
    int n,
  ) =>
      base.take(n);

  @override
  Iterable<E> takeWhile(
    bool Function(E) test,
  ) =>
      base.takeWhile(test);

  @override
  List<E> toList({
    bool growable = true,
  }) =>
      base.toList(growable: growable);

  @override
  Set<E> toSet() => base.toSet();

  @override
  Iterable<E> where(
    bool Function(E) test,
  ) =>
      base.where(test);

  @override
  Iterable<T> whereType<T>() => base.whereType<T>();

  @override
  String toString() => base.toString();
}

// Accepts every key, so lookups of other types reach equals instead of
// returning null early.
bool _any_valid_key(Object? _) => true;
