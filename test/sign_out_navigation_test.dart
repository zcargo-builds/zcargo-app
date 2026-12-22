import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zcargo_app/core/auth/session_cubit.dart';
import 'package:zcargo_app/core/auth/sign_out.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import 'package:zcargo_app/core/navigation/app_navigator.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';
import 'package:zcargo_app/l10n/app_localizations_ar.dart';

import 'support/demo_fixtures.dart';

/// جلسة اختبار: خروج فوري بدون تخزين آمن.
class _DriverSession extends DemoSessionCubit {
  _DriverSession() : super(role: UserRole.driver, companyId: 'co-1');

  @override
  Future<void> signOut() async {
    emit(const SessionSignedOut());
  }
}

/// بوابة جلسة مصغّرة زي AppRouter: مسجّل → رئيسية، خارج → دخول.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is SessionSignedOut) {
          return const Scaffold(body: Center(child: Text('login-screen')));
        }
        return Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (routeContext) => Scaffold(
                      appBar: AppBar(title: const Text('settings')),
                      body: Center(
                        child: OutlinedButton(
                          onPressed: () => confirmSignOut(
                            routeContext,
                            actionLabel: AppLocalizationsAr().logout,
                          ),
                          child: Text(AppLocalizationsAr().logout),
                        ),
                      ),
                    ),
                  ),
                );
              },
              child: const Text('open-settings'),
            ),
          ),
        );
      },
    );
  }
}

void main() {
  testWidgets('خروج من شاشة مدفوعة فوق البوابة يرجّع لشاشة الدخول', (tester) async {
    final cubit = _DriverSession();
    final l10n = AppLocalizationsAr();

    await tester.pumpWidget(
      BlocProvider<SessionCubit>.value(
        value: cubit,
        child: MaterialApp(
          navigatorKey: AppNavigator.key,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const _Gate(),
        ),
      ),
    );

    await tester.tap(find.text('open-settings'));
    await tester.pumpAndSettle();
    expect(find.text('settings'), findsOneWidget);

    await tester.tap(find.text(l10n.logout));
    await tester.pumpAndSettle();
    expect(find.text(l10n.signOutTitle), findsOneWidget);

    // تأكيد الخروج في الحوار (نفس نص زر الحساب).
    await tester.tap(find.widgetWithText(FilledButton, l10n.logout));
    await tester.pumpAndSettle();

    expect(cubit.state, isA<SessionSignedOut>());
    expect(find.text('login-screen'), findsOneWidget);
    expect(find.text('settings'), findsNothing);
  });
}
