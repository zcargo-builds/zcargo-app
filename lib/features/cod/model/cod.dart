import '../../../core/api/json_util.dart';

/// تحصيل الدفع عند الاستلام — GET /v1/cod, GET /v1/cod/:id
class CodCollection {
  const CodCollection({
    required this.id,
    required this.status,
    this.tripId,
    this.expectedAmount = 0,
    this.collectedAmount,
    this.currency = 'EGP',
    this.orderReference,
    this.holdUntil,
  });

  final String id;
  final String status;
  final String? tripId;
  final double expectedAmount;
  final double? collectedAmount;
  final String currency;
  final String? orderReference;
  final DateTime? holdUntil;

  /// الفرق بين المتوقع والمحصّل: سالب يعني نقص في النقدية.
  double? get shortfall {
    final collected = collectedAmount;
    if (collected == null) return null;
    return collected - expectedAmount;
  }

  factory CodCollection.fromJson(Map<String, dynamic> json) => CodCollection(
        id: asString(json, ['id', 'codId', 'cod_id']) ?? '',
        status: asString(json, ['status', 'state']) ?? 'unknown',
        tripId: asString(json, ['tripId', 'trip_id']),
        expectedAmount:
            asDouble(json, ['expectedAmount', 'expected_amount', 'amountExpected']) ?? 0,
        collectedAmount:
            asDouble(json, ['collectedAmount', 'collected_amount', 'amountCollected']),
        currency: asString(json, ['currency']) ?? 'EGP',
        orderReference: asString(json, ['orderReference', 'order_reference', 'clientReference']),
        holdUntil: asDate(json, ['holdUntil', 'hold_until', 'settlesAt', 'settles_at']),
      );
}

/// معاينة التحصيل — POST /v1/cod/:id/preview
class CodPreview {
  const CodPreview({
    required this.expectedAmount,
    required this.commission,
    required this.handlingFee,
    required this.netToCompany,
    this.currency = 'EGP',
    this.holdDays,
  });

  final double expectedAmount;
  final double commission;
  final double handlingFee;
  final double netToCompany;
  final String currency;
  final int? holdDays;

  factory CodPreview.fromJson(Map<String, dynamic> json) => CodPreview(
        expectedAmount: asDouble(json, ['expectedAmount', 'expected_amount', 'amount']) ?? 0,
        commission: asDouble(json, ['commission', 'commissionAmount', 'commission_amount']) ?? 0,
        handlingFee: asDouble(json, ['handlingFee', 'handling_fee']) ?? 0,
        netToCompany: asDouble(json, ['netToCompany', 'net_to_company', 'net']) ?? 0,
        currency: asString(json, ['currency']) ?? 'EGP',
        holdDays: (asDouble(json, ['holdDays', 'hold_days']))?.toInt(),
      );
}
