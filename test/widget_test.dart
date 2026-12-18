import 'package:afinador/screens/tuner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows brand and string selectors', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: TunerScreen(autoStart: false),
      ),
    );
    await tester.pump();

    expect(find.text('AFINADOR'), findsOneWidget);
    expect(find.text('CORDA'), findsOneWidget);
    expect(find.text('Ligar microfone'), findsOneWidget);
    expect(find.text('Aguardando som…'), findsOneWidget);
    expect(find.text('Aumentar'), findsNothing);
    expect(find.text('Diminuir'), findsNothing);
  });
}
