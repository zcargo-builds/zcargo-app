import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:zcargo_app/core/auth/session_cubit.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/auth/view/signup_page.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';
import 'support/demo_fixtures.dart';

class _RecordingSession extends DemoSessionCubit {
  _RecordingSession(this.behaviour) : super(role: UserRole.client);
  final Future<SignUpOutcome> Function() behaviour;
  int calls = 0;
  String? lastEmail;
  String? lastName;

  @override
  Future<SignUpOutcome> signUpClient({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) {
    calls++;
    lastEmail = email;
    lastName = fullName;
    return behaviour();
  }
}

Future<_RecordingSession> _open(
  WidgetTester tester,
  Future<SignUpOutcome> Function() behaviour,
) async {
  final session = _RecordingSession(behaviour);
  final getIt = GetIt.instance;
  await getIt.reset();
  getIt.registerSingleton<SessionCubit>(session);
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.light,
    home: const SignupPage(),
  ));
  await tester.pumpAndSettle();
  // الخطوة 1
  await tester.enterText(find.byType(TextFormField).at(0), 'عمر السيد');
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  // الخطوة 2
  await tester.enterText(find.byType(TextFormField).at(0), 'omar.test@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'Passw0rd!x');
  return session;
}

void main() {
  testWidgets('tapping create account actually submits (was silently dead)', (tester) async {
    final s = await _open(tester, () async => SignUpOutcome.error);
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(s.calls, 1);
    expect(s.lastEmail, 'omar.test@example.com');
    expect(s.lastName, 'عمر السيد');
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows loading while waiting', (tester) async {
    final s = await _open(tester, () => Future.delayed(const Duration(seconds: 2), () => SignUpOutcome.error));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(s.calls, 1);
  });

  testWidgets('unexpected exception becomes a visible error, not silence', (tester) async {
    await _open(tester, () async => throw StateError('boom'));
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
