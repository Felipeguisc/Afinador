import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Arco visual do afinador: -50 a +50 cents.
class TunerGauge extends StatelessWidget {
  const TunerGauge({
    super.key,
    required this.cents,
    required this.hasSignal,
    required this.isInTune,
  });

  final double cents;
  final bool hasSignal;
  final bool isInTune;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.35,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _GaugePainter(
              cents: cents.clamp(-50, 50),
              hasSignal: hasSignal,
              isInTune: isInTune,
            ),
          ),
          // Dicas laterais: grave → aumentar; agudo → diminuir.
          // Sem sinal: ocultas para não deixar direção antiga na tela.
          if (hasSignal) ...[
            Align(
              alignment: const Alignment(-0.92, 0.55),
              child: _SideHint(
                icon: Icons.arrow_upward_rounded,
                label: 'Aumentar',
                active: !isInTune && cents < 0,
              ),
            ),
            Align(
              alignment: const Alignment(0.92, 0.55),
              child: _SideHint(
                icon: Icons.arrow_downward_rounded,
                label: 'Diminuir',
                active: !isInTune && cents > 0,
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
    required this.hasSignal,
    required this.isInTune,
  });

  final double cents;
  final bool hasSignal;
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

    if (!hasSignal) return;

    final needleColor = isInTune ? AppTheme.sage : AppTheme.amber;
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
      Paint()..color = AppTheme.ink,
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
        oldDelegate.hasSignal != hasSignal ||
        oldDelegate.isInTune != isInTune;
  }
}
