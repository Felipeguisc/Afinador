/// Direção de afinação em relação à nota/corda alvo.
///
/// Compara o desvio em cents (frequência detectada vs frequência alvo):
/// negativo = grave demais → aumentar; positivo = agudo demais → diminuir.
enum TuningDirectionKind { idle, inTune, raise, lower }

class TuningDirection {
  const TuningDirection({
    required this.kind,
    required this.label,
    this.detail,
  });

  final TuningDirectionKind kind;

  /// Instrução principal em português.
  final String label;

  /// Detalhe opcional (ex.: desvio em cents).
  final String? detail;

  /// Mesmo limiar usado por [AudioTunerService].
  static const inTuneCents = 5.0;

  /// Deriva a direção a partir do sinal e do desvio em cents vs a nota alvo.
  static TuningDirection fromCents({
    required bool hasSignal,
    required double cents,
    double threshold = inTuneCents,
  }) {
    if (!hasSignal) {
      return const TuningDirection(
        kind: TuningDirectionKind.idle,
        label: 'Aguardando som…',
      );
    }

    if (cents.abs() <= threshold) {
      return const TuningDirection(
        kind: TuningDirectionKind.inTune,
        label: 'Afinado',
      );
    }

    if (cents < 0) {
      return TuningDirection(
        kind: TuningDirectionKind.raise,
        label: 'Aumentar',
        detail: '${cents.abs().toStringAsFixed(0)} cents grave',
      );
    }

    return TuningDirection(
      kind: TuningDirectionKind.lower,
      label: 'Diminuir',
      detail: '${cents.toStringAsFixed(0)} cents agudo',
    );
  }
}
