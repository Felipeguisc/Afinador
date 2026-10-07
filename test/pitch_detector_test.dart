import 'dart:math' as math;
import 'dart:typed_data';

import 'package:afinador/services/pitch_detector.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _sinePcm({
  required double frequency,
  required int sampleRate,
  required double durationSeconds,
}) {
  final count = (sampleRate * durationSeconds).round();
  final bytes = ByteData(count * 2);
  for (var i = 0; i < count; i++) {
    final sample = math.sin(2 * math.pi * frequency * i / sampleRate);
    final intSample = (sample * 0.6 * 32767).round().clamp(-32768, 32767);
    bytes.setInt16(i * 2, intSample, Endian.little);
  }
  return bytes.buffer.asUint8List();
}

void main() {
  test('detects a 110 Hz sine close to A2', () {
    const sampleRate = 44100;
    final pcm = _sinePcm(
      frequency: 110,
      sampleRate: sampleRate,
      durationSeconds: 0.4,
    );
    final detector = PitchDetector(sampleRate: sampleRate);
    final hz = detector.detect(pcm);
    expect(hz, isNotNull);
    expect(hz!, closeTo(110, 2));
  });

  test('returns null for silence', () {
    final silent = Uint8List(8192 * 2);
    final detector = PitchDetector();
    expect(detector.detect(silent), isNull);
  });
}
