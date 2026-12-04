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
                SizedBox(
                  width: 96,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: const LinearProgressIndicator(
                      minHeight: 3,
                      backgroundColor: Color(0x1F0E1B2C),
                      valueColor: AlwaysStoppedAnimation<Color>(Tokens.brand),
                    ),
                  ),
                ),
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
