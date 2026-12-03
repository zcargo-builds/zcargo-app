import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Tokens.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Tokens.brandSoft,
                borderRadius: BorderRadius.circular(Tokens.rXl),
              ),
              child: Icon(icon, color: Tokens.brand, size: 32),
            ),
            const SizedBox(height: Tokens.s4),
            Text(title, textAlign: TextAlign.center, style: Tokens.h3),
            if (subtitle != null) ...[
              const SizedBox(height: Tokens.s2),
              Text(subtitle!, textAlign: TextAlign.center, style: Tokens.body.copyWith(color: Tokens.inkSoft)),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: Tokens.s5),
              SizedBox(
                width: 200,
                child: FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
