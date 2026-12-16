import 'dart:math' show Random;
import 'dart:typed_data' show ByteData;

void main() {
  // print(subsets_factory(items: ["a", "b", "c", "d"]).run_all().join("\n"));
  print(amalgams_factory(r: 2, items: ["a", "b", "c", "d"]).run_all().join("\n"));
}

// region public
// region storage
Storage<T> storage_factory<T>({
  required Combinatorics<T> combinatorics,
}) {
  return _StorageImpl(
    combinatorics: combinatorics,
  );
}

/// A storage wrapper for a combinatorics instance.
///
/// This allows us to remove selections from the structure and
/// keep track of the remaining selections in a memory efficient
/// way (one bit per selection).
///
/// (Only meant for small to moderate sized combinatorics structures.)
abstract class Storage<T> {
  /// The combinatorics object being wrapped.
  Combinatorics<T> get combinatorics;

  /// Whether a selection is still in the storage structure.
  bool contains(
    List<T> selection,
  );

  /// Toggle whether a selection is still in the storage structure.
  void toggle(
    List<T> selection,
  );

  /// Remove a selection from the storage structure.
  void remove(
    List<T> selection,
  );

  /// Remove some selections from the storage structure.
  void removeAll(
    List<List<T>> selections,
  );

  /// Remove selections matching a predicate from the storage structure.
  void removeWhere(
    bool Function(List<T>) predicate,
  );

  /// Add a selection to the storage structure.
  void add(
    List<T> selection,
  );

  /// Add some selections to the storage structure.
  void addAll(
    List<List<T>> selections,
  );

  /// Add selections matching a predicate to the storage selection.
  void addWhere(
    bool Function(List<T>) predicate,
  );

  /// The first remaining selection in the storage structure.
  List<T> firstRemaining();
}
// endregion

// region factories
// region amalgams
/// A pseudo-list of amalgams (permutations with repetition).
///
/// A pseudo-list 'containing' all the `r`-amalgams (order important,
/// repetition allowed) of objects taken from the list `items`.
Combinatorics<T> amalgams_factory<T>({
  required int r,
  required List<T> items,
}) {
  return _Amalgams(
    r: r,
    items: items,
  );
}
// endregion

// region combinations
/// A pseudo-list 'containing' all the `r`-combinations of objects taken from
/// the list `items`.
Combinatorics<T> combinations_factory<T>({
  required int r,
  required List<T> items,
}) {
  return _Combinations(
    r: r,
    items: items,
  );
}
// endregion

// region compositions
/// A pseudo-list of Compositions (combinations with repetition).
///
/// A pseudo-list 'containing' all the `r`-Compositions of objects taken from
/// the list `items`.
Combinatorics<T> compositions_factory<T>({
  required int r,
  required List<T> items,
}) {
  return _Compositions(
    r: r,
    items: items,
  );
}
// endregion

// region permutations
/// A pseudo-list 'containing' all the `r`-permutations of objects taken from
/// the list `items`.
Combinatorics<T> permutations_factory<T>({
  required int r,
  required List<T> items,
}) {
  return _Permutations(
    r: r,
    items: items,
  );
}
// endregion

// region compounds
/// A pseudo-list 'containing' all the compounds (permutations of
/// unspecified length) of objects taken from the list `elements`.
Combinatorics<T> compounds_factory<T>({
  required List<T> items,
}) {
  return _Compounds(
    items: items,
  );
}
// endregion

// region subsets
/// A pseudo-list 'containing' all the subsets of objects taken from
/// the list `elements`.
/// Also known as the powerset if the given items are considered to
/// be an alphabet.
// TODO equality might be tricky here.
Combinatorics<T> subsets_factory<T>({
  required List<T> items,
}) {
  return _Subsets(
    items: items,
  );
}
// endregion
// endregion

// region combinatorics
extension CombinatoricsExtension<T> on Combinatorics<T> {
  Iterable<List<T>> run_but_last() {
    return run(
      BigInt.zero,
      this.length - BigInt.one,
    );
  }

  Iterable<List<T>> run_all() {
    return run(
      BigInt.zero,
      this.length,
    );
  }
}

abstract class Combinatorics<T> {
  /// The source list of this pseudo-list.
  List<T> get items;

  /// The number of arrangements 'contained' in this pseudo-list.
  BigInt get length;

  /// Returns a range of arrangements.
  ///
  /// The arrangements 'stored' in this pseudo-list from index `from`
  /// up to but not including `to`.
  Iterable<List<T>> range(
    BigInt fromTo, [
    BigInt? to,
  ]);

  /// An `Iterable` object that 'contains' all the arrangements.
  ///
  /// Example:
  ///
  ///     var permutations = Permutations(3, characters('abcd'));
  ///     for (var permutation in permutations.iterable) {
  ///       print(permutation);
  ///     }
  ///
  /// The `iterable` property can also be obtained by simply calling the
  /// combinatoric object. For example, the above code is equivalent to:
  ///
  ///     var permutations = Permutations(3, characters('abcd'));
  ///     for (var permutation in permutations()) {
  ///       print(permutation);
  ///     }
  Iterable<List<T>> run([
    BigInt? from_to,
    BigInt? to,
  ]);

  /// Generates a random sample of arrangements from this pseudo-list.
  Iterable<List<T>> sample(
    int n, {
    int? seed,
    bool with_replacement = false,
  });

  /// The `k`th arrangement.
  List<T> get(
    BigInt k,
  );

  /// The index of `arrangement`.
  BigInt indexOf(
    List<T> arrangement, [
    BigInt start,
  ]);

  /// Whether the structure contains `arrangement`.
  bool contains(
    List<T> arrangement,
  );
}
// endregion
// endregion

// region internal
// region storage
class _StorageImpl<T> implements Storage<T> {
  @override
  final Combinatorics<T> combinatorics;

  _StorageImpl({
    required this.combinatorics,
  }) {
    final bitsInByte = BigInt.from(8),
        numberOfBytes =
            (combinatorics.length ~/ bitsInByte + BigInt.one).toInt();
    _data = ByteData(numberOfBytes);
  }

  /// The data storing whether each selection is contained.
  late ByteData _data;

  void _checkselection(List<T> selection) {
    if (!combinatorics.contains(selection)) {
      throw Exception('''
Combinatorics structure:
  $combinatorics
does not contain:
  $selection
''');
    }
  }

  @override
  bool contains(List<T> selection) {
    _checkselection(selection);
    final index = combinatorics.indexOf(selection).toInt(),
        byte = index ~/ 8,
        bit = index % 8,
        mask = 1 << bit;
    return _data.getUint8(byte) & mask == 0;
  }

  @override
  void toggle(List<T> selection) {
    _checkselection(selection);
    final index = combinatorics.indexOf(selection).toInt(),
        byte = index ~/ 8,
        bit = index % 8,
        mask = 1 << bit;
    _data.setUint8(byte, _data.getUint8(byte) ^ mask);
  }

  @override
  void remove(List<T> selection) {
    _checkselection(selection);
    if (contains(selection)) {
      toggle(selection);
    }
  }

  @override
  void removeAll(List<List<T>> selections) {
    for (final selection in selections) {
      remove(selection);
    }
  }

  @override
  void removeWhere(bool Function(List<T>) predicate) {
    for (final selection in combinatorics.run().where(predicate)) {
      remove(selection);
    }
  }

  @override
  void add(List<T> selection) {
    _checkselection(selection);
    if (!contains(selection)) {
      toggle(selection);
    }
  }

  @override
  void addAll(List<List<T>> selections) {
    for (final selection in selections) {
      add(selection);
    }
  }

  @override
  void addWhere(bool Function(List<T>) predicate) {
    for (final selection in combinatorics.run().where(predicate)) {
      add(selection);
    }
  }

  @override
  List<T> firstRemaining() {
    int byte = 0;
    int mask = 1;
    int bit = 0;
    while (byte < _data.lengthInBytes && _data.getUint8(byte) == 255) {
      byte++;
    }
    if (byte == _data.lengthInBytes) {
      return <T>[];
    } else {
      while (_data.getUint8(byte) & mask != 0) {
        mask <<= 1;
        bit++;
      }
      return combinatorics.get(BigInt.from(8 * byte + bit));
    }
  }
}
// endregion

// region impl
// region amalgams
class _Amalgams<T> with _CombinatoricsMixin<T> {
  @override
  final List<T> items;

  /// The number of items taken from `items`.
  final int r;
  @override
  late final BigInt length;

  _Amalgams({
    required this.r,
    required this.items,
  }) {
    if (r < 0) throw Exception('Cannot take $r items from ${items.length}.');
    if (!_itemsAreUnique(items)) throw Exception('Items are not unique.');
    // math.pow(items.length, r).toInt();
    length = BigInt.from(items.length).pow(r);
  }

  @override
  List<T> get(BigInt k) {
    return _amalgam(_adjusted_index(k, length), r, items);
  }

  /// Returns the index of `amalgam` in the list of arranged amalgams.
  @override
  BigInt indexOf(List<T> amalgam, [BigInt? start]) {
    final startIndex = start ?? BigInt.zero;
    if (contains(amalgam)) {
      final result = _inverse_amalgam(amalgam, items);
      if (result >= startIndex) {
        return result;
      } else {
        return BigInt.from(-1);
      }
    } else {
      return BigInt.from(-1);
    }
  }

  /// Returns whether `x` is in the pseudo-list.
  @override
  bool contains(List<T> x) {
    return _itemsExistInUniversal(x, items);
  }
}
// endregion

// region combinations
class _Combinations<T> with _CombinatoricsMixin<T> {
  @override
  final List<T> items;
  @override
  late final BigInt length = _nCr(items.length, r);
  final int r;

  _Combinations({
    required this.r,
    required this.items,
  }) {
    if (r < 0 || r > items.length) {
      throw Exception('Cannot take $r items from ${items.length}.');
    }
    if (!_itemsAreUnique(items)) throw Exception('Items are not unique.');
  }

  @override
  List<T> get(BigInt k) {
    return _combination(_adjusted_index(k, length), r, items);
  }

  /// Returns the index of `combination` in the list of
  /// arranged combinations.
  @override
  BigInt indexOf(List<T> combination, [BigInt? start]) {
    final startIndex = start ?? BigInt.zero;
    if (contains(combination)) {
      final result = _inverseCombination(combination, items);
      if (result >= startIndex) {
        return result;
      } else {
        return BigInt.from(-1);
      }
    } else {
      return BigInt.from(-1);
    }
  }

  /// Returns whether `x` is in the pseudo-list.
  @override
  bool contains(List<T> x) =>
      _itemsExistInUniversal(x, items) && _itemsAreUnique(x);
}
// endregion

// region compositions
class _Compositions<T> with _CombinatoricsMixin<T> {
  @override
  final List<T> items;

  /// The number of items taken from `items`.
  final int r;
  @override
  late final BigInt length = _nCr(items.length + r - 1, r);

  _Compositions({
    required this.r,
    required this.items,
  }) {
    if (r < 0) throw Exception('Cannot take $r items from ${items.length}.');
    if (!_itemsAreUnique(items)) throw Exception('Items are not unique.');
  }

  @override
  List<T> get(BigInt k) {
    return _composition(_adjusted_index(k, length), r, items);
  }

  /// Returns the index of `selection` in the list of arranged Compositions.
  @override
  BigInt indexOf(List<T> selection, [BigInt? start]) {
    final startIndex = start ?? BigInt.zero;
    if (contains(selection)) {
      final result = _inverseComposition(selection, items);
      if (result >= startIndex) {
        return result;
      } else {
        return BigInt.from(-1);
      }
    } else {
      return BigInt.from(-1);
    }
  }

  /// Returns whether `x` is in the pseudo-list.
  @override
  bool contains(List<T> x) => _itemsExistInUniversal(x, items);
}
// endregion

// region permutations
class _Permutations<T> with _CombinatoricsMixin<T> {
  @override
  final List<T> items;

  /// The number of items taken from `items`.
  final int r;
  @override
  late final BigInt length = _nPr(items.length, r);

  _Permutations({
    required this.r,
    required this.items,
  }) {
    if (r < 0 || r > items.length) {
      throw Exception('Cannot take $r items from ${items.length}.');
    }
    if (!_itemsAreUnique(items)) {
      throw Exception('Items are not unique.');
    }
  }

  @override
  List<T> get(BigInt k) {
    return _permutation(_adjusted_index(k, length), r, items);
  }

  /// Returns the index of `permutation` in the list of arranged permutations.
  @override
  BigInt indexOf(List<T> permutation, [BigInt? start]) {
    final startIndex = start ?? BigInt.zero;
    if (contains(permutation)) {
      final result = _inverse_permutation(permutation, items);
      if (result >= startIndex) {
        return result;
      } else {
        return BigInt.from(-1);
      }
    } else {
      return BigInt.from(-1);
    }
  }

  /// Returns whether `x` is in the pseudo-list.
  @override
  bool contains(List<T> x) {
    return _itemsExistInUniversal(x, items) && _itemsAreUnique(x);
  }
}
// endregion

// region compounds
class _Compounds<T> with _CombinatoricsMixin<T> {
  @override
  final List<T> items;
  @override
  late final BigInt length = List<BigInt>.generate(
      items.length + 1, (r) => _nPr(items.length, r)).fold<BigInt>(
    BigInt.zero,
        (a, b) => a + b,
  );

  _Compounds({
    required this.items,
  }) {
    if (!_itemsAreUnique(items)) throw Exception('Items are not unique.');
  }

  @override
  List<T> get(BigInt k) {
    return _compound(_adjusted_index(k, length), items);
  }

  /// Returns the index of `subset` in the list of arranged subsets.
  @override
  BigInt indexOf(List<T> compound, [BigInt? start]) {
    final startIndex = start ?? BigInt.zero;
    if (contains(compound)) {
      final result = _inverseCompound(compound, items);
      if (result >= startIndex) {
        return result;
      } else {
        return BigInt.from(-1);
      }
    } else {
      return BigInt.from(-1);
    }
  }

  /// Returns whether `x` is in the pseudo-list.
  @override
  bool contains(List<T> x) {
    return _itemsExistInUniversal(x, items) && _itemsAreUnique(x);
  }
}
// endregion

// region subsets
class _Subsets<T> with _CombinatoricsMixin<T> {
  @override
  final List<T> items;
  @override
  late final BigInt length = BigInt.one << items.length;

  _Subsets({
    required this.items,
  }) {
    if (!_itemsAreUnique(items)) throw Exception('Items are not unique.');
  }

  @override
  List<T> get(BigInt k) {
    return _subset(_adjusted_index(k, length), items);
  }

  /// Returns the index of `subset` in the list of arranged subsets.
  @override
  BigInt indexOf(List<T> subset, [BigInt? start]) {
    final startIndex = start ?? BigInt.zero;
    if (contains(subset)) {
      final result = _inverse_subset(subset, items);
      if (result >= startIndex) {
        return result;
      } else {
        return BigInt.from(-1);
      }
    } else {
      return BigInt.from(-1);
    }
  }

  /// Returns whether `x` is in the pseudo-list.
  @override
  bool contains(List<T> x) {
    return _itemsExistInUniversal(x, items) && _itemsAreUnique(x);
  }
}
// endregion
// endregion

// region logic
// region combinatorics
/// Calculates `n`!
// TODO simplify to an iterative solution.
final _fact = () {
  // Cache to store calculated factorials.
  final _fact_cache = <int, BigInt>{};
  BigInt fact(
    int n,
  ) {
    if (_fact_cache.containsKey(n)) {
      return _fact_cache[n]!;
    } else {
      if (n < 2) {
        return BigInt.one;
      } else {
        return _fact_cache[n] = BigInt.from(n) * fact(n - 1);
      }
    }
  }

  return fact;
}();

/// Calculates the number of permutations of `r` items taken from `n`.
BigInt _nPr(
  int n,
  int r,
) {
  // TODO simplify to an iterative solution
  return _fact(n) ~/ _fact(n - r);
}

/// Calculates the number of combinations of `r` items taken from `n`.
BigInt _nCr(
  int n,
  int r,
) {
  return _nPr(n, r) ~/ _fact(r);
}
// endregion

// region permutation worker
/// Gives `k`th permutation in the ordered list of permutations of
/// items taken from `items`.
List<T> _permutation_worker<T>(
  BigInt k,
  List<T> items,
) {
  final n = items.length;
  if (n <= 1) {
    return items;
  } else {
    final bi_n = BigInt.from(n);
    final group = k ~/ bi_n;
    final mod = k % bi_n;
    final position =
        group % BigInt.two == BigInt.zero ? bi_n - mod - BigInt.one : mod;
    return _permutation_worker<T>(group, items.sublist(0, n - 1))
      ..insert(position.toInt(), items[n - 1]);
  }
}

/// Gives the index of `permutation` in the ordered list of permutations of
/// items taken from `items`.
BigInt _inverse_permutation_worker<T>(
  List<T> permutation,
  List<T> items,
) {
  if (permutation.length == 1) {
    return BigInt.zero;
  }
  final n = items.length;
  final biN = BigInt.from(n);
  final index = BigInt.from(permutation.indexOf(items.last));
  final group = _inverse_permutation_worker<T>(
    permutation.where((x) => x != items.last).toList(),
    items.sublist(0, items.length - 1),
  );
  return biN * group +
      (group % BigInt.two == BigInt.zero ? biN - index - BigInt.one : index);
}
// endregion

// region impl
// region combination
/// Gives `k`th combination in the ordered list of combinations of
/// `r` items taken from `items`.
List<T> _combination<T>(
  BigInt k,
  int r,
  List<T> items,
) {
  if (r == 0) {
    return [];
  }
  final n = items.length;
  int position = 0;
  BigInt d = _nCr(n - position - 1, r - 1);
  while (k >= d) {
    // ignore: parameter_assignments
    k -= d;
    position += 1;
    d = _nCr(n - position - 1, r - 1);
  }
  final tail = items.sublist(position + 1);
  return [items[position], ..._combination<T>(k, r - 1, tail)];
}

/// Gives the index of `combination` in the ordered list of combinations of
/// items taken from `items`.
BigInt _inverseCombination<T>(
  List<T> combination,
  List<T> items,
) {
  BigInt helper(List<T> combination, List<T> items) {
    if (combination.isEmpty) {
      return BigInt.zero;
    }
    int r = combination.length, n = items.length, itemIndex = 0;
    BigInt k = BigInt.zero;
    while (combination[0] != items[itemIndex]) {
      k += _nCr(n - itemIndex - 1, r - 1);
      itemIndex += 1;
    }
    return k + helper(combination.sublist(1), items.sublist(itemIndex + 1));
  }

  return helper(_sortedArrangement<T>(combination, items), items);
}
// endregion

// region composition
/// Gives `k`th composition in the ordered list of compositions of
/// `r` items taken from `items`.
List<T> _composition<T>(
  BigInt k,
  int r,
  List<T> items,
) {
  int n = items.length, position = 0;
  BigInt d = _nCr(n + r - position - 2, r - 1);
  while (k >= d) {
    // ignore: parameter_assignments
    k -= d;
    position += 1;
    d = _nCr(n + r - position - 2, r - 1);
  }
  if (r == 0) {
    return [];
  } else {
    final tail = items.sublist(position);
    return [items[position], ..._composition<T>(k, r - 1, tail)];
  }
}

/// Gives the index of `composition` in the ordered list of compositions of
/// items taken from `items`.
BigInt _inverseComposition<T>(
  List<T> composition,
  List<T> items,
) {
  BigInt helper(
    List<T> composition,
    List<T> items,
  ) {
    if (composition.isEmpty) {
      return BigInt.zero;
    }
    int n = items.length, r = composition.length, itemIndex = 0;
    BigInt k = BigInt.zero;
    while (composition[0] != items[itemIndex]) {
      k += _nCr(n + r - itemIndex - 2, r - 1);
      itemIndex += 1;
    }

    return k + helper(composition.sublist(1), items.sublist(itemIndex));
  }

  return helper(_sortedArrangement<T>(composition, items), items);
}
// endregion

// region permutation
/// Gives `k`th permutation in the ordered list of permutations of
/// `r` items taken from `items`.
List<T> _permutation<T>(
  BigInt k,
  int r,
  List<T> items,
) {
  final f = _fact(r);
  final group = k ~/ f;
  final item = k % f;
  final comb = _combination<T>(group, r, items);
  return _permutation_worker<T>(item, comb);
}

/// Gives the index of `permutation` in the ordered list of permutations of
/// items taken from `items`.
BigInt _inverse_permutation<T>(
  List<T> permutation,
  List<T> items,
) {
  final r = permutation.length;
  if (r == 0) {
    return BigInt.zero;
  } else {
    final sortedPermutation = _sortedArrangement<T>(permutation, items);
    final group = _inverseCombination<T>(sortedPermutation, items);
    return group * _fact(r) +
        _inverse_permutation_worker<T>(permutation, sortedPermutation);
  }
}
// endregion

// region amalgam
/// Gives `k`th amalgam in the ordered list of amalgams of
/// `r` items taken from `items`.
List<T> _amalgam<T>(
  BigInt k,
  int r,
  List<T> items,
) {
  return List<T>.generate(r, (i) {
    final p = BigInt.from(items.length).pow(r - i - 1);
    final index = k ~/ p;
    // ignore: parameter_assignments
    k %= p;
    return items[index.toInt()];
  });
}

/// Gives the index of `amalgam` in the ordered list of amalgams of
/// items taken from `items`.
BigInt _inverse_amalgam<T>(
  List<T> amalgam,
  List<T> items,
) {
  final r = amalgam.length;
  final n = BigInt.from(items.length);
  final powers = List<BigInt>.filled(r, BigInt.one, growable: false);
  for (int i = 1; i < powers.length; i++) {
    powers[i] = powers[i - 1] * n;
  }
  return List<BigInt>.generate(
          r,
          (position) =>
              BigInt.from(items.indexOf(amalgam[position])) *
              powers[r - position - 1])
      .fold<BigInt>(BigInt.zero, (a, b) => a + b);
}
// endregion

// region subset
/// Gives `k`th subset in the ordered list of subsets of
/// items taken from `items`.
List<T> _subset<T>(
  BigInt j,
  List<T> items,
) {
  final l = items.length;
  final k = _adjusted_index(j, BigInt.one << l);
  final r = <T>[];
  for (int i = 0; i < l; i++) {
    if (k & (BigInt.one << i) != BigInt.zero) {
      r.add(items[i]);
    }
  }
  return r;
}

/// Gives the index of `subset` in the ordered list of subsets of
/// items taken from `items`.
BigInt _inverse_subset<T>(
  List<T> subset,
  List<T> items,
) {
  BigInt helper(List<T> subset, List<T> items) {
    BigInt k = BigInt.zero, power = BigInt.one;
    for (int index = 0; index < items.length; index++) {
      if (subset.contains(items[index])) {
        k += power;
      }
      power *= BigInt.two;
    }
    return k;
  }

  return helper(_sortedArrangement<T>(subset.toSet().toList(), items), items);
}
// endregion

// region compound
/// Gives `k`th compound in the ordered list of compounds of
/// items taken from `items`.
List<T> _compound<T>(
  BigInt k,
  List<T> items,
) {
  final n = items.length;
  int r = 0;
  BigInt j = k;
  for (; r < n; r++) {
    final group_size = _nPr(n, r);
    if (j >= group_size) {
      j -= group_size;
    } else {
      break;
    }
  }
  return _permutation<T>(j, r, items);
}

/// Gives the index of `compound` in the ordered list of compounds of
/// items taken from `items`.
BigInt _inverseCompound<T>(
  List<T> compound,
  List<T> items,
) {
  BigInt k =
      List<BigInt>.generate(compound.length, (r) => _nPr(items.length, r))
          .fold<BigInt>(BigInt.zero, (a, b) => a + b);
  // ignore: join_return_with_assignment
  k += _inverse_permutation<T>(compound, items);
  return k;
}
// endregion
// endregion

// region combinatorics
mixin _CombinatoricsMixin<T> implements Combinatorics<T> {
  Iterable<List<T>> _range(
    BigInt from,
    BigInt to,
  ) sync* {
    do {
      yield this.get(_adjusted_index(from, length));
      // ignore: parameter_assignments
      from += BigInt.one;
    } while (_adjusted_index(from, length) != _adjusted_index(to, length));
  }

  @override
  Iterable<List<T>> range(
    BigInt fromTo, [
    BigInt? to,
  ]) {
    BigInt bi_from = fromTo;
    final BigInt biTo;
    if (to == null) {
      biTo = bi_from;
      bi_from = BigInt.zero;
    } else {
      biTo = to;
    }
    if (bi_from == biTo) {
      return const Iterable.empty();
    } else {
      return _range(bi_from, biTo);
    }
  }

  @override
  Iterable<List<T>> run([
    BigInt? from_to,
    BigInt? to,
  ]) {
    BigInt biFrom;
    BigInt biTo;
    if (from_to == null && to == null) {
      biFrom = BigInt.zero;
      biTo = length;
    } else {
      if (from_to is BigInt) {
        biFrom = from_to;
      } else {
        throw Exception('Expecting int or BigInt in range.');
      }
      if (to == null) {
        biTo = biFrom;
        biFrom = BigInt.zero;
      } else {
        biTo = to;
      }
    }

    return _range(biFrom, biTo);
  }

  @override
  Iterable<List<T>> sample(
    int n, {
    int? seed,
    bool with_replacement = false,
  }) {
    BigInt indexGenerator() {
      final rand = seed == null ? Random() : Random(seed);
      BigInt index = BigInt.zero;
      final bits = length.bitLength + 1;
      for (var i = 0; i < bits; i++) {
        index += rand.nextBool() ? BigInt.one : BigInt.zero;
        if (i < bits - 1) {
          index <<= 1;
        }
        if (index > length - BigInt.one) {
          index = BigInt.zero;
          i = 0;
        }
      }
      return index;
    }

    if (with_replacement) {
      return List<BigInt>.generate(n, (_) => indexGenerator())
          .map((i) => this.get(i));
    } else {
      if (BigInt.from(n) > length) {
        throw Exception("Cannot take more than $length without replacement.");
      }
      final indices = <BigInt>{};
      while (indices.length < n) {
        indices.add(indexGenerator());
      }
      return indices.map((i) => this.get(i));
    }
  }
}
// endregion

// region other
/// Returns an index in the domain [0, n[.
BigInt _adjusted_index(
  BigInt k,
  BigInt n,
) {
  return k % n;
}

/// Returns the items in `arrangement` in the same order as they appear in `items`.
List<T> _sortedArrangement<T>(
  List<T> arrangement,
  List<T> items,
) {
  // TODO • implicit equality.
  return (List<T>.from(arrangement))
    ..sort((x, y) => items.indexOf(x).compareTo(items.indexOf(y)));
}

/// Checks whether the items in `items` are unique.
bool _itemsAreUnique<T>(
  List<T> items,
) {
  // TODO • implicit equality.
  return items.toSet().length == items.length;
}

/// Checks whether all items in `items` are in `universal`.
bool _itemsExistInUniversal<T>(
  List<T> items,
  List<T> universal,
) {
  // TODO • implicit equality.
  return items.every(universal.contains);
}
// endregion
// endregion
// endregion
