import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/theme/tokens.dart';
import 'package:zcargo_app/core/widgets/money_text.dart';

const String _iconPath =
    '/tmp/flutter-sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';

void main() {
  testWidgets('money strings render with no missing glyphs', (tester) async {
    final cairo = await rootBundle.load('assets/fonts/Cairo-Variable.ttf');
    await (FontLoader('Cairo')..addFont(Future<ByteData>.value(cairo))).load();
    final icons = File(_iconPath);
    if (icons.existsSync()) {
      await (FontLoader('MaterialIcons')
            ..addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync())))))
          .load();
    }
    tester.view.physicalSize = const Size(420, 620);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const samples = <(String, double, bool)>[
      ('قيمة الطلب', 980.00, false),
      ('قيمة الطلب', 1250.50, false),
      ('رصيد المحفظة', 48250.75, false),
      ('حركة واردة', 25000.00, true),
      ('حركة صادرة', -1250.50, true),
      ('تحصيل', 2100.00, false),
    ];

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in samples)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        SizedBox(width: 110, child: Text(s.$1, style: Tokens.caption.copyWith(color: Tokens.inkSoft))),
                        MoneyText(
                          amount: s.$2,
                          showSign: s.$3,
                          style: Tokens.h1.copyWith(color: Tokens.ink),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 28),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Tokens.brandSoft, borderRadius: BorderRadius.circular(Tokens.rPill)),
                      child: const Text('EGP', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Tokens.brandDeep)),
                    ),
                    const SizedBox(width: 10),
                    const Text('EGP 12,480.00', style: TextStyle(fontFamily: 'Cairo', fontSize: 18, color: Tokens.ink)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/98_money.png'));
  });
}
