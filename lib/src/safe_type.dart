bool Function<U extends T>() typed_is<T>(
  T a,
) =>
    <U extends T>() => a is U;

bool Function<RESULT extends BOUND>() safe_is_check<BOUND extends Object>(
  BOUND obj,
) => <RESULT extends BOUND>() => obj is RESULT;

T Function<T extends BOUND>() safe_as<BOUND>(
  BOUND obj,
) => <T extends BOUND>() {
  return obj as T;
};
