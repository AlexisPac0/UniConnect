import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Signs attendance QR tokens without depending on Flutter or Firestore.
///
/// SCRUM-39 verifyCheckIn must use the same protocol with server time:
/// decode sessionSecret as 32 base64url bytes, compute the Unix time window
/// using floor(seconds / interval), and HMAC-SHA256 the UTF-8 bytes of
/// sessionId.window. Encode the digest as padded RFC 4648 base64url and
/// accept only the current or previous window for the requested session.
/// Compare the signature in constant time. The server must also check that
/// the session is open and the student is authorized to check in.
class AttendanceQrToken {
  AttendanceQrToken(String sessionSecret) : _hmac = Hmac(
    sha256,
    _decodeSecret(sessionSecret),
  );

  final Hmac _hmac;

  static List<int> _decodeSecret(String secret) {
    final bytes = base64Url.decode(secret);
    if (bytes.length != 32) {
      throw const FormatException('Invalid attendance session secret');
    }
    return bytes;
  }

  static int _window(DateTime now, int intervalSeconds) {
    if (intervalSeconds <= 0) {
      throw ArgumentError.value(intervalSeconds, 'intervalSeconds');
    }
    return (now.millisecondsSinceEpoch / (intervalSeconds * 1000)).floor();
  }

  String _signature(String sessionId, int window) => base64UrlEncode(
    _hmac.convert(utf8.encode('$sessionId.$window')).bytes,
  );

  String generate({
    required String sessionId,
    required int intervalSeconds,
    required DateTime now,
  }) {
    if (sessionId.isEmpty || sessionId.contains('.')) {
      throw ArgumentError.value(sessionId, 'sessionId');
    }
    final window = _window(now, intervalSeconds);
    return 'v1.$sessionId.$window.${_signature(sessionId, window)}';
  }

  bool verify({
    required String token,
    required String sessionId,
    required int intervalSeconds,
    required DateTime now,
  }) {
    final parts = token.split('.');
    if (parts.length != 4 || parts[0] != 'v1' || parts[1] != sessionId) {
      return false;
    }
    if (sessionId.isEmpty || sessionId.contains('.')) return false;
    final window = int.tryParse(parts[2]);
    if (window == null || window.toString() != parts[2]) return false;
    final current = _window(now, intervalSeconds);
    if (window != current && window != current - 1) return false;
    return _constantTimeEquals(_signature(sessionId, window), parts[3]);
  }

  static bool _constantTimeEquals(String expected, String actual) {
    if (expected.length != actual.length) return false;
    var difference = 0;
    for (var i = 0; i < expected.length; i++) {
      difference |= expected.codeUnitAt(i) ^ actual.codeUnitAt(i);
    }
    return difference == 0;
  }
}
