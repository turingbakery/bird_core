import '../dni.dart';

/// Linear interpolation between [from] and [to], and its inverse.
class DoubleLerp {
  final double from;
  final double to;

  const DoubleLerp(
    this.from,
    this.to,
  );

  /// Linearly interpolates between [from] and [to].
  double lerp(
    double t,
  ) =>
      double_lerp(from, to, t);

  /// Inverse of [lerp].
  /// Example:
  ///
  ///  for
  ///   from = 10
  ///   to = 20
  ///  reLerp(15) // 0.5
  double reLerp(
    double value,
  ) =>
      (value - from) / (to - from);

  DoubleLerp copyWith({
    double? from,
    double? to,
  }) =>
      DoubleLerp(
        from ?? this.from,
        to ?? this.to,
      );

  @override
  bool operator ==(
    Object other,
  ) =>
      identical(this, other) || other is DoubleLerp && from == other.from && to == other.to;

  @override
  int get hashCode => Object.hash(from, to);
}
