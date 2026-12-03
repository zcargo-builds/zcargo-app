/// صور السائق من حزمة assets/photos (التراخيص في assets/photos/MANIFEST.md
/// وشاشة الاعتمادات).
class DriverPhotos {
  const DriverPhotos._();

  static const String highway = 'assets/photos/routes/route_desert_highway.jpg';
  static const String loading = 'assets/photos/cargo/loading_truck_boxes.jpg';
  static const String parcels = 'assets/photos/cargo/cargo_boxes_van.jpg';
  static const String trailerNight = 'assets/photos/trucks/truck_trailer_night.jpg';
  static const String cab = 'assets/photos/drivers/driver_cab_ornaments.jpg';

  /// صورة مصغرة (480px) لفئة الشاحنة، أو null إن لم تُعرف الفئة.
  static String? truckThumb(String? truckClass) {
    final c = (truckClass ?? '').replaceAll('٥', '5').replaceAll('١٠', '10').replaceAll('٠', '0');
    if (c.contains('ربع')) return 'assets/photos/trucks/truck_quarter_s.jpg';
    if (c.contains('جامبو')) return 'assets/photos/trucks/truck_jumbo_s.jpg';
    if (c.contains('10')) return 'assets/photos/trucks/truck_10t_s.jpg';
    if (c.contains('5')) return 'assets/photos/trucks/truck_5t_s.jpg';
    if (c.contains('تريلا')) return 'assets/photos/trucks/truck_trailer_s.jpg';
    return null;
  }
}
