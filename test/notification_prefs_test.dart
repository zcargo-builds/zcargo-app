import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/di/locator.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/client/data/client_repository.dart';
import 'package:zcargo_app/features/client/model/notification_prefs.dart';
import 'package:zcargo_app/features/profile/view/notification_preferences_page.dart';

class _FakeClient implements ClientRepository {
  _FakeClient({this.failSave = false});

  final bool failSave;
  final List<String> saved = <String>[];
  bool tripsEnabled = true;

  @override
  Future<Result<List<NotificationCategoryPref>>> notificationPreferences() async => Success([
        NotificationCategoryPref(
          category: 'trips',
          channels: {'whatsapp': tripsEnabled, 'push': tripsEnabled},
        ),
        const NotificationCategoryPref(category: 'finance', channels: {'whatsapp': true, 'push': true}),
      ]);

  @override
  Future<Result<void>> setNotificationPreference({
    required String category,
    required String channel,
    required bool enabled,
  }) async {
    if (failSave) {
      return Err<void>(ApiException.network());
    }
    saved.add('$category:$channel:$enabled');
    if (category == 'trips') tripsEnabled = enabled;
    return const Success(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('parses categories and treats a missing switch as on', () {
    final pref = NotificationCategoryPref.fromJson({
      'category': 'trips',
      'channels': [
        {'channel': 'whatsapp', 'enabled': true},
        {'channel': 'push'},
      ],
    });

    expect(pref.category, 'trips');
    expect(pref.allEnabled, isTrue);
    expect(pref.labelAr, 'الرحلات والتسليم');
  });

  testWidgets('switching a category off saves every channel', (tester) async {
    final repo = _FakeClient();
    await locator.reset();
    locator.registerSingleton<ClientRepository>(repo);

    await tester.pumpWidget(const MaterialApp(home: NotificationPreferencesPage()));
    await tester.pumpAndSettle();

    expect(find.text('الرحلات والتسليم'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(repo.saved, ['trips:whatsapp:false', 'trips:push:false']);
    await locator.reset();
  });

  testWidgets('a failed save tells the user and reloads the real state', (tester) async {
    final repo = _FakeClient(failSave: true);
    await locator.reset();
    locator.registerSingleton<ClientRepository>(repo);

    await tester.pumpWidget(const MaterialApp(home: NotificationPreferencesPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('تعذر حفظ التفضيل'), findsOneWidget);
    await locator.reset();
  });
}
