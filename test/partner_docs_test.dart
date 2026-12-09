import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/uploads_api.dart';
import 'package:zcargo_app/features/auth/view/partner_docs_picker.dart';

void main() {
  test('خطوة الوثائق بتستخدم نفس وثائق طلب الشراكة المعرّفة على الخادم', () {
    final wizard = partnerDocFields.map((d) => d.code).toSet();
    expect(wizard, partnerDocTypes.keys.toSet());
    // الاسم اللي بيتعرض جاي من القائمة الوحيدة، مش نسخة تانية.
    for (final d in partnerDocFields) {
      expect(d.label, partnerDocTypes[d.code]);
    }
    // الرخصة والبطاقة ورخصة المركبة إلزامية، وصورة المركبة اختيارية.
    expect(partnerDocFields.where((d) => d.required).map((d) => d.code).toSet(),
        {'license', 'national_id', 'registration'});
    expect(partnerDocFields.firstWhere((d) => d.code == 'vehicle_photo').required, isFalse);
  });
}
