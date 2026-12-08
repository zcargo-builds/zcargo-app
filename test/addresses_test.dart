import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/client/data/client_repository.dart';
import 'package:zcargo_app/features/client/view/addresses_page.dart';

import 'support/client_fakes.dart';

Future<FakeClientRepo> _setup(WidgetTester tester, Widget page) async {
  final repo = FakeClientRepo();
  final g = GetIt.instance;
  await g.reset();
  g.registerSingleton<ClientRepository>(repo);
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ar'),
    theme: AppTheme.light,
    builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: page,
  ));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('address edit: الفورم بيفتح مليان وبحفظ بـPATCH مش عنوان جديد', (tester) async {
    final repo = await _setup(tester, const AddressesPage());
    await tester.tap(find.text('المخزن'));
    await tester.pumpAndSettle();

    expect(find.text('تعديل العنوان'), findsOneWidget);
    expect(find.text('حفظ التعديل'), findsOneWidget);
    expect(find.text('شارع 9'), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.text('مدينة نصر'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'شارع 9 عمارة 3');
    await tester.tap(find.text('حفظ التعديل'));
    await tester.pumpAndSettle();

    expect(repo.saved, isEmpty, reason: 'التعديل مايعملش عنوان جديد');
    expect(repo.updates.single['id'], 'a2');
    expect(repo.updates.single['address'], 'القاهرة - مدينة نصر - شارع 9 عمارة 3');
    expect(find.text('تعديل العنوان'), findsNothing, reason: 'بيرجع لقائمة العناوين');
  });

  testWidgets('address default: من القائمة بقى في عنوان افتراضي واحد بس', (tester) async {
    final repo = await _setup(tester, const AddressesPage());
    await tester.tap(find.byTooltip('خيارات العنوان').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعيين كافتراضي'));
    await tester.pumpAndSettle();

    expect(repo.updates.single, {'id': 'a2', 'isDefault': true});
    expect(repo.list.firstWhere((a) => a.id == 'a2').isDefault, isTrue);
    expect(repo.list.firstWhere((a) => a.id == 'a1').isDefault, isFalse);
  });

  testWidgets('address delete: بيطلب تأكيد قبل الحذف', (tester) async {
    final repo = await _setup(tester, const AddressesPage());

    await tester.tap(find.byTooltip('خيارات العنوان').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(find.text('حذف العنوان؟'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(repo.deleted, isEmpty, reason: 'الإلغاء مابيحذفش');

    await tester.tap(find.byTooltip('خيارات العنوان').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pumpAndSettle();
    expect(repo.deleted.single, 'a2');
  });
}
