import 'package:bird_core/eq.dart';

/// Equality on lists.
///
/// Two lists are equal if they have the same length and their elements
/// at each index are equal.
///
/// This is effectively the same as IterableEquality except that it
/// accesses elements by index instead of through iteration.
///
/// The [equals] and [hash] methods accepts `null` values,
/// even if the isValidKey returns `false` for `null`.
/// The [hash] of `null` is `null.hashCode`.
class ListEqHash<T> extends EqHashBase<List<T>> {
  ListEqHash(
    ListEq<T> eq,
    ListHash<T> hash,
  ) : super(eq.call, hash.call);

  ListEqHash.both(
    EqHash<T> eq,
  ) : super(
          ListEq(eq.equals).call,
          ListHash(eq.hash).call,
        );
}

class ListEq<T> {
  final bool Function(T a, T b) elementEq;

  const ListEq(
    this.elementEq,
  );

  bool call(
    List<T> list1,
    List<T> list2,
  ) {
    if (identical(list1, list2)) {
      return true;
    } else {
      final length = list1.length;
      if (length != list2.length) {
        return false;
      } else {
        for (int i = 0; i < length; i++) {
          if (!elementEq(list1[i], list2[i])) {
            return false;
          }
        }
        return true;
      }
    }
  }
}

class ListHash<T> {
  static const int _HASH_MASK = 0x7fffffff;

  final int Function(T a) elementHash;

  const ListHash(
    this.elementHash,
  );

  int call(
    List<T> list,
  ) {
    // if (list == null) return null.hashCode;
    // Jenkins's one-at-a-time hash function.
    // This code is almost identical to the one in IterableEquality, except
    // that it uses indexing instead of iterating to get the elements.
    int hash = 0;
    for (int i = 0; i < list.length; i++) {
      final c = elementHash(list[i]);
      hash = (hash + c) & _HASH_MASK;
      hash = (hash + (hash << 10)) & _HASH_MASK;
      hash ^= hash >> 6;
    }
    hash = (hash + (hash << 3)) & _HASH_MASK;
    hash ^= hash >> 11;
    hash = (hash + (hash << 15)) & _HASH_MASK;
    return hash;
  }
}
