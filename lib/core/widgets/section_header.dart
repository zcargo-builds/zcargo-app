import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.action, this.onAction, super.key});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Tokens.s3),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: Tokens.brand,
              borderRadius: BorderRadius.circular(Tokens.rPill),
            ),
          ),
          const SizedBox(width: Tokens.s2),
          Expanded(child: Text(title, style: Tokens.h2)),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: Tokens.s2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(action!, style: Tokens.caption.copyWith(color: Tokens.brand, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}
