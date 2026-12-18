import 'dart:async';
import 'dart:typed_data';

import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../models/note.dart';
import '../models/tuning.dart';
import '../models/tuning_direction.dart';
import 'pitch_detector.dart';

enum TunerStatus { idle, listening, denied, error }

class TunerReading {
  const TunerReading({
    required this.frequency,
    required this.detectedNote,
    required this.targetString,
    required this.cents,
    required this.isInTune,
  });

  final double frequency;
  final Note detectedNote;
  final GuitarString targetString;
  final double cents;
  final bool isInTune;
}

/// Captura o microfone, detecta pitch e calcula o desvio da afinação.
class AudioTunerService {
  AudioTunerService({
    AudioRecorder? recorder,
    PitchDetector? detector,
  })  : _recorder = recorder ?? AudioRecorder(),
        _detector = detector ?? PitchDetector(sampleRate: _sampleRate);

  static const _sampleRate = 44100;
  static const _inTuneCents = TuningDirection.inTuneCents;

  final AudioRecorder _recorder;
  final PitchDetector _detector;

  final _statusController = StreamController<TunerStatus>.broadcast();
  final _readingController = StreamController<TunerReading?>.broadcast();

  StreamSubscription<Uint8List>? _audioSub;
  final BytesBuilder _buffer = BytesBuilder(copy: false);
  GuitarString? _lockedString;
  TunerStatus _status = TunerStatus.idle;

  Stream<TunerStatus> get statusStream => _statusController.stream;
  Stream<TunerReading?> get readingStream => _readingController.stream;
  TunerStatus get status => _status;

  /// Trava a análise em uma corda; null = modo automático.
  void lockToString(GuitarString? string) {
    _lockedString = string;
  }

  Future<void> start() async {
    final mic = await Permission.microphone.request();
    if (!mic.isGranted) {
      _setStatus(TunerStatus.denied);
      return;
    }

    final available = await _recorder.hasPermission();
    if (!available) {
      _setStatus(TunerStatus.denied);
      return;
    }

    try {
      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _sampleRate,
          numChannels: 1,
          bitRate: 256000,
        ),
      );

      _setStatus(TunerStatus.listening);
      _audioSub = stream.listen(
        _onAudioChunk,
        onError: (_) => _setStatus(TunerStatus.error),
      );
    } catch (_) {
      _setStatus(TunerStatus.error);
    }
  }

  Future<void> stop() async {
    await _audioSub?.cancel();
    _audioSub = null;
    _buffer.clear();
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
    _readingController.add(null);
    _setStatus(TunerStatus.idle);
  }

  void _onAudioChunk(Uint8List chunk) {
    _buffer.add(chunk);
    // ~90 ms de áudio a 44.1 kHz mono 16-bit ≈ 8000 bytes.
    const windowBytes = 8192 * 2;
    if (_buffer.length < windowBytes) return;

    final bytes = _buffer.takeBytes();
    // Mantém overlap para estabilidade.
    final keepFrom = bytes.length - (windowBytes ~/ 2);
    if (keepFrom > 0 && keepFrom < bytes.length) {
      _buffer.add(Uint8List.sublistView(bytes, keepFrom));
    }

    final analysis = Uint8List.sublistView(
      bytes,
      bytes.length > windowBytes ? bytes.length - windowBytes : 0,
    );

    final hz = _detector.detect(analysis);
    if (hz == null) {
      _readingController.add(null);
      return;
    }

    final target = _lockedString ?? StandardTuning.nearestString(hz);
    final note = Note.fromFrequency(hz);
    final cents = Note.centsBetween(hz, target.frequency);

    _readingController.add(
      TunerReading(
        frequency: hz,
        detectedNote: note,
        targetString: target,
        cents: cents,
        isInTune: cents.abs() <= _inTuneCents,
      ),
    );
  }

  void _setStatus(TunerStatus status) {
    _status = status;
    _statusController.add(status);
  }

  Future<void> dispose() async {
    await stop();
    await _recorder.dispose();
    await _statusController.close();
    await _readingController.close();
  }
}
