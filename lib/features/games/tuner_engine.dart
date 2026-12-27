import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';

import '../songs/chordpro/chordpro.dart';

/// Chromatic tuner engine (Flutter port of the web lib/use-tuner.ts).
///
/// flutter_sound gives us a PCM16 microphone stream; pitch detection is done
/// here in Dart with the same normalised autocorrelation (McLeod pitch method)
/// the web uses. The O(n²) correlation is throttled to ~10/sec so it doesn't
/// jank the UI thread (a future optimisation could move it to an isolate).

const int _frame = 4096; // long enough to hold two periods of a low bass string
const double _rmsFloor = 0.01;
const double _clarityFloor = 0.5; // how periodic (0..1) a sound must be to count as a note

class TunerReading {
  final String note;
  final int octave;
  final int cents; // signed offset from the nearest note, ~-50..+50
  final double frequency;
  const TunerReading(this.note, this.octave, this.cents, this.frequency);
}

class TunerEngine {
  final FlutterSoundRecorder _rec = FlutterSoundRecorder();
  StreamController<Uint8List>? _controller;
  StreamSubscription<Uint8List>? _sub;
  bool _opened = false;
  bool _disposed = false;
  final List<double> _buf = [];
  final int _sampleRate = 44100;

  double a4 = 440;
  bool listening = false;

  void Function(TunerReading? reading)? onReading;
  void Function(String message)? onError;

  int? _lastMidi;
  double _smoothCents = 0;
  int _lastProcessMs = 0;
  int _silentFrames = 0;

  Future<bool> start() async {
    if (listening || _disposed) return listening;
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      onError?.call('Microphone access was blocked — allow it, then start again.');
      return false;
    }
    if (!_opened) {
      await _rec.openRecorder();
      _opened = true;
    }
    // Screen closed while we waited on the permission prompt / recorder.
    if (_disposed) {
      await _rec.closeRecorder();
      return false;
    }
    _controller = StreamController<Uint8List>();
    _sub = _controller!.stream.listen(_onChunk, onError: (_) {});
    _silentFrames = 0;
    try {
      // Disable echo/noise DSP — it warps the signal and throws off detection.
      await _rec.startRecorder(
        codec: Codec.pcm16,
        toStream: _controller!.sink,
        sampleRate: _sampleRate,
        numChannels: 1,
        enableEchoCancellation: false,
        enableNoiseSuppression: false,
      );
    } catch (_) {
      await stop();
      onError?.call('Couldn\'t start the microphone — is another app using it?');
      return false;
    }
    listening = true;
    return true;
  }

  Future<void> stop() async {
    listening = false;
    if (_rec.isRecording) await _rec.stopRecorder();
    await _sub?.cancel();
    _sub = null;
    await _controller?.close();
    _controller = null;
    _buf.clear();
    _lastMidi = null;
    onReading?.call(null);
  }

  void dispose() {
    _disposed = true;
    // Stop the recorder before closing the stream it writes into.
    () async {
      await stop();
      if (_opened) await _rec.closeRecorder();
    }();
  }

  void _onChunk(Uint8List bytes) {
    final bd = ByteData.sublistView(bytes);
    for (var i = 0; i + 1 < bytes.length; i += 2) {
      _buf.add(bd.getInt16(i, Endian.little) / 32768.0);
    }
    if (_buf.length > _frame * 4) {
      _buf.removeRange(0, _buf.length - _frame * 2);
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_buf.length < _frame || now - _lastProcessMs < 90) {
      return;
    }
    _lastProcessMs = now;
    final frame = Float64List.fromList(_buf.sublist(_buf.length - _frame));
    _emit(detectPitch(frame, _sampleRate.toDouble()));
  }

  void _emit(double freq) {
    if (freq <= 0) {
      _silentFrames++;
      if (_silentFrames >= 5) {
        _lastMidi = null;
        onReading?.call(null);
      }
      return;
    }
    _silentFrames = 0;
    final midi = (12 * _log2(freq / a4) + 69).round();
    final refFreq = a4 * math.pow(2, (midi - 69) / 12);
    final rawCents = 1200 * _log2(freq / refFreq);
    if (midi == _lastMidi) {
      _smoothCents = _smoothCents * 0.7 + rawCents * 0.3;
    } else {
      _smoothCents = rawCents;
      _lastMidi = midi;
    }
    onReading?.call(TunerReading(
      sharpNotes[((midi % 12) + 12) % 12],
      (midi ~/ 12) - 1,
      _smoothCents.round(),
      (freq * 10).round() / 10,
    ));
  }

  double _log2(double x) => math.log(x) / math.ln2;
}

/// Returns the detected fundamental in Hz, or -1 when there's no clear pitch.
double detectPitch(Float64List buf, double sampleRate) {
  final n = buf.length;
  var energy = 0.0;
  for (final v in buf) {
    energy += v * v;
  }
  if (math.sqrt(energy / n) < _rmsFloor) return -1;

  // Correlation at each lag, normalised by the energy of the overlapping
  // parts. Without that the shrinking overlap drags peaks early and low
  // strings read sharp.
  final maxLag = n ~/ 2;
  final c = Float64List(maxLag);
  var m = 2 * energy;
  for (var lag = 0; lag < maxLag; lag++) {
    var sum = 0.0;
    for (var i = 0; i < n - lag; i++) {
      sum += buf[i] * buf[i + lag];
    }
    c[lag] = m > 0 ? 2 * sum / m : 0;
    m -= buf[lag] * buf[lag] + buf[n - 1 - lag] * buf[n - 1 - lag];
  }

  // Skip the zero-lag hump, then take the first peak close to the highest one:
  // later peaks are multiples of the period (an octave or more too low).
  var start = 0;
  while (start < maxLag && c[start] > 0) {
    start++;
  }
  var best = 0.0;
  for (var i = start; i < maxLag; i++) {
    best = math.max(best, c[i]);
  }
  if (best < _clarityFloor) return -1;
  for (var i = start + 1; i < maxLag - 1; i++) {
    if (c[i] < best * 0.9 || c[i] < c[i - 1] || c[i] < c[i + 1]) continue;
    // Parabolic interpolation around the peak for sub-sample accuracy.
    final a = (c[i - 1] + c[i + 1] - 2 * c[i]) / 2;
    final b = (c[i + 1] - c[i - 1]) / 2;
    return sampleRate / (a == 0 ? i : i - b / (2 * a));
  }
  return -1;
}
