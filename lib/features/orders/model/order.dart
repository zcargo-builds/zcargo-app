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
  });

  final String id;
  final String status;
  final String? clientReference;
  final String? pickupAddress;
  final String? dropoffAddress;
  final double? weightKg;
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
    );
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
