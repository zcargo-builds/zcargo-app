/// سطر وجهة من جدول أسعار النقل الدولي: السعر بعملته، والجنيه مشتق بسعر
/// البنك المركزي، والتريلا اللي السعر عليها.
class IntlLaneVehicle {
  const IntlLaneVehicle({
    required this.code,
    required this.nameAr,
    required this.maxWeightKg,
    required this.maxVolumeM3,
  });

  final String code;
  final String nameAr;
  final double maxWeightKg;
  final double maxVolumeM3;

  static IntlLaneVehicle? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final j = Map<String, dynamic>.from(raw);
    return IntlLaneVehicle(
      code: '${j['code'] ?? ''}',
      nameAr: '${j['name_ar'] ?? j['nameAr'] ?? ''}',
      maxWeightKg: _d(j['max_weight_kg'] ?? j['maxWeightKg']) ?? 0,
      maxVolumeM3: _d(j['max_volume_m3'] ?? j['maxVolumeM3']) ?? 0,
    );
  }
}

class IntlLane {
  const IntlLane({
    required this.id,
    required this.laneAr,
    required this.amount,
    required this.currency,
    this.egpAmount,
    this.rateMissing = false,
    this.rateStale = false,
    this.rateExpired = false,
    this.rateSource,
    this.rateManual = false,
    this.rateAgeHours,
    this.vehicle,
    this.noteAr,
  });

  final String id;
  final String laneAr;

  /// السعر بعملة السطر زي ما هو في الجدول.
  final double amount;
  final String currency;

  /// نفس السعر بالجنيه بسعر الصرف المسجل، وبيبقى null لو العملة مش موثّقة.
  final double? egpAmount;
  final bool rateMissing;
  final bool rateStale;
  final bool rateExpired;
  final String? rateSource;
  final bool rateManual;
  final double? rateAgeHours;
  final IntlLaneVehicle? vehicle;
  final String? noteAr;

  /// وجهة بسعر موثّق: العميل يشوف جنيه قبل ما يطلب.
  bool get priceable => egpAmount != null;

  /// سعر من البنك المركزي ولا إدخال يدوي من الإدارة.
  bool get officialRate => (rateSource ?? '') == 'cbe_auto';

  factory IntlLane.fromJson(Map<String, dynamic> json) => IntlLane(
        id: '${json['id'] ?? ''}',
        laneAr: '${json['lane_ar'] ?? json['laneAr'] ?? ''}',
        amount: _d(json['amount']) ?? 0,
        currency: '${json['currency'] ?? 'EGP'}',
        egpAmount: _d(json['egp_amount'] ?? json['egpAmount']),
        rateMissing: json['rate_missing'] == true || json['rateMissing'] == true,
        rateStale: json['rate_stale'] == true || json['rateStale'] == true,
        rateExpired: json['rate_expired'] == true || json['rateExpired'] == true,
        rateSource: json['rate_source'] as String? ?? json['rateSource'] as String?,
        rateManual: json['rate_manual'] == true || json['rateManual'] == true,
        rateAgeHours: _d(json['rate_age_hours'] ?? json['rateAgeHours']),
        vehicle: IntlLaneVehicle.fromJson(json['vehicle']),
        noteAr: json['note_ar'] as String? ?? json['noteAr'] as String?,
      );
}

double? _d(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
