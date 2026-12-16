// TODO • K should extends Object not Object?.
extension TypeSafeMap<K, V> on Map<K, V> {
  @pragma("vm:prefer-inline")
  bool typed_contains_key(
    K key,
  ) => this.containsKey(key);

  @pragma("vm:prefer-inline")
  V? typed_get(
    K key,
  ) => this[key];

  @pragma("vm:prefer-inline")
  V typed_set(
    K key,
    V value,
  ) => this[key] = value;

  @pragma("vm:prefer-inline")
  V typed_put(
    K key,
    V Function() init,
    void Function(V) action,
  ) {
    if (typed_contains_key(key)) {
      return typed_get(key)!;
    } else {
      final val = typed_set(key, init());
      action(val);
      return val;
    }
  }

  @pragma("vm:prefer-inline")
  W typed_set_2<W extends V>(
    K key,
    W value,
  ) {
    return this[key] = value;
  }

  /// Throws if a value for the given key already exists.
  @pragma("vm:prefer-inline")
  V force_set(
    K key,
    V value, {
    Exception Function(K key)? exception_on_exists,
  }) {
    if (this.containsKey(key)) {
      if (exception_on_exists == null) {
        return throw Exception("The key " + key.toString() + " is already inside the map, but shouldn't be.");
      } else {
        return throw exception_on_exists(key);
      }
    } else {
      return this[key] = value;
    }
  }

  /// Throws if a value for the given key already exists.
  @pragma("vm:prefer-inline")
  W force_set_2<W extends V>(
    K key,
    W value, {
    String Function()? error_message,
  }) {
    if (this.containsKey(key)) {
      throw Exception(
        "The key " +
            key.toString() +
            " is already inside the map, but shouldn't be." +
            () {
              if (error_message == null) {
                return "";
              } else {
                return " Reason: " + error_message();
              }
            }(),
      );
    } else {
      return this[key] = value;
    }
  }

  /// Throws if a value for the given does not already exist.
  @pragma("vm:prefer-inline")
  V override_set(
    K key,
    V Function(V) value, {
    String Function()? error_message,
  }) {
    if (!this.containsKey(key)) {
      throw Exception(
        "The key " +
            key.toString() +
            " is not inside the map, but should be." +
            () {
              if (error_message == null) {
                return "";
              } else {
                return " Reason: " + error_message();
              }
            }(),
      );
    } else {
      return this[key] = value(this[key]!);
    }
  }

  /// Throws if a value for the given key already exists.
  @pragma("vm:prefer-inline")
  K force_set_k(
    K key,
    V value, {
    String Function()? error_message,
  }) {
    if (this.containsKey(key)) {
      throw Exception(
        "The key " +
            key.toString() +
            " is already inside the map, but shouldn't be." +
            () {
              if (error_message == null) {
                return "";
              } else {
                return " Reason: " + error_message();
              }
            }(),
      );
    } else {
      this[key] = value;
      return key;
    }
  }

  @pragma("vm:prefer-inline")
  V force_get(
    K key, {
    String? error_message,
  }) {
    final value = typed_contains_key(key);
    if (!value) {
      throw Exception(
        "Null check operator used on a null value for key: " +
            // Commented out because some keys can take very long to serialize to a string.
            key.toString() +
            () {
              if (error_message == null) {
                return "";
              } else {
                return " (" + error_message + ")";
              }
            }() +
            " had '" +
            this.length.toString() +
            "' elements.",
      );
    } else {
      return this[key]!;
    }
  }

  @pragma("vm:prefer-inline")
  V? typed_remove(
    K key,
  ) => this.remove(key);

  @pragma("vm:prefer-inline")
  V force_remove(
    K key,
  ) {
    final v = typed_remove(key);
    if (v == null) {
      throw Exception(
        "No value for key " + key.toString() + " within map.",
      );
    } else {
      return v;
    }
  }

  @pragma("vm:prefer-inline")
  V get_or_set(
    K key,
    V Function(K) value,
  ) {
    final a = this[key];
    if (a == null) {
      return this[key] = value(key);
    } else {
      return a;
    }
  }
}

extension TypeSafeMapOnObject<K, V extends Object> on Map<K, V> {
  @pragma("vm:prefer-inline")
  V force_get_0(
    K key,
  ) => this[key]!;
}

extension TypeSafeMapEntries<K, V> on Iterable<MapEntry<K, V>> {
  /// Folds entries into a [Map], throwing if any key appears more than once.
  /// The [Map.fromEntries] constructor silently keeps the last value on
  /// collision; this one surfaces the collision instead.
  Map<K, V> to_unique_map({
    String Function(K key)? exception_on_exists,
  }) {
    final out = <K, V>{};
    for (final entry in this) {
      out.force_set(
        entry.key,
        entry.value,
        exception_on_exists: exception_on_exists == null
            ? null
            : (k) => Exception(exception_on_exists(k)),
      );
    }
    return out;
  }
}

extension TypeSafeSet<K> on Set<K> {
  @pragma("vm:prefer-inline")
  bool typed_contains(
    K key,
  ) => this.contains(key);

  @pragma("vm:prefer-inline")
  bool typed_contains_all(
    Iterable<K> key,
  ) => this.containsAll(key);

  /// Throws if a value for the given key already exists.
  @pragma("vm:prefer-inline")
  void force_add(
    K key, {
    String? error_message,
  }) {
    if (this.contains(key)) {
      throw Exception(
        "The key " +
            key.toString() +
            " is already inside the map, but shouldn't be." +
            () {
              if (error_message == null) {
                return "";
              } else {
                return " Reason: " + error_message;
              }
            }(),
      );
    } else {
      this.add(key);
    }
  }

  @pragma("vm:prefer-inline")
  void force_add_all(
    Iterable<K> key, {
    String? error_message,
  }) {
    for(final k in key) {
      force_add(k);
    }
  }

  /// Throws if a value for the given key already exists.
  @pragma("vm:prefer-inline")
  void force_remove(
    K key, {
    String? error_message,
  }) {
    if (!this.contains(key)) {
      throw Exception(
        "The key " +
            key.toString() +
            " is not inside the map, but should have been." +
            () {
              if (error_message == null) {
                return "";
              } else {
                return " Reason: " + error_message;
              }
            }(),
      );
    } else {
      this.remove(key);
    }
  }

  @pragma("vm:prefer-inline")
  bool typed_remove(
    K key,
  ) => this.remove(key);

  @pragma("vm:prefer-inline")
  Set<K> typed_intersection(
    Set<K> key,
  ) => this.intersection(key);

  @pragma("vm:prefer-inline")
  Set<K> typed_difference(
    Set<K> key,
  ) => this.difference(key);

  @pragma("vm:prefer-inline")
  void typed_remove_all(
    Iterable<K> key,
  ) => this.removeAll(key);

  @pragma("vm:prefer-inline")
  Set<K> toggle(
    K value,
  ) {
    if (contains(value)) {
      return Set.of(this)..remove(value);
    } else {
      return Set.of(this)..add(value);
    }
  }
}
