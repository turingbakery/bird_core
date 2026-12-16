import 'lerp.dart';

/// Custom animation controller with loop modes that doesn't need
/// to be disposed of and doesn't depend on flutter.
abstract class DartAnimationController {
  /// The initialization values used for the animation controller.
  DoubleLerp get initValues;

  /// The currently animated value.
  double get currentValue;

  /// Resets and starts the animation controller.
  void init();

  /// A delta of 1.0 means a second has passed.
  void update(
    Duration delta,
  );

  /// Tells whether the controller has stopped. It is stopped after a finishing
  /// loopmode has finished or if it hasn't been [init]ialized before.
  bool get isDone;
}

/// Loop modes for [DartAnimationController].
enum DeltaLoopMode {
  /// When an animation ends it will end and not repeat again.
  dontRepeat,

  /// When an animation ends it restarts again in reverse.
  ///
  /// The duration of an animation is only affecting one direction.
  pingPong,

  /// When an animation ends it restarts again from the beginning.
  restart,
}

class DartAnimationControllerImpl implements DartAnimationController {
  final Duration _duration;
  @override
  final DoubleLerp initValues;
  DoubleLerp current_bounds;
  final DeltaLoopMode _loop_mode;
  Duration _current_time;
  @override
  double currentValue;
  bool _stopped = true;
  double initialValue;

  DartAnimationControllerImpl(
    Duration duration, {
    double startValue = 0.0,
    double targetValue = 1.0,
    double? initialValue,
    DeltaLoopMode loopMode = DeltaLoopMode.dontRepeat,
  })  : assert(startValue <= targetValue, "The start value must be less/equal than the target value."),
        assert(
          initialValue == null || (initialValue <= targetValue && initialValue >= startValue),
          "The initial value must not have been provided or it must lie between the start and target values.",
        ),
        currentValue = initialValue ?? startValue,
        this.initialValue = initialValue ?? startValue,
        this._duration = duration,
        this._loop_mode = loopMode,
        this._current_time = Duration.zero,
        this.initValues = DoubleLerp(startValue, targetValue),
        this.current_bounds = DoubleLerp(startValue, targetValue);

  @override
  void init() {
    current_bounds = initValues;
    currentValue = initialValue;
    _current_time = Duration(
      milliseconds: (current_bounds.reLerp(initialValue) * 1000.0 * 2).toInt(),
    );
    _stopped = false;
  }

  // Visible for testing.
  void debugSetCurrentValue(
    double value,
  ) =>
      currentValue = value;

  /// A delta of 1.0 means a second has passed.
  @override
  void update(
    Duration delta,
  ) {
    if (!_stopped) {
      _current_time += delta;
      final amtMS = _current_time.inMilliseconds / _duration.inMilliseconds;
      currentValue = current_bounds.lerp(
        amtMS.clamp(0.0, 1.0),
      );
      if (currentValue == current_bounds.to) {
        switch (_loop_mode) {
          case DeltaLoopMode.dontRepeat:
            _stopped = true;
          case DeltaLoopMode.pingPong:
            _current_time = Duration.zero;
            current_bounds = DoubleLerp(
              current_bounds.to,
              current_bounds.from,
            );
          case DeltaLoopMode.restart:
            init();
        }
      }
    }
  }

  @override
  bool get isDone => _stopped;
}
