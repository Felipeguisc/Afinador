import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/tuning.dart';
import '../services/audio_tuner_service.dart';
import '../theme/app_theme.dart';
import '../widgets/string_selector.dart';
import '../widgets/tuner_gauge.dart';

class TunerScreen extends StatefulWidget {
  const TunerScreen({
    super.key,
    this.service,
    this.autoStart = true,
  });

  final AudioTunerService? service;
  final bool autoStart;

  @override
  State<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends State<TunerScreen>
    with SingleTickerProviderStateMixin {
  late final AudioTunerService _service;
  late final AnimationController _pulse;
  var _ownsService = false;

  StreamSubscription<TunerStatus>? _statusSub;
  StreamSubscription<TunerReading?>? _readingSub;

  TunerStatus _status = TunerStatus.idle;
  TunerReading? _reading;
  GuitarString? _lockedString;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AudioTunerService();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _statusSub = _service.statusStream.listen((status) {
      if (!mounted) return;
      setState(() => _status = status);
    });
    _readingSub = _service.readingStream.listen((reading) {
      if (!mounted) return;
      setState(() => _reading = reading);
    });

    if (widget.autoStart) {
      _service.start();
    }
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _readingSub?.cancel();
    _pulse.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_status == TunerStatus.listening) {
      await _service.stop();
    } else {
      await _service.start();
    }
  }

  void _onStringSelected(GuitarString? string) {
    setState(() => _lockedString = string);
    _service.lockToString(string);
  }

  @override
  Widget build(BuildContext context) {
    final hasSignal = _reading != null;
    final cents = _reading?.cents ?? 0;
    final isInTune = _reading?.isInTune ?? false;
    final noteLabel = _reading?.targetString.label ??
        _lockedString?.label ??
        '—';
    final octaveHint = _lockedString != null
        ? 'Corda ${_lockedString!.stringNumber}'
        : (hasSignal
            ? 'Corda ${_reading!.targetString.stringNumber}'
            : 'Toque uma corda');

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1511),
              AppTheme.ink,
              Color(0xFF0C0A08),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              children: [
                _Header(status: _status, pulse: _pulse),
                const SizedBox(height: 24),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                    maxHeight: 260,
                  ),
                  child: TunerGauge(
                    cents: cents,
                    hasSignal: hasSignal,
                    isInTune: isInTune,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  style: GoogleFonts.bebasNeue(
                    fontSize: 88,
                    height: 0.9,
                    color: isInTune
                        ? AppTheme.sage
                        : hasSignal
                            ? AppTheme.amberSoft
                            : AppTheme.muted,
                  ),
                  child: Text(noteLabel),
                ),
                Text(
                  octaveHint,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    color: AppTheme.muted,
                  ),
                ),
                const SizedBox(height: 10),
                _CentsBadge(
                  hasSignal: hasSignal,
                  cents: cents,
                  isInTune: isInTune,
                  frequency: _reading?.frequency,
                ),
                const SizedBox(height: 28),
                StringSelector(
                  selected: _lockedString,
                  onSelected: _onStringSelected,
                ),
                const SizedBox(height: 20),
                _MicButton(
                  status: _status,
                  onPressed: _toggleListening,
                ),
                if (_status == TunerStatus.denied) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Permita o microfone nas configurações do aparelho.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      color: AppTheme.rust,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.status, required this.pulse});

  final TunerStatus status;
  final AnimationController pulse;

  @override
  Widget build(BuildContext context) {
    final listening = status == TunerStatus.listening;
    return Row(
      children: [
        Expanded(
          child: Text(
            'AFINADOR',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.bebasNeue(
              fontSize: 30,
              letterSpacing: 2,
              color: AppTheme.amberSoft,
            ),
          ),
        ),
        const SizedBox(width: 8),
        FadeTransition(
          opacity: listening
              ? Tween(begin: 0.35, end: 1.0).animate(pulse)
              : const AlwaysStoppedAnimation(0.35),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.line),
              color: AppTheme.panel,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: listening ? AppTheme.sage : AppTheme.muted,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  listening ? 'Ouvindo' : 'Parado',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CentsBadge extends StatelessWidget {
  const _CentsBadge({
    required this.hasSignal,
    required this.cents,
    required this.isInTune,
    required this.frequency,
  });

  final bool hasSignal;
  final double cents;
  final bool isInTune;
  final double? frequency;

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;
    if (!hasSignal) {
      label = 'Aguardando som…';
      color = AppTheme.muted;
    } else if (isInTune) {
      label = 'Afinado';
      color = AppTheme.sage;
    } else if (cents < 0) {
      label = '${cents.abs().toStringAsFixed(0)} cents grave';
      color = AppTheme.amber;
    } else {
      label = '${cents.toStringAsFixed(0)} cents agudo';
      color = AppTheme.amber;
    }

    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        if (frequency != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${frequency!.toStringAsFixed(1)} Hz',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: AppTheme.muted,
              ),
            ),
          ),
      ],
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({required this.status, required this.onPressed});

  final TunerStatus status;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final listening = status == TunerStatus.listening;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: listening ? AppTheme.panel : AppTheme.amber,
          foregroundColor: listening ? AppTheme.amberSoft : AppTheme.ink,
          side: BorderSide(
            color: listening ? AppTheme.line : AppTheme.amber,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded),
        label: Text(
          listening ? 'Pausar microfone' : 'Ligar microfone',
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
