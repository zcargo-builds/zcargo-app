import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// رقم واحد داخل شريط الأرقام.
class ZcStat {
  const ZcStat({required this.value, required this.label, this.icon});

  final String value;
  final String label;
  final IconData? icon;
}

/// شريط ٣–٤ أرقام بفواصل رأسية رقيقة: المسافة، الوقت، الوزن، الأجرة.
/// هذا هو العنصر الذي يجعل البطاقة تحمل معلومات لوجستية حقيقية بدل سطر واحد.
class ZcStatStrip extends StatelessWidget {
  const ZcStatStrip({required this.stats, this.divider = true, super.key})
      : assert(stats.length >= 2 && stats.length <= 4);

  final List<ZcStat> stats;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < stats.length; i++) {
      children.add(Expanded(child: _StatCell(stat: stats[i])));
      if (divider && i != stats.length - 1) {
        children.add(Container(width: 1, height: 30, color: Tokens.line));
      }
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: children);
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.stat});

  final ZcStat stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (stat.icon != null) ...[
          Icon(stat.icon, size: 16, color: Tokens.inkFaint),
          const SizedBox(height: Tokens.s1),
        ],
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            stat.value,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: Tokens.h3.copyWith(color: Tokens.ink),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          stat.label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Tokens.caption.copyWith(color: Tokens.inkSoft),
        ),
      ],
    );
  }
}
