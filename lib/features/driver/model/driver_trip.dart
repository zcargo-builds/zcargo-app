import '../../../core/api/json_util.dart';

/// رحلة السائق — GET /v1/driver/trips
class DriverTrip {
  const DriverTrip({
    required this.id,
    required this.status,
    this.orderReference,
    this.pickupAddress,
    this.dropoffAddress,
    this.truckPlate,
    this.startedAt,
  });

  final String id;
  final String status;
  final String? orderReference;
  final String? pickupAddress;
  final String? dropoffAddress;
  final String? truckPlate;
  final DateTime? startedAt;

  bool get isActive => status != 'delivered' && status != 'closed' && status != 'cancelled';

  factory DriverTrip.fromJson(Map<String, dynamic> json) {
    final pickup = asMap(json['pickup']);
    final dropoff = asMap(json['dropoff']);
    final truck = asMap(json['truck']);
    return DriverTrip(
      id: asString(json, ['id', 'tripId', 'trip_id']) ?? '',
      status: asString(json, ['status']) ?? 'unknown',
      orderReference: asString(json, ['orderReference', 'order_reference', 'clientReference']),
      pickupAddress:
          asString(json, ['pickupAddress', 'pickup_address']) ?? asString(pickup, ['address']),
      dropoffAddress:
          asString(json, ['dropoffAddress', 'dropoff_address']) ?? asString(dropoff, ['address']),
      truckPlate: asString(json, ['truckPlate', 'truck_plate', 'plate']) ?? asString(truck, ['plate']),
      startedAt: asDate(json, ['startedAt', 'started_at', 'assignedAt', 'assigned_at']),
    );
  }
}

/// إجراء متاح على الرحلة — GET /v1/trips/:id/actions
class TripAction {
  const TripAction({required this.action, this.label, this.toStatus});

  final String action;
  final String? label;
  final String? toStatus;

  factory TripAction.fromJson(Map<String, dynamic> json) {
    final raw = asString(json, ['action', 'name', 'code']) ?? '';
    return TripAction(
      action: raw,
      label: asString(json, ['label', 'title']) ?? raw,
      toStatus: asString(json, ['to', 'toStatus', 'to_status', 'status']),
    );
  }
}
