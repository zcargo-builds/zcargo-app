import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';

/// المحفظة: مش مفعّلة بعد. بنقولها صريحة بدل ما نعرض رصيد أو حركات مش حقيقية.
/// الصفحة القديمة (رصيد + حركات من الخادم) محفوظة في تاريخ الريبو وترجع لما
/// المحفظة تتفتح فعليًا.
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BrandScaffold(
      title: 'المحفظة',
      subtitle: 'قريبًا',
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.s4),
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
                child: const Icon(Icons.account_balance_wallet_outlined, color: Tokens.brand, size: 34),
              ),
              const SizedBox(height: Tokens.s4),
              Text('المحفظة قريبًا', style: Tokens.h2),
              const SizedBox(height: Tokens.s2),
              Text(
                'بنشتغل عليها. لما تتفتح هتلاقي هنا رصيدك وكل حركة عليه، وتقدر تدفع منها.',
                textAlign: TextAlign.center,
                style: Tokens.body.copyWith(color: Tokens.inkSoft),
              ),
              const SizedBox(height: Tokens.s3),
              Text(
                'لو عندك مبلغ مستحق أو استفسار عن حسابك، كلّم الدعم من تبويب الدعم.',
                textAlign: TextAlign.center,
                style: Tokens.caption.copyWith(color: Tokens.inkFaint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
