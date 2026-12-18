import 'dart:math' as math;

/// First-order exponential smoother for continuous UI values.
///
/// Each [tick] moves [value] toward [target] with time constant [tau]:
/// `value += (target - value) * (1 - e^(-dt / tau))`.
///
/// Smaller [tau] tracks the target more tightly (more responsive);
/// larger [tau] glides more slowly (smoother, more lag).
class ExponentialSmoother {
  ExponentialSmoother({
    this.tau = 0.05,
    double initial = 0,
  })  : assert(tau > 0),
        value = initial;

  /// Time constant in seconds.
  final double tau;

  /// Current smoothed value.
  double value;

  /// Maximum dt applied in one tick (avoids huge jumps after a pause).
  static const maxDt = 0.1;

  /// Advance the smoother by [dt] seconds toward [target].
  double tick(double target, double dt) {
    if (dt <= 0) return value;
    final clampedDt = dt > maxDt ? maxDt : dt;
    final alpha = 1 - math.exp(-clampedDt / tau);
    value += (target - value) * alpha;
    return value;
  }

  /// Snap immediately to [target] (no interpolation).
  void jumpTo(double target) {
    value = target;
  }
}
