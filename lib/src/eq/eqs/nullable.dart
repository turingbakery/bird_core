class NullableEq<T> {
  final bool Function(T a, T b) eq;

  const NullableEq(
    this.eq,
  );

  NullableEq.notconst(
    this.eq,
  ); // https://github.com/dart-lang/linter/issues/2472

  bool call(
    T? a,
    T? b,
  ) {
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
        return eq(a, b);
      }
    }
  }
}

class NullableHash<T> {
  final int? nullHash;
  final int Function(T) hash;

  const NullableHash(
    this.hash, [
    this.nullHash,
  ]);

  int call(
    T? a,
  ) {
    if (a == null) {
      return nullHash ?? null.hashCode;
    } else {
      return hash(a);
    }
  }
}
