import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/device/battery_monitor.dart';

void main() {
  test('warns when the battery is low and not charging', () {
    expect(batteryWarning(const BatteryReading(percent: 12, charging: false)), contains('12%'));
  });

  test('stays quiet at or above the threshold', () {
    expect(batteryWarning(const BatteryReading(percent: 20, charging: false)), isNull);
    expect(batteryWarning(const BatteryReading(percent: 55, charging: false)), isNull);
  });

  test('stays quiet while charging', () {
    expect(batteryWarning(const BatteryReading(percent: 8, charging: true)), isNull);
  });

  test('stays quiet when the platform gives no reading', () {
    expect(batteryWarning(null), isNull);
  });
}
