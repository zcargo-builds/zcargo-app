import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class InfoRow extends StatelessWidget {
  const InfoRow({required this.label, required this.value, this.icon, super.key});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: Tokens.inkFaint),
            const SizedBox(width: Tokens.s2),
          ],
          SizedBox(width: 96, child: Text(label, style: Tokens.caption.copyWith(color: Tokens.inkSoft))),
          Expanded(child: Text(value, style: Tokens.body.copyWith(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
