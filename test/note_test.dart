import 'package:afinador/models/note.dart';
import 'package:afinador/models/tuning.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Note', () {
    test('A4 is recognized from 440 Hz', () {
      final note = Note.fromFrequency(440);
      expect(note.name, 'A');
      expect(note.octave, 4);
    });

    test('cents are near zero when on pitch', () {
      final cents = Note.centsBetween(110, 110);
      expect(cents.abs(), lessThan(0.01));
    });

    test('sharp note yields positive cents', () {
      final cents = Note.centsBetween(112, 110);
      expect(cents, greaterThan(0));
    });
  });

  group('StandardTuning', () {
    test('maps low E near 82 Hz', () {
      final string = StandardTuning.nearestString(82.4);
      expect(string.id, 'e2');
      expect(string.stringNumber, 6);
    });

    test('maps high E near 330 Hz', () {
      final string = StandardTuning.nearestString(329.6);
      expect(string.id, 'e4');
      expect(string.stringNumber, 1);
    });
  });
}
