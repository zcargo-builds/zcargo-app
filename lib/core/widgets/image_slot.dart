import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// مساحة صورة بعمق: صورة حقيقية + طبقة تعتيم سفلية + محتوى يُعرض فوقها.
/// عند غياب الصورة أو فشل تحميلها تُرسم خلفية هادئة بدل مربع مكسور.
class ZcImageSlot extends StatelessWidget {
  const ZcImageSlot({
    required this.image,
    this.height = 180,
    this.radius = Tokens.rLg,
    this.scrim = 0.62,
    this.child,
    this.alignment = AlignmentDirectional.bottomStart,
    super.key,
  });

  final String image;
  final double height;
  final double radius;

  /// قوة التعتيم السفلي (0 = بلا تعتيم).
  final double scrim;
  final Widget? child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _ImageFallback(),
            ),
            if (scrim > 0)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: scrim * 0.15),
                      Colors.black.withValues(alpha: scrim),
                    ],
                    stops: const [0.35, 1],
                  ),
                ),
              ),
            if (child != null)
              Align(
                alignment: alignment,
                child: Padding(
                  padding: const EdgeInsets.all(Tokens.s4),
                  child: child,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFF2D3748), Color(0xFF1A202C)],
        ),
      ),
      child: Center(
        child: Icon(Icons.local_shipping_outlined, color: Colors.white24, size: 40),
      ),
    );
  }
}
