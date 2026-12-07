import '../../../core/api/json_util.dart';

/// فئة شاحنة من `GET /v1/fleet/truck-types`: السعة والوزن ونوع التبريد.
/// هذه هي فئات الأسطول الخمس التي يعمل بها النشاط (ربع نقل، جامبو، ٥ طن، ١٠ طن، تريلا).
class TruckType {
  const TruckType({
    required this.code,
    required this.nameAr,
    this.nameEn,
    this.maxWeightKg,
    this.maxVolumeM3,
    this.isRefrigerated = false,
    this.baseFare,
    this.perKm,
    this.perTonOverFirst,
    this.coolingFee,
    this.waitingPerHour,
  });

  final String code;
  final String nameAr;
  final String? nameEn;
  final double? maxWeightKg;
  final double? maxVolumeM3;
  final bool isRefrigerated;

  /// قواعد التسعير من `GET /v1/pricing/rules` لنفس فئة الشاحنة.
  final double? baseFare;
  final double? perKm;
  final double? perTonOverFirst;
  final double? coolingFee;
  final double? waitingPerHour;

  bool get hasPricing => baseFare != null || perKm != null;

  TruckType withPricing(Map<String, dynamic> rule) => TruckType(
        code: code,
        nameAr: nameAr,
        nameEn: nameEn,
        maxWeightKg: maxWeightKg,
        maxVolumeM3: maxVolumeM3,
        isRefrigerated: isRefrigerated,
        baseFare: asDouble(rule, ['base_fare', 'baseFare']) ?? baseFare,
        perKm: asDouble(rule, ['per_km', 'perKm']) ?? perKm,
        perTonOverFirst:
            asDouble(rule, ['per_ton_over_first', 'perTonOverFirst']) ?? perTonOverFirst,
        coolingFee: asDouble(rule, ['cooling_fee', 'coolingFee']) ?? coolingFee,
        waitingPerHour:
            asDouble(rule, ['waiting_per_hour', 'waitingPerHour']) ?? waitingPerHour,
      );

  factory TruckType.fromJson(Map<String, dynamic> json) => TruckType(
        code: asString(json, ['code', 'truck_type_code']) ?? '—',
        nameAr: asString(json, ['name_ar', 'nameAr', 'name']) ?? '—',
        nameEn: asString(json, ['name_en', 'nameEn']),
        maxWeightKg: asDouble(json, ['max_weight_kg', 'maxWeightKg', 'capacity_weight_kg']),
        maxVolumeM3: asDouble(json, ['max_volume_m3', 'maxVolumeM3', 'capacity_volume_m3']),
        isRefrigerated: json['is_refrigerated'] == true || json['has_cooling'] == true,
      );
}

/// أداء شاحنة من `GET /v1/analytics/fleet` (عبر كل الشركات، لصلاحية analytics.read).
class FleetTruck {
  const FleetTruck({
    required this.id,
    required this.plate,
    this.trips = 0,
    this.completed = 0,
    this.utilisationPct,
    this.revenue = 0,
  });

  final String id;
  final String plate;
  final int trips;
  final int completed;
  final double? utilisationPct;
  final double revenue;

  factory FleetTruck.fromJson(Map<String, dynamic> json) => FleetTruck(
        id: asString(json, ['truck_id', 'id']) ?? '',
        plate: asString(json, ['plate_no', 'plate']) ?? '—',
        trips: (asDouble(json, ['trips', 'trips_count']) ?? 0).round(),
        completed: (asDouble(json, ['completed', 'completed_trips']) ?? 0).round(),
        utilisationPct: asDouble(json, ['utilisation_pct', 'utilization_pct']),
        revenue: asDouble(json, ['revenue', 'earnings']) ?? 0,
      );
}

/// أداء سائق من `GET /v1/analytics/drivers`.
class DriverRow {
  const DriverRow({
    required this.id,
    required this.name,
    this.trips = 0,
    this.completed = 0,
    this.onTimePct,
    this.earnings = 0,
    this.rating,
    this.status,
  });

  final String id;
  final String name;
  final int trips;
  final int completed;
  final double? onTimePct;
  final double earnings;
  final double? rating;

  /// حالة السائق من `GET /v1/fleet/drivers` إن أمكن قراءتها، وإلا null.
  final String? status;

  bool get isActive => status == null || status == 'active';

  DriverRow withStatus(String? value) => DriverRow(
        id: id,
        name: name,
        trips: trips,
        completed: completed,
        onTimePct: onTimePct,
        earnings: earnings,
        rating: rating,
        status: value,
      );

  factory DriverRow.fromJson(Map<String, dynamic> json) => DriverRow(
        id: asString(json, ['driver_id', 'id', 'profile_id']) ?? '',
        name: asString(json, ['full_name', 'name']) ?? '—',
        trips: (asDouble(json, ['trips']) ?? 0).round(),
        completed: (asDouble(json, ['completed', 'completed_trips']) ?? 0).round(),
        onTimePct: asDouble(json, ['on_time_pct', 'onTimePct']),
        earnings: asDouble(json, ['earnings', 'revenue']) ?? 0,
        rating: asDouble(json, ['rating', 'avg_rating']),
        status: asString(json, ['status']),
      );
}

/// سائق صالح للتعيين مع شاحنته ومن أي شركة، من `GET /v1/fleet/drivers` و`/v1/fleet/trucks`.
class AssignableDriver {
  const AssignableDriver({
    required this.id,
    required this.name,
    required this.status,
    this.companyId,
    this.companyName,
    this.truckId,
    this.truckPlate,
    this.truckStatus,
    this.truckTypeName,
  });

  final String id;
  final String name;
  final String status;
  final String? companyId;
  final String? companyName;
  final String? truckId;
  final String? truckPlate;
  final String? truckStatus;
  final String? truckTypeName;

  /// سبب عدم صلاحيته للتعيين دلوقتي، أو null لو جاهز.
  String? get blocker {
    if (status != 'active') return 'السائق مش مفعّل';
    if (truckId == null) return 'مفيش شاحنة مربوطة بالسائق';
    if (truckStatus != null && truckStatus != 'available') return 'الشاحنة مش متاحة دلوقتي';
    return null;
  }
}

/// اقتراح سائق للطلب من `GET /v1/admin/orders/:id/driver-suggestions`.
/// الترتيب في الخادم: نفس الشركة، نوع العربية، التبريد، فاضي، الأقرب، التقييم.
/// الأسباب جاهزة للعرض، والقرار النهائي للمشغّل عن طريق التعيين العادي.
class DriverSuggestion {
  const DriverSuggestion({
    required this.driverId,
    required this.name,
    required this.truckId,
    this.phone,
    this.companyId,
    this.companyName,
    this.plateNo,
    this.truckTypeName,
    this.rating,
    this.distanceKm,
    this.activeTrips = 0,
    this.score = 0,
    this.reasons = const <String>[],
  });

  final String driverId;
  final String name;
  final String truckId;
  final String? phone;
  final String? companyId;
  final String? companyName;
  final String? plateNo;
  final String? truckTypeName;
  final double? rating;
  final double? distanceKm;
  final int activeTrips;
  final double score;
  final List<String> reasons;

  factory DriverSuggestion.fromJson(Map<String, dynamic> json) => DriverSuggestion(
        driverId: asString(json, ['driverId', 'driver_id']) ?? '',
        name: asString(json, ['name', 'full_name']) ?? 'سائق',
        truckId: asString(json, ['truckId', 'truck_id']) ?? '',
        phone: asString(json, ['phone']),
        companyId: asString(json, ['companyId', 'company_id']),
        companyName: asString(json, ['companyName', 'company_name']),
        plateNo: asString(json, ['plateNo', 'plate_no']),
        truckTypeName: asString(json, ['truckTypeNameAr', 'truck_type_name_ar']),
        rating: asDouble(json, ['rating']),
        distanceKm: asDouble(json, ['distanceKm', 'distance_km']),
        activeTrips: (asDouble(json, ['activeTrips', 'active_trips']) ?? 0).round(),
        score: asDouble(json, ['score']) ?? 0,
        reasons: (json['reasons'] is List)
            ? (json['reasons'] as List).map((e) => e.toString()).toList(growable: false)
            : const <String>[],
      );
}
