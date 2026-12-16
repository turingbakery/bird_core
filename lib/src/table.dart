extension type Table<K extends num, V>(List<V> _list) implements Object {
  // region accessy
  @pragma('vm:prefer-inline')
  V get(
    K key,
  ) =>
      _list[key as int];

  @pragma('vm:prefer-inline')
  V set(
    K key,
    V value,
  ) =>
      _list[key as int] = value;

  void add(
    V v,
  ) => _list.add(v);

  void add_all(
    Iterable<V> v,
  ) => _list.addAll(v);
  // endregion

  // region iteration
  @pragma('vm:prefer-inline')
  void for_all(
    void Function(K key, V value) fn,
  ) {
    for (int i = 0; i < _list.length; i++) {
      fn(i as K, _list[i]);
    }
  }

  @pragma('vm:prefer-inline')
  void for_values(
    void Function(V value) fn,
  ) {
    for (int i = 0; i < _list.length; i++) {
      fn(_list[i]);
    }
  }

  @pragma('vm:prefer-inline')
  void for_keys(
    void Function(K value) fn,
  ) {
    for (int i = 0; i < _list.length; i++) {
      fn(i as K);
    }
  }

  /// Like [for_all], but with early exit: returning `true` from [fn] stops the
  /// iteration (a `break`); returning `false` continues. Zero allocation, unlike
  /// iterating entries.
  @pragma('vm:prefer-inline')
  void for_all_eager(
    bool Function(K key, V value) fn,
  ) {
    for (int i = 0; i < _list.length; i++) {
      if (fn(i as K, _list[i])) return;
    }
  }
  // endregion

  // region transformation
  @pragma('vm:prefer-inline')
  Table<K, V2> map_values<V2>(
    V2 Function(V) fn,
  ) =>
      Table(
        [
          for (int i = 0; i < _list.length; i++) fn(_list[i]),
        ],
      );

  @pragma('vm:prefer-inline')
  Table<K, V2> map_all<V2>(
    V2 Function(K, V) fn,
  ) =>
      Table(
        [
          for (int i = 0; i < _list.length; i++) fn(i as K, _list[i]),
        ],
      );

  @pragma('vm:prefer-inline')
  Table<K, V2> map_keys<V2>(
    V2 Function(K) fn,
  ) =>
      Table(
        [
          for (int i = 0; i < _list.length; i++) fn(i as K),
        ],
      );

  @pragma('vm:prefer-inline')
  Table<K, V2> map_none<V2>(
    V2 Function() fn,
  ) =>
      Table(
        [
          for (int i = 0; i < _list.length; i++) fn(),
        ],
      );
  // endregion

  // region listing
  @pragma('vm:prefer-inline')
  List<K> get keys => List.generate(_list.length, (i) => i as K);

  @Deprecated("---")
  @pragma('vm:prefer-inline')
  List<V> get raw => _list;

  @pragma('vm:prefer-inline')
  List<V> get raw2 => _list;

  @pragma('vm:prefer-inline')
  @Deprecated('allocates a MapEntry per row; use for_all / for_all_eager (or for_keys/for_values). '
      'Kept only for the few call sites that need expression/collection-for or yield.')
  Iterable<MapEntry<K, V>> entries() => _list
      .asMap()
      .entries
      .map((a) => MapEntry<K, V>(a.key as K, a.value));
  // endregion

  // region stats
  @pragma('vm:prefer-inline')
  int get length => _list.length;
  // endregion
}

extension TableExtension<K extends num, V extends Object> on Table<K, V?> {
  V put_if_absent(
    K k,
    V Function() fn,
  ) {
    final v = this.get(k);
    if (v == null) {
      final x = fn();
      this.set(k, x);
      return x;
    } else {
      return v;
    }
  }
}

extension TableAllocate<K extends num, V> on Table<K, V> {
  K allocate(
    V value,
  ) {
    final k = length as K;
    raw2.add(value);
    return k;
  }
}