import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../l10n/app_localizations.dart';

/// شروط الاستخدام داخل التطبيق (نص ثابت) — سياسة الخصوصية تُفتح من الرابط الخارجي.
class LegalTermsPage extends StatelessWidget {
  const LegalTermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: l10n.settingsTerms, showBack: true, height: 96),
      ),
      body: ListView(
        padding: Tokens.pagePadding,
        children: [
          Text(l10n.legalTermsBody, style: Tokens.body.copyWith(height: 1.55)),
        ],
      ),
    );
  }
}
