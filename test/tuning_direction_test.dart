import 'package:afinador/models/note.dart';
import 'package:afinador/models/tuning.dart';
import 'package:afinador/models/tuning_direction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TuningDirection.fromCents', () {
    test('idle when there is no signal', () {
      final direction = TuningDirection.fromCents(hasSignal: false, cents: -20);
      expect(direction.kind, TuningDirectionKind.idle);
      expect(direction.label, 'Aguardando som…');
      expect(direction.detail, isNull);
    });

    test('in tune within threshold', () {
      final direction = TuningDirection.fromCents(hasSignal: true, cents: 3);
      expect(direction.kind, TuningDirectionKind.inTune);
      expect(direction.label, 'Afinado');
      expect(direction.detail, isNull);
    });

    test('raise pitch when flat (negative cents)', () {
      final direction = TuningDirection.fromCents(hasSignal: true, cents: -18);
      expect(direction.kind, TuningDirectionKind.raise);
      expect(direction.label, 'Aumentar');
      expect(direction.detail, '18 cents grave');
    });

    test('lower pitch when sharp (positive cents)', () {
      final direction = TuningDirection.fromCents(hasSignal: true, cents: 22);
      expect(direction.kind, TuningDirectionKind.lower);
      expect(direction.label, 'Diminuir');
      expect(direction.detail, '22 cents agudo');
    });

    test('idle clears stale direction even if cents were previously sharp', () {
      final live = TuningDirection.fromCents(hasSignal: true, cents: 40);
      final idle = TuningDirection.fromCents(hasSignal: false, cents: 40);
      expect(live.kind, TuningDirectionKind.lower);
      expect(idle.kind, TuningDirectionKind.idle);
      expect(idle.label, isNot(equals(live.label)));
    });
  });

  group('direction vs selected target frequency', () {
    test('far below locked A2 still says aumentar', () {
      // E2 heard while locked to A2 (110 Hz) — well below target.
      const target = 110.0;
      final cents = Note.centsBetween(82.41, target);
      final direction = TuningDirection.fromCents(
        hasSignal: true,
        cents: cents,
      );
      expect(cents, lessThan(0));
      expect(direction.kind, TuningDirectionKind.raise);
      expect(direction.label, 'Aumentar');
    });

    test('far above locked A2 still says diminuir', () {
      const target = 110.0;
      final cents = Note.centsBetween(196.0, target);
      final direction = TuningDirection.fromCents(
        hasSignal: true,
        cents: cents,
      );
      expect(cents, greaterThan(0));
      expect(direction.kind, TuningDirectionKind.lower);
      expect(direction.label, 'Diminuir');
    });

    test('uses locked string frequency, not nearest chromatic alone', () {
      final locked = StandardTuning.strings.firstWhere((s) => s.id == 'a2');
      // 100 Hz is closer to G2 chromatically, but target is still A2.
      final cents = Note.centsBetween(100, locked.frequency);
      final direction = TuningDirection.fromCents(
        hasSignal: true,
        cents: cents,
      );
      expect(cents, lessThan(0));
      expect(direction.kind, TuningDirectionKind.raise);
    });
  });
}
