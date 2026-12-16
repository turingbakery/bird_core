import 'dart:collection';
import 'dart:typed_data';

import '../eq.dart';
import '../bird_core.dart';

// region public
Exdo<K> exdo_object_factory<K>({
  required EqHash<K> eqhash,
  required Iterable<K> keys,
}) {
  return _ExdoObject(
    eqhash: eqhash,
    values: keys,
  );
}

Exdo<int> exdo_list_factory({
  required int size,
}) {
  return _ExdoList(
    size: size,
  );
}

// TODO have excosasas (matrices) for sets that contain sets (or rather lists that contain lists which could be represented as a single list).
abstract class Exdo<K> {
  Iterable<K> get values;

  // TODO Be explicit about trade-offs.
  // TODO  * filled list lookup table with flagdata
  // TODO  * filled list lookup table with actual data
  // TODO  * scarce map lookup table with flagdata
  // TODO  * scarce map lookup table with actual data
  ExcomaFactory<K> get excoma_factory;

  // TODO Be explicit about trade-offs.
  // TODO  * save memory via sets but overall slower
  // TODO  * O(a constant smaller than n) memory over the whole domain, but everything else is fast except iteration where it is bigger than O(n)
  // TODO  * O(n) and everything else is O(1) foreach is O(n)
  ExcosaFactory<K> get excosa_factory;
}

abstract class ExcomaFactory<K> {
  Excoma<K, V> start<V>({
    required V Function() fn,
  });

  Excoma<K, V> init<V>({
    required V Function(K) fn,
  });

  // Excoma<K, V> init2<V>({
  //   required final V Function(K, int) fn,
  // });

  // TODO init where the li value is also available while init.
}

abstract class ExcosaFactory<K> {
  Excosa<K> start();
}

abstract class Excoma<K, V> {
  V get(
    K key,
  );

  bool includes(
    K key,
  );

  void set(
    K key,
    V value,
  );

  Iterable<K> get all_keys;

  Iterable<V> get all_values;

  Iterable<MapEntry<K, V>> get all_entries;

  int get size;

  void forall(
    void Function(K, V) fn,
  );
}

abstract class Excosa<V> {
  void force(
    V key,
  );

  bool has(
    V key,
  );

  void add_all(
    Iterable<V> key,
  );

  Iterable<V> get all_set;
}

extension ExcosaExtension<V> on Excosa<V> {
  bool add(
    V v,
  ) {
    if (this.has(v)) {
      return false;
    } else {
      this.force(v);
      return true;
    }
  }

  bool addAll(
    Iterable<V> v,
  ) {
    bool added = false;
    for (final x in v) {
      if (this.has(x)) {
        // Already inside.
      } else {
        this.force(x);
        added = true;
      }
    }
    return added;
  }
}
// endregion

// region impl
// region exdos
class _ExdoObject<K> implements Exdo<K> {
  final EqHash<K> eqhash;
  @override
  final Iterable<K> values;

  _ExdoObject({
    required this.eqhash,
    required this.values,
  });

  @override
  late final ExcomaFactory<K> excoma_factory = _ExcomaFactoryMap(
    eqhash: eqhash,
    keys: values,
  );

  @override
  late final ExcosaFactory<K> excosa_factory = _ExcosaFactorySetImpl(
    eqhash: eqhash,
    keys: values,
  );
}

class _ExdoList implements Exdo<int> {
  final int size;

  @override
  late final values = Iterable.generate(size, id);

  _ExdoList({
    required this.size,
  });

  @override
  late final ExcomaFactory<int> excoma_factory = _ExcomaFactoryListImpl(
    amount: size,
  );

  @override
  late final ExcosaFactory<int> excosa_factory = _ExcosaFactoryListImpl(
    amount: size,
  );
}
// endregion

// region excoma map
class _ExcomaFactoryMap<K> implements ExcomaFactory<K> {
  final EqHash<K> eqhash;
  final Iterable<K> keys;

  const _ExcomaFactoryMap({
    required this.eqhash,
    required this.keys,
  });

  @override
  Excoma<K, V> start<V>({
    required V Function() fn,
  }) {
    return _ExcomaMapImpl.start(
      eqhash: eqhash,
      keys: keys,
      value_factory: fn,
    );
  }

  @override
  Excoma<K, V> init<V>({
    required V Function(K) fn,
  }) {
    return _ExcomaMapImpl.init(
      eqhash: eqhash,
      keys: keys,
      value_factory: fn,
    );
  }

  // @override
  // Excoma<K, V> init2<V>({
  //   required final V Function(K p1, int p2) fn,
  // }) {
  //   throw Exception("TODO");
  // }
}

class _ExcomaMapImpl<K, V> implements Excoma<K, V> {
  final Map<K, V> map;

  _ExcomaMapImpl.start({
    required EqHash<K> eqhash,
    required Iterable<K> keys,
    required V Function() value_factory,
  }) : map = HashMap(
    equals: eqhash.equals,
    hashCode: eqhash.hash,
  ) {
    for (final k in keys) {
      map.force_set(
        k,
        value_factory(),
      );
    }
  }

  _ExcomaMapImpl.init({
    required EqHash<K> eqhash,
    required Iterable<K> keys,
    required V Function(K) value_factory,
  }) : map = HashMap(
          equals: eqhash.equals,
          hashCode: eqhash.hash,
        ) {
    for (final k in keys) {
      map.force_set(
        k,
        value_factory(k),
      );
    }
  }

  @override
  V get(
    K key,
  ) {
    return map.force_get(key);
  }

  @override
  bool includes(
    K key,
  ) {
    return map.containsKey(key);
  }

  @override
  Iterable<MapEntry<K, V>> get all_entries {
    return map.entries;
  }

  @override
  Iterable<K> get all_keys {
    return map.keys;
  }

  @override
  Iterable<V> get all_values {
    return map.values;
  }

  @override
  void set(
    K key,
    V value,
  ) {
    map[key] = value;
  }

  @override
  void forall(
    void Function(K p1, V p2) fn,
  ) {
    map.forEach(fn);
  }

  @override
  int get size => map.length;
}
// endregion

// region excoma list
class _ExcomaFactoryListImpl implements ExcomaFactory<int> {
  final int amount;

  const _ExcomaFactoryListImpl({
    required this.amount,
  });

  // TODO fixed size values where the size is driven by an exdo?

  @override
  Excoma<int, V> start<V>({
    required V Function() fn,
  }) {
    return _ExcomaListImpl.start(
      amount: amount,
      value_factory: fn,
    );
  }

  @override
  Excoma<int, V> init<V>({
    required V Function(int) fn,
  }) {
    return _ExcomaListImpl.init(
      amount: amount,
      value_factory: fn,
    );
  }
}

// TODO • I felt like there's a place where I'd need this, but maybe I don't.
// TODO   However, If I treat matrices as a single list, then this would become
// TODO   useful. It would be good if I generalized the data structures that
// TODO   have stride support from vector_math and reuse them here?
// ignore: unused_element
class _ExcomaListIntegerImpl with _ExcomaListMixin<int> {
  @override
  final Int32List map;
  @override
  final int amount;

  _ExcomaListIntegerImpl.zero({
    required this.amount,
  }) : map = Int32List(
          amount,
        );
}

class _ExcomaListImpl<V> with _ExcomaListMixin<V> {
  @override
  final List<V> map;
  @override
  final int amount;

  _ExcomaListImpl.start({
    required this.amount,
    required V Function() value_factory,
  }) : map = List.generate(
          amount,
          (_) => value_factory(),
        );

  _ExcomaListImpl.init({
    required this.amount,
    required V Function(int) value_factory,
  }) : map = List.generate(
          amount,
          value_factory,
        );
}

mixin _ExcomaListMixin<V> implements Excoma<int, V> {
  List<V> get map;

  int get amount;

  @override
  V get(
    int key,
  ) {
    return map[key];
  }

  @override
  bool includes(
    int key,
  ) {
    return key >= 0 && key < amount;
  }

  @override
  Iterable<MapEntry<int, V>> get all_entries {
    return map.asMap().entries;
  }

  @override
  Iterable<int> get all_keys {
    return map.asMap().keys;
  }

  @override
  Iterable<V> get all_values {
    return map;
  }

  @override
  void set(
    int key,
    V value,
  ) {
    map[key] = value;
  }

  @override
  void forall(
    void Function(int p1, V p2) fn,
  ) {
    for (int i = 0; i < amount; i++) {
      fn(i, map[i]);
    }
  }

  @override
  int get size => amount;
}
// endregion

// region excosa set
class _ExcosaFactorySetImpl<K> implements ExcosaFactory<K> {
  final EqHash<K> eqhash;
  final Iterable<K> keys;

  const _ExcosaFactorySetImpl({
    required this.eqhash,
    required this.keys,
  });

  @override
  Excosa<K> start() {
    return _ExcosaSetImpl(
      eqhash: eqhash,
      keys: keys,
    );
  }
}

class _ExcosaFactoryListImpl implements ExcosaFactory<int> {
  final int amount;

  const _ExcosaFactoryListImpl({
    required this.amount,
  });

  // TODO find an optimal implementation
  @override
  Excosa<int> start() {
    // TODO Just too slow.
    // return _ExcosaBitsetRoaringImpl(
    //   capacity: amount,
    // );
    // TODO nothing special
    // return _ExcosaSplayTreeSetImpl();
    // return _ExcosaBitsetAgilordImpl(
    //   capacity: amount,
    // );
    // return _ExcosaBitmapRoaringImpl(
    //   capacity: amount,
    // );
    // return _ExcosaBitsetRoaringImpl(
    //   capacity: amount,
    // );
    // return _ExcosaSetImpl(
    //   eqhash: IntEqHash,
    //   keys: [],
    // );
    return _ExcosaIntegerSetImpl();
    // return _ExcosaBitsetFastsetImpl(
    //   amount: amount,
    // );
  }
}

class _ExcosaSetImpl<K> implements Excosa<K> {
  final Set<K> set;

  _ExcosaSetImpl({
    required EqHash<K> eqhash,
    required Iterable<K> keys,
  }) : set = HashSet(
          equals: eqhash.equals,
          hashCode: eqhash.hash,
        )..addAll(keys);

  @override
  bool has(
    K key,
  ) {
    return set.typed_contains(key);
  }

  @override
  void force(
    K key,
  ) {
    // TODO unfortunately, I can't efficiently verify that key is from a finite domain.
    set.force_add(key);
  }

  @override
  void add_all(
    Iterable<K> key,
  ) =>
      set.addAll(key);

  @override
  Iterable<K> get all_set => set;
}

class _ExcosaIntegerSetImpl implements Excosa<int> {
  final Set<int> set;

  _ExcosaIntegerSetImpl() : set = HashSet();

  @override
  bool has(
    int key,
  ) {
    return set.typed_contains(key);
  }

  @override
  void force(
    int key,
  ) {
    // TODO unfortunately, I can't efficiently verify that key is from a finite domain.
    set.force_add(key);
  }

  @override
  void add_all(
    Iterable<int> key,
  ) =>
      set.addAll(key);

  @override
  Iterable<int> get all_set => set;
}

// ignore: unused_element
class _ExcosaSplayTreeSetImpl implements Excosa<int> {
  final SplayTreeSet<int> set;

  _ExcosaSplayTreeSetImpl() : set = SplayTreeSet(Comparable.compare);

  @override
  bool has(
    int key,
  ) {
    return set.typed_contains(key);
  }

  @override
  void force(
    int key,
  ) {
    // TODO unfortunately, I can't efficiently verify that key is from a finite domain.
    set.force_add(key);
  }

  @override
  void add_all(
    Iterable<int> key,
  ) =>
      set.addAll(key);

  @override
  Iterable<int> get all_set => set;
}

// ignore: unused_element
class _ExcosaListImpl implements Excosa<int> {
  final List<bool> set;

  _ExcosaListImpl({
    required int amount,
  }) : set = List.filled(amount, false);

  @override
  bool has(
    int key,
  ) {
    return set.elementAt(key);
  }

  @override
  void force(
    int key,
  ) {
    set[key] = true;
  }

  @override
  void add_all(
    Iterable<int> key,
  ) {
    for (final x in key) {
      force(x);
    }
  }

  @override
  Iterable<int> get all_set =>
      set.asMap().entries.where((a) => a.value).map((a) => a.key);
}
