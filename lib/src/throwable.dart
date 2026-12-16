abstract class Throwable<T extends Object> {
  T get exception;

  StackTrace get stack_trace;
}

class ThrowableImpl<T extends Object> implements Throwable<T> {
  @override
  final T exception;
  @override
  final StackTrace stack_trace;

  const ThrowableImpl(
    this.exception,
    this.stack_trace,
  );

  @override
  String toString() {
    return 'Throwable{exception: ' +
        exception.toString() +
        ', stackTrace: ' +
        stack_trace.toString() +
        '}';
  }
}
