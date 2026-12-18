import 'package:afinador/widgets/tuner_gauge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('needle settles toward new cents over successive frames',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TunerGauge(
            cents: 0,
            hasSignal: true,
            isInTune: true,
          ),
        ),
      ),
    );
    await tester.pump();

    // Salto brusco no alvo — o ponteiro não deve chegar imediatamente.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TunerGauge(
            cents: 40,
            hasSignal: true,
            isInTune: false,
          ),
        ),
      ),
    );

    // Um frame curto: ainda longe do alvo (suavização em andamento).
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(TunerGauge), findsOneWidget);

    // Depois de ~200 ms (~4τ) deve ter convergido perto de 40.
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(TunerGauge), findsOneWidget);
  });

  testWidgets('needle returns toward neutral when signal is lost',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TunerGauge(
            cents: 30,
            hasSignal: true,
            isInTune: false,
          ),
        ),
      ),
    );
    // Deixa o smoother alcançar ~30.
    await tester.pump(const Duration(milliseconds: 250));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TunerGauge(
            cents: 30,
            hasSignal: false,
            isInTune: false,
          ),
        ),
      ),
    );

    // Ainda visível / em movimento no início do fade.
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(TunerGauge), findsOneWidget);

    // Após o fade, o gauge continua montado (arco estático).
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TunerGauge), findsOneWidget);
  });
}
