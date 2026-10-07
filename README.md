# Afinador

Afinador de violão e guitarra para Android e iOS — sem anúncios.

Detecta a nota pelo microfone (algoritmo YIN), mostra o desvio em cents e permite travar em cada corda da afinação padrão **EADGBE**.

## Pasta do projeto

No Mac, a pasta padrão de projetos é:

```text
/Users/felipegui/Projects/Afinador
```

Neste ambiente cloud o código está em `/workspace` (mesmo app).

## Rodar no Android

Pré-requisitos: [Flutter](https://docs.flutter.dev/get-started/install) e Android SDK (Android Studio).

```bash
flutter pub get
flutter run
```

Na primeira execução, liberar o microfone quando o sistema pedir.

## Estrutura

- `lib/services/pitch_detector.dart` — detecção de frequência (YIN)
- `lib/services/audio_tuner_service.dart` — captura do microfone
- `lib/screens/tuner_screen.dart` — tela principal
- `lib/models/tuning.dart` — cordas E2 A2 D3 G3 B3 E4

## Testes

```bash
flutter test
```

## iOS

O projeto já inclui a plataforma iOS e a permissão de microfone. No momento o foco é Android; para iOS use um Mac com Xcode:

```bash
flutter run -d ios
```
