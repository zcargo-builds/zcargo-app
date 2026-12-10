/// حدود المقاسات اللي الخادم بيرفضها (زي أرامكس): أي ضلع 158 سم بحد أقصى،
/// ومجموع الأبعاد التلاتة 274 سم.
const double kMaxBoxSideCm = 158;
const double kMaxBoxDimensionsSumCm = 274;

/// كرتونة في الشحنة: أبعادها بالسنتيمتر ووزنها بالكيلو وعددها.
/// الوزن الحجمي = (الطول × العرض × الارتفاع × العدد) ÷ معامل الخادم.
class ShipmentBox {
  const ShipmentBox({
    required this.lengthCm,
    required this.widthCm,
    required this.heightCm,
    required this.weightKg,
    this.quantity = 1,
  });

  final double lengthCm;
  final double widthCm;
  final double heightCm;
  final double weightKg;
  final int quantity;

  /// حجم الكراتين دي بالمتر المكعب.
  double get volumeM3 => (lengthCm * widthCm * heightCm * quantity) / 1000000;

  /// الوزن الفعلي للكراتين دي.
  double get totalWeightKg => weightKg * quantity;

  /// الأبعاد بشكل مقروء: ٩٩ × ٩٩ × ٩٩ سم.
  String get dimensionsLabel => '${_num(lengthCm)} × ${_num(widthCm)} × ${_num(heightCm)} سم';

  static String _num(double v) => v == v.truncateToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  Map<String, dynamic> toJson() => {
        'lengthCm': lengthCm,
        'widthCm': widthCm,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'quantity': quantity,
      };

  factory ShipmentBox.fromJson(Map<String, dynamic> j) {
    double d(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
    return ShipmentBox(
      lengthCm: d(j['length_cm'] ?? j['lengthCm']),
      widthCm: d(j['width_cm'] ?? j['widthCm']),
      heightCm: d(j['height_cm'] ?? j['heightCm']),
      weightKg: d(j['weight_kg'] ?? j['weightKg']),
      quantity: (j['quantity'] is num) ? (j['quantity'] as num).toInt() : 1,
    );
  }

  ShipmentBox copyWith({double? lengthCm, double? widthCm, double? heightCm, double? weightKg, int? quantity}) =>
      ShipmentBox(
        lengthCm: lengthCm ?? this.lengthCm,
        widthCm: widthCm ?? this.widthCm,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        quantity: quantity ?? this.quantity,
      );
}
