import '../eq.dart';
import '../eq_base.dart';

// TODO have own equalities for each use of default eq hash and replace (remove?) default eq hash.
class EqHashDeflt<T> extends EqHashBase<T> {
  static bool ceq(
    Object? e1,
    Object? e2,
  ) {
    return identical(e1, e2) || e1 == e2;
  }

  static int chash(
    Object? e1,
  ) {
    return e1.hashCode;
  }

  const EqHashDeflt()
      : super(
          ceq,
          chash,
        );
}

class EqHashEnum<T extends Enum> extends EqHashBase<T> {
  static bool ceq(
    Object? e1,
    Object? e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    Object? e1,
  ) {
    return e1.hashCode;
  }

  const EqHashEnum()
      : super(
          ceq,
          chash,
        );
}

class EqHashMapEntry<K, V> extends EqHashBase<MapEntry<K, V>> {
  EqHashMapEntry({
    required EqHash<K> key,
    required EqHash<V> value,
  }) : super(
          (a, b) => key.equals(a.key, b.key) && value.equals(a.value, b.value),
          (a) => key.hash(a.key) ^ value.hash(a.value),
        );
}
// TODO move all eqs into separate files.
// TODO have a constant top level instance for each eq and make constructor private?
const StringEqHash = EqHashString._();

class EqHashString extends EqHashBase<String> {
  static bool ceq(
    String e1,
    String e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    String e1,
  ) {
    return e1.hashCode;
  }

  const EqHashString._()
      : super(
          ceq,
          chash,
        );
}

class EqHashSymbol extends EqHashBase<Symbol> {
  static bool ceq(
    Symbol e1,
    Symbol e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    Symbol e1,
  ) {
    return e1.hashCode;
  }

  const EqHashSymbol()
      : super(
          ceq,
          chash,
        );
}

const StringEqHashNullable = EqHashNullableString();

class EqHashNullableString extends EqHashBase<String?> {
  static bool ceq(
    String? e1,
    String? e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    String? e1,
  ) {
    return e1.hashCode;
  }

  const EqHashNullableString()
      : super(
          ceq,
          chash,
        );
}

const BoolEqHash = EqHashBool();

class EqHashBool extends EqHashBase<bool> {
  static bool ceq(
    bool e1,
    bool e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    bool e1,
  ) {
    return e1.hashCode;
  }

  const EqHashBool()
      : super(
          ceq,
          chash,
        );
}

const IntEqHash = EqHashInt();

class EqHashInt extends EqHashBase<int> {
  static bool ceq(
    int e1,
    int e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    int e1,
  ) {
    return e1.hashCode;
  }

  const EqHashInt()
      : super(
          ceq,
          chash,
        );
}

const IntEqHashNullable = EqHashNullableInt();

class EqHashNullableInt extends EqHashBase<int?> {
  static bool ceq(
    int? e1,
    int? e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    int? e1,
  ) {
    return e1.hashCode;
  }

  const EqHashNullableInt()
      : super(
          ceq,
          chash,
        );
}

class EqHashNullable<T extends Object> extends EqHashBase<T?> {
  EqHashNullable(
    EqHash<T> eqhash,
  )
      : super(
          (a, b) {
            if (a == null) {
              if (b == null) {
                return true;
              } else {
                return false;
              }
            } else {
              if (b == null) {
                return false;
              } else {
                return eqhash.equals(a, b);
              }
            }
          },
          (a) {
            if (a == null) {
              return a.hashCode;
            } else {
              return eqhash.hash(a);
            }
          },
        );
}

class EqHashDouble extends EqHashBase<double> {
  static bool ceq(
    double e1,
    double e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    double e1,
  ) {
    return e1.hashCode;
  }

  const EqHashDouble()
      : super(
          ceq,
          chash,
        );
}

class EqHashType extends EqHashBase<Type> {
  static bool ceq(
    Type e1,
    Type e2,
  ) {
    return e1 == e2;
  }

  static int chash(
    Type e1,
  ) {
    return e1.hashCode;
  }

  const EqHashType()
      : super(
          ceq,
          chash,
        );
}
