/// A set-once value: a wrapper based version of `late final` whose state
/// can be inspected and passed around.
library;

// TODO have a Mutable behavior that is also recognized by the string routines.

/// A type that implements late binding capabilities.
abstract class LateFinal<T extends Object> {
  /// Sets a value or throws if a value
  /// has already been set before.
  void set(
    T val,
  );

  /// Returns the value or throws if no
  /// value has been set yet.
  T get();

  /// Returns the value or a null if no
  /// value has been set yet.
  T? get_or_null();
}

class LateFinalSetImpl<T extends Object> implements LateFinal<T> {
  final T value;

  const LateFinalSetImpl(
    this.value,
  );

  /// Sets a value or throws if a value
  /// has already been set before.
  @override
  void set(
    T val,
  ) {
    throw Exception(
      "Value has already been set.",
    );
  }

  /// Returns the value or throws if no
  /// value has been set yet.
  @override
  T get() => value;

  /// Returns the value or a null if no
  /// value has been set yet.
  @override
  T? get_or_null() => value;
}

// class LateFinalLazyImpl<T extends Object> implements LateFinal<T> {
//   final T value;
//   final T Function() make;
//   LateFinalLazyImpl(
//     final this.make,
//   );
//
//   /// Sets a value or throws if a value
//   /// has already been set before.
//   @override
//   void set(
//     final T val,
//   ) {
//
//     throw Exception(
//         "Value has already been set.",
//       );
//   }
//
//   /// Returns the value or throws if no
//   /// value has been set yet.
//   @override
//   T get() => value;
//
//   /// Returns the value or a null if no
//   /// value has been set yet.
//   @override
//   T? getOrNull() => value;
// }

class LateFinalImpl<T extends Object> implements LateFinal<T> {
  T? _value;

  LateFinalImpl();

  @override
  void set(
    T val,
  ) {
    if (_value != null) {
      throw Exception(
        "Value already set.",
      );
    } else {
      this._value = val;
    }
  }

  @override
  T get() {
    final _val = _value;
    if (_val != null) {
      return _val;
    } else {
      throw Exception(
        "Value not set",
      );
    }
  }

  @override
  T? get_or_null() => _value;
}

class LateNotFinalImpl<T extends Object> implements LateFinal<T> {
  T? _value;

  LateNotFinalImpl();

  @override
  void set(
    T val,
  ) {
    this._value = val;
  }

  @override
  T get() {
    final _val = _value;
    if (_val != null) {
      return _val;
    } else {
      throw Exception(
        "Value not set",
      );
    }
  }

  @override
  T? get_or_null() => _value;
}
