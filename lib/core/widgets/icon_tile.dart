import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// نغمة لونية موحّدة لحاويات الأيقونات: خلفية باستيل + أيقونة من نفس العائلة.
enum IconTone { brand, success, warning, danger, info, neutral }

/// حاوية أيقونة مربعة بحواف ناعمة. كل أيقونة في التطبيق تسكن داخل واحدة منها
/// حتى لا تظهر أيقونات عائمة بلا إطار.
class ZcIconTile extends StatelessWidget {
  const ZcIconTile({
    required this.icon,
    this.tone = IconTone.neutral,
    this.size = 44,
    this.iconSize = 20,
    super.key,
  });

  final IconData icon;
  final IconTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _colors(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size >= 40 ? Tokens.rMd : Tokens.rSm),
      ),
      child: Icon(icon, size: iconSize, color: fg),
    );
  }

  static (Color fg, Color bg) _colors(IconTone tone) {
    switch (tone) {
      case IconTone.brand:
        return (Tokens.brandDeep, Tokens.brandSoft);
      case IconTone.success:
        return (Tokens.success, Tokens.successSoft);
      case IconTone.warning:
        return (Tokens.warning, Tokens.warningSoft);
      case IconTone.danger:
        return (Tokens.danger, Tokens.dangerSoft);
      case IconTone.info:
        return (Tokens.info, Tokens.infoSoft);
      case IconTone.neutral:
        return (Tokens.inkSoft, Tokens.surfaceMuted);
    }
  }
}
