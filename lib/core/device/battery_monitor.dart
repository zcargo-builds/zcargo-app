import 'package:battery_plus/battery_plus.dart';

/// قراءة بطارية الجهاز.
class BatteryReading {
  const BatteryReading({required this.percent, required this.charging});

  final int percent;
  final bool charging;
}

/// مصدر مستوى البطارية — واجهة رفيعة حتى يبقى التحذير قابلاً للاختبار.
abstract class BatteryMonitor {
  Future<BatteryReading?> read();
}

class DeviceBatteryMonitor implements BatteryMonitor {
  DeviceBatteryMonitor([Battery? battery]) : _battery = battery ?? Battery();

  final Battery _battery;

  @override
  Future<BatteryReading?> read() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      return BatteryReading(percent: level, charging: state == BatteryState.charging);
    } catch (_) {
      return null; // المنصة مش مدعومة (ويب مثلاً) — مفيش تحذير بدون قراءة حقيقية.
    }
  }
}

/// أقل من 20% وغير موصول بالشاحن: السواق محتاج يعرف قبل ما التطبيق يقفل في نص الرحلة.
const int batteryLowThreshold = 20;

String? batteryWarning(BatteryReading? reading) {
  if (reading == null) return null;
  if (reading.charging) return null;
  if (reading.percent >= batteryLowThreshold) return null;
  return 'بطارية الجهاز ${reading.percent}% — اشحن قبل ما تكمّل الرحلة.';
}
