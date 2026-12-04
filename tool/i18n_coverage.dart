// تقرير تغطية الترجمة: كم نص عربي لا يزال مكتوبًا داخل الكود، وكم مفتاح في الـarb.
// التشغيل: dart run tool/i18n_coverage.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

void main() {
  final dir = Directory('lib');
  final files = <String, int>{};
  var total = 0;
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.contains('lib/l10n/app_localizations')) continue;
    final lines = entity.readAsLinesSync();
    final hits = lines.where(_arabic.hasMatch).length;
    if (hits > 0) {
      files[entity.path] = hits;
      total += hits;
    }
  }
  final sorted = files.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

  int arbKeys(String path) {
    final raw = json.decode(File(path).readAsStringSync()) as Map<String, dynamic>;
    return raw.keys.where((k) => !k.startsWith('@')).length;
  }

  print('مفاتيح الترجمة (ar): ${arbKeys('lib/l10n/app_ar.arb')}');
  print('مفاتيح الترجمة (en): ${arbKeys('lib/l10n/app_en.arb')}');
  print('ملفات فيها نص عربي داخل الكود: ${files.length}');
  print('أسطر فيها نص عربي داخل الكود: $total');
  print('');
  print('أعلى 15 ملفًا:');
  for (final entry in sorted.take(15)) {
    print('  ${entry.value.toString().padLeft(4)}  ${entry.key}');
  }
}
