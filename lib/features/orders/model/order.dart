import 'shipment_box.dart';

/// نموذج الطلب كما يرجعه الـAPI (GET /v1/orders و GET /v1/orders/:id).
/// القراءة متسامحة مع الأسماء: snake_case أو camelCase، وكائنات متداخلة.
class Order {
  const Order({
    required this.id,
    required this.status,
    this.clientReference,
    this.pickupAddress,
    this.dropoffAddress,
    this.weightKg,
    this.cargoDescription,
    this.createdAt,
    this.tripId,
    this.tripStatus,
    this.priceTotal,
    this.currency = 'EGP',
    this.pickupWindowStart,
    this.boxes = const [],
    this.actualWeightKg,
    this.volumetricWeightKg,
    this.chargeableWeightKg,
    this.chargeableBasis,
  });

  final String id;
  final String status;
  final String? clientReference;
  final String? pickupAddress;
  final String? dropoffAddress;
  final double? weightKg;

  /// كراتين الشحنة كما عرّفها العميل (فاضية للطلبات القديمة والمركبة بس).
  final List<ShipmentBox> boxes;

  /// أرقام الوزن من آخر تسعيرة: الفعلي، الحجمي، والمحتسب.
  final double? actualWeightKg;
  final double? volumetricWeightKg;
  final double? chargeableWeightKg;
  final String? chargeableBasis;

  bool get chargedOnVolume => chargeableBasis == 'volumetric';

  /// الوزن اللي يتعرض في القوايم: الوزن العادي، ولو الشحنة بالكراتين
  /// فالمحتسب (اللي السعر اتحسب عليه).
  double? get displayWeightKg => weightKg ?? chargeableWeightKg ?? actualWeightKg;
  int get boxCount => boxes.fold(0, (sum, b) => sum + b.quantity);
  final String? cargoDescription;
  final DateTime? createdAt;
  final String? tripId;
  final String? tripStatus;
  final double? priceTotal;
  final String currency;

  /// الموعد اللي العميل اختاره للتحميل. فاضي = أقرب وقت متاح.
  final DateTime? pickupWindowStart;

  factory Order.fromJson(Map<String, dynamic> json) {
    final pickup = _asMap(json['pickup']);
    final dropoff = _asMap(json['dropoff']);
    final trip = _asMap(json['trip']);
    return Order(
      id: _str(json, ['id', 'order_id', 'orderId']) ?? '',
      status: _str(json, ['status', 'order_status']) ?? 'unknown',
      clientReference: _str(json, ['client_reference', 'clientReference', 'reference']),
      pickupAddress:
          _str(json, ['pickup_address', 'pickupAddress']) ?? _str(pickup, ['address']),
      dropoffAddress:
          _str(json, ['dropoff_address', 'dropoffAddress']) ?? _str(dropoff, ['address']),
      weightKg: _num(json, ['weight_kg', 'weightKg']),
      cargoDescription: _str(json, ['cargo_description', 'cargoDescription']),
      createdAt: _date(json, ['created_at', 'createdAt']),
      tripId: _str(json, ['trip_id', 'tripId', 'current_trip_id']) ?? _str(trip, ['id']),
      tripStatus: _str(json, ['trip_status', 'tripStatus']) ?? _str(trip, ['status']),
      priceTotal: _num(json, ['price_amount', 'priceAmount', 'price_total', 'priceTotal', 'total', 'total_price']),
      currency: _str(json, ['currency']) ?? 'EGP',
      pickupWindowStart: _date(json, ['pickup_window_start', 'pickupWindowStart']) ??
          _date(pickup, ['window_start', 'windowStart']),
      boxes: _boxes(json['boxes']),
      actualWeightKg: _num(json, ['actual_weight_kg', 'actualWeightKg']) ??
          _num(_asMap(json['chargeable']), ['actualWeightKg', 'actual_weight_kg']),
      volumetricWeightKg: _num(json, ['volumetric_weight_kg', 'volumetricWeightKg']) ??
          _num(_asMap(json['chargeable']), ['volumetricWeightKg', 'volumetric_weight_kg']),
      chargeableWeightKg: _num(json, ['chargeable_weight_kg', 'chargeableWeightKg']) ??
          _num(_asMap(json['chargeable']), ['chargeableWeightKg', 'chargeable_weight_kg']),
      chargeableBasis: _str(json, ['chargeable_basis', 'chargeableBasis']) ??
          _str(_asMap(json['chargeable']), ['chargeableBasis', 'chargeable_basis']),
    );
  }

  static List<ShipmentBox> _boxes(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((b) => ShipmentBox.fromJson(Map<String, dynamic>.from(b)))
        .toList(growable: false);
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static String? _str(Map<String, dynamic>? json, List<String> keys) {
    if (json == null) return null;
    for (final k in keys) {
      final v = json[k];
      if (v is String && v.isNotEmpty) return v;
      if (v is num) return v.toString();
    }
    return null;
  }

  static double? _num(Map<String, dynamic>? json, List<String> keys) {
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

  static DateTime? _date(Map<String, dynamic>? json, List<String> keys) {
    final raw = _str(json, keys);
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
