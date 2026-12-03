import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/widgets/async_view.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';

Widget wrap(Widget child) => MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('shows a spinner while loading', (tester) async {
    await tester.pumpWidget(wrap(const AsyncView(loading: true, child: Text('محتوى'))));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the error and a retry button that fires the callback', (tester) async {
    var retried = 0;
    await tester.pumpWidget(wrap(AsyncView(
      error: const ApiException(code: 'forbidden', message: 'role_not_allowed', statusCode: 403),
      onRetry: () => retried++,
      child: const Text('محتوى'),
    )));

    expect(find.text('role_not_allowed'), findsOneWidget);
    await tester.tap(find.byType(OutlinedButton));
    expect(retried, 1);
  });

  testWidgets('renders the child when there is no error', (tester) async {
    await tester.pumpWidget(wrap(const AsyncView(child: Text('محتوى'))));
    expect(find.text('محتوى'), findsOneWidget);
  });
}
