/// شركة كما تظهر في اختيار الأسعار (GET /v1/admin/pricing/companies).
class PricingCompany {
  const PricingCompany({required this.id, required this.name, this.isActive = true});

  final String id;
  final String name;
  final bool isActive;

  factory PricingCompany.fromJson(Map<String, dynamic> json) => PricingCompany(
        id: '${json['id'] ?? ''}',
        name: '${json['name'] ?? ''}',
        isActive: json['is_active'] != false,
      );
}

/// أسعار شركة واحدة (GET/PUT /v1/pricing-rules?companyId=).
/// مفيش صف للشركة = القيم الافتراضية للمنصة، وده اللي [CompanyPricing.defaults] بيعرضه.
class CompanyPricing {
  const CompanyPricing({
    this.companyId,
    this.baseFare = 250,
    this.perTonOverFirst = 120,
    this.coolingFee = 400,
    this.waitingPerHour = 75,
    this.perKmOverrides = const <String, double>{},
    this.taxPercent = 0,
    this.hasRow = false,
  });

  final String? companyId;
  final double baseFare;
  final double perTonOverFirst;
  final double coolingFee;
  final double waitingPerHour;
  final Map<String, double> perKmOverrides;
  final double taxPercent;

  /// false يعني الشركة لسه على قيم المنصة (مفيش صف في pricing_rules).
  final bool hasRow;

  static const CompanyPricing defaults = CompanyPricing();

  /// فئات الشاحنات اللي ليها سعر كيلومتر خاص، بنفس أكواد الباك إند.
  static const List<String> truckCodes = ['quarter', 'jumbo', 'truck_5t', 'truck_10t', 'trailer'];

  double? perKm(String code) => perKmOverrides[code];

  CompanyPricing copyWith({
    double? baseFare,
    double? perTonOverFirst,
    double? coolingFee,
    double? waitingPerHour,
    Map<String, double>? perKmOverrides,
    double? taxPercent,
  }) =>
      CompanyPricing(
        companyId: companyId,
        baseFare: baseFare ?? this.baseFare,
        perTonOverFirst: perTonOverFirst ?? this.perTonOverFirst,
        coolingFee: coolingFee ?? this.coolingFee,
        waitingPerHour: waitingPerHour ?? this.waitingPerHour,
        perKmOverrides: perKmOverrides ?? this.perKmOverrides,
        taxPercent: taxPercent ?? this.taxPercent,
        hasRow: hasRow,
      );

  factory CompanyPricing.fromJson(Map<String, dynamic> json) {
    final raw = json['per_km_overrides'];
    final overrides = <String, double>{};
    if (raw is Map) {
      raw.forEach((key, value) {
        final parsed = value is num ? value.toDouble() : double.tryParse('$value');
        if (parsed != null) overrides['$key'] = parsed;
      });
    }
    double num_(Object? v, double fallback) {
      if (v is num) return v.toDouble();
      return double.tryParse('${v ?? ''}') ?? fallback;
    }

    return CompanyPricing(
      companyId: json['company_id'] as String?,
      baseFare: num_(json['base_fare'], 250),
      perTonOverFirst: num_(json['per_ton_over_first'], 120),
      coolingFee: num_(json['cooling_fee'], 400),
      waitingPerHour: num_(json['waiting_per_hour'], 75),
      perKmOverrides: overrides,
      taxPercent: num_(json['tax_percent'], 0),
      hasRow: true,
    );
  }

  /// جسم PUT: القيم كلها، عشان اللي الأدمن شايفه هو اللي يتكتب.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'baseFare': baseFare,
        'perTonOverFirst': perTonOverFirst,
        'coolingFee': coolingFee,
        'waitingPerHour': waitingPerHour,
        'perKmOverrides': perKmOverrides,
        'taxPercent': taxPercent,
      };
}
