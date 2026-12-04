import 'package:flutter/material.dart';

import '../l10n/status_labels.dart';
import '../theme/tokens.dart';

/// شارة حالة موحّدة (نفس شكل ZSpeed: حشو صغير، انحناء كامل، لون حسب الحالة).
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = Tokens.badge(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Tokens.rPill)),
      child: Text(
        statusLabelOf(context, status),
        style: Tokens.caption.copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: 11.5),
      ),
    );
  }
}
