import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_exception.dart';

void main() {
  test('429 from the server reads as rate limited', () {
    expect(const ApiException(code: '429', message: 'too many', statusCode: 429).isRateLimited, isTrue);
    expect(const ApiException(code: 'over_email_send_rate_limit', message: 'x').isRateLimited, isTrue);
    expect(const ApiException(code: 'unknown_error', message: 'x', statusCode: 500).isRateLimited, isFalse);
  });

  test('auth errors keep their own meaning', () {
    expect(const ApiException(code: 'unauthorized', message: 'x', statusCode: 401).isUnauthorized, isTrue);
    expect(const ApiException(code: 'forbidden', message: 'x', statusCode: 403).isForbidden, isTrue);
  });
}
