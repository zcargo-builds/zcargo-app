import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// شارة حالة بلغة المكتب: حالات الطلب والرحلة والتحصيل كلها بالعربية،
/// بدل تسريب قيم الـAPI الإنجليزية إلى الواجهة.
class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge({required this.status, super.key});

  final String status;

  static const Map<String, String> _labels = {
    'draft': 'مسودة',
    'quoted': 'مسعَّر',
    'confirmed': 'مؤكد',
    'scheduled': 'مجدول',
    'assigned': 'معيّن',
    'driver_en_route': 'في الطريق للاستلام',
    'at_pickup': 'عند الاستلام',
    'loaded': 'محمّل',
    'in_transit': 'في الطريق',
    'at_dropoff': 'عند التسليم',
    'delivered': 'مسلَّم',
    'completed': 'مكتملة',
    'cancelled': 'ملغي',
    'failed': 'فاشلة',
    'closed': 'مغلق',
    'pending': 'قيد التحصيل',
    'collected': 'محصَّل',
    'short': 'نقص',
    'settled': 'مسوّى',
    'refused': 'مرفوض',
    'returned': 'مرتجع',
    'available': 'متاحة',
    'on_trip': 'في رحلة',
    'active': 'نشط',
    'suspended': 'موقوف',
  };

  static String label(String status) => _labels[status] ?? status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _colors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Tokens.rPill)),
      child: Text(
        label(status),
        style: Tokens.caption.copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: 11.5),
      ),
    );
  }

  static (Color, Color) _colors(String status) {
    switch (status) {
      case 'delivered':
      case 'completed':
      case 'settled':
      case 'collected':
      case 'available':
      case 'active':
        return (Tokens.success, Tokens.successSoft);
      case 'in_transit':
      case 'at_pickup':
      case 'at_dropoff':
      case 'loaded':
      case 'driver_en_route':
      case 'assigned':
      case 'on_trip':
        return (Tokens.brandDeep, Tokens.brandSoft);
      case 'pending':
      case 'scheduled':
      case 'quoted':
      case 'draft':
        return (Tokens.warning, Tokens.warningSoft);
      case 'short':
      case 'cancelled':
      case 'failed':
      case 'refused':
      case 'suspended':
        return (Tokens.danger, Tokens.dangerSoft);
      default:
        return (Tokens.inkSoft, Tokens.surfaceMuted);
    }
  }
}
