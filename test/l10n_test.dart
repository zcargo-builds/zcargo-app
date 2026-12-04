import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/l10n/status_labels.dart';
import 'package:zcargo_app/l10n/app_localizations_ar.dart';
import 'package:zcargo_app/l10n/app_localizations_en.dart';

/// الحالات التي يعيدها الباكند فعليًا (orders / trips / cod / collections).
const List<String> apiStatuses = <String>[
  'draft',
  'quoted',
  'confirmed',
  'scheduled',
  'assigned',
  'in_progress',
  'driver_en_route',
  'at_pickup',
  'loaded',
  'in_transit',
  'at_dropoff',
  'delivered',
  'completed',
  'failed',
  'closed',
  'cancelled',
  'pending',
  'collected',
  'settled',
  'short',
  'refused',
  'returned',
  // cod_collections.status: النقدية المتوقعة قبل التحصيل
  'expected',
];

void main() {
  final ar = AppLocalizationsAr();
  final en = AppLocalizationsEn();

  test('كل حالة API لها نص عربي وإنجليزي، ولا واحدة ترجع للكود الخام', () {
    for (final status in apiStatuses) {
      expect(statusLabel(ar, status), isNot(status), reason: 'ar ناقص: $status');
      expect(statusLabel(en, status), isNot(status), reason: 'en ناقص: $status');
      expect(statusLabel(ar, status), isNot(ar.statusUnknown), reason: 'ar وقع على statusUnknown: $status');
      expect(statusLabel(en, status), isNot(en.statusUnknown), reason: 'en وقع على statusUnknown: $status');
    }
  });

  test('حالة COD المتوقعة تظهر «معلّق» مش «غير معروف»', () {
    expect(statusLabel(ar, 'expected'), ar.statusPending);
    expect(statusLabel(en, 'expected'), en.statusPending);
  });

  test('حالة غير معروفة ترجع نص "غير معروف" لا الكود', () {
    expect(statusLabel(ar, 'weird_status'), ar.statusUnknown);
    expect(statusLabel(en, 'weird_status'), en.statusUnknown);
  });

  test('حالات تذاكر الدعم مترجمة في اللغتين', () {
    for (final status in <String>['open', 'answered', 'closed']) {
      expect(ticketStatusLabel(ar, status), isNot(status), reason: 'ar ناقص: $status');
      expect(ticketStatusLabel(en, status), isNot(status), reason: 'en ناقص: $status');
    }
  });

  test('مفاتيح ar و en متطابقة ولا يوجد نص فارغ', () {
    final arKeys = _arb('lib/l10n/app_ar.arb');
    final enKeys = _arb('lib/l10n/app_en.arb');
    expect(arKeys.keys.toSet(), enKeys.keys.toSet(), reason: 'مفاتيح اللغتين مختلفتان');
    for (final key in arKeys.keys) {
      expect(arKeys[key]!.trim(), isNotEmpty, reason: 'ar فارغ: $key');
      expect(enKeys[key]!.trim(), isNotEmpty, reason: 'en فارغ: $key');
    }
  });
}

Map<String, String> _arb(String path) {
  final raw = json.decode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return <String, String>{
    for (final entry in raw.entries)
      if (!entry.key.startsWith('@')) entry.key: '${entry.value}',
  };
}
