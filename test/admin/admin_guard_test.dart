import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/auth/session_cubit.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';
import 'package:zcargo_app/features/admin/view/admin_shell.dart';
import 'package:zcargo_app/features/admin/view/admin_strings.dart';

import '../support/admin_demo.dart';
import '../support/demo_fixtures.dart';

Widget _app(SessionCubit session) {
  return BlocProvider<SessionCubit>.value(
    value: session,
    child: MaterialApp(
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: AdminSurface(repository: DemoAdminRepository()),
    ),
  );
}

void main() {
  testWidgets('a client account never reaches the operations desk', (tester) async {
    await tester.pumpWidget(_app(DemoSessionCubit(role: UserRole.client)));
    await tester.pumpAndSettle();

    expect(find.text(AdminStrings.accessDenied), findsOneWidget);
    expect(find.byType(AdminShell), findsNothing);
  });

  testWidgets('a company admin account never reaches the operations desk', (tester) async {
    await tester.pumpWidget(_app(DemoSessionCubit(role: UserRole.companyAdmin)));
    await tester.pumpAndSettle();

    expect(find.text(AdminStrings.accessDenied), findsOneWidget);
    expect(find.byType(AdminShell), findsNothing);
  });

  testWidgets('the platform admin role from the API opens the desk', (tester) async {
    await tester.pumpWidget(_app(DemoSessionCubit(role: UserRole.platformAdmin)));
    await tester.pumpAndSettle();

    expect(find.byType(AdminShell), findsOneWidget);
    expect(find.text(AdminStrings.accessDenied), findsNothing);
    expect(find.text(AdminStrings.dashboard), findsWidgets);
  });
}
