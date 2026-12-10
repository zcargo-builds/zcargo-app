import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// مسودة شحنة محفوظة على الجهاز (مش على الخادم).
class ShipmentDraft {
  const ShipmentDraft({required this.id, required this.kind, required this.updatedAt, required this.data});

  final String id;
  final String kind;
  final DateTime updatedAt;
  final Map<String, dynamic> data;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'updatedAt': updatedAt.toIso8601String(),
        'data': data,
      };

  factory ShipmentDraft.fromJson(Map<String, dynamic> j) => ShipmentDraft(
        id: '${j['id']}',
        kind: '${j['kind']}',
        updatedAt: DateTime.tryParse('${j['updatedAt']}') ?? DateTime.now(),
        data: Map<String, dynamic>.from(j['data'] as Map? ?? const {}),
      );
}

/// تخزين المسودات. الخادم ما فيهوش مسودات للطلبات، فبنحفظها على الجهاز
/// لحد ما يتضاف ليها جدول على الخادم.
abstract class DraftStore {
  Future<List<ShipmentDraft>> all();
  Future<void> save(ShipmentDraft draft);
  Future<void> delete(String id);
}

class SecureDraftStore implements DraftStore {
  SecureDraftStore([FlutterSecureStorage? storage]) : _s = storage ?? const FlutterSecureStorage();
  static const _key = 'shipment_drafts_v1';
  final FlutterSecureStorage _s;

  @override
  Future<List<ShipmentDraft>> all() async {
    try {
      final raw = await _s.read(key: _key);
      if (raw == null || raw.isEmpty) return const [];
      final list = (jsonDecode(raw) as List).whereType<Map>().map((e) => ShipmentDraft.fromJson(Map<String, dynamic>.from(e))).toList();
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    } catch (_) {
      return const [];
    }
  }

  /// الكتابة على التخزين الآمن ممكن تفشل على أجهزة فيها مشكلة في الـkeystore.
  /// المسودة رفاهية: فشلها مايوقفش إرسال الطلب ولا يرمي استثناء للشاشة.
  Future<void> _write(List<ShipmentDraft> l) async {
    try {
      await _s.write(key: _key, value: jsonEncode(l.map((e) => e.toJson()).toList()));
    } catch (_) {
      // بنسيب المسودة القديمة زي ما هي بدل ما نكسر التدفق.
    }
  }

  @override
  Future<void> save(ShipmentDraft draft) async {
    final l = (await all()).where((d) => d.id != draft.id).toList()..add(draft);
    await _write(l);
  }

  @override
  Future<void> delete(String id) async {
    await _write((await all()).where((d) => d.id != id).toList());
  }
}

/// نسخة في الذاكرة للاختبارات.
class MemoryDraftStore implements DraftStore {
  final Map<String, ShipmentDraft> _m = {};
  @override
  Future<List<ShipmentDraft>> all() async => _m.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  @override
  Future<void> save(ShipmentDraft draft) async => _m[draft.id] = draft;
  @override
  Future<void> delete(String id) async => _m.remove(id);
}
