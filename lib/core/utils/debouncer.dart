import 'dart:async';

/// Debouncer utility for delaying function execution
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  /// Run the action after the delay
  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  /// Cancel any pending action
  void cancel() {
    _timer?.cancel();
  }

  /// Dispose the debouncer
  void dispose() {
    _timer?.cancel();
  }
}

/// Throttler utility for limiting function execution frequency
class Throttler {
  final Duration duration;
  bool _isReady = true;
  Timer? _timer;

  Throttler({required this.duration});

  /// Run the action if ready (not throttled)
  void run(void Function() action) {
    if (_isReady) {
      action();
      _isReady = false;
      _timer = Timer(duration, () {
        _isReady = true;
      });
    }
  }

  /// Dispose the throttler
  void dispose() {
    _timer?.cancel();
  }
}
