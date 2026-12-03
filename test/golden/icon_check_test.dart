import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const String _iconPath =
    '/tmp/flutter-sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';

const Map<String, IconData> _icons = {
  'account_balance_wallet_outlined': Icons.account_balance_wallet_outlined,
  'alternate_email': Icons.alternate_email,
  'arrow_forward_rounded': Icons.arrow_forward_rounded,
  'assignment_turned_in_outlined': Icons.assignment_turned_in_outlined,
  'business_outlined': Icons.business_outlined,
  'chevron_left': Icons.chevron_left,
  'cloud_off_rounded': Icons.cloud_off_rounded,
  'confirmation_number_outlined': Icons.confirmation_number_outlined,
  'dashboard_outlined': Icons.dashboard_outlined,
  'error_outline': Icons.error_outline,
  'insights_outlined': Icons.insights_outlined,
  'inventory_2_outlined': Icons.inventory_2_outlined,
  'language_outlined': Icons.language_outlined,
  'list_alt_outlined': Icons.list_alt_outlined,
  'local_shipping_outlined': Icons.local_shipping_outlined,
  'local_shipping_rounded': Icons.local_shipping_rounded,
  'lock_outline': Icons.lock_outline,
  'logout_rounded': Icons.logout_rounded,
  'my_location_rounded': Icons.my_location_rounded,
  'near_me_outlined': Icons.near_me_outlined,
  'north_east_rounded': Icons.north_east_rounded,
  'notifications_none_rounded': Icons.notifications_none_rounded,
  'payments_outlined': Icons.payments_outlined,
  'person_outline': Icons.person_outline,
  'play_arrow_rounded': Icons.play_arrow_rounded,
  'receipt_long_outlined': Icons.receipt_long_outlined,
  'route_outlined': Icons.route_outlined,
  'scale_outlined': Icons.scale_outlined,
  'sensors_rounded': Icons.sensors_rounded,
  'shield_outlined': Icons.shield_outlined,
  'south_west_rounded': Icons.south_west_rounded,
  'speed_rounded': Icons.speed_rounded,
  'verified_user_outlined': Icons.verified_user_outlined,
  'visibility_outlined': Icons.visibility_outlined,
  'warning_amber_rounded': Icons.warning_amber_rounded,
};

void main() {
  testWidgets('icon glyph coverage', (tester) async {
    final icons = File(_iconPath);
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync()))));
      await loader.load();
    }
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _icons.entries
                .map((e) => SizedBox(
                      width: 90,
                      child: Column(
                        children: [
                          Icon(e.value, size: 28, color: Colors.black),
                          Text(e.key, style: const TextStyle(fontSize: 7), maxLines: 2),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/99_icons.png'));
  });
}
