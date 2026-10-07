import 'dart:math' as math;
import 'dart:typed_data';

/// Detector de pitch com algoritmo YIN (de Cheveigné & Kawahara).
///
/// Esperado: PCM 16-bit mono little-endian.
class PitchDetector {
  PitchDetector({
    this.sampleRate = 44100,
    this.threshold = 0.15,
    this.minFrequency = 60,
    this.maxFrequency = 1200,
  });

  final int sampleRate;
  final double threshold;
  final double minFrequency;
  final double maxFrequency;

  /// Retorna frequência em Hz, ou null se a confiança for baixa.
  double? detect(Uint8List pcmBytes) {
    final samples = _toNormalizedSamples(pcmBytes);
    if (samples.length < 1024) return null;

    final rms = _rms(samples);
    // Silêncio / ruído de fundo — ignora.
    if (rms < 0.01) return null;

    final minPeriod = (sampleRate / maxFrequency).floor();
    final maxPeriod = (sampleRate / minFrequency).floor().clamp(
      minPeriod + 1,
      samples.length ~/ 2,
    );

    final yinBuffer = Float64List(maxPeriod + 1);
    yinBuffer[0] = 1;

    // Diferença acumulada.
    for (var tau = 1; tau <= maxPeriod; tau++) {
      var sum = 0.0;
      for (var i = 0; i < maxPeriod; i++) {
        final delta = samples[i] - samples[i + tau];
        sum += delta * delta;
      }
      yinBuffer[tau] = sum;
    }

    // Normalização cumulativa.
    var runningSum = 0.0;
    for (var tau = 1; tau <= maxPeriod; tau++) {
      runningSum += yinBuffer[tau];
      yinBuffer[tau] = runningSum == 0 ? 1 : yinBuffer[tau] * tau / runningSum;
    }

    // Primeiro mínimo abaixo do limiar.
    var tauEstimate = -1;
    for (var tau = minPeriod; tau < maxPeriod; tau++) {
      if (yinBuffer[tau] < threshold) {
        while (tau + 1 < maxPeriod && yinBuffer[tau + 1] < yinBuffer[tau]) {
          tau++;
        }
        tauEstimate = tau;
        break;
      }
    }

    if (tauEstimate == -1) {
      // Fallback: menor valor no intervalo.
      var minVal = double.infinity;
      for (var tau = minPeriod; tau <= maxPeriod; tau++) {
        if (yinBuffer[tau] < minVal) {
          minVal = yinBuffer[tau];
          tauEstimate = tau;
        }
      }
      if (minVal > 0.5) return null;
    }

    final betterTau = _parabolicInterpolation(yinBuffer, tauEstimate);
    if (betterTau <= 0) return null;

    final frequency = sampleRate / betterTau;
    if (frequency < minFrequency || frequency > maxFrequency) return null;
    return frequency;
  }

  Float64List _toNormalizedSamples(Uint8List bytes) {
    final count = bytes.length ~/ 2;
    final samples = Float64List(count);
    final byteData = ByteData.sublistView(bytes);
    for (var i = 0; i < count; i++) {
      samples[i] = byteData.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return samples;
  }

  double _rms(Float64List samples) {
    var sum = 0.0;
    for (final s in samples) {
      sum += s * s;
    }
    return math.sqrt(sum / samples.length);
  }

  double _parabolicInterpolation(Float64List buffer, int tau) {
    if (tau <= 0 || tau >= buffer.length - 1) return tau.toDouble();
    final s0 = buffer[tau - 1];
    final s1 = buffer[tau];
    final s2 = buffer[tau + 1];
    final denom = 2 * (2 * s1 - s2 - s0);
    if (denom.abs() < 1e-12) return tau.toDouble();
    return tau + (s2 - s0) / denom;
  }
}
