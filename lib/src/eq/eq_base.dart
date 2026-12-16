import 'eq.dart';

class EqBase<T> implements Eq<T> {
  @override
  final bool Function(T e1, T e2) equals;

  const EqBase(
    this.equals,
  );
}

class EqHashBase<T> implements EqHash<T> {
  @override
  final bool Function(T e1, T e2) equals;
  @override
  final int Function(T e) hash;

  // TODO both should be named. but generated code depends on this.
  const EqHashBase(
    this.equals,
    this.hash,
  );
}
