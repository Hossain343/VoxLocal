import 'dart:typed_data';

/// Decodes little-endian PCM16, preserving a sample split across callbacks.
class Pcm16Decoder {
  int? _pendingByte;

  List<int> decode(Uint8List bytes) {
    final samples = <int>[];
    var offset = 0;
    if (_pendingByte != null && bytes.isNotEmpty) {
      samples.add((_pendingByte! | (bytes[0] << 8)).toSigned(16));
      _pendingByte = null;
      offset = 1;
    }
    for (; offset + 1 < bytes.length; offset += 2) {
      samples.add((bytes[offset] | (bytes[offset + 1] << 8)).toSigned(16));
    }
    if (offset < bytes.length) _pendingByte = bytes[offset];
    return samples;
  }

  void reset() => _pendingByte = null;
}
