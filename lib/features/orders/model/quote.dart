import 'order.dart';

/// نتيجة التسعير من الخادم — داخلي (مسافة) أو دولي (وزن حجمي + رسوم).
class Quote {
  const Quote({
    required this.scope,
    required this.total,
    required this.currency,
    this.distanceKm,
    this.distanceSource,
    this.mode,
    this.chargeableWeightKg,
    this.actualWeightKg,
    this.volumetricWeightKg,
    this.chargeableBasis,
    this.volumetricDivisor,
    this.freight,
    this.customsFee,
    this.docsFee,
    this.baseFare,
    this.distanceFare,
    this.weightFare,
    this.coolingFee,
    this.waitingFee,
    this.taxPercent,
    this.taxAmount,
    this.perKm,
    this.laneAr,
    this.laneCurrency,
    this.baseAmount,
    this.adjustedAmount,
    this.rateSource,
    this.rateManual = false,
  });

  final String scope;
  final double total;
  final String currency;
  final double? distanceKm;
  final String? distanceSource;
  final String? mode;
  final double? chargeableWeightKg;

  /// الأوزان الثلاثة: الفعلي من الكراتين، الحجمي من الأبعاد ÷ المعامل،
  /// والمحتسب (الأكبر) وهو اللي السعر بيتحسب عليه فعلاً.
  final double? actualWeightKg;
  final double? volumetricWeightKg;

  /// 'actual' أو 'volumetric' — بنقول للعميل مين اللي اتغلب.
  final String? chargeableBasis;
  final int? volumetricDivisor;

  /// الوزن الحجمي هو اللي بيتحاسب عليه.
  bool get chargedOnVolume => chargeableBasis == 'volumetric';
  final double? freight;
  final double? customsFee;
  final double? docsFee;
  final double? baseFare;
  final double? distanceFare;
  final double? weightFare;
  final double? coolingFee;
  final double? waitingFee;
  final double? taxPercent;
  final double? taxAmount;

  /// سعر الكيلومتر المستخدم في الحساب (من breakdown الخادم).
  final double? perKm;

  /// تسعير سطر الوجهة الدولي: اسم السطر، عملته، سعره الأساسي، والتعديل،
  /// ومصدر سعر الصرف اللي اتحوّل بيه للجنيه.
  final String? laneAr;
  final String? laneCurrency;
  final double? baseAmount;
  final double? adjustedAmount;
  final String? rateSource;
  final bool rateManual;

  /// التسعير جاي من سطر وجهة (تريلا) مش من معادلة الوزن.
  bool get isLanePriced => laneAr != null;

  bool get isInternational => scope == 'international';

  factory Quote.fromJson(Map<String, dynamic> json) {
    double? d(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
    return Quote(
      scope: '${json['scope'] ?? 'domestic'}',
      total: d(json['total']) ?? 0,
      currency: '${json['currency'] ?? 'EGP'}',
      distanceKm: d(json['distanceKm'] ?? json['distance_km']),
      distanceSource: json['distanceSource'] as String? ?? json['distance_source'] as String?,
      mode: json['mode'] as String?,
      chargeableWeightKg: d(json['chargeableWeightKg'] ?? json['chargeable_weight_kg']),
      actualWeightKg: d(json['actualWeightKg'] ?? json['actual_weight_kg']),
      volumetricWeightKg: d(json['volumetricWeightKg'] ?? json['volumetric_weight_kg']),
      chargeableBasis: json['chargeableBasis'] as String? ?? json['chargeable_basis'] as String?,
      volumetricDivisor: (json['volumetricDivisor'] ?? json['volumetric_divisor']) is num
          ? ((json['volumetricDivisor'] ?? json['volumetric_divisor']) as num).toInt()
          : null,
      freight: d(json['freight']),
      customsFee: d(json['customsFee'] ?? json['customs_fee']),
      docsFee: d(json['docsFee'] ?? json['docs_fee']),
      baseFare: d(json['baseFare'] ?? json['base_fare']),
      distanceFare: d(json['distanceFare'] ?? json['distance_fare']),
      weightFare: d(json['weightFare'] ?? json['weight_fare']),
      coolingFee: d(json['coolingFee'] ?? json['cooling_fee']),
      waitingFee: d(json['waitingFee'] ?? json['waiting_fee']),
      taxPercent: d(json['taxPercent'] ?? json['tax_percent']),
      taxAmount: d(json['taxAmount'] ?? json['tax_amount']),
      perKm: json['breakdown'] is Map ? d((json['breakdown'] as Map)['perKm']) : null,
      laneAr: json['laneAr'] as String? ?? json['lane_ar'] as String?,
      laneCurrency: json['breakdown'] is Map
          ? (json['breakdown'] as Map)['currency'] as String?
          : null,
      baseAmount: d(json['baseAmount'] ?? json['base_amount']),
      adjustedAmount: d(json['adjustedAmount'] ?? json['adjusted_amount']),
      rateSource: json['rateSource'] as String? ?? json['rate_source'] as String?,
      rateManual: json['rateManual'] == true || json['rate_manual'] == true,
    );
  }
}

class OrderQuoteResult {
  const OrderQuoteResult({required this.order, required this.quote, this.quoteError});

  final Order order;

  /// فارغ إذا أُنشئ الطلب لكن التسعير لم يكتمل — [quoteError] يقول السبب.
  final Quote? quote;
  final String? quoteError;
}
