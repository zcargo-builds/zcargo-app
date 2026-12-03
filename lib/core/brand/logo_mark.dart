import 'package:flutter/material.dart';

/// علامة ZCargo: شاحنة مبسّطة داخل مربع بحواف دائرية.
///
/// مرسومة بالكود (CustomPainter) لا كصورة نقطية، فتبقى حادة عند أي مقاس،
/// ويمكن استخدامها على أي خلفية بتحديد لوني المربع والشكل.
class ZcLogoMark extends StatelessWidget {
  const ZcLogoMark({
    required this.size,
    this.background,
    this.glyph = Colors.white,
    this.radiusFactor = 0.30,
    super.key,
  });

  final double size;
  final Color? background;
  final Color glyph;
  final double radiusFactor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LogoMarkPainter(
          background: background,
          glyph: glyph,
          radiusFactor: radiusFactor,
        ),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter({
    required this.background,
    required this.glyph,
    required this.radiusFactor,
  });

  final Color? background;
  final Color glyph;
  final double radiusFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100; // الشبكة المرجعية 100×100
    final radius = size.width * radiusFactor;

    if (background != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
        Paint()..color = background!,
      );
    }

    final glyphPaint = Paint()..color = glyph;
    final cutPaint = Paint()..color = background ?? Colors.transparent;

    // العجلات: قرص ثم ثقب بلون الخلفية.
    for (final cx in <double>[34, 70]) {
      canvas.drawCircle(Offset(cx * u, 68 * u), 8 * u, glyphPaint);
      canvas.drawCircle(Offset(cx * u, 68 * u), 3.4 * u, cutPaint);
    }

    // الصندوق.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(14 * u, 30 * u, 50 * u, 34 * u),
        Radius.circular(6 * u),
      ),
      glyphPaint,
    );

    // الكابينة بواجهة مائلة.
    final cab = Path()
      ..moveTo(64 * u, 38 * u)
      ..lineTo(76 * u, 38 * u)
      ..lineTo(86 * u, 52 * u)
      ..lineTo(86 * u, 64 * u)
      ..lineTo(64 * u, 64 * u)
      ..close();
    canvas.drawPath(cab, glyphPaint);

    // خط الأرض يثبّت الشكل بصريًا.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(24 * u, 80 * u, 52 * u, 4 * u),
        Radius.circular(2 * u),
      ),
      Paint()..color = glyph.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_LogoMarkPainter old) =>
      old.background != background || old.glyph != glyph || old.radiusFactor != radiusFactor;
}
