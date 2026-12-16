import 'dart:collection';
import 'dart:math';

import 'int.dart';

// TODO this should not implement List. A proper base interface should be defined and a mapping to the list interface should exist separately.
// TODO The semantics of list methods should be reevaluated to see what makes sense with what proofs.
// TODO How to do the same here for iterables.
// TODO new proof for common modulo amount list lengths for lists containing points
// TODO The given lists may be mutated and the proofs may become unsound. There need to be separate ProvenLists for sound and unsound lists. Unsound lists will generally be more efficient, sound lists will always copy the given list into the proof.
// TODO there should be a way to build a map where it can be proven that each key has a child via a phantom typed registry. The phantom type could be made private by having subclasses of map and unit.
// TODO There should be a way to build a graph that maintains a proof that it is a single component i.e either one lone node or no lone nodes at all i.e. (Parents | Children | Parents, Children) | None.
// TODO what if instead of phantom types, proper subtypes would be introduced?
// TODO proven paths to replace strings and not use File/Directory from dart:io
// TODO where length is GT, GE, LT, LE, Modulo
// TODO swap type params.
// TODO subtype that doesn't allow mutation.
// TODO have iterable with proofs to pass on via map and back to a proven list via toList.
// TODO • have a way to express that a list is owned by the receiver
// TODO   or not.
/// Clients may only use [List2.of] to create a [List2] from other lists.
// TODO • migrate to extension types.
abstract class List2<T, LENGTH extends IntPositive> implements List<T> {
  UnmodifiableListView<T> get list;

  /// Creates a new [List2] that can be used to construct proofs about itself.
  static List2<T, IntPositive> of<T>(
    List<T> list,
  ) {
    return _UnprovenList2<T, IntPositive>._(
      source: list,
    );
  }

  /// Instantiates a List2 whose size is
  /// [IntStrictlyPositive] without checking
  /// the lists size.
  // I'm using this at kingi because using [prove_is_not_empty_or_null] would be too much work right now.
  static List2NonEmpty<T> unsafe_positive<T>(
    List<T> list,
  ) {
    return _UnprovenList2<T, IntStrictlyPositive>._(
      source: list,
    );
  }

  static List2<T, IntGreater1> unsafe_IntGreater1<T>(
    List<T> list,
  ) {
    return _UnprovenList2<T, IntGreater1>._(
      source: list,
    );
  }

  static List2NonEmpty<T>? prove_plus<T>(
    List<T> list,
  ) {
    if (list.isNotEmpty) {
      return _UnprovenList2._(
        source: list,
      );
    } else {
      return null;
    }
  }

  @Deprecated("-")
  static R Function<R>({
    required R Function() empty,
    required R Function(List2NonEmpty<T>) nonEmpty,
  }) prove_0_N<T>(
    List<T> list,
  ) {
    return <R>({
      required R Function() empty,
      required R Function(List2NonEmpty<T>) nonEmpty,
    }) {
      if (list.isEmpty) {
        return empty();
      } else {
        return nonEmpty(
          _UnprovenList2._(
            source: list,
          ),
        );
      }
    };
  }

  @pragma('vm:prefer-inline')
  static R prove_0_N2<T, R>(
    List<T> list, {
    required R Function() empty,
    required R Function(List2NonEmpty<T>) nonEmpty,
  }) {
    if (list.isEmpty) {
      return empty();
    } else {
      return nonEmpty(
        _UnprovenList2._(
          source: list,
        ),
      );
    }
  }

  @pragma('vm:prefer-inline')
  static R Function<R>({
    required R Function(T) one,
    required R Function(List2<T, IntGreater1>) many,
  }) prove_1_N<T>(
    List2<T, IntStrictlyPositive> list,
  ) {
    return <R>({
      required R Function(T) one,
      required R Function(List2<T, IntGreater1>) many,
    }) {
        if (list.isEmpty) {
          throw Exception("Invalid State.");
        } else if (list.length == 1) {
          return one(list.single);
        } else {
          return many(
            _UnprovenList2._(
              source: list,
            ),
          );
        }
      };
  }

  static R Function<R>({
    required R Function(T) one,
  }) prove_1<T>(
    List<T> list, {
    String extra_message = "",
  }) {
    return <R>({
      required one,
    }) {
      if (list.isEmpty) {
        return throw Exception(
          "The given list was empty, but a single value was expected. "
              + extra_message,
        );
      } else {
        if (list.length == 1) {
          return one(list.single);
        } else {
          return throw Exception(
            "The given list has more than one value, but a single value was expected. "
                + extra_message,
          );
        }
      }
    };
  }

  List2<R, LENGTH> list_map<R>(
    R Function(T) map,
  );

  static List2One<R> one<R>(
    R a,
  ) => _UnprovenList2._(
    source: [
      a,
    ],
  );

  List2<T, LENGTH> clone();
}

extension type Prove01N<T>(List<T> list) {
  R call<R>({
    required R Function() empty,
    required R Function(T) one,
    required R Function(List2<T, IntGreater1>) many,
  }) {
    if (list.isEmpty) {
      return empty();
    } else {
      if (list.length == 1) {
        return one(list.single);
      } else {
        return many(
          _UnprovenList2._(
            source: list,
          ),
        );
      }
    }
  }

  R call2<R>({
    required R Function() empty,
    required R Function(T) one,
    required R Function(List<T>) many,
  }) {
    if (list.isEmpty) {
      return empty();
    } else {
      if (list.length == 1) {
        return one(list.single);
      } else {
        return many(
          list,
        );
      }
    }
  }
}

extension type Prove0N<T>(List<T> list) {
  R call<R>({
    required R Function() empty,
    required R Function(List2NonEmpty<T>) nonEmpty,
  }) {
    if (list.isEmpty) {
      return empty();
    } else {
      return nonEmpty(
        _UnprovenList2._(
          source: list,
        ),
      );
    }
  }
}

extension ProvenListIsAnyExtensions<T> on List2<T, IntPositive> {
  R prove_0_N<R>({
    required R Function() empty,
    required R Function(List2NonEmpty<T>) non_empty,
  }) {
    if (list.isNotEmpty) {
      return non_empty(
        _UnprovenList2._(
          source: list,
        ),
      );
    } else {
      return empty();
    }
  }

  List2NonEmpty<T>? prove_is_not_empty_or_null() {
    return List2.prove_plus(list);
  }

  R prove_0_1_N<R>({
    required R Function() empty,
    required R Function(T) one,
    required R Function(List2<T, IntGreater1>) many,
  }) {
    return Prove01N(
      list,
    )(
      empty: empty,
      one: one,
      many: many,
    );
  }
}

extension ProvenListIsNonEmptyExtensions<T> on List2NonEmpty<T> {
  R prove_1_N<R>({
    required R Function(T) one,
    required R Function(List2Many<T>) non_empty,
  }) {
    if (list.isEmpty) {
      throw Exception("Invalid state");
    } else if (list.length == 1) {
      return one(list.single);
    } else {
      return non_empty(_UnprovenList2._(source: list));
    }
  }
}

/// A [List2] that has no proofs attached to it.
// TODO • migrate to extension types.
class _UnprovenList2<T, LENGTH extends IntPositive> extends DelegatingList<T> implements List2<T, LENGTH> {
  @override
  final UnmodifiableListView<T> list;

  _UnprovenList2._({
    required List<T> source,
  })  : list = UnmodifiableListView(source),
        super(source);

  @override
  List2<R, LENGTH> list_map<R>(
    R Function(T) map,
  ) => _UnprovenList2._(
    source: list.map(map).toList(),
  );

  @override
  List2<T, LENGTH> clone() => _UnprovenList2._(
    source: list.toList(),
  );

  @override
  String toString() => '_UnprovenList{list: ' + list.toString() + '}';
}

extension ListIsProvenLengthExtension<T, LENGTH extends IntPositive> on List2<T, LENGTH> {
  ProvenInt<LENGTH> get proven_length => ProvenInt.unsafe<LENGTH>(length);

  List2<Z, LENGTH> safe_map<Z>(
    Z Function(T) fn,
  ) {
    return _UnprovenList2<Z, LENGTH>._(
      source: list.map(fn).toList(),
    );
  }
}

typedef List2NonEmpty<T> = List2<T, IntStrictlyPositive>;

typedef List2Any<T> = List2<T, IntPositive>;

typedef List2One<T> = List2<T, Int1>;

typedef List2Many<T> = List2<T, IntGreater1>;

/// A [List] that delegates all operations to a base list.
///
/// This class can be used to hide non-`List` methods of a list object, or it
/// can be extended to add extra functionality on top of an existing list
/// object.
class DelegatingList<E> extends _DelegatingIterableBase<E> implements List<E> {
  @override
  final List<E> _base;

  const DelegatingList(List<E> base) : _base = base;

  @override
  E operator [](int index) => _base[index];

  @override
  void operator []=(int index, E value) => _base[index] = value;

  @override
  List<E> operator +(List<E> other) => _base + other;

  @override
  void add(E value) => _base.add(value);

  @override
  void addAll(Iterable<E> iterable) => _base.addAll(iterable);

  @override
  Map<int, E> asMap() => _base.asMap();

  @override
  List<T> cast<T>() => _base.cast<T>();

  @override
  void clear() => _base.clear();

  @override
  void fillRange(int start, int end, [E? fillValue]) => _base.fillRange(start, end, fillValue);

  @override
  set first(E value) {
    if (isEmpty) {
      throw RangeError.index(0, this);
    } else {
      this[0] = value;
    }
  }

  @override
  Iterable<E> getRange(int start, int end) => _base.getRange(start, end);

  @override
  int indexOf(E element, [int start = 0]) => _base.indexOf(element, start);

  @override
  int indexWhere(bool Function(E) test, [int start = 0]) => _base.indexWhere(test, start);

  @override
  void insert(int index, E element) => _base.insert(index, element);

  @override
  void insertAll(int index, Iterable<E> iterable) => _base.insertAll(index, iterable);

  @override
  set last(E value) {
    if (isEmpty) {
      throw RangeError.index(0, this);
    } else {
      this[length - 1] = value;
    }
  }

  @override
  int lastIndexOf(E element, [int? start]) => _base.lastIndexOf(element, start);

  @override
  int lastIndexWhere(bool Function(E) test, [int? start]) => _base.lastIndexWhere(test, start);

  @override
  set length(int newLength) => _base.length = newLength;

  @override
  bool remove(Object? value) => _base.remove(value);

  @override
  E removeAt(int index) => _base.removeAt(index);

  @override
  E removeLast() => _base.removeLast();

  @override
  void removeRange(int start, int end) => _base.removeRange(start, end);

  @override
  void removeWhere(bool Function(E) test) => _base.removeWhere(test);

  @override
  void replaceRange(int start, int end, Iterable<E> iterable) => _base.replaceRange(start, end, iterable);

  @override
  void retainWhere(bool Function(E) test) => _base.retainWhere(test);

  @override
  Iterable<E> get reversed => _base.reversed;

  @override
  void setAll(int index, Iterable<E> iterable) => _base.setAll(index, iterable);

  @override
  void setRange(int start, int end, Iterable<E> iterable, [int skipCount = 0]) =>
      _base.setRange(start, end, iterable, skipCount);

  @override
  void shuffle([Random? random]) => _base.shuffle(random);

  @override
  void sort([int Function(E, E)? compare]) => _base.sort(compare);

  @override
  List<E> sublist(int start, [int? end]) => _base.sublist(start, end);
}

/// A base class for delegating iterables.
///
/// Subclasses can provide a [_base] that should be delegated to. Unlike
/// DelegatingIterable, this allows the base to be created on demand.
abstract class _DelegatingIterableBase<E> implements Iterable<E> {
  Iterable<E> get _base;

  const _DelegatingIterableBase();

  @override
  bool any(bool Function(E) test) => _base.any(test);

  @override
  Iterable<T> cast<T>() => _base.cast<T>();

  @override
  bool contains(Object? element) => _base.contains(element);

  @override
  E elementAt(int index) => _base.elementAt(index);

  @override
  bool every(bool Function(E) test) => _base.every(test);

  @override
  Iterable<T> expand<T>(Iterable<T> Function(E) f) => _base.expand(f);

  @override
  E get first => _base.first;

  @override
  E firstWhere(bool Function(E) test, {E Function()? orElse}) => _base.firstWhere(test, orElse: orElse);

  @override
  T fold<T>(T initialValue, T Function(T previousValue, E element) combine) => _base.fold(initialValue, combine);

  @override
  Iterable<E> followedBy(Iterable<E> other) => _base.followedBy(other);

  @override
  void forEach(void Function(E) f) => _base.forEach(f);

  @override
  bool get isEmpty => _base.isEmpty;

  @override
  bool get isNotEmpty => _base.isNotEmpty;

  @override
  Iterator<E> get iterator => _base.iterator;

  @override
  String join([String separator = '']) => _base.join(separator);

  @override
  E get last => _base.last;

  @override
  E lastWhere(bool Function(E) test, {E Function()? orElse}) => _base.lastWhere(test, orElse: orElse);

  @override
  int get length => _base.length;

  @override
  Iterable<T> map<T>(T Function(E) f) => _base.map(f);

  @override
  E reduce(E Function(E value, E element) combine) => _base.reduce(combine);

  @override
  E get single => _base.single;

  @override
  E singleWhere(bool Function(E) test, {E Function()? orElse}) => _base.singleWhere(test, orElse: orElse);

  @override
  Iterable<E> skip(int n) => _base.skip(n);

  @override
  Iterable<E> skipWhile(bool Function(E) test) => _base.skipWhile(test);

  @override
  Iterable<E> take(int n) => _base.take(n);

  @override
  Iterable<E> takeWhile(bool Function(E) test) => _base.takeWhile(test);

  @override
  List<E> toList({bool growable = true}) => _base.toList(growable: growable);

  @override
  Set<E> toSet() => _base.toSet();

  @override
  Iterable<E> where(bool Function(E) test) => _base.where(test);

  @override
  Iterable<T> whereType<T>() => _base.whereType<T>();

  @override
  String toString() => _base.toString();
}