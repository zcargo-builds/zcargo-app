import 'package:flutter/material.dart';

import '../../../core/assets/images.dart';
import '../../../core/theme/tokens.dart';

/// شاشة البداية: شعار زد كارجو الكامل فوق فن الأفق والشاحنة، مع مؤشر تحميل برتقالي.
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
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF3F5F8)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Image.asset(ZcImages.brandSplashBottom, fit: BoxFit.fitWidth),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Column(
              children: [
                const Spacer(flex: 3),
                Image.asset(ZcImages.brandLogoFull, width: 196, fit: BoxFit.contain),
                const SizedBox(height: Tokens.s5),
                const _SplashLoader(),
                const Spacer(flex: 4),
              ],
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
