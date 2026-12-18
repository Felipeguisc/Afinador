import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../utils/exponential_smoother.dart';

/// Arco visual do afinador: -50 a +50 cents.
///
/// O ponteiro não segue os cents crus (que chegam em saltos a cada janela
/// de áudio ~90 ms). Em vez disso, um smoother exponencial interpola a cada
/// frame para o movimento ficar fluido sem perder responsividade.
class TunerGauge extends StatefulWidget {
  const TunerGauge({
    super.key,
    required this.cents,
    required this.hasSignal,
    required this.isInTune,
    this.inTuneCents = 5.0,
  });

  final double cents;
  final bool hasSignal;
  final bool isInTune;

  /// Limiar visual (cents) para pintar o ponteiro como afinado.
  final double inTuneCents;

  @override
  State<TunerGauge> createState() => _TunerGaugeState();
}

class _TunerGaugeState extends State<TunerGauge>
    with SingleTickerProviderStateMixin {
  /// ~48 ms: cobre o intervalo entre leituras sem atraso perceptível.
  static const _centsTau = 0.048;

  /// Fade do ponteiro um pouco mais rápido que o ângulo.
  static const _opacityTau = 0.04;

  late final Ticker _ticker;
  Duration? _lastElapsed;

  late final ExponentialSmoother _cents;
  late final ExponentialSmoother _opacity;

  @override
  void initState() {
    super.initState();
    final initialCents =
        widget.hasSignal ? widget.cents.clamp(-50.0, 50.0) : 0.0;
    _cents = ExponentialSmoother(tau: _centsTau, initial: initialCents);
    _opacity = ExponentialSmoother(
      tau: _opacityTau,
      initial: widget.hasSignal ? 1.0 : 0.0,
    );
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final last = _lastElapsed;
    _lastElapsed = elapsed;
    if (last == null) return;

    final dt = (elapsed - last).inMicroseconds / 1e6;
    final targetCents =
        widget.hasSignal ? widget.cents.clamp(-50.0, 50.0) : 0.0;
    final targetOpacity = widget.hasSignal ? 1.0 : 0.0;

    final prevCents = _cents.value;
    final prevOpacity = _opacity.value;
    _cents.tick(targetCents, dt);
    _opacity.tick(targetOpacity, dt);

    final centsDelta = (_cents.value - prevCents).abs();
    final opacityDelta = (_opacity.value - prevOpacity).abs();
    if (centsDelta < 0.01 && opacityDelta < 0.005) {
      // Já chegou perto do alvo — evita rebuilds inúteis em repouso.
      if (_opacity.value < 0.01 && targetOpacity == 0) {
        _opacity.jumpTo(0);
        _cents.jumpTo(0);
      }
      return;
    }

    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedCents = _cents.value.clamp(-50.0, 50.0);
    final needleOpacity = _opacity.value.clamp(0.0, 1.0);
    // Cor baseada na posição suavizada para não "piscar" antes do ponteiro.
    final visuallyInTune = needleOpacity > 0.3 &&
        displayedCents.abs() <= widget.inTuneCents;

    return AspectRatio(
      aspectRatio: 1.35,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _GaugePainter(
              cents: displayedCents,
              needleOpacity: needleOpacity,
              isInTune: visuallyInTune,
            ),
          ),
          // Dicas laterais: grave → aumentar; agudo → diminuir.
          // Sem sinal: ocultas para não deixar direção antiga na tela.
          if (widget.hasSignal) ...[
            Align(
              alignment: const Alignment(-0.92, 0.55),
              child: _SideHint(
                icon: Icons.arrow_upward_rounded,
                label: 'Aumentar',
                active: !visuallyInTune && displayedCents < 0,
              ),
            ),
            Align(
              alignment: const Alignment(0.92, 0.55),
              child: _SideHint(
                icon: Icons.arrow_downward_rounded,
                label: 'Diminuir',
                active: !visuallyInTune && displayedCents > 0,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SideHint extends StatelessWidget {
  const _SideHint({
    required this.icon,
    required this.label,
    required this.active,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? AppTheme.amber
        : AppTheme.muted.withValues(alpha: 0.35);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: active ? 1 : 0.55,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.cents,
    required this.needleOpacity,
    required this.isInTune,
  });

  final double cents;
  final double needleOpacity;
  final bool isInTune;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.92);
    final radius = size.width * 0.42;

    final track = Paint()
      ..color = AppTheme.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    const start = math.pi;
    const sweep = math.pi;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      track,
    );

    // Marcas a cada 10 cents.
    final tickPaint = Paint()
      ..color = AppTheme.muted.withValues(alpha: 0.55)
      ..strokeWidth = 2;

    for (var c = -50; c <= 50; c += 10) {
      final angle = _angleFor(c.toDouble());
      final outer = Offset(
        center.dx + math.cos(angle) * (radius + 4),
        center.dy + math.sin(angle) * (radius + 4),
      );
      final inner = Offset(
        center.dx + math.cos(angle) * (radius - (c == 0 ? 22 : 14)),
        center.dy + math.sin(angle) * (radius - (c == 0 ? 22 : 14)),
      );
      tickPaint.color = c == 0
          ? AppTheme.amber.withValues(alpha: 0.9)
          : AppTheme.muted.withValues(alpha: 0.45);
      tickPaint.strokeWidth = c == 0 ? 3 : 2;
      canvas.drawLine(inner, outer, tickPaint);
    }

    if (needleOpacity < 0.01) return;

    final baseColor = isInTune ? AppTheme.sage : AppTheme.amber;
    final needleColor = baseColor.withValues(alpha: needleOpacity);
    final angle = _angleFor(cents);
    final tip = Offset(
      center.dx + math.cos(angle) * (radius - 8),
      center.dy + math.sin(angle) * (radius - 8),
    );

    final needle = Paint()
      ..color = needleColor
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, needle);

    canvas.drawCircle(
      center,
      8,
      Paint()..color = needleColor,
    );
    canvas.drawCircle(
      center,
      3.5,
      Paint()..color = AppTheme.ink.withValues(alpha: needleOpacity),
    );
  }

  double _angleFor(double cents) {
    // -50 → π, 0 → 3π/2, +50 → 2π (arco superior).
    final t = (cents + 50) / 100;
    return math.pi + t * math.pi;
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.cents != cents ||
        oldDelegate.needleOpacity != needleOpacity ||
        oldDelegate.isInTune != isInTune;
  }
}
