extension BirdNullableListExtensions<T extends Object> on List<T?> {
  void force_set(
    int key,
    T value,
  ) {
    if (this[key] == null) {
      this[key] = value;
    } else {
      throw Exception("Value already set." + key.toString());
    }
  }

  @pragma("vm:prefer-inline")
  T putIfAbsent(
    int key,
    T Function() ifAbsent,
  ) => this[key] ??= ifAbsent();
}

extension BirdListExtensions<T> on List<T> {
  void force_set2(
    int key,
    T value,
    T identity,
  ) {
    if (this[key] == identity) {
      this[key] = value;
    } else {
      throw Exception("Value already set. " + key.toString());
    }
  }

  T force_get2(
    int key,
    T identity,
  ) {
    final val = this[key];
    if (val == identity) {
      throw Exception("No value set.");
    } else {
      return val;
    }
  }

  U add2<U extends T>(
    U t,
  ) {
    add(t);
    return t;
  }

  T add1(
    T t,
  ) {
    add(t);
    return t;
  }

  T get(
    int index,
  ) {
    return this[index];
  }

  void set(
    int index,
    T value,
  ) {
    this[index] = value;
  }

  R safe_element_at<R>({
    required int intex,
    required R Function(OutOfRangeReason) out_of_range,
    required R Function(T) element,
  }) {
    if (intex < 0) {
      return out_of_range(OutOfRangeReason.less_than_zero);
    } else if (intex >= this.length) {
      return out_of_range(OutOfRangeReason.greater_than_length);
    } else {
      return element(this[intex]);
    }
  }
}

enum OutOfRangeReason {
  less_than_zero,
  greater_than_length,
}
