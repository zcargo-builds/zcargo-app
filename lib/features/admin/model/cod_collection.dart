import '../../../core/api/json_util.dart';

/// تحصيل نقدي عند الاستلام من `GET /v1/cod`، مع حالة الرحلة المرتبطة.
class CodCollection {
  const CodCollection({
    required this.id,
    required this.status,
    this.tripId,
    this.tripStatus,
    this.expectedAmount = 0,
    this.collectedAmount,
    this.netPayable,
    this.commission,
    this.handlingFee,
    this.createdAt,
  });

  final String id;
  final String status;
  final String? tripId;
  final String? tripStatus;
  final double expectedAmount;
  final double? collectedAmount;
  final double? netPayable;
  final double? commission;
  final double? handlingFee;
  final DateTime? createdAt;

  /// الفرق بين المتوقع والمحصّل: موجب يعني نقصًا في النقدية.
  double get shortfall {
    final collected = collectedAmount;
    if (collected == null) return 0;
    final diff = expectedAmount - collected;
    return diff > 0 ? diff : 0;
  }

  bool get hasShortfall => shortfall > 0.004;

  bool get isSettleable => status == 'collected' || status == 'short';

  factory CodCollection.fromJson(Map<String, dynamic> json) => CodCollection(
        id: asString(json, ['id', 'collection_id']) ?? '',
        status: asString(json, ['status']) ?? 'unknown',
        tripId: asString(json, ['trip_id']),
        tripStatus: asString(json, ['trip_status']),
        expectedAmount: asDouble(json, ['expected_amount', 'expectedAmount']) ?? 0,
        collectedAmount: asDouble(json, ['collected_amount', 'collectedAmount']),
        netPayable: asDouble(json, ['net_payable', 'netPayable']),
        commission: asDouble(json, ['commission_amount', 'commissionAmount', 'commission']),
        handlingFee: asDouble(json, ['handling_fee', 'handlingFee']),
        createdAt: asDate(json, ['created_at', 'createdAt']),
      );
}
