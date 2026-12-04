import 'package:flutter/material.dart';

import '../../../core/widgets/icon_tile.dart';
import '../../../l10n/app_localizations.dart';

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

  /// نص المرحلة من arb؛ [status] الخام يرجع زي ما هو لو مش معروف.
  static String label(AppLocalizations l10n, String status) => switch (status) {
        'scheduled' => l10n.driverStageScheduled,
        'assigned' => l10n.driverStageAssigned,
        'driver_en_route' => l10n.driverStageEnRoute,
        'at_pickup' => l10n.driverStageAtPickup,
        'loaded' => l10n.driverStageLoaded,
        'in_transit' => l10n.driverStageInTransit,
        'at_dropoff' => l10n.driverStageAtDropoff,
        'delivered' => l10n.driverStageDelivered,
        'completed' => l10n.driverStageCompleted,
        'closed' => l10n.driverStageClosed,
        'cancelled' => l10n.driverStageCancelled,
        'failed' => l10n.driverStageFailed,
        _ => status,
      };

  /// نص زر الإجراء الذي ينقل الرحلة إلى [target].
  static String actionLabel(AppLocalizations l10n, String target) => switch (target) {
        'driver_en_route' => l10n.driverActionEnRoute,
        'at_pickup' => l10n.driverActionAtPickup,
        'loaded' => l10n.driverActionLoaded,
        'in_transit' => l10n.driverActionStart,
        'at_dropoff' => l10n.driverActionAtDropoff,
        'delivered' => l10n.driverActionDelivered,
        'failed' => l10n.driverActionFailed,
        'cancelled' => l10n.driverActionCancel,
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
