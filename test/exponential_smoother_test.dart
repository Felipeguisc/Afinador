import 'dart:math' as math;

import 'package:afinador/utils/exponential_smoother.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExponentialSmoother', () {
    test('starts at the initial value', () {
      final s = ExponentialSmoother(initial: 12);
      expect(s.value, 12);
    });

    test('moves toward the target without overshooting', () {
      final s = ExponentialSmoother(tau: 0.05, initial: 0);
      s.tick(40, 0.016);
      expect(s.value, greaterThan(0));
      expect(s.value, lessThan(40));

      // Vários frames a 60 fps devem aproximar sem passar do alvo.
      for (var i = 0; i < 120; i++) {
        s.tick(40, 1 / 60);
        expect(s.value, lessThanOrEqualTo(40 + 1e-9));
      }
      expect(s.value, closeTo(40, 0.5));
    });

    test('settles near target after a few time constants', () {
      final s = ExponentialSmoother(tau: 0.05, initial: 0);
      // Após ~3τ (~95% do caminho em teoria).
      for (var i = 0; i < 10; i++) {
        s.tick(100, 0.016);
      }
      // 10 * 16ms = 160ms ≈ 3.2τ → ~96% do caminho.
      final expected = 100 * (1 - math.exp(-0.16 / 0.05));
      expect(s.value, closeTo(expected, 0.01));
    });

    test('jumpTo snaps immediately', () {
      final s = ExponentialSmoother(initial: 0);
      s.jumpTo(-25);
      expect(s.value, -25);
    });

    test('zero or negative dt leaves value unchanged', () {
      final s = ExponentialSmoother(initial: 7);
      expect(s.tick(100, 0), 7);
      expect(s.tick(100, -0.01), 7);
    });

    test('large dt is capped so a pause does not teleport', () {
      final s = ExponentialSmoother(tau: 0.05, initial: 0);
      s.tick(100, 5); // seria quase 100 sem o teto
      final afterCap = 100 * (1 - math.exp(-ExponentialSmoother.maxDt / 0.05));
      expect(s.value, closeTo(afterCap, 0.01));
      expect(s.value, lessThan(100));
    });

    test('tracks a moving target smoothly', () {
      final s = ExponentialSmoother(tau: 0.048, initial: 0);
      final samples = <double>[];
      // Simula leituras de pitch a cada ~90 ms com jitter.
      final targets = [10.0, 18.0, 12.0, 15.0, 14.0];
      for (final target in targets) {
        // ~5 frames entre leituras
        for (var i = 0; i < 5; i++) {
          s.tick(target, 0.018);
          samples.add(s.value);
        }
      }
      // Sem saltos bruscos entre amostras consecutivas.
      for (var i = 1; i < samples.length; i++) {
        expect((samples[i] - samples[i - 1]).abs(), lessThan(8));
      }
    });
  });
}
