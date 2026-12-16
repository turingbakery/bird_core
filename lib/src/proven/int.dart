abstract class IntN1 implements IntStrictlyNegative {}

abstract class IntN2 implements IntStrictlyNegative {}

abstract class IntN3 implements IntStrictlyNegative {}

abstract class IntN4 implements IntStrictlyNegative {}

abstract class IntN5 implements IntStrictlyNegative {}

abstract class IntN6 implements IntStrictlyNegative {}

abstract class IntN7 implements IntStrictlyNegative {}

abstract class IntN8 implements IntStrictlyNegative {}

abstract class IntN9 implements IntStrictlyNegative {}

abstract class Int0 implements IntPositive, IntNegative {}

abstract class Int1 implements IntStrictlyPositive {}

abstract class Int2 implements IntStrictlyPositive {}

abstract class Int3 implements IntStrictlyPositive {}

abstract class Int4 implements IntStrictlyPositive {}

abstract class Int5 implements IntStrictlyPositive {}

abstract class Int6 implements IntStrictlyPositive {}

abstract class Int7 implements IntStrictlyPositive {}

abstract class Int8 implements IntStrictlyPositive {}

abstract class Int9 implements IntStrictlyPositive {}

abstract class IntStrictlyNegative implements IntNegative {}

abstract class IntStrictlyPositive implements IntPositive {}

abstract class IntGreater1 implements IntStrictlyPositive {}

abstract class IntPositive implements IntAny {}

abstract class IntNegative implements IntAny {}

abstract class IntAny implements IntProof {}

abstract class IntProof {}

abstract class ProvenInt<PROPERTY extends IntProof> {
  int get value;

  static ProvenInt<IntProof> of(
    int integer,
  ) =>
      _UnprovenInt._(integer);

  static ProvenInt<PROPERTY> unsafe<PROPERTY extends IntProof>(
    int integer,
  ) =>
      _UnprovenInt._(integer);
}

extension ProvenIntExtensions on ProvenInt<IntProof> {
  ProvenInt<IntPositive>? proveIsPositive() {
    if (value >= 0) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntNegative>? proveIsNegative() {
    if (value <= 0) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntStrictlyPositive>? proveIsStrictlyPositive() {
    if (value > 0) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntStrictlyNegative>? proveIsStrictlyNegative() {
    if (value < 0) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN9>? proveIsNeg9() {
    if (value == -9) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN8>? proveIsNeg8() {
    if (value == -8) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN7>? proveIsNeg7() {
    if (value == -7) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN6>? proveIsNeg6() {
    if (value == -6) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN5>? proveIsNeg5() {
    if (value == -5) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN4>? proveIsNeg4() {
    if (value == -4) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN3>? proveIsNeg3() {
    if (value == -3) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN2>? proveIsNeg2() {
    if (value == -2) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<IntN1>? proveIsNeg1() {
    if (value == -1) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int0>? proveIs0() {
    if (value == 0) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int1>? proveIs1() {
    if (value == 1) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int2>? proveIs2() {
    if (value == 2) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int3>? proveIs3() {
    if (value == 3) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int4>? proveIs4() {
    if (value == 4) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int5>? proveIs5() {
    if (value == 5) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int6>? proveIs6() {
    if (value == 6) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int7>? proveIs7() {
    if (value == 7) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int8>? proveIs8() {
    if (value == 8) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }

  ProvenInt<Int9>? proveIs9() {
    if (value == 9) {
      return _UnprovenInt._(value);
    } else {
      return null;
    }
  }
}

class _UnprovenInt<PROPERTY extends IntProof> implements ProvenInt<PROPERTY> {
  @override
  final int value;

  const _UnprovenInt._(
    this.value,
  );
}
