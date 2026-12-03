import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// شريحة اختيار واحدة.
class ZcChipItem {
  const ZcChipItem({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;
}

/// صف شرائح أفقي (تصفية/تبديل). الشريحة المختارة بلون العلامة، والباقي بحدود رقيقة.
class ZcChipRow extends StatelessWidget {
  const ZcChipRow({required this.chips, this.padding, super.key});

  final List<ZcChipItem> chips;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: Tokens.s4),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: Tokens.s2),
        itemBuilder: (context, i) {
          final chip = chips[i];
          return GestureDetector(
            onTap: chip.onTap,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
              decoration: BoxDecoration(
                color: chip.selected ? Tokens.brand : Tokens.surface,
                borderRadius: BorderRadius.circular(Tokens.rPill),
                border: Border.all(
                  color: chip.selected ? Tokens.brand : Tokens.line,
                ),
              ),
              child: Text(
                chip.label,
                style: Tokens.caption.copyWith(
                  color: chip.selected ? Colors.white : Tokens.ink,
                  fontWeight: chip.selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
