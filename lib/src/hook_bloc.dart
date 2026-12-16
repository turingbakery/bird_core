import 'dart:async';
import 'dart:collection';

extension HookBlocExtension on HookBloc {
  T Function(
    void Function(T) dispose,
  ) disposable<T>(
    T val,
  ) {
    return (dispose) {
      later(
        () => dispose(val),
      );
      return val;
    };
  }

  // TODO optimally, every user of later should use the return cancellable? think more about that.
  /// Runs [dispose] when this bloc is disposed, in the order of the calls
  /// to later. A [dispose] that returns a future is awaited before the next
  /// one runs, a sync one runs at once after the one before it.
  ///
  /// A later while this bloc disposes or after it is disposed runs
  /// [dispose] at once. A future it returns while the bloc disposes is
  /// awaited by that dispose, after the other callbacks.
  Cancellable later(
    FutureOr<void> Function() dispose,
  ) {
    if (isDisposed || isDisposing) {
      final pending = dispose();
      if (pending is Future<void>) {
        if (isDisposing) {
          _lateFutures.add(pending);
        } else {
          unawaited(pending);
        }
      }
      return const CancellableEmptyImpl();
    } else {
      // Late bind so that later can refer to itself later.
      late FutureOr<void> Function() later;
      later = () {
        // Remove itself from the dirty list if it was called.
        _onDispose?.remove(later);
        // Dispose, the bloc awaits a future it returns.
        return dispose();
      };
      // Add this to the dirty list.
      _onDispose!.add(later);
      // Remove from dirty list and dispose when cancelled.
      return CancellableAnonymousImpl(
        () {
          final pending = later();
          if (pending is Future<void>) {
            unawaited(pending);
          }
        },
      );
    }
  }

  /// See [IndexLock].
  IndexLock indexLock() {
    final lock = IndexLock._();
    later(
      () => lock._destroy(),
    );
    return lock;
  }
}

// TODO • Where does the disposal process need to be async? Would a differentiation between fully sync and async hookblocs make sense?.
// TODO • Should I be able to link a hook bloc to a hook bloc and unlink it later on?

class HookBloc with HookBlocMixin {
  HookBloc();
}

mixin HookBlocMixin implements BlocBase {
  bool get isDisposed => _onDispose == null;

  /// Whether [dispose] runs now: it awaits an async callback.
  bool get isDisposing => _disposing;

  bool _disposing = false;

  LinkedHashSet<FutureOr<void> Function()>? _onDispose = LinkedHashSet();

  /// The futures of laters made while this bloc disposes, see [later].
  final List<Future<void>> _lateFutures = [];

  @override
  Future<void> dispose() async {
    await disposeNow();
  }

  /// Like [dispose], but runs every sync callback before it returns and
  /// returns a future only if a callback was async: a parent bloc that
  /// disposes this one does not wait a microtask for a bloc of sync
  /// callbacks.
  FutureOr<void> disposeNow() {
    if (isDisposed || _disposing) {
      return null;
    } else {
      _disposing = true;
      return _runFrom(_onDispose!.toList(), 0);
    }
  }

  FutureOr<void> _runFrom(
    List<FutureOr<void> Function()> callbacks,
    int from,
  ) {
    for (var i = from; i < callbacks.length; i++) {
      // Only an async callback waits: the sync ones all run at once, so
      // nothing sees a bloc half disposed between microtasks.
      final pending = callbacks[i]();
      if (pending is Future<void>) {
        return pending.then((_) => _runFrom(callbacks, i + 1));
      }
    }
    if (_lateFutures.isNotEmpty) {
      final late = _lateFutures.toList();
      _lateFutures.clear();
      return Future.wait(late).then((_) => _runFrom(const [], 0));
    }
    _onDispose = null;
    _disposing = false;
    return null;
  }
}

abstract class BlocBase {
  Future<void> dispose();
}

class CancellableAnonymousImpl implements Cancellable {
  final void Function() cancel_;

  const CancellableAnonymousImpl(
    this.cancel_,
  );

  @override
  void cancel() => cancel_();
}

class CancellableEmptyImpl implements Cancellable {
  const CancellableEmptyImpl();

  @override
  void cancel() {}
}

abstract class Cancellable {
  void cancel();
}

/// Call [run] an let your future execute inside of it. Afterwards,
/// check the provided active method to see if another [run] was called
/// while the future was running. If true is returned, the lock is still the
/// active lock or in other words, nobody else has called [run] while the
/// future ran. If false, another [run] call occurred while the future ran.
class IndexLock {
  int? _counter = 0;

  IndexLock._();

  T run<T>(
    T Function(bool Function() active, int? debugId) callback,
  ) {
    if (this._counter != null) {
      _counter = _counter! + 1;
      final currentCounter = _counter;
      return callback(
        () => currentCounter == _counter,
        _counter,
      );
    } else {
      throw Exception("Invalid state");
    }
  }

  void _destroy() => _counter = null;
}
