import 'dart:math';

import 'package:bird_core/bird_core.dart';

class SimpleAnonymousBenchmarkBase extends BenchmarkBase {
  final void Function() run_;

  SimpleAnonymousBenchmarkBase({
    required String name,
    required this.run_,
  }) : super(PrintEmitter(name));

  @override
  void run() => run_();
}

class AnonymousBenchmarkBase extends BenchmarkBase {
  final void Function() setup_;
  final void Function() run_;

  AnonymousBenchmarkBase({
    required String name,
    required this.setup_,
    required this.run_,
  }) : super(PrintEmitter(name));

  @override
  void setup() => setup_();

  @override
  void run() => run_();
}

class Setup1AnonymousBenchmarkBase<T> extends BenchmarkBase {
  final T Function() setup_;
  final void Function(T value) run_;

  late T value;

  Setup1AnonymousBenchmarkBase({
    required String name,
    required this.setup_,
    required this.run_,
  }) : super(PrintEmitter(name));

  @override
  void setup() => value = setup_();

  @override
  void run() => run_(value);
}

class Setup2AnonymousBenchmarkBase<A, B> extends BenchmarkBase {
  final A Function() setupA_;
  final B Function(A) setupB_;
  final void Function(A a, B b) run_;

  late A a;
  late B b;

  Setup2AnonymousBenchmarkBase({
    required String name,
    required this.setupA_,
    required this.setupB_,
    required this.run_,
  }) : super(PrintEmitter(name));

  @override
  void setup() {
    a = setupA_();
    b = setupB_(a);
  }

  @override
  void run() => run_(a, b);
}

abstract class BenchmarkBase {
  final ScoreEmitter emitter;

  const BenchmarkBase(
    this.emitter,
  );

  void setup() {}

  /// The benchmark code.
  /// This function is not used, if both [warmup] and [exercise] are overwritten.
  void run() {}

  /// Runs a short version of the benchmark. By default invokes [run] once.
  void warmup() => run();

  /// Exercises the benchmark. By default invokes [run] 10 times.
  void exercise() {
    for (var i = 0; i < 10; i++) {
      run();
    }
  }

  /// Not measures teardown code executed after the benchmark runs.
  void teardown() {}

  // Measures the score for this benchmark by executing it repeatedly until
  // time minimum has been reached.
  static double measureFor(
    void Function() f,
    int minimumMillis,
  ) {
    final minimumMicros = minimumMillis * 1000;
    var iter = 0;
    final watch = Stopwatch();
    watch.start();
    var elapsed = 0;
    while (elapsed < minimumMicros) {
      f();
      elapsed = watch.elapsedMicroseconds;
      iter++;
    }
    return elapsed / iter;
  }

  /// Measures the score for the benchmark and returns it.
  double measure() {
    setup();
    // Warmup for at least 100ms. Discard result.
    measureFor(warmup, 100);
    // Run the benchmark for at least 2000ms.
    final result = measureFor(exercise, 2000);
    teardown();
    return result;
  }

  void report() => emitter.emit(measure());
}

abstract class ScoreEmitter {
  void emit(
    double value,
  );
}

class PrintEmitter implements ScoreEmitter {
  final String name;

  const PrintEmitter(
    this.name,
  );

  @override
  void emit(
    double value,
  ) {
    print_string(
      name.padRight(20) + ': ' + doubleStr_(value / 1000) + ' ms.',
    );
  }
}

BenchmarkBase Function(void Function(List<int>)) listBenchmarkBase1({
  required String name,
  required int n,
}) {
  return (run) => Setup1AnonymousBenchmarkBase<List<int>>(
        name: name,
        setup_: () =>
            List.generate(n, (idx) => Random().nextInt(1 << 32)),
        run_: run,
      );
}

BenchmarkBase Function(void Function(List<int>, B b)) listBenchmarkBase2<B>({
  required String name,
  required int n,
  required B Function(List<int>) setup,
}) {
  return (run) => Setup2AnonymousBenchmarkBase<List<int>, B>(
        name: name,
        setupA_: () => List.generate(
          n,
          (idx) => Random().nextInt(1 << 32),
        ),
        setupB_: setup,
        run_: run,
      );
}

void benchmarking(
  String name,
  void Function() run,
) {
  print_string("\n > " + name);
  run();
}
