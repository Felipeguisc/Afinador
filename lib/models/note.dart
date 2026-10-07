import 'dart:math' as math;

/// Nota musical com frequência de referência (A4 = 440 Hz).
class Note {
  const Note({
    required this.name,
    required this.octave,
    required this.frequency,
  });

  final String name;
  final int octave;
  final double frequency;

  String get label => '$name$octave';

  static const _names = [
    'C',
    'C♯',
    'D',
    'D♯',
    'E',
    'F',
    'F♯',
    'G',
    'G♯',
    'A',
    'A♯',
    'B',
  ];

  /// Converte frequência em Hz para a nota mais próxima.
  static Note fromFrequency(double hz) {
    if (hz <= 0) {
      return const Note(name: '—', octave: 0, frequency: 0);
    }
    final midi = (12 * (math.log(hz / 440) / math.ln2) + 69).round();
    final name = _names[midi % 12];
    final octave = (midi ~/ 12) - 1;
    final frequency = 440 * math.pow(2, (midi - 69) / 12).toDouble();
    return Note(name: name, octave: octave, frequency: frequency);
  }

  /// Desvio em cents em relação a [targetHz]. Positivo = agudo demais.
  static double centsBetween(double hz, double targetHz) {
    if (hz <= 0 || targetHz <= 0) return 0;
    return 1200 * (math.log(hz / targetHz) / math.ln2);
  }
}
