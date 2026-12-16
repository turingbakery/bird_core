import '../eq_base.dart';

class IdentityEqHash<T> extends EqHashBase<T> {
  const IdentityEqHash()
      : super(
          identical,
          identityHashCode,
        ); //
}
