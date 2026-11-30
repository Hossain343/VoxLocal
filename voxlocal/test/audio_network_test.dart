import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:voxlocal/network_address.dart';
import 'package:voxlocal/pcm_decoder.dart';

void main() {
  test('only explicit IPv4 addresses and valid ports are accepted', () {
    expect(isValidPeerAddress('192.168.1.24:45890'), isTrue);
    for (final invalid in ['example.com:80', '192.168.1.1', '192.168.1.1:0',
      '192.168.1.1:65536', '0.0.0.0:99', '[::1]:80', '192.168.1.1:-1']) {
      expect(isValidPeerAddress(invalid), isFalse, reason: invalid);
    }
  });
  test('PCM16 decoder preserves samples across chunk boundaries', () {
    final decoder = Pcm16Decoder();
    expect(decoder.decode(Uint8List.fromList([0x34])), isEmpty);
    expect(decoder.decode(Uint8List.fromList([0x12, 0xff, 0xff, 0x00])), [0x1234, -1]);
    expect(decoder.decode(Uint8List.fromList([0x80])), [-32768]);
    decoder.decode(Uint8List.fromList([1]));
    decoder.reset();
    expect(decoder.decode(Uint8List.fromList([0x02, 0x00])), [2]);
  });
}
