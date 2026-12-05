import 'package:flutter/material.dart';

/// رموز التصميم المستخرجة من نظام ZSpeed البصري (Cairo + برتقالي العلامة)
/// ومعاد استخدامها في ZCargo.
class Tokens {
  const Tokens._();

  static const Color brand = Color(0xFFF35535);
  static const Color brandSoft = Color(0xFFFFEBE8);
  static const Color brandDeep = Color(0xFFD8381C);

  static const Color ink = Color(0xFF2D3748);
  static const Color inkSoft = Color(0xFF5A6B82);
  static const Color inkFaint = Color(0xFF8391A5);

  static const Color canvas = Colors.white;
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF9FAFB);
  static const Color line = Color(0xFFE2E8F0);

  static const Color success = Color(0xFF14866D);
  static const Color successSoft = Color(0xFFE3F5EF);
  static const Color warning = Color(0xFFB7791F);
  static const Color warningSoft = Color(0xFFFDF3DD);
  static const Color danger = Color(0xFFC53030);
  static const Color dangerSoft = Color(0xFFFDE8E8);
  static const Color info = Color(0xFF2B6CB0);
  static const Color infoSoft = Color(0xFFE6EFFA);

  static const Color darkCanvas = Color(0xFF0F1117);
  static const Color darkSurface = Color(0xFF181B26);
  static const Color darkElevated = Color(0xFF222636);
  static const Color darkLine = Color(0xFF2A2F40);
  static const Color darkInk = Color(0xFFF8FAFC);
  static const Color darkInkSoft = Color(0xFF94A3B8);

  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;

  static const double rSm = 10;
  static const double rMd = 12;
  static const double rLg = 16;
  static const double rXl = 20;
  static const double rPill = 999;

  static const EdgeInsets pagePadding = EdgeInsets.all(s4);
  static const EdgeInsets cardPadding = EdgeInsets.all(s4);

  static const List<BoxShadow> shadowSoft = [
    BoxShadow(color: Color(0x0F1A202C), blurRadius: 16, offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> shadowLifted = [
    BoxShadow(color: Color(0x141A202C), blurRadius: 18, spreadRadius: -2, offset: Offset(0, 6)),
  ];

  static const String fontFamily = 'Cairo';

  static const TextStyle display = TextStyle(
    fontFamily: fontFamily, fontSize: 28, height: 1.25,
    fontWeight: FontWeight.w700, letterSpacing: -0.2,
  );
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily, fontSize: 22, height: 1.3, fontWeight: FontWeight.w700,
  );
  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily, fontSize: 18, height: 1.35, fontWeight: FontWeight.w700,
  );
  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily, fontSize: 16, height: 1.4, fontWeight: FontWeight.w600,
  );
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily, fontSize: 14, height: 1.5, fontWeight: FontWeight.w400,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily, fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w500,
  );
  static const TextStyle overline = TextStyle(
    fontFamily: fontFamily, fontSize: 11.5, height: 1.3,
    fontWeight: FontWeight.w600, letterSpacing: 0.4,
  );

  /// لون الشارة حسب حالة الـAPI.
  static (Color fg, Color bg) badge(String status) {
    switch (status) {
      case 'confirmed':
      case 'assigned':
      case 'loaded':
        return (info, infoSoft);
      case 'driver_en_route':
      case 'in_transit':
      case 'at_pickup':
      case 'at_dropoff':
        return (brandDeep, brandSoft);
      case 'delivered':
      case 'completed':
      case 'closed':
      case 'settled':
      case 'collected':
        return (success, successSoft);
      case 'scheduled':
      case 'pending':
      case 'quoted':
      case 'draft':
        return (warning, warningSoft);
      case 'cancelled':
      case 'failed':
      case 'refused':
      case 'short':
        return (danger, dangerSoft);
      default:
        return (inkSoft, surfaceMuted);
    }
  }
}
