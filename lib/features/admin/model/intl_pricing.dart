import '../../../core/api/json_util.dart';

/// سطر وجهة من جدول النقل الدولي المبرد (`GET /v1/intl-tariffs`).
/// الأسعار بعملة السطر: الجدول بيقول السعر الأساسي، ونطاق الأحمال المجمدة
/// (زيادة ٣–٥ ورقات) والجافة (نقص ٣–٥ ورقات) بنفس عملة السطر.
class IntlTariff {
  const IntlTariff({
    required this.id,
    required this.laneAr,
    required this.amount,
    required this.currency,
    this.noteValue,
    this.adjustMin = 3,
    this.adjustMax = 5,
    this.frozenMin,
    this.frozenMax,
    this.dryMin,
    this.dryMax,
    this.egpAmount,
    this.convertsToEgp = false,
    this.rateMissing = false,
    this.rateAsOf,
    this.rateAgeHours,
    this.rateStale = false,
    this.rateExpired = false,
    this.rateSource,
    this.rateManual = false,
    this.vehicle,
    this.noteAr,
    this.isActive = true,
  });

  final String id;
  final String laneAr;
  final double amount;
  final String currency;
  final String? noteAr;
  final bool isActive;

  /// قيمة الورقة بعملة السطر (افتراضي ١٠٠) وعدد الورقات الأدنى والأعلى.
  final double? noteValue;
  final int adjustMin;
  final int adjustMax;

  final double? frozenMin;
  final double? frozenMax;
  final double? dryMin;
  final double? dryMax;

  /// سعر السطر بالجنيه بسعر البنك المركزي لعملته. المبلغ الأصلي بيفضل بعملته.
  final double? egpAmount;
  final bool convertsToEgp;
  final bool rateMissing;

  /// حارس السلامة: بعد ٢٤ ساعة السعر قديم، وبعد ٤٨ ساعة التحويل بيقف.
  final String? rateAsOf;
  final double? rateAgeHours;
  final bool rateStale;
  final bool rateExpired;

  /// مصدر سعر الصرف: cbe_auto من البنك المركزي، manual إدخال يدوي من الأدمن.
  final String? rateSource;
  final bool rateManual;

  /// الشاحنة اللي السعر محسوب عليها (التريلا) وسعتها.
  final IntlVehicle? vehicle;

  bool get hasSpread => frozenMin != null && dryMin != null;

  factory IntlTariff.fromJson(Map<String, dynamic> json) => IntlTariff(
        id: asString(json, ['id']) ?? '',
        laneAr: asString(json, ['lane_ar', 'laneAr']) ?? '—',
        amount: asDouble(json, ['amount']) ?? 0,
        currency: asString(json, ['currency']) ?? 'EGP',
        noteAr: asString(json, ['note_ar', 'noteAr']),
        isActive: json['is_active'] != false,
        noteValue: asDouble(json, ['note_value', 'noteValue']),
        adjustMin: (asDouble(json, ['adjust_min', 'adjustMin']) ?? 3).round(),
        adjustMax: (asDouble(json, ['adjust_max', 'adjustMax']) ?? 5).round(),
        frozenMin: asDouble(json, ['frozen_min', 'frozenMin']),
        frozenMax: asDouble(json, ['frozen_max', 'frozenMax']),
        dryMin: asDouble(json, ['dry_min', 'dryMin']),
        dryMax: asDouble(json, ['dry_max', 'dryMax']),
        egpAmount: asDouble(json, ['egp_amount', 'egpAmount']),
        convertsToEgp: json['converts_to_egp'] == true,
        rateMissing: json['rate_missing'] == true,
        rateAsOf: asString(json, ['rate_as_of', 'rateAsOf']),
        rateAgeHours: asDouble(json, ['rate_age_hours', 'rateAgeHours']),
        rateStale: json['rate_stale'] == true,
        rateExpired: json['rate_expired'] == true,
        rateSource: asString(json, ['rate_source', 'rateSource']),
        rateManual: json['rate_manual'] == true,
        vehicle: json['vehicle'] is Map<String, dynamic>
            ? IntlVehicle.fromJson(json['vehicle'] as Map<String, dynamic>)
            : null,
      );
}

/// قيمة الورقة لكل عملة (`GET /v1/admin/currency-notes`).
class CurrencyNote {
  const CurrencyNote({required this.code, required this.noteValue, this.updatedAt});

  final String code;
  final double noteValue;
  final String? updatedAt;

  factory CurrencyNote.fromJson(Map<String, dynamic> json) => CurrencyNote(
        code: asString(json, ['code']) ?? '—',
        noteValue: asDouble(json, ['note_value', 'noteValue']) ?? 0,
        updatedAt: asString(json, ['updated_at', 'updatedAt']),
      );
}

/// سعر صرف مسجّل (`GET /v1/admin/currency-rates`) من البنك المركزي.
class CurrencyRate {
  const CurrencyRate({
    required this.code,
    required this.egpPerUnit,
    this.convertToEgp = false,
    this.source,
    this.updatedAt,
    this.setBy,
    this.setByName,
    this.isAutomatic = false,
  });

  final String code;
  final double egpPerUnit;
  final bool convertToEgp;
  final String? source;
  final String? updatedAt;

  /// مين كتب السعر اليدوي ووقته، وهل العملة دي البنك المركزي بينشرها (تلقائي).
  final String? setBy;
  final String? setByName;
  final bool isAutomatic;

  factory CurrencyRate.fromJson(Map<String, dynamic> json) => CurrencyRate(
        code: asString(json, ['code']) ?? '—',
        egpPerUnit: asDouble(json, ['egp_per_unit', 'egpPerUnit']) ?? 0,
        convertToEgp: json['convert_to_egp'] == true,
        source: asString(json, ['source']),
        updatedAt: asString(json, ['updated_at', 'updatedAt']),
        setBy: asString(json, ['set_by', 'setBy']),
        setByName: asString(json, ['set_by_name', 'setByName']),
        isAutomatic: json['is_automatic'] == true,
      );
}

/// شاحنة سطر النقل الدولي: كل الأسعار للتريلا.
class IntlVehicle {
  const IntlVehicle({
    required this.code,
    required this.nameAr,
    this.maxWeightKg = 0,
    this.maxVolumeM3 = 0,
  });

  final String code;
  final String nameAr;
  final double maxWeightKg;
  final double maxVolumeM3;

  factory IntlVehicle.fromJson(Map<String, dynamic> json) => IntlVehicle(
        code: asString(json, ['code']) ?? '',
        nameAr: asString(json, ['name_ar', 'nameAr']) ?? '',
        maxWeightKg: asDouble(json, ['max_weight_kg', 'maxWeightKg']) ?? 0,
        maxVolumeM3: asDouble(json, ['max_volume_m3', 'maxVolumeM3']) ?? 0,
      );
}

/// نتيجة جلب أسعار البنك المركزي (`POST /v1/admin/currency-rates/refresh`).
/// `written` العملات اللي اتحدّثت، و`skipped` العملات اللي البنك مش بينشرها
/// (زي الدينار الليبي) — دي بتفضل من غير سعر ومفيش استبدال بمصدر تاني.
class CurrencyRateRefresh {
  const CurrencyRateRefresh({
    required this.ok,
    this.asOf,
    this.written = const <String>[],
    this.skipped = const <String>[],
    this.error,
    this.fetchedAt,
  });

  final bool ok;
  final String? asOf;
  final List<String> written;
  final List<String> skipped;
  final String? error;
  final String? fetchedAt;

  factory CurrencyRateRefresh.fromJson(Map<String, dynamic> json) => CurrencyRateRefresh(
        ok: json['ok'] == true,
        asOf: asString(json, ['asOf', 'as_of']),
        written: (json['written'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => e.toString())
            .toList(growable: false),
        skipped: (json['skipped'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => e.toString())
            .toList(growable: false),
        error: asString(json, ['error']),
        fetchedAt: asString(json, ['fetchedAt', 'fetched_at']),
      );
}
