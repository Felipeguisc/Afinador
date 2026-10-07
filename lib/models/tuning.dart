/// Corda de um instrumento com frequência alvo.
class GuitarString {
  const GuitarString({
    required this.id,
    required this.label,
    required this.frequency,
    required this.stringNumber,
  });

  final String id;
  final String label;
  final double frequency;

  /// Numeração do músico (1 = mi agudo, 6 = mi grave).
  final int stringNumber;
}

/// Afinação padrão de violão/guitarra (EADGBE).
class StandardTuning {
  const StandardTuning._();

  static const name = 'Padrão (EADGBE)';

  static const strings = <GuitarString>[
    GuitarString(
      id: 'e2',
      label: 'E',
      frequency: 82.41,
      stringNumber: 6,
    ),
    GuitarString(
      id: 'a2',
      label: 'A',
      frequency: 110.00,
      stringNumber: 5,
    ),
    GuitarString(
      id: 'd3',
      label: 'D',
      frequency: 146.83,
      stringNumber: 4,
    ),
    GuitarString(
      id: 'g3',
      label: 'G',
      frequency: 196.00,
      stringNumber: 3,
    ),
    GuitarString(
      id: 'b3',
      label: 'B',
      frequency: 246.94,
      stringNumber: 2,
    ),
    GuitarString(
      id: 'e4',
      label: 'E',
      frequency: 329.63,
      stringNumber: 1,
    ),
  ];

  /// Encontra a corda mais próxima da frequência detectada.
  static GuitarString nearestString(double hz) {
    return strings.reduce((best, next) {
      final bestDiff = (best.frequency - hz).abs();
      final nextDiff = (next.frequency - hz).abs();
      return nextDiff < bestDiff ? next : best;
    });
  }
}
