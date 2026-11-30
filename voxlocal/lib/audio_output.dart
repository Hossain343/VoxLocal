import 'dart:typed_data';

import 'package:flutter_soloud/flutter_soloud.dart';

/// Bounded, real-time PCM output. SoLoud is an FFI audio backend with native
/// implementations on Windows, Android and iOS; no method channel is needed.
class AudioOutput {
  RealtimeStreamHandle? _stream;
  bool _disposed = false;

  Future<void> initialize() async {
    await SoLoud.instance.init(sampleRate: 48000, bufferSize: 512);
    if (_disposed) {
      SoLoud.instance.deinit();
      return;
    }
    try {
      final stream = SoLoud.instance.setRealtimeStream(
        sampleRate: 24000,
        channels: Channels.mono,
        format: BufferType.s16le,
        bufferFrames: 4096,
      );
      final voice = SoLoud.instance.play(stream.source);
      stream.bindActiveVoice(voice);
      _stream = stream;
    } catch (_) {
      SoLoud.instance.deinit();
      rethrow;
    }
  }

  void play(List<int> samples) {
    final stream = _stream;
    if (_disposed || stream == null || samples.isEmpty) return;
    // The bounded native ring never grows during network bursts. Drop excess
    // frames rather than allowing voice latency to increase indefinitely.
    final available = stream.availableToWrite;
    if (available <= 0) return;
    final count = samples.length < available ? samples.length : available;
    stream.pushInt16(Int16List.fromList(samples.sublist(0, count)));
  }

  void reset() {
    if (SoLoud.instance.isInitialized) SoLoud.instance.deinit();
    _stream = null;
  }

  void dispose() {
    _disposed = true;
    reset();
  }
}
