import 'eq/forbid.dart';

enum IsConsumable {
  /// Should be animated.
  consumable,

  /// Should not be animated.
  consumed,
}

/// Annotates a value with a boolean.
/// Animation frameworks should use this hint to either abruptly
/// switch over to the new value when [consumable] is true or animate
/// smoothly when [consumable] is false.
class Consumable<T> with ForbidEqHash {
  final T value;
  final IsConsumable consumable;

  const Consumable({
    required this.value,
    required this.consumable,
  });

  Consumable<U> fmap<U>({
    required U Function(T) map,
  }) =>
      Consumable(
        value: map(value),
        consumable: consumable,
      );
}

class ConsumableEq<T> {
  final bool Function(T, T) tEq;

  const ConsumableEq(
    this.tEq,
  );

  bool call(
    Consumable<T> a,
    Consumable<T> b,
  ) =>
      a.consumable == b.consumable && tEq(a.value, b.value);
}
