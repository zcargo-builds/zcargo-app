import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// بطاقة رأس بارزة (تدرّج برتقالي العلامة) تُستخدم أعلى الشاشات الرئيسية.
class HeroCard extends StatelessWidget {
  const HeroCard({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(Tokens.s5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFFF35535), Color(0xFFD8381C)],
        ),
        borderRadius: BorderRadius.circular(Tokens.rXl),
        boxShadow: Tokens.shadowLifted,
      ),
      child: child,
    );
  }
}
