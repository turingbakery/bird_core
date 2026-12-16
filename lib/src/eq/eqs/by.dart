import 'package:bird_core/eq.dart';

class EqHashBy<E, F> extends EqHashBase<E> {
  EqHashBy(
    EqBy<E, F> eq,
    HashBy<E, F> hash,
  ) : super(
    eq.call,
    hash.call,
  );

  EqHashBy.from(
    F Function(E) map,
    EqHash<F> e,
  ) : super(
    EqBy<E, F>(e.equals, map).call,
    HashBy<E, F>(e.hash, map).call,
  );
}

class EqHashBy2<E, F> extends EqHashBase<E> {
  EqHashBy2(
    EqBy<E, F> eq,
    HashBy<E, F> hash,
  ) : super(
    eq.call,
    hash.call,
  );

  EqHashBy2.from(
    F Function(E) map,
    EqHash<F> e,
  ) : super(
    EqBy<E, F>(e.equals, map).call,
    HashBy<E, F>(e.hash, map).call,
  );
}

class EqBy<E, F> {
  final F Function(E) map;
  final bool Function(F a, F b) eq;

  const EqBy(
    this.eq,
    this.map,
  );

  bool call(
    E a,
    E b,
  ) {
    return eq(
      map(a),
      map(b),
    );
  }
}

class HashBy<E, F> {
  final F Function(E) map;
  final int Function(F a) hash;

  const HashBy(
    this.hash,
    this.map,
  );

  int call(
    E a,
  ) {
    return hash(
      map(
        a,
      ),
    );
  }
}
