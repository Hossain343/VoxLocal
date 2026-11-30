import 'dart:io';

/// Accept only explicit IPv4:port, never hostnames or an implicit port.
bool isValidPeerAddress(String value) {
  final parts = value.split(':');
  if (parts.length != 2 || !RegExp(r'^\d+$').hasMatch(parts[1])) return false;
  final ip = InternetAddress.tryParse(parts[0]);
  final port = int.tryParse(parts[1]);
  return ip != null && ip.type == InternetAddressType.IPv4 &&
      ip.address != '0.0.0.0' && port != null && port > 0 && port <= 65535;
}
