import 'package:flutter/material.dart';

import '../../../core/assets/images.dart';
import '../../../core/theme/tokens.dart';

/// شاشة البداية: الشعار الكامل على خلفية بيضاء نظيفة مع مؤشر تحميل برتقالي.
/// من غير صور تحت المؤشر، الشعار وحده في المنتصف.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.15),
                  radius: 0.9,
                  colors: [Color(0xFFFFF4EF), Color(0xFFFFFFFF)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) => Opacity(
                  opacity: t,
                  child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: child),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(ZcImages.brandLogoCut, width: 230, fit: BoxFit.contain),
                    const SizedBox(height: Tokens.s6),
                    const _SplashLoader(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// مؤشر تحميل البراند: مسار رفيع وشريط برتقالي بتدرّج ولمعة بيعدّي بنعومة.
class _SplashLoader extends StatefulWidget {
  const _SplashLoader();

  @override
  State<_SplashLoader> createState() => _SplashLoaderState();
}

class _SplashLoaderState extends State<_SplashLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const w = 132.0;
    const seg = 54.0;
    return SizedBox(
      width: w,
      height: 4,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0x1A0E1B2C))),
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final t = Curves.easeInOutCubic.transform(_c.value);
                return Positioned(
                  left: -seg + (w + seg) * t,
                  width: seg,
                  top: 0,
                  bottom: 0,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0x00F35535), Tokens.brand, Color(0x00F35535)],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
