extension SafeWhereTypeIterableExtension<S> on Iterable<S> {
  Iterable<T> safe_where_type<T extends S>() sync* {
    for (final element in this) {
      if (element is T) {
        yield element;
      }
    }
  }

  S? firstWhereOrNull(
    bool Function(S value) test,
  ) {
    for (final element in this) {
      if (test(element)) {
        return element;
      }
    }
    return null;
  }

  bool typed_contains(
    S key,
  ) {
    return this.contains(key);
  }

  S first_where_single(
    bool Function(S a) fn,
  ) {
    final results = <S>[];
    for (final x in this) {
      if (fn(x)) {
        results.add(x);
      }
    }
    if (results.isEmpty) {
      throw Exception("first_where_single found nothing.");
    } else if (results.length == 1) {
      return results.single;
    } else {
      throw Exception("first_where_single matched more than one element.");
    }
  }
}
