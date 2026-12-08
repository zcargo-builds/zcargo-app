import 'package:flutter/material.dart';

import '../format/money.dart';
import '../theme/tokens.dart';

/// مبلغ مالي بأرقام LTR داخل واجهة RTL، مع رمز العملة.
class MoneyText extends StatelessWidget {
  const MoneyText({
    required this.amount,
    this.currency = 'EGP',
    this.style,
    this.color,
    this.showSign = false,
    super.key,
  });

  final double amount;
  final String currency;
  final TextStyle? style;
  final Color? color;
  final bool showSign;

  @override
  Widget build(BuildContext context) {
    final sign = showSign && amount > 0 ? '+' : '';
    final text = '$sign${moneyLabel(amount, currency: currency)}';
    return Text(
      text,
      textDirection: TextDirection.ltr,
      style: (style ?? Tokens.h3).copyWith(color: color ?? (style?.color ?? Tokens.ink)),
    );
  }
}
