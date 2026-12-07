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

  /// السعر بالجنيه لو العملة بتتحول (الدولار بس حالياً).
  final double? egpAmount;
  final bool convertsToEgp;
  final bool rateMissing;

  /// حارس السلامة: بعد ٢٤ ساعة السعر قديم، وبعد ٤٨ ساعة التحويل بيقف.
  final String? rateAsOf;
  final double? rateAgeHours;
  final bool rateStale;
  final bool rateExpired;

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

/// سعر صرف مسجّل (`GET /v1/admin/currency-rates`). التحويل للجنيه بيحصل
/// بس للعملة المعلَّمة `convertToEgp` — الدولار حسب كلام عمر.
class CurrencyRate {
  const CurrencyRate({
    required this.code,
    required this.egpPerUnit,
    this.convertToEgp = false,
    this.source,
    this.updatedAt,
  });

  final String code;
  final double egpPerUnit;
  final bool convertToEgp;
  final String? source;
  final String? updatedAt;

  factory CurrencyRate.fromJson(Map<String, dynamic> json) => CurrencyRate(
        code: asString(json, ['code']) ?? '—',
        egpPerUnit: asDouble(json, ['egp_per_unit', 'egpPerUnit']) ?? 0,
        convertToEgp: json['convert_to_egp'] == true,
        source: asString(json, ['source']),
        updatedAt: asString(json, ['updated_at', 'updatedAt']),
      );
}
