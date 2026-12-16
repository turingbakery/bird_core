abstract class MustForbidEqHash {
  /// This is a marker value meant to indicate that [ForbidEqHash] must be mixed in.
  /// With this value users of interfaces that implement [MustForbidEqHash] are
  /// notified by the analyzer and compiler to implement [ForbidEqHash].
  Never get forbid_eq_hash_marker;
}

abstract class MustForbidToString {
  /// This is a marker value meant to indicate that [ForbidEqHash] must be mixed in.
  /// With this value users of interfaces that implement [MustForbidEqHash] are
  /// notified by the analyzer and compiler to implement [ForbidEqHash].
  Never get forbid_to_string_marker;
}

mixin ForbidEqHash implements MustForbidEqHash {
  @override
  bool operator ==(
    Object other,
  ) {
    throw Exception(
      "Cannot use .== on " +
          runtimeType.toString() +
          ". Use or define " +
          runtimeType.toString() +
          "EqHash instead",
    );
  }

  @override
  int get hashCode {
    throw Exception(
      "Cannot use .hashCode on " +
          runtimeType.toString() +
          ". Use or define " +
          runtimeType.toString() +
          "EqHash instead",
    );
  }

  @override
  Never get forbid_eq_hash_marker {
    throw Exception("-");
  }
}

mixin ForbidToString implements MustForbidToString {
  @override
  String toString() {
    throw Exception(
      "Cannot use .toString() on "
          + runtimeType.toString()
          + ". Use or define a toString function instead",
    );
  }

  @override
  Never get forbid_to_string_marker {
    throw Exception("-");
  }
}
