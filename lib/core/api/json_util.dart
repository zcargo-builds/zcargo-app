/// أدوات قراءة JSON متسامحة مع أسماء الحقول (snake_case أو camelCase)
/// ومع أشكال الردود المختلفة (قائمة مباشرة أو داخل مفتاح).
library;

Map<String, dynamic>? asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

String? asString(Map<String, dynamic>? json, List<String> keys) {
  if (json == null) return null;
  for (final k in keys) {
    final v = json[k];
    if (v is String && v.isNotEmpty) return v;
    if (v is num) return v.toString();
  }
  return null;
}

double? asDouble(Map<String, dynamic>? json, List<String> keys) {
  if (json == null) return null;
  for (final k in keys) {
    final v = json[k];
    if (v is num) return v.toDouble();
    if (v is String) {
      final parsed = double.tryParse(v);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

DateTime? asDate(Map<String, dynamic>? json, List<String> keys) {
  final raw = asString(json, keys);
  if (raw == null) return null;
  return DateTime.tryParse(raw)?.toLocal();
}

/// أول قائمة موجودة في الرد تحت أي من المفاتيح المتوقعة، أو أي قيمة قائمة.
List<Map<String, dynamic>> asList(Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = json[k];
    if (v is List) return v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
  for (final v in json.values) {
    if (v is List) {
      return v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
  }
  return const <Map<String, dynamic>>[];
}
