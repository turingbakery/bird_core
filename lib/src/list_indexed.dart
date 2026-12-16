import 'dart:collection';

import '../eq.dart';
import 'excoma.dart';
import '../bird_core.dart';

// region public
ListIndexed<T> li_starter<T>({
  required Iterable<T> entities,
}) {
  // This is only valid because I assume all nodes to be unique, but maybe I shouldn't do that.
  final node_eq = EqHashDeflt<T>();
  final li = list_indexed_factory<T>(
    eqhash: node_eq,
  );
  for (final x in entities) {
    li.force_allocate(x);
  }
  return li;
}

// TODO • get rid of this and perhaps have a Table based wrapper?
ListIndexed<T> list_indexed_factory<T>({
  required EqHash<T> eqhash,
  bool lock_on_build = true,
}) {
  return _ListIndexedImpl<T>(
    eqhash: eqhash,
    lock_on_build: lock_on_build,
  );
}

ListIndexed<T> list_indexed_lazy_lookup_factory<T>({
  required EqHash<T> eqhash,
  bool lock_on_build = true,
}) {
  return _ListIndexedLazyLookupImpl<T>(
    eqhash: eqhash,
    lock_on_build: lock_on_build,
  );
}

abstract class ListIndexed<T>
    implements ListIndexedMutate<T>, ListIndexedView<T> {}

extension ListIndexedMutateExtension<T> on ListIndexed<T> {
  int force_allocate_at(
    T Function(int next_adress) val,
  ) {
    return force_allocate(
      val(
        next_address,
      ),
    );
  }
}

abstract class ListIndexedMutate<T> {
  int force_allocate(
    T val,
  );

  int may_allocate(
    T val,
  );

  void force_alloc_all(
    Iterable<T> i,
  );

  void lock();
}

abstract class ListIndexedView<T> {
  EqHash<T> get eqhash;

  T index_to_value(
    int index,
  );

  int value_to_index(
    T value,
  );

  int? value_to_index_maybe(
    T value,
  );

  Exdo<int> get exdo;

  // TODO • map/foreach over index and value?

  void for_each(
    void Function(
      T v,
      int k,
    ) fn,
  );

  Exdo<T> get exdo_key;

  int get next_address;

  int get length;

  /// Throws if t has not been registered before.
  T guard_contains(
    T t,
  );

  bool does_contain(
    T t,
  );
}

extension ListIndexedExtension<T> on ListIndexed<T> {
  int put_if_absent({
    required T value,
    required void Function(int) on_add,
  }) {
    final q = value_to_index_maybe(value);
    if (q == null) {
      final q = force_allocate(value);
      on_add(q);
      return q;
    } else {
      return q;
    }
  }
}
// endregion

// region impl
class _ListIndexedImpl<T> implements ListIndexed<T> {
  // region preamble
  final List<T> all;
  final HashMap<T, int> map;
  @override
  final EqHash<T> eqhash;

  _ListIndexedImpl({
    required this.eqhash,
    required this.lock_on_build,
  })  : all = <T>[],
        map = eqhash is EqHashDeflt<T>
            ? HashMap<T, int>()
            : HashMap(
                equals: eqhash.equals,
                hashCode: eqhash.hash,
                isValidKey: (_) => true,
              ),
        _lock = null;
  // endregion

  // region view
  @override
  Exdo<int> get exdo {
    force_lock();
    return exdo_list_factory(
      size: all.length,
    );
  }

  @override
  Exdo<T> get exdo_key {
    force_lock();
    return exdo_object_factory(
      eqhash: eqhash,
      keys: all,
    );
  }

  @override
  T index_to_value(
    int index,
  ) {
    return all[index];
  }

  @override
  int value_to_index(
    T value,
  ) {
    return map.force_get(value);
  }

  @override
  int? value_to_index_maybe(
    T value,
  ) {
    return map[value];
  }

  @override
  T guard_contains(
    T t,
  ) {
    if (map.typed_contains_key(t)) {
      return t;
    } else {
      throw Exception(
        "Invalid State, expected the given value to have been indexed before. value: '$t'",
      );
    }
  }

  @override
  bool does_contain(
    T t,
  ) =>
      map.containsKey(t);
  // endregion

  // region mutate
  @override
  int force_allocate(
    T val,
  ) {
    check_lock();
    final _next_address = next_address;
    map.force_set(val, _next_address);
    all.add(val);
    return _next_address;
  }

  @override
  int may_allocate(
    T val,
  ) {
    check_lock();
    if (map.typed_contains_key(val)) {
      return map.force_get(val);
    } else {
      return force_allocate(val);
    }
  }

  @override
  void force_alloc_all(
    Iterable<T> i,
  ) {
    for (final x in i) {
      force_allocate(x);
    }
  }

  @override
  int get next_address => all.length;

  @override
  int get length => all.length;

  @override
  void for_each(
    void Function(T value, int key) fn,
  ) {
    map.forEach(fn);
  }
  // endregion

  // region lock related
  final bool lock_on_build;
  StackTrace? _lock;

  @override
  void lock() {
    if (_lock != null) {
      throw Exception("Already locked.");
    } else {
      force_lock();
    }
  }

  void force_lock() {
    _lock = StackTrace.current;
  }

  void check_lock() {
    if (lock_on_build) {
      if (_lock != null) {
        throw Exception(
            "Can't allocate once an exdo has been built. Built at: $_lock");
      }
    }
  }
  // endregion
}

class _ListIndexedLazyLookupImpl<T> implements ListIndexed<T> {
  final List<T> all;
  HashMap<T, int>? _map;
  @override
  final EqHash<T> eqhash;

  _ListIndexedLazyLookupImpl({
    required this.eqhash,
    required this.lock_on_build,
  })  : all = <T>[],
        _map = null,
        _lock = null;

  HashMap<T, int> get map => _map ??= () {
        final result = eqhash is EqHashDeflt<T>
            ? HashMap<T, int>()
            : HashMap<T, int>(
                equals: eqhash.equals,
                hashCode: eqhash.hash,
                isValidKey: (_) => true,
              );
        for (int i = 0; i < all.length; i++) {
          result.force_set(all[i], i);
        }
        return result;
      }();

  @override
  Exdo<int> get exdo {
    force_lock();
    return exdo_list_factory(
      size: all.length,
    );
  }

  @override
  Exdo<T> get exdo_key {
    force_lock();
    return exdo_object_factory(
      eqhash: eqhash,
      keys: all,
    );
  }

  @override
  T index_to_value(
    int index,
  ) {
    return all[index];
  }

  @override
  int value_to_index(
    T value,
  ) {
    return map.force_get(value);
  }

  @override
  int? value_to_index_maybe(
    T value,
  ) {
    return map[value];
  }

  @override
  T guard_contains(
    T t,
  ) {
    if (map.typed_contains_key(t)) {
      return t;
    } else {
      throw Exception(
        "Invalid State, expected the given value to have been indexed before. value: '$t'",
      );
    }
  }

  @override
  bool does_contain(
    T t,
  ) =>
      map.containsKey(t);

  @override
  int force_allocate(
    T val,
  ) {
    check_lock();
    final _next_address = next_address;
    _map?.force_set(val, _next_address);
    all.add(val);
    return _next_address;
  }

  @override
  int may_allocate(
    T val,
  ) {
    check_lock();
    if (map.typed_contains_key(val)) {
      return map.force_get(val);
    } else {
      return force_allocate(val);
    }
  }

  @override
  void force_alloc_all(
    Iterable<T> i,
  ) {
    for (final x in i) {
      force_allocate(x);
    }
  }

  @override
  int get next_address => all.length;

  @override
  int get length => all.length;

  @override
  void for_each(
    void Function(T value, int key) fn,
  ) {
    for (int i = 0; i < all.length; i++) {
      fn(all[i], i);
    }
  }

  final bool lock_on_build;
  StackTrace? _lock;

  @override
  void lock() {
    if (_lock != null) {
      throw Exception("Already locked.");
    } else {
      force_lock();
    }
  }

  void force_lock() {
    _lock = StackTrace.current;
  }

  void check_lock() {
    if (lock_on_build) {
      if (_lock != null) {
        throw Exception(
            "Can't allocate once an exdo has been built. Built at: $_lock");
      }
    }
  }
}
// endregion
