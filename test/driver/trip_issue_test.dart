import 'package:zcargo_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/driver/view/driver_sheets.dart';

void main() {
  test('the ticket carries the reference, reason and note', () {
    final ticket = tripIssueTicket(
      issue: const TripIssue(reason: 'عطل في الشاحنة', note: 'الإطار الخلفي'),
      reference: 'DELTA-2210',
      tripId: 'trip-9',
    );

    expect(ticket.subject, 'مشكلة في الطريق — DELTA-2210');
    expect(ticket.body, contains('عطل في الشاحنة'));
    expect(ticket.body, contains('الإطار الخلفي'));
    expect(ticket.body, contains('trip-9'));
  });

  test('falls back to the trip id when there is no reference', () {
    final ticket = tripIssueTicket(issue: const TripIssue(reason: 'حادث على الطريق'), tripId: 'trip-9');
    expect(ticket.subject, 'مشكلة في الطريق — trip-9');
    expect(ticket.body, isNot(contains('ملاحظة السائق')));
  });

  testWidgets('the sheet needs a reason before it sends', (tester) async {
    TripIssue? result;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                result = await showTripIssueSheet(context, reference: 'DELTA-2210');
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('مشكلة في الطريق'), findsOneWidget);

    await tester.tap(find.text('إرسال للمشغّل'));
    await tester.pumpAndSettle();
    expect(result, isNull, reason: 'بدون سبب مفيش إرسال');

    await tester.tap(find.text('عطل في الشاحنة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'الإطار الخلفي');
    await tester.tap(find.text('إرسال للمشغّل'));
    await tester.pumpAndSettle();

    expect(result?.reason, 'عطل في الشاحنة');
    expect(result?.note, 'الإطار الخلفي');
  });
}
