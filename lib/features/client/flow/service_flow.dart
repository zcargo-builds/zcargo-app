import '../model/client_models.dart';

/// أنواع الخدمات في الواجهة، وكل واحدة ليها خطوات وحقول مختلفة.
enum ServiceKind { furniture, governorates, parcel, freight }

extension ServiceKindX on ServiceKind {
  String get title => switch (this) {
        ServiceKind.furniture => 'نقل أثاث وعفش',
        ServiceKind.governorates => 'شحن بين المحافظات',
        ServiceKind.parcel => 'طرود',
        ServiceKind.freight => 'نقل بضائع',
      };

  String get cargoLabel => switch (this) {
        ServiceKind.furniture => 'أثاث وعفش',
        ServiceKind.governorates => 'شحنة بين محافظات',
        ServiceKind.parcel => 'طرود',
        ServiceKind.freight => 'بضائع',
      };
}

/// قطعة أثاث بتقدير وزن وحجم. العميل ما بيدخلش كيلوهات: بنحسبها من القطع.
class FurnitureItem {
  const FurnitureItem(this.code, this.name, this.kg, this.m3);
  final String code;
  final String name;
  final double kg;
  final double m3;
}

const furnitureCatalog = <FurnitureItem>[
  FurnitureItem('bed_single', 'سرير مفرد', 40, 1.5),
  FurnitureItem('bed_double', 'سرير مزدوج', 70, 2.5),
  FurnitureItem('wardrobe_2', 'دولاب ٢ ضلفة', 60, 1.5),
  FurnitureItem('wardrobe_4', 'دولاب ٤ ضلفة', 110, 3.0),
  FurnitureItem('sofa', 'كنبة ٣ مقاعد', 60, 2.0),
  FurnitureItem('corner', 'ركنة', 100, 3.5),
  FurnitureItem('dining', 'سفرة', 90, 2.5),
  FurnitureItem('desk', 'مكتب', 40, 1.0),
  FurnitureItem('fridge', 'ثلاجة', 70, 0.8),
  FurnitureItem('washer', 'غسالة', 65, 0.6),
  FurnitureItem('stove', 'بوتاجاز', 40, 0.5),
  FurnitureItem('tv', 'تلفزيون', 15, 0.3),
  FurnitureItem('box', 'كرتونة', 10, 0.1),
];

/// مقاس الطرد.
class ParcelSize {
  const ParcelSize(this.code, this.name, this.hint, this.kg, this.m3);
  final String code;
  final String name;
  final String hint;
  final double kg;
  final double m3;
}

const parcelSizes = <ParcelSize>[
  ParcelSize('s', 'صغير', 'علبة أو ظرف كبير، لحد ٥ كجم', 5, 0.02),
  ParcelSize('m', 'متوسط', 'كرتونة، لحد ٢٠ كجم', 20, 0.08),
  ParcelSize('l', 'كبير', 'كرتونة كبيرة أو شنطة سفر، لحد ٥٠ كجم', 50, 0.25),
];

/// حجم الحمولة لشحن المحافظات.
class LoadSize {
  const LoadSize(this.code, this.name, this.hint, this.kg, this.m3);
  final String code;
  final String name;
  final String hint;
  final double kg;
  final double m3;
}

const loadSizes = <LoadSize>[
  LoadSize('small', 'حمولة صغيرة', 'كام قطعة أو غرفة واحدة', 400, 4),
  LoadSize('medium', 'حمولة متوسطة', 'شقة صغيرة أو بضاعة محل صغير', 1200, 10),
  LoadSize('large', 'حمولة كبيرة', 'شقة كاملة أو بضاعة كتير', 3500, 24),
];

/// خيارات الأثاث الإضافية اللي بتتحط في وصف الطلب للسواق والتشغيل.
class FurnitureOptions {
  const FurnitureOptions({this.floor = 0, this.elevator = false, this.packing = false, this.assembly = false});
  final int floor;
  final bool elevator;
  final bool packing;
  final bool assembly;

  String describe() {
    final parts = <String>[
      floor == 0 ? 'الدور الأرضي' : 'الدور $floor${elevator ? ' (فيه أسانسير)' : ' (من غير أسانسير)'}',
      if (packing) 'تغليف',
      if (assembly) 'فك وتركيب',
    ];
    return parts.join('، ');
  }
}

/// الحمولة المقدّرة للطلب.
class LoadEstimate {
  const LoadEstimate({required this.weightKg, required this.volumeM3});
  final double weightKg;
  final double volumeM3;
}

LoadEstimate estimateFurniture(Map<String, int> qty) {
  var kg = 0.0;
  var m3 = 0.0;
  for (final item in furnitureCatalog) {
    final n = qty[item.code] ?? 0;
    kg += item.kg * n;
    m3 += item.m3 * n;
  }
  // هامش ١٥٪ للوزن و٢٠٪ للحجم عشان الحشو والفراغات.
  return LoadEstimate(weightKg: kg * 1.15, volumeM3: m3 * 1.2);
}

LoadEstimate estimateParcels(Map<String, int> qty) {
  var kg = 0.0;
  var m3 = 0.0;
  for (final s in parcelSizes) {
    final n = qty[s.code] ?? 0;
    kg += s.kg * n;
    m3 += s.m3 * n;
  }
  return LoadEstimate(weightKg: kg, volumeM3: m3);
}

/// أصغر مركبة تشيل الحمولة (وزن وحجم وتبريد). null لو مفيش مركبة تكفي.
TruckTypeOption? pickTruck(List<TruckTypeOption> trucks, LoadEstimate load, {bool cooling = false}) {
  final sorted = [...trucks]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  for (final t in sorted) {
    if (cooling && !t.isRefrigerated) continue;
    final w = t.maxWeightKg;
    final v = t.maxVolumeM3;
    if (w != null && load.weightKg > w) continue;
    if (v != null && load.volumeM3 > v) continue;
    return t;
  }
  return null;
}
