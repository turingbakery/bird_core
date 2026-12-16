import 'dart:collection';

import 'package:bird_core/eq.dart';

/// Equality on maps.
///
/// Two maps are equal if they have the same number of entries, and if the
/// entries of the two maps are pairwise equal on both key and value.
///
/// The [equals] and [hash] methods accepts `null` values,
/// even if the isValidKey returns `false` for `null`.
/// The [hash] of `null` is `null.hashCode`.
class MapEqHash<K extends Object, V extends Object>
    extends EqHashBase<Map<K, V>> {
  const MapEqHash(
    bool Function(Map<K, V> e1, Map<K, V> e2) equals,
    int Function(Map<K, V> e) hash,
  ) : super(
          equals,
          hash,
        );
}

class MapHash<K extends Object, V extends Object> {
  static const int _HASH_MASK = 0x7fffffff;

  final int Function(K) khash;
  final int Function(V) vhash;

  const MapHash(this.khash, this.vhash);

  int hash(
    Map<K, V> map,
  ) {
    // if (map == null) return null.hashCode;
    var hash = 0;
    for (final e in map.entries) {
      final keyHash = khash(e.key);
      final valueHash = vhash(e.value);
      hash = (hash + 3 * keyHash + 7 * valueHash) & _HASH_MASK;
    }
    hash = (hash + (hash << 3)) & _HASH_MASK;
    hash ^= hash >> 11;
    hash = (hash + (hash << 15)) & _HASH_MASK;
    return hash;
  }
}

class MapEq<K, V> {
  final int Function(K) khash;
  final int Function(V) vhash;
  final bool Function(K, K) keq;
  final bool Function(V, V) veq;

  const MapEq(
    this.keq,
    this.veq,
    this.khash,
    this.vhash,
  );

  bool call(Map<K, V>? map1, Map<K, V>? map2) {
    if (identical(map1, map2)) {
      return true;
    }
    if (map1 == null || map2 == null) {
      return false;
    }
    final length = map1.length;
    if (length != map2.length) {
      return false;
    }
    final equalElementCounts = HashMap<_MapEntryWithEqAndHash<K, V>, int>();
    for (final key in map1.keys) {
      final entry =
          _MapEntryWithEqAndHash<K, V>(khash, vhash, keq, veq, key, map1[key]);
      final count = equalElementCounts[entry] ?? 0;
      equalElementCounts[entry] = count + 1;
    }
    for (final key in map2.keys) {
      final entry =
          _MapEntryWithEqAndHash<K, V>(khash, vhash, keq, veq, key, map2[key]);
      final count = equalElementCounts[entry];
      if (count == null || count == 0) {
        return false;
      }
      equalElementCounts[entry] = count - 1;
    }
    return true;
  }
}

class _MapEntryWithEqAndHash<K, V> {
  static const int _HASH_MASK = 0x7fffffff;

  final int Function(K) khash;
  final int Function(V) vhash;
  final bool Function(K, K) keq;
  final bool Function(V, V) veq;
  final K? key;
  final V? value;

  _MapEntryWithEqAndHash(
      this.khash, this.vhash, this.keq, this.veq, this.key, this.value);

  @override
  int get hashCode =>
      (3 * NullableHash(khash)(key) + 7 * NullableHash(vhash)(value)) &
      _HASH_MASK;

  @override
  bool operator ==(Object other) =>
      other is _MapEntryWithEqAndHash<K, V> &&
      NullableEq<K>(keq)(key, other.key) &&
      NullableEq<V>(veq)(value, other.value);
}
