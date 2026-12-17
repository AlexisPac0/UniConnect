import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_qr_token.dart';

void main() {
  final signer = AttendanceQrToken(base64UrlEncode(List<int>.filled(32, 7)));
  final now = DateTime.utc(2026, 12, 17, 12);
  String generate(DateTime time, {String sessionId = 'session-1'}) =>
      signer.generate(sessionId: sessionId, intervalSeconds: 10, now: time);
  bool verify(String token, {String sessionId = 'session-1'}) => signer.verify(
    token: token,
    sessionId: sessionId,
    intervalSeconds: 10,
    now: now,
  );

  test('matches the HMAC-SHA256 interoperability vector', () {
    expect(
      generate(now),
      'v1.session-1.179750880.EBkbcIvPZs2edHS0poQo6iq82H6wR5W2nuROLuMokTE=',
    );
  });

  test('rotates on a ten-second Unix time boundary', () {
    expect(generate(now), generate(now.add(const Duration(seconds: 9))));
    expect(generate(now), isNot(generate(now.add(const Duration(seconds: 10)))));
  });

  test('accepts current and previous windows', () {
    expect(verify(generate(now)), isTrue);
    expect(verify(generate(now.subtract(const Duration(seconds: 10)))), isTrue);
  });

  test('rejects expired and future windows', () {
    expect(verify(generate(now.subtract(const Duration(seconds: 20)))), isFalse);
    expect(verify(generate(now.add(const Duration(seconds: 10)))), isFalse);
  });

  test('rejects a modified signature and a different session', () {
    final token = generate(now);
    final parts = token.split('.');
    final signature = parts[3];
    parts[3] = '${signature.startsWith('A') ? 'B' : 'A'}${signature.substring(1)}';
    expect(verify(parts.join('.')), isFalse);
    expect(verify(token, sessionId: 'session-2'), isFalse);
    parts[1] = 'session-2';
    expect(verify(parts.join('.'), sessionId: 'session-2'), isFalse);
  });

  test('rejects a token signed with another key', () {
    final other = AttendanceQrToken(base64UrlEncode(List<int>.filled(32, 8)));
    expect(
      verify(other.generate(sessionId: 'session-1', intervalSeconds: 10, now: now)),
      isFalse,
    );
  });

  test('rejects malformed tokens and invalid secrets', () {
    expect(verify('invalid'), isFalse);
    expect(verify('v2.session-1.0.signature'), isFalse);
    expect(() => AttendanceQrToken('YQ=='), throwsFormatException);
  });
}
