import 'dart:collection' show HashMap, LinkedHashMap;

import 'eq.dart';
import 'eqs/default.dart';

// region simple
@pragma('vm:prefer-inline')
HashMap<K, V> ehhm0<K, V>(
  EqHash<K> eqhash,
) => eqhash is EqHashDeflt<K>
  ? HashMap<K, V>()
  : HashMap<K, V>(
      equals: eqhash.equals,
      hashCode: eqhash.hash,
      isValidKey: _any_valid_key,
    );

@pragma('vm:prefer-inline')
LinkedHashMap<K, V> ehlhm0<K, V>(
  EqHash<K> eqhash,
) => eqhash is EqHashDeflt<K>
  ? LinkedHashMap<K, V>()
  : LinkedHashMap<K, V>(
      equals: eqhash.equals,
      hashCode: eqhash.hash,
      isValidKey: _any_valid_key,
    );
// endregion

// region public
// region public factory
const EqHashMaapFactoryFactory EqHashMaaps = _EqHashMaapFactoryFactoryImpl();
// endregion

// region factory
// TODO • remove all.
abstract class EqHashMaapFactoryFactory {
  // TODO • remove this.
  EqHashLinkedHashMaapFactory<K, V> linked<K, V>();

  // TODO • remove this.
  EqHashHashMaapFactory<K, V> unlinked<K, V>();
}

typedef EqHashHashMaapFactory<K, V> = EqHashMaapFactory<EqHashHashMaapKind, K, V>;

typedef EqHashLinkedHashMaapFactory<K, V> = EqHashMaapFactory<EqHashLinkedHashMaapKind, K, V>;

abstract class EqHashMaapFactory<KIND extends EqHashMaapKind, K, V> {
  EqHashRawMaap<KIND, K, V> init({
    required EqHash<K> eq_hash,
  });

  EqHashRawMaap<KIND, K, V> filled({
    required EqHash<K> eq_hash,
    required Iterable<K> keys,
    required V Function() value,
    required V Function(V previous) update,
  });

  EqHashRawMaap<KIND, K, V> eq_of({
    required EqHash<K> eq,
    required Map<K, V> other,
  });

  EqHashRawMaap<KIND, K, V> from_entries({
    required EqHash<K> eq,
    required Iterable<MapEntry<K, V>> other,
  });

  EqHashRawMaap<KIND, K, List<V>> group_by({
    required EqHash<K> eq,
    required K Function(V) map_to_key,
    required Iterable<V> values,
  });

  EqHashRawMaap<KIND, K, List<K>> relationship_test({
    required EqHash<K> eq_hash,
    required Iterable<K> nodes,
    required bool Function(K a, K b) a_points_to_b,
  });

  EqHashRawMaap<KIND, K, V> project_onto({
    required EqHash<K> eq,
    required V Function(K) project,
    required Iterable<K> keys,
  });

  EqHashRawMaap<KIND, K, List<V>> group_by_raw<T>({
    required EqHash<K> eq,
    required Iterable<T> values,
    required K Function(T) map_to_key,
    required V Function(T) map_to_value,
  });

  /// Returns a map that instead of tracking the
  /// children of each node, tracks the parents.
  EqHashRawMaap<KIND, K, List<V>> inverse_list_map({
    required EqHash<K> keq,
    required void Function(void Function(V, Iterable<K>)) for_each,
  });

  EqHashRawMaap<KIND, K, COLLECTION>
      group_by_many_raw_collection<T, COLLECTION>({
    required Iterable<T> values,
    required EqHash<K> eq,
    required Iterable<K> Function(T) map_to_keys,
    required V Function(T) map_to_value,
    required COLLECTION Function() new_identity,
    required void Function(COLLECTION, V) add_to_collection,
  });

  /// Returns a map that instead of tracking the children of each node, tracks the parents.
  EqHashRawMaap<KIND, T, List<V>> transformed_inverse_map<T>({
    required T Function(K) k_to_t,
    required EqHash<T> keq,
    required void Function(void Function(V, K)) for_each,
  });
}
// endregion

// region map
typedef EqHashMaap<K, V> = EqHashRawMaap<EqHashMaapKind, K, V>;

typedef EqHashHashMaap<K, V> = EqHashRawMaap<EqHashHashMaapKind, K, V>;

typedef EqHashLinkedHashMaap<K, V> = EqHashRawMaap<EqHashLinkedHashMaapKind, K, V>;

typedef EqHashMaapView<K, V> = EqHashRawMaapView<EqHashMaapKind, K, V>;

typedef EqHashHashMaapView<K, V> = EqHashRawMaapView<EqHashHashMaapKind, K, V>;

typedef EqHashLinkedHashMaapView<K, V>= EqHashRawMaapView<EqHashLinkedHashMaapKind, K, V>;

extension EqHashRawMaapExtension<KIND extends EqHashMaapKind, K, V> on EqHashRawMaap<KIND, K, V> {
  EqHashRawMaapView<KIND, K, V> get view {
    return this;
  }
}

/// Base class for maps.
abstract class EqHashRawMaap<KIND extends EqHashMaapKind, K, V>
    implements Map<K, V>, EqHashRawMaapView<KIND, K, V> {
  @override
  EqHash<K> get eqHash;

  @override
  EqHashRawMaap<KIND, K, V> clone();
}

/// Base class for read only maps.
// TODO should this have its own kind subcaist?
abstract class EqHashRawMaapView<KIND extends EqHashMaapKind, K, V> {
  EqHash<K> get eqHash;

  EqHashRawMaapView<KIND, K, V> clone();

  // Map<RK, RV> cast<RK, RV>();

  /// Typesafe view-only portion of the Map interface.
  bool containsValue(
    V value,
  );

  /// Typesafe view-only portion of the Map interface.
  bool containsKey(
    K key,
  );

  /// Typesafe index operator equivalent.
  V? get(
    K key,
  );

  // Unsafe.
  // V? operator [](Object? key);

  /// Typesafe index= operator equivalent.
  V set(
    K key,
    V value,
  );

  // void operator []=(K key, V value);

  /// View-only portion of the Map interface.
  Iterable<MapEntry<K, V>> get entries;

  /// View-only portion of the Map interface.
  Map<K2, V2> map<K2, V2>(
    MapEntry<K2, V2> Function(K key, V value) convert,
  );

  // void addEntries(Iterable<MapEntry<K, V>> newEntries);

  // V update(K key, V update(V value), {V ifAbsent()?});

  // void updateAll(V update(K key, V value));

  // void removeWhere(bool test(K key, V value));

  // V putIfAbsent(K key, V ifAbsent());

  // void addAll(Map<K, V> other);

  // V? remove(Object? key);

  // void clear();

  // view-only portion of the Map interface.
  void forEach(
    void Function(K key, V value) action,
  );

  /// View-only portion of the Map interface.
  Iterable<K> get keys;

  /// View-only portion of the Map interface.
  Iterable<V> get values;

  /// View-only portion of the Map interface.
  int get length;

  /// View-only portion of the Map interface.
  bool get isEmpty;

  /// View-only portion of the Map interface.
  bool get isNotEmpty;
}
// endregion

// region kind hierarchy
/// The type of the concrete type constructor.
abstract class EqHashMaapKind {}

abstract class EqHashHashMaapKind implements EqHashMaapKind {}

abstract class EqHashLinkedHashMaapKind implements EqHashMaapKind {}
// endregion
// endregion

// region impl
class _EqHashMaapFactoryFactoryImpl implements EqHashMaapFactoryFactory {
  const _EqHashMaapFactoryFactoryImpl();

  @override
  _EqHashLinkedHashMaapFactoryImpl<K, V> linked<K, V>() {
    return _EqHashLinkedHashMaapFactoryImpl<K, V>();
  }

  @override
  _EqHashHashMaapFactoryImpl<K, V> unlinked<K, V>() {
    return _EqHashHashMaapFactoryImpl<K, V>();
  }
}

class _EqHashHashMaapFactoryImpl<K, V>
    with _EqHashMaapFactoryMixin<EqHashHashMaapKind, K, V> {
  const _EqHashHashMaapFactoryImpl();

  @override
  EqHashHashMaap<K, V> init({
    required EqHash<K> eq_hash,
  }) {
    return _EqHashHashMaapImpl<K, V>._(eq_hash);
  }

  @override
  _EqHashHashMaapFactoryImpl<K2, V2> v_factory<K2, V2>() {
    return _EqHashHashMaapFactoryImpl<K2, V2>();
  }
}

class _EqHashLinkedHashMaapFactoryImpl<K, V>
    with _EqHashMaapFactoryMixin<EqHashLinkedHashMaapKind, K, V> {
  const _EqHashLinkedHashMaapFactoryImpl();

  @override
  EqHashLinkedHashMaap<K, V> init({
    required EqHash<K> eq_hash,
  }) {
    return _EqHashLinkedHashMaapImpl<K, V>._(eq_hash);
  }

  @override
  _EqHashLinkedHashMaapFactoryImpl<K2, V2> v_factory<K2, V2>() {
    return _EqHashLinkedHashMaapFactoryImpl<K2, V2>();
  }
}

class _EqHashHashMaapImpl<K, V>
    with _DelegatingMapMixin<K, V>
    implements EqHashRawMaap<EqHashHashMaapKind, K, V> {
  @override
  final EqHash<K> eqHash;
  @override
  late final HashMap<K, V> base = eqHash is EqHashDeflt<K>
    ? HashMap<K, V>()
    : HashMap(
        equals: eqHash.equals,
        hashCode: eqHash.hash,
        isValidKey: _any_valid_key,
      );

  _EqHashHashMaapImpl._(
    this.eqHash,
  );

  @override
  _EqHashHashMaapImpl<K, V> clone() {
    return _EqHashHashMaapImpl<K, V>._(eqHash)..addAll(this);
  }

  @override
  V? get(
    K key,
  ) {
    return this[key];
  }

  @override
  V set(
    K key,
    V value,
  ) {
    return this[key] = value;
  }
}

class _EqHashLinkedHashMaapImpl<K, V>
    with _DelegatingMapMixin<K, V>
    implements EqHashRawMaap<EqHashLinkedHashMaapKind, K, V> {
  @override
  final EqHash<K> eqHash;
  @override
  late final LinkedHashMap<K, V> base = eqHash is EqHashDeflt<K>
    ? LinkedHashMap<K, V>()
    : LinkedHashMap(
        equals: eqHash.equals,
        hashCode: eqHash.hash,
        isValidKey: _any_valid_key,
      );

  _EqHashLinkedHashMaapImpl._(
    this.eqHash,
  );

  @override
  _EqHashLinkedHashMaapImpl<K, V> clone() {
    return _EqHashLinkedHashMaapImpl<K, V>._(eqHash)..addAll(this);
  }

  @override
  V? get(
    K key,
  ) {
    return this[key];
  }

  @override
  V set(
    K key,
    V value,
  ) {
    return this[key] = value;
  }
}

mixin _DelegatingMapMixin<K, V> implements Map<K, V> {
  Map<K, V> get base;

  @override
  V? operator [](
    Object? key,
  ) {
    return base[key];
  }

  @override
  void operator []=(
    K key,
    V value,
  ) {
    base[key] = value;
  }

  @override
  void addAll(
    Map<K, V> other,
  ) {
    base.addAll(other);
  }

  @override
  void addEntries(
    Iterable<MapEntry<K, V>> entries,
  ) {
    base.addEntries(entries);
  }

  @override
  void clear() {
    base.clear();
  }

  @override
  Map<K2, V2> cast<K2, V2>() {
    return base.cast<K2, V2>();
  }

  @override
  bool containsKey(
    Object? key,
  ) {
    return base.containsKey(key);
  }

  @override
  bool containsValue(
    Object? value,
  ) {
    return base.containsValue(value);
  }

  @override
  Iterable<MapEntry<K, V>> get entries {
    return base.entries;
  }

  @override
  void forEach(
    void Function(K, V) f,
  ) {
    base.forEach(f);
  }

  @override
  bool get isEmpty {
    return base.isEmpty;
  }

  @override
  bool get isNotEmpty {
    return base.isNotEmpty;
  }

  @override
  Iterable<K> get keys {
    return base.keys;
  }

  @override
  int get length {
    return base.length;
  }

  @override
  Map<K2, V2> map<K2, V2>(
    MapEntry<K2, V2> Function(K, V) transform,
  ) {
    return base.map(transform);
  }

  @override
  V putIfAbsent(
    K key,
    V Function() ifAbsent,
  ) {
    return base.putIfAbsent(
      key,
      ifAbsent,
    );
  }

  @override
  V? remove(
    Object? key,
  ) {
    return base.remove(key);
  }

  @override
  void removeWhere(
    bool Function(K, V) test,
  ) {
    base.removeWhere(test);
  }

  @override
  Iterable<V> get values {
    return base.values;
  }

  @override
  String toString() {
    return base.toString();
  }

  @override
  V update(
    K key,
    V Function(V) update, {
    V Function()? ifAbsent,
  }) {
    return base.update(
      key,
      update,
      ifAbsent: ifAbsent,
    );
  }

  @override
  void updateAll(
    V Function(K, V) update,
  ) {
    base.updateAll(
      update,
    );
  }
}

mixin _EqHashMaapFactoryMixin<KIND extends EqHashMaapKind, K, V> implements EqHashMaapFactory<KIND, K, V> {
  _EqHashMaapFactoryMixin<KIND, K2, V2> v_factory<K2, V2>();

  @override
  EqHashRawMaap<KIND, K, V> filled({
    required EqHash<K> eq_hash,
    required Iterable<K> keys,
    required V Function() value,
    required V Function(V previous) update,
  }) {
    final ret = init(
      eq_hash: eq_hash,
    );
    for (final v in keys) {
      ret.update(v, update, ifAbsent: value);
    }
    return ret;
  }

  @override
  EqHashRawMaap<KIND, K, V> eq_of({
    required EqHash<K> eq,
    required Map<K, V> other,
  }) {
    final map = init(
      eq_hash: eq,
    );
    map.addAll(other);
    return map;
  }

  @override
  EqHashRawMaap<KIND, K, V> from_entries({
    required EqHash<K> eq,
    required Iterable<MapEntry<K, V>> other,
  }) {
    final map = init(
      eq_hash: eq,
    );
    map.addEntries(other);
    return map;
  }

  @override
  EqHashRawMaap<KIND, K, V> project_onto({
    required EqHash<K> eq,
    required V Function(K) project,
    required Iterable<K> keys,
  }) {
    final entries = keys.map(
      (value) {
        final val = project(value);
        return MapEntry(value, val);
      },
    );
    return from_entries(
      eq: eq,
      other: entries,
    );
  }

  @override
  EqHashRawMaap<KIND, K, List<V>> group_by_raw<T>({
    required EqHash<K> eq,
    required Iterable<T> values,
    required K Function(T) map_to_key,
    required V Function(T) map_to_value,
  }) {
    final map = v_factory<K, List<V>>().init(
      eq_hash: eq,
    );
    for (final element in values) {
      final key = map_to_key(element);
      final collection = map.putIfAbsent(key, () => []);
      final new_value = map_to_value(element);
      collection.add(new_value);
    }
    return map;
  }

  @override
  EqHashRawMaap<KIND, K, List<V>> inverse_list_map({
    required EqHash<K> keq,
    required void Function(void Function(V, Iterable<K>)) for_each,
  }) {
    final parents = v_factory<K, List<V>>().init(
      eq_hash: keq,
    );
    for_each(
      (parent, children) {
        for (final child in children) {
          parents.insert(child, parent);
        }
      },
    );
    return parents;
  }

  @override
  EqHashRawMaap<KIND, K, COLLECTION>
      group_by_many_raw_collection<T, COLLECTION>({
    required Iterable<T> values,
    required EqHash<K> eq,
    required Iterable<K> Function(T) map_to_keys,
    required V Function(T) map_to_value,
    required COLLECTION Function() new_identity,
    required void Function(COLLECTION, V) add_to_collection,
  }) {
    final map = v_factory<K, COLLECTION>().init(
      eq_hash: eq,
    );
    for (final element in values) {
      final keys = map_to_keys(element);
      for (final key in keys) {
        final collection = map.putIfAbsent(
          key,
          () => new_identity(),
        );
        final value = map_to_value(element);
        add_to_collection(collection, value);
      }
    }
    return map;
  }

  @override
  EqHashRawMaap<KIND, K, List<K>> relationship_test({
    required EqHash<K> eq_hash,
    required Iterable<K> nodes,
    required bool Function(K a, K b) a_points_to_b,
  }) {
    final children_map = v_factory<K, List<K>>().init(
      eq_hash: eq_hash,
    );
    for (final parent in nodes) {
      children_map.set(parent, <K>[]);
      for (final child in nodes) {
        if (a_points_to_b(parent, child)) {
          if (child != parent) {
            children_map.get(parent)!.add(child);
          }
        }
      }
    }
    return children_map;
  }

  @override
  EqHashRawMaap<KIND, K, List<V>> group_by({
    required EqHash<K> eq,
    required K Function(V) map_to_key,
    required Iterable<V> values,
  }) {
    final map = group_by_raw<V>(
      eq: eq,
      map_to_key: map_to_key,
      map_to_value: (v) => v,
      values: values,
    );
    return map;
  }

  @override
  EqHashRawMaap<KIND, T, List<V>> transformed_inverse_map<T>({
    required T Function(K) k_to_t,
    required EqHash<T> keq,
    required void Function(void Function(V, K)) for_each,
  }) {
    final map = v_factory<T, List<V>>().init(
      eq_hash: keq,
    );
    for_each(
      (node, value) {
        final ley = k_to_t(value);
        map.putIfAbsent(ley, () => []).add(node);
      },
    );
    return map;
  }
}
// endregion

// region todo
// region extension TODO move somewhere else
extension MapListExtension<K, V> on Map<K, List<V>> {
  void insert(
    K k,
    V v,
  ) {
    this
        .putIfAbsent(
          k,
          () => [],
        )
        .add(v);
  }

  void insert_all(
    K k,
    Iterable<V> v,
  ) {
    this
        .putIfAbsent(
          k,
          () => [],
        )
        .addAll(v);
  }
}
// endregion

// TODO have an interface
// TODO maybe move into eqhashmaap
// region lru map
/// An implementation of a [Map] which has a maximum size and uses a Least
/// Recently Used (http://en.wikipedia.org/wiki/Cache_algorithms#LRU) algorithm
/// to remove items from the [Map] when the [maximumSize] is reached and new
/// items are added.
///
/// It is safe to access the [keys] and [values] collections without affecting
/// the "used" ordering - as well as using [forEach]. Other types of access,
/// including bracket, and [putIfAbsent], promotes the key-value pair to the
/// MRU position.
///
/// A linked hash-table based implementation of LruMap.
class LruHashMap<K, V> {
  late final LinkedHashMap<K, _LinkedEntry<K, V>> _entries =
      LinkedHashMap<K, _LinkedEntry<K, V>>(
    equals: eq.equals,
    hashCode: eq.hash,
    isValidKey: _any_valid_key,
  );

  /// Maximum size of the [Map]. If [length] exceeds
  /// this value at any time, n entries accessed the
  /// earliest are removed, where n is [length] -
  /// [maximumSize].
  int _maximum_size;
  _LinkedEntry<K, V>? _head;

  final EqHash<K> eq;

  /// Create a new LinkedLruHashMap with a [maximumSize].
  LruHashMap(
    this.eq,
    this._maximum_size,
  );

  _LinkedEntry<K, V>? _tail;

  /// Adds all key-value pairs of [other] to this map.
  ///
  /// The operation is equivalent to doing `this[key] = value` for each key and
  /// associated value in [other]. It iterates over [other], which must
  /// therefore not change during the iteration.
  ///
  /// If a key of [other] is already in this map, its value is overwritten. If
  /// the number of unique keys is greater than [maximumSize] then the least
  /// recently use keys are evicted. For keys written to by [other], the least
  /// recently user order is determined by [other]'s iteration order.
  void addAll(
    Map<K, V> other,
  ) =>
      other.forEach(
        (k, v) => this[k] = v,
      );

  void addEntries(
    Iterable<MapEntry<K, V>> entries,
  ) {
    for (final entry in entries) {
      this[entry.key] = entry.value;
    }
  }

  V? get(
    K k,
  ) =>
      this[k];

  V set(
    K k,
    V v,
  ) =>
      this[k] = v;

  void clear() {
    _entries.clear();
    _head = _tail = null;
  }

  bool containsKey(
    K? key,
  ) =>
      _entries.containsKey(key);

  bool containsValue(
    K? value,
  ) =>
      values.contains(value);

  Iterable<MapEntry<K, V>> get entries => _entries.values.map(
        (entry) => MapEntry<K, V>(
          entry.key,
          entry.value,
        ),
      );

  /// Applies [action] to each key-value pair
  /// of the map in order of MRU to LRU.
  ///
  /// Calling `action` must not add or remove
  /// keys from the map.
  void forEach(
    void Function(K key, V value) action,
  ) {
    var head = _head;
    while (head != null) {
      action(head.key, head.value);
      head = head.next;
    }
  }

  int get length => _entries.length;

  bool get isEmpty => _entries.isEmpty;

  bool get isNotEmpty => _entries.isNotEmpty;

  /// Creates an [Iterable] around the entries of the map.
  Iterable<_LinkedEntry<K, V>> _iterable() sync* {
    final head = _head;
    if (head != null) {
      yield head;
      var next = head.next;
      while (next != null) {
        yield next;
        next = next.next;
      }
    }
  }

  /// The keys of this - in order of MRU to LRU.
  ///
  /// The returned iterable does *not* have
  /// efficient `length` or `contains`.
  Iterable<K> get keys => _iterable().map(
        (e) => e.key,
      );

  /// The values of this - in order of MRU to LRU.
  ///
  /// The returned iterable does *not* have
  /// efficient `length` or `contains`.
  Iterable<V> get values => _iterable().map(
        (e) => e.value,
      );

  int get maximumSize => _maximum_size;

  set maximumSize(
    int maximumSize,
  ) {
    while (length > maximumSize) {
      _removeLru();
    }
    _maximum_size = maximumSize;
  }

  /// Look up the value associated with [key], or add a new value if it isn't
  /// there. The pair is promoted to the MRU position.
  ///
  /// Otherwise calls [ifAbsent] to get a new value, associates [key] to that
  /// value, and then returns the new value, with the key-value pair in the
  /// MRU position. If this causes [length] to exceed [maximumSize], then the
  /// LRU position is removed.
  V putIfAbsent(
    K key,
    V Function() ifAbsent,
  ) {
    final entry = _entries.putIfAbsent(
      key,
      () => _createEntry(key, ifAbsent()),
    );
    if (length > maximumSize) {
      _removeLru();
    }
    _promoteEntry(entry);
    return entry.value;
  }

  /// Get the value for a [key] in the [Map].
  /// The [key] will be promoted to the 'Most Recently Used' position.
  ///
  /// *NOTE*: Calling `[]` inside an iteration over keys/values is currently
  /// unsupported; use [keys] or [values] if you need information about entries
  /// without modifying their position.
  V? operator [](
    K? key,
  ) {
    final entry = _entries[key];
    if (entry != null) {
      _promoteEntry(entry);
      return entry.value;
    } else {
      return null;
    }
  }

  /// If [key] already exists, promotes it to the MRU position & assigns
  /// [value].
  ///
  /// Otherwise, adds [key] and [value] to the MRU position.  If [length]
  /// exceeds [maximumSize] while adding, removes the LRU position.
  void operator []=(
    K key,
    V value,
  ) {
    // Add this item to the MRU position.
    _insertMru(_createEntry(key, value));
    // Remove the LRU item if the size would be exceeded by adding this item.
    if (length > maximumSize) {
      // assert(length == maximumSize + 1, "Size was $length but was expected to be ${maximumSize + 1}");
      _removeLru();
    }
  }

  V? remove(
    Object? key,
  ) {
    final entry = _entries.remove(key);
    if (entry == null) {
      return null;
    } else {
      if (entry == _head && entry == _tail) {
        _head = _tail = null;
      } else if (entry == _head) {
        _head = _head!.next;
        _head?.previous = null;
      } else if (entry == _tail) {
        _tail = _tail!.previous;
        _tail?.next = null;
      } else {
        entry.previous!.next = entry.next;
        entry.next!.previous = entry.previous;
      }
      return entry.value;
    }
  }

  void removeWhere(
    bool Function(K key, V value) test,
  ) {
    final keysToRemove = <K>[];
    _entries.forEach(
      (key, entry) {
        if (test(key, entry.value)) {
          keysToRemove.add(key);
        }
      },
    );
    keysToRemove.forEach(remove);
  }

  V update(
    K key,
    V Function(V value) update, {
    V Function()? ifAbsent,
  }) {
    V newValue;
    if (containsKey(key)) {
      newValue = update(this[key]!);
    } else {
      if (ifAbsent == null) {
        throw ArgumentError.value(key, 'key', 'Key not in map');
      } else {
        newValue = ifAbsent();
      }
    }
    // Add this item to the MRU position.
    _insertMru(_createEntry(key, newValue));
    // Remove the LRU item if the size would be exceeded by adding this item.
    if (length > maximumSize) {
      assert(length == maximumSize + 1, "The size would be exceeded by one.");
      _removeLru();
    }
    return newValue;
  }

  void updateAll(
    V Function(K key, V value) update,
  ) {
    _entries.forEach((key, entry) {
      final newValue = _createEntry(key, update(key, entry.value));
      _entries[key] = newValue;
    });
  }

  /// Moves [entry] to the MRU position, shifting the linked list if necessary.
  void _promoteEntry(
    _LinkedEntry<K, V> entry,
  ) {
    // If this entry is already in the MRU position we are done.
    if (entry != _head) {
      if (entry.previous != null) {
        // If already existed in the map, link previous to next.
        entry.previous!.next = entry.next;
        // If this was the tail element, assign a new tail.
        if (_tail == entry) {
          _tail = entry.previous;
        }
      }
      // If this entry is not the end of the list then link the next entry to the previous entry.
      if (entry.next != null) {
        entry.next!.previous = entry.previous;
      }
      // Replace head with this element.
      if (_head != null) {
        _head!.previous = entry;
      }
      entry.previous = null;
      entry.next = _head;
      _head = entry;
      // Add a tail if this is the first element.
      if (_tail == null) {
        assert(length == 1, "This must be the first element.");
        _tail = _head;
      }
    }
  }

  /// Creates and returns an entry from [key] and [value].
  _LinkedEntry<K, V> _createEntry(
    K key,
    V value,
  ) =>
      _LinkedEntry<K, V>(
        key,
        value,
      );

  /// If [entry] does not exist, inserts it into the backing map.  If it does,
  /// replaces the existing [_LinkedEntry.value] with entry.value.  Then, in
  /// either case, promotes [entry] to the MRU position.
  void _insertMru(
    _LinkedEntry<K, V> entry,
  ) {
    // Insert a new entry if necessary (only 1 hash lookup in entire function).
    // Otherwise, just updates the existing value.
    final value = entry.value;
    _promoteEntry(
      _entries.putIfAbsent(
        entry.key,
        () => entry,
      )..value = value,
    );
  }

  /// Removes the LRU position, shifting the linked list if necessary.
  void _removeLru() {
    // Remove the tail from the internal map.
    _entries.remove(_tail!.key);
    // Remove the tail element itself.
    _tail = _tail!.previous;
    _tail?.next = null;
    // If we removed the last element, clear the head too.
    if (_tail == null) {
      _head = null;
    }
  }
}

/// Simple implementation of a linked-list entry that contains a [key] and
/// [value].
class _LinkedEntry<K, V> {
  final K key;
  V value;
  _LinkedEntry<K, V>? next;
  _LinkedEntry<K, V>? previous;

  _LinkedEntry(
    this.key,
    this.value,
  );
}
// endregion

// TODO add this to the EqHashMap family
// region bimap
abstract class BiMap<K, V> implements Map<K, V> {
  /// Adds an association between key and value.
  ///
  /// Throws [ArgumentError] if an association involving [value] exists in the
  /// map; otherwise, the association is inserted, overwriting any existing
  /// association for the key.
  @override
  void operator []=(
    K key,
    V value,
  );

  /// Replaces any existing associations(s) involving key and value.
  ///
  /// If an association involving [key] or [value] exists in the map, it is
  /// removed.
  void replace(
    K key,
    V value,
  );

  /// Returns the inverse of this map, with key-value pairs (v, k) for each pair
  /// (k, v) in this map.
  BiMap<V, K> get inverse;
}

/// A hash-table based implementation of BiMap.
class BiMapLinkedHashImpl<K, V> with BiMapMixin<K, V> {
  @override
  final Map<K, V> forward_map;
  @override
  final Map<V, K> inverse_map;

  BiMapLinkedHashImpl()
      : forward_map = <K, V>{},
        inverse_map = <V, K>{};

  BiMapLinkedHashImpl.eqhash({
    required EqHash<K> key,
    required EqHash<V> value,
  })  : forward_map = EqHashMaaps.linked<K, V>().init(eq_hash: key),
        inverse_map = EqHashMaaps.linked<V, K>().init(eq_hash: value);

  BiMapLinkedHashImpl.identity()
      : forward_map = LinkedHashMap<K, V>.identity(),
        inverse_map = LinkedHashMap<V, K>.identity();

  BiMapLinkedHashImpl._from(
    this.forward_map,
    this.inverse_map,
  );
}

mixin BiMapMixin<K, V> implements BiMap<K, V> {
  Map<K, V> get forward_map;

  Map<V, K> get inverse_map;

  BiMap<V, K>? _cached;

  @override
  V? operator [](
    Object? key,
  ) =>
      forward_map[key];

  @override
  void operator []=(
    K key,
    V value,
  ) {
    _add(key, value, false);
  }

  @override
  void replace(
    K key,
    V value,
  ) {
    _add(key, value, true);
  }

  @override
  void addAll(
    Map<K, V> other,
  ) =>
      other.forEach((k, v) => _add(k, v, false));

  @override
  bool containsKey(
    Object? key,
  ) =>
      forward_map.containsKey(key);

  @override
  bool containsValue(
    Object? value,
  ) =>
      inverse_map.containsKey(value);

  @override
  void forEach(
    void Function(K key, V value) f,
  ) =>
      forward_map.forEach(f);

  @override
  bool get isEmpty => forward_map.isEmpty;

  @override
  bool get isNotEmpty => forward_map.isNotEmpty;

  @override
  Iterable<K> get keys => forward_map.keys;

  @override
  int get length => forward_map.length;

  @override
  Iterable<V> get values => inverse_map.keys;

  @override
  BiMap<V, K> get inverse => _cached ??= BiMapLinkedHashImpl._from(
        inverse_map,
        forward_map,
      );

  @override
  void addEntries(
    Iterable<MapEntry<K, V>> entries,
  ) {
    for (final entry in entries) {
      _add(entry.key, entry.value, false);
    }
  }

  @override
  Map<K2, V2> cast<K2, V2>() {
    // TODO(cbracken): Dart 2.0 requires this method to be implemented.
    throw UnimplementedError('cast');
  }

  @override
  Iterable<MapEntry<K, V>> get entries => forward_map.entries;

  @override
  Map<K2, V2> map<K2, V2>(
    MapEntry<K2, V2> Function(K key, V value) transform,
  ) =>
      forward_map.map(transform);

  @override
  V putIfAbsent(
    K key,
    V Function() ifAbsent,
  ) {
    if (containsKey(key)) {
      return forward_map[key]!;
    } else {
      // TODO should this be a false?
      return _add(key, ifAbsent(), true);
    }
  }

  @override
  V? remove(
    Object? key,
  ) {
    inverse_map.remove(forward_map[key]);
    return forward_map.remove(key);
  }

  @override
  void removeWhere(
    bool Function(K key, V value) test,
  ) {
    inverse_map.removeWhere((v, k) => test(k, v));
    forward_map.removeWhere(test);
  }

  @override
  V update(K key, V Function(V value) update,
      {V Function()? ifAbsent}) {
    final value = forward_map[key];
    if (value != null) {
      return _add(key, update(value), true);
    } else {
      if (ifAbsent == null) {
        throw ArgumentError.value(key, 'key', 'Key not in map');
      } else {
        return _add(key, ifAbsent(), false);
      }
    }
  }

  @override
  void updateAll(V Function(K key, V value) update) {
    for (final key in keys) {
      _add(key, update(key, forward_map[key]!), true);
    }
  }

  @override
  void clear() {
    forward_map.clear();
    inverse_map.clear();
  }

  V _add(
    K key,
    V value,
    bool replace,
  ) {
    final old_value = forward_map[key];
    if (containsKey(key) && old_value == value) {
      return value;
    } else {
      if (inverse_map.containsKey(value)) {
        if (replace) {
          forward_map.remove(inverse_map[value]);
        } else {
          throw ArgumentError('Mapping for ' + value.toString() + ' exists');
        }
      }
      if (old_value != null) {
        if (inverse_map.containsKey(old_value)) {
          inverse_map.remove(old_value);
        }
      }
      forward_map[key] = value;
      inverse_map[value] = key;
      return value;
    }
  }
}
// endregion
// endregion

// Accepts every key, so lookups of other types reach equals instead of
// returning null early.
bool _any_valid_key(Object? _) => true;
