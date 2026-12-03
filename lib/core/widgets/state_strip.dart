import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'icon_tile.dart';

/// شريط حالة رقيق (استثناء، تنبيه، فراغ) داخل الصفحة، بدل شاشة كاملة فارغة.
class ZcStateStrip extends StatelessWidget {
  const ZcStateStrip({
    required this.title,
    this.message,
    this.icon = Icons.info_outline,
    this.tone = IconTone.info,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? message;
  final IconData icon;
  final IconTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _tone(tone);
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Tokens.rMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZcIconTile(icon: icon, tone: tone, size: 34, iconSize: 17),
          const SizedBox(width: Tokens.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Tokens.h3.copyWith(color: fg)),
                if (message != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    message!,
                    style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: Tokens.caption.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static (Color, Color) _tone(IconTone tone) {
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
