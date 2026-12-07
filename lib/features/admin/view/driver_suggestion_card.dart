import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../model/fleet.dart';

/// كارت الاقتراح: أعلى سائق مرتَّب للطلب ده، بأسبابه، وزرار اعتماد واحد.
/// الترتيب من الخادم (نفس الشركة، نوع العربية، التبريد، فاضي، الأقرب، التقييم)،
/// والقرار النهائي للمشغّل: يعتمد المقترح أو يختار من القائمة تحته.
class DriverSuggestionCard extends StatelessWidget {
  const DriverSuggestionCard({
    required this.suggestion,
    required this.onApprove,
    this.approving = false,
    super.key,
  });

  final DriverSuggestion suggestion;
  final VoidCallback? onApprove;
  final bool approving;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (suggestion.plateNo != null) suggestion.plateNo!,
      if (suggestion.truckTypeName != null) suggestion.truckTypeName!,
      if (suggestion.companyName != null) suggestion.companyName!,
    ].join(' • ');

    return Container(
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.brandSoft,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.brand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ZcIconTile(
                icon: Icons.person_pin_circle_outlined,
                tone: IconTone.brand,
                size: 32,
                iconSize: 16,
              ),
              const SizedBox(width: Tokens.s2),
              Text(
                'مقترح تلقائي',
                style: Tokens.caption.copyWith(
                  color: Tokens.brandDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          Text(suggestion.name, style: Tokens.h3),
          if (subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(subtitle, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
            ),
          if (suggestion.reasons.isNotEmpty) ...[
            const SizedBox(height: Tokens.s2),
            Wrap(
              spacing: Tokens.s2,
              runSpacing: Tokens.s2,
              children: [
                for (final reason in suggestion.reasons)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Tokens.surface,
                      borderRadius: BorderRadius.circular(Tokens.rPill),
                      border: Border.all(color: Tokens.line),
                    ),
                    child: Text(reason, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: Tokens.s3),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: approving ? null : onApprove,
              child: Text(approving ? '...' : 'اعتمد المقترح'),
            ),
          ),
        ],
      ),
    );
  }
}
