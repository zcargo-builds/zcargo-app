import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_exception.dart';

void main() {
  test('أخطاء الشبكة بتتقرأ عربي، مش كود خام', () {
    // انقطاع الشبكة من غير رد من الخادم.
    expect(ApiException.fromBody(null, null).authMessageAr, contains('اتصال'));
    expect(
      const ApiException(code: 'unknown_error', message: 'unknown_error').authMessageAr,
      contains('اتصال'),
    );
    // رسالة فاضية أو كود خام مايتعرضوش للعميل زي ما هما.
    final empty = const ApiException(code: 'some_code', message: '').authMessageAr;
    expect(empty.trim(), isNotEmpty);
    expect(empty, isNot('some_code'));
  });

  test('بيانات الدخول الغلط ليها رسالة مفهومة', () {
    expect(
      const ApiException(code: 'invalid_credentials', message: 'Invalid login credentials').authMessageAr,
      contains('كلمة السر'),
    );
  });
}
