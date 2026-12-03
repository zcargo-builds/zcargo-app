import 'package:flutter/material.dart';

import '../../../core/widgets/icon_tile.dart';

/// مراحل رحلة السائق بالترتيب الذي يفرضه الباكند (tripStateMachine).
class DriverStage {
  const DriverStage._();

  static const List<String> order = [
    'assigned',
    'driver_en_route',
    'at_pickup',
    'loaded',
    'in_transit',
    'at_dropoff',
    'delivered',
  ];

  /// الحالة التالية الطبيعية (تطابق TRANSITIONS في الباكند) — تُستخدم قبل وصول /actions.
  static String? next(String status) => switch (status) {
        'assigned' => 'driver_en_route',
        'driver_en_route' => 'at_pickup',
        'at_pickup' => 'loaded',
        'loaded' => 'in_transit',
        'in_transit' => 'at_dropoff',
        'at_dropoff' => 'delivered',
        _ => null,
      };

  static bool canFail(String status) => const {
        'assigned', 'driver_en_route', 'at_pickup', 'loaded', 'in_transit', 'at_dropoff',
      }.contains(status);

  static String label(String status) => switch (status) {
        'scheduled' => 'مجدولة',
        'assigned' => 'مُسندة لك',
        'driver_en_route' => 'في الطريق للاستلام',
        'at_pickup' => 'عند الاستلام',
        'loaded' => 'تم التحميل',
        'in_transit' => 'في الطريق',
        'at_dropoff' => 'عند التسليم',
        'delivered' => 'تم التسليم',
        'completed' => 'مكتملة',
        'closed' => 'مغلقة',
        'cancelled' => 'ملغاة',
        'failed' => 'تعذّرت',
        _ => status,
      };

  /// نص زر الإجراء الذي ينقل الرحلة إلى [target].
  static String actionLabel(String target) => switch (target) {
        'driver_en_route' => 'قبول الرحلة والتحرك',
        'at_pickup' => 'وصلت نقطة الاستلام',
        'loaded' => 'تم التحميل',
        'in_transit' => 'بدء الرحلة',
        'at_dropoff' => 'وصلت نقطة التسليم',
        'delivered' => 'تأكيد التسليم',
        'failed' => 'تعذّرت الرحلة',
        'cancelled' => 'إلغاء',
        _ => target,
      };

  static IconData icon(String status) => switch (status) {
        'assigned' => Icons.assignment_outlined,
        'driver_en_route' => Icons.navigation_outlined,
        'at_pickup' => Icons.place_outlined,
        'loaded' => Icons.inventory_2_outlined,
        'in_transit' => Icons.local_shipping_outlined,
        'at_dropoff' => Icons.flag_outlined,
        'delivered' || 'completed' || 'closed' => Icons.check_circle_outline,
        'failed' || 'cancelled' => Icons.report_gmailerrorred_outlined,
        _ => Icons.local_shipping_outlined,
      };

  static IconTone tone(String status) => switch (status) {
        'assigned' || 'scheduled' => IconTone.info,
        'driver_en_route' || 'at_pickup' || 'loaded' || 'in_transit' || 'at_dropoff' => IconTone.brand,
        'delivered' || 'completed' || 'closed' => IconTone.success,
        'failed' || 'cancelled' => IconTone.danger,
        _ => IconTone.neutral,
      };
}
