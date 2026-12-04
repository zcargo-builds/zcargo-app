import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// قاموس الحالات المشترك: كل شاشة تعرض حالة قادمة من الـAPI تمر من هنا،
/// والنص يأتي من AppLocalizations حسب لغة التطبيق (ar أساسي، en موجود).
/// التغطية والتطابق بين اللغتين محروس في test/l10n_test.dart.
String statusLabel(AppLocalizations l10n, String status) => switch (status) {
      'draft' => l10n.statusDraft,
      'quoted' => l10n.statusQuoted,
      'confirmed' => l10n.statusConfirmed,
      'scheduled' => l10n.statusScheduled,
      'assigned' => l10n.statusAssigned,
      'in_progress' => l10n.statusInProgress,
      'driver_en_route' => l10n.statusDriverEnRoute,
      'at_pickup' => l10n.statusAtPickup,
      'loaded' => l10n.statusLoaded,
      'in_transit' => l10n.statusInTransit,
      'at_dropoff' => l10n.statusAtDropoff,
      'delivered' => l10n.statusDelivered,
      'completed' => l10n.statusCompleted,
      'failed' => l10n.statusFailed,
      'closed' => l10n.statusClosed,
      'cancelled' => l10n.statusCancelled,
      'pending' => l10n.statusPending,
      // cod_collections.status: النقدية المتوقعة اللي لسه ما اتحصّلتش
      'expected' => l10n.statusPending,
      'collected' => l10n.statusCollected,
      'settled' => l10n.statusSettled,
      'short' => l10n.statusShort,
      'refused' => l10n.statusRefused,
      'returned' => l10n.statusReturned,
      // أسطول وسواقين
      'available' => l10n.statusAvailable,
      'on_trip' => l10n.statusOnTrip,
      'active' => l10n.statusActive,
      'suspended' => l10n.statusSuspended,
      _ => l10n.statusUnknown,
    };

/// نفس الترجمة من أي مكان فيه BuildContext.
String statusLabelOf(BuildContext context, String status) =>
    statusLabel(AppLocalizations.of(context), status);

/// حالات تذاكر الدعم: مسارها مختلف عن حالات الطلب والرحلة.
String ticketStatusLabel(AppLocalizations l10n, String status) => switch (status) {
      'open' => l10n.ticketOpen,
      'answered' => l10n.ticketAnswered,
      'closed' => l10n.ticketClosed,
      _ => status,
    };

String ticketStatusLabelOf(BuildContext context, String status) =>
    ticketStatusLabel(AppLocalizations.of(context), status);
