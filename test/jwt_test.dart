import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/auth/jwt.dart';
import 'package:zcargo_app/core/auth/user_role.dart';

String fakeJwt(Map<String, dynamic> payload) {
  String enc(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${enc({'alg': 'RS256'})}.${enc(payload)}.signature';
}

void main() {
  group('JwtClaims', () {
    test('reads sub, email, role and company from app_metadata', () {
      final token = fakeJwt({
        'sub': 'p-1',
        'email': 'ops@company.example',
        'exp': 1900000000,
        'app_metadata': {'user_role': 'client', 'company_id': 'c-1'},
      });

      final claims = JwtClaims.parse(token)!;
      expect(claims.subject, 'p-1');
      expect(claims.email, 'ops@company.example');
      expect(claims.apiRole, 'client');
      expect(claims.companyId, 'c-1');
      expect(claims.expiresAt, isNotNull);
    });

    test('maps api roles to app roles', () {
      expect(UserRole.fromApi('admin'), UserRole.platformAdmin);
      expect(UserRole.fromApi('driver'), UserRole.driver);
      expect(UserRole.fromApi(null), UserRole.client);
    });

    test('returns null on a malformed token', () {
      expect(JwtClaims.parse('not-a-jwt'), isNull);
    });
  });
}
