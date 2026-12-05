import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// شريط تبويبات العميل: كحلي غامق، والتبويب المختار في كبسولة برتقالية.
class ClientTabBar extends StatelessWidget {
  const ClientTabBar({
    required this.index,
    required this.onSelected,
    required this.items,
    super.key,
  });

  final int index;
  final ValueChanged<int> onSelected;
  final List<({IconData icon, IconData activeIcon, String label})> items;

  static const Color navy = Color(0xFF0E1B2C);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: navy,
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    label: items[i].label,
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () {
                        if (i != index) HapticFeedback.selectionClick();
                        onSelected(i);
                      },
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.symmetric(
                            horizontal: i == index ? Tokens.s4 : Tokens.s3,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: i == index
                                ? const LinearGradient(
                                    colors: [Tokens.brand, Tokens.brandDeep],
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: i == index
                                ? [
                                    BoxShadow(
                                      color: Tokens.brand.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                i == index
                                    ? items[i].activeIcon
                                    : items[i].icon,
                                size: 20,
                                color: i == index
                                    ? Colors.white
                                    : const Color(0xFF9FB0C6),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                items[i].label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: i == index
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: i == index
                                      ? Colors.white
                                      : const Color(0xFF9FB0C6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
