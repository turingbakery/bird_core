/// Use this to require values of type T where
/// more general types are allowed like in
/// string interpolations or print statements.
abstract class Present<T> {
  /// Transforms the given [value] to a human readable description of type String.
  String present(
    T value,
  );

  /// Convenience implementation so that instances can be used as functions.
  String call(
    T value,
  );
}

mixin PresentMixin<T> implements Present<T> {
  @override
  String call(
    T value,
  ) {
    return present(value);
  }
}

/// Use this to indicate that a nullable string is expected.
const nullStr_ = PresentNullableString();

class PresentNullableString with PresentMixin<String?> {
  const PresentNullableString();

  @override
  String present(
    String? value,
  ) {
    return value ?? PresentToString.nullString;
  }
}

/// Use this to indicate that a nullable value is expected.
String Function(String Function(T)) nullableStr_<T>(
  T value,
) {
  return (m) => PresentNullableValue(m)(value);
}

class PresentNullableValue<T> with PresentMixin<T> {
  final String Function(T) valueToStr;

  const PresentNullableValue(
    this.valueToStr,
  );

  @override
  String present(
    T value,
  ) {
    if (value == null) {
      return PresentToString.nullString;
    } else {
      return valueToStr(value);
    }
  }
}

/// Use this to indicate that a string is expected.
const str_ = PresentString();

class PresentString with PresentMixin<String> {
  const PresentString();

  @override
  String present(
    String value,
  ) {
    return value;
  }
}

String to_str_n(
  String? str,
) {
  if (str == null) {
    return "null";
  } else {
    return str;
  }
}

/// Use this to be explicit that the given value should be .toString()'ed.
const to_str_ = PresentToString();

String to_strin(
  dynamic a,
) => a.toString();

class PresentToString with PresentMixin<Object?> {
  static const String nullString = "null";

  const PresentToString();

  @override
  String present(
    Object? value,
  ) {
    return value?.toString() ?? nullString;
  }
}

/// Use this to be explicit that the given value should be .toString()'ed.
const typeStr_ = PresentType();

class PresentType with PresentMixin<Type> {
  const PresentType();

  @override
  String present(
    Type value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given value should be .toString()'ed.
const dateTimeStr_ = PresentDateTime();

class PresentDateTime with PresentMixin<DateTime> {
  const PresentDateTime();

  @override
  String present(
    DateTime value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given url should be .toString()'ed.
const uriStr_ = PresentUri();

class PresentUri with PresentMixin<Uri> {
  const PresentUri();

  @override
  String present(
    Uri value,
  ) {
    return value.toString();
  }
}

// TODO rename intStr_ to int_str_
/// Use this to be explicit that the given int should be .toString()'ed.
const intStr_ = PresentInt();

class PresentInt with PresentMixin<int> {
  const PresentInt();

  @override
  String present(
    int value,
  ) {
    return value.toString();
  }
}

const intStrN_ = PresentIntN();

class PresentIntN with PresentMixin<int?> {
  const PresentIntN();

  @override
  String present(
    int? value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given StringBuffer should be .toString()'ed.
const stringBufferStr_ = PresentStringBuffer();

class PresentStringBuffer with PresentMixin<StringBuffer> {
  const PresentStringBuffer();

  @override
  String present(
    StringBuffer value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given bool should be .toString()'ed.
const boolStr_ = PresentBool();

class PresentBool with PresentMixin<bool> {
  const PresentBool();

  @override
  String present(
    bool value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given bool should be .toString()'ed.
const boolStrN_ = PresentBoolN();

class PresentBoolN with PresentMixin<bool?> {
  const PresentBoolN();

  @override
  String present(
    bool? value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given bigint should be .toString()'ed.
const bigIntStr_ = PresentBigInt();

class PresentBigInt with PresentMixin<BigInt> {
  const PresentBigInt();

  @override
  String present(
    BigInt value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given double should be .toString()'ed.
const doubleStr_ = PresentDouble();

class PresentDouble with PresentMixin<double> {
  const PresentDouble();

  @override
  String present(
    double value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given num should be .toString()'ed.
const numStr_ = PresentNum();

class PresentNum with PresentMixin<num> {
  const PresentNum();

  @override
  String present(
    num value,
  ) {
    return value.toString();
  }
}

/// Use this to be explicit that the given Exception should be .toString()'ed.
const exceptionStr_ = PresentException();

class PresentException with PresentMixin<Exception> {
  const PresentException();

  @override
  String present(
    Exception value,
  ) =>
      value.toString();
}

/// and the list wrapped in brackets where items are separated by a comma ', '.
String listToStr_<T>(
  List<T> v_,
) =>
    PresentListOf<T>().present(v_);

class PresentListOf<T> with PresentMixin<List<T>> {
  const PresentListOf();

  @override
  String present(
    List<T> value,
  ) =>
      "[" + value.join(", ") + "]";
}

/// Use this to be explicit that the elements in the given list should be .toString()'ed
/// and the list wrapped in brackets where items are separated by a comma ', '.
String listStr<T>(
  String Function(T) elementToStr,
  List<T> v_,
) =>
    PresentListOfCustom<T>(elementToStr).present(v_);

class PresentListOfCustom<T> with PresentMixin<List<T>> {
  final String Function(T) elementToStr;

  const PresentListOfCustom(
    this.elementToStr,
  );

  @override
  String present(
    List<T> value,
  ) =>
      "[" + value.map(elementToStr).join(", ") + "]";
}

// /// Read only array.
// abstract class Listable<T> {
//   T get(int index);
//
//   int get length;
// }

// /// Read only map.
// abstract class Mappable<K, V> {
//   Iterable<K> get keys;
//
//   Iterable<String> get keys;
// }
