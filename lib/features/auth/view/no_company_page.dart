import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';

/// حساب مسجّل لكن مش مربوط بشركة: كل مسارات الـAPI بترجع 403 no_company،
/// فبدل لوحة فاضية بأخطاء، بنقول للمستخدم الحقيقة والخطوة اللي بعدها.
class NoCompanyPage extends StatelessWidget {
  const NoCompanyPage({required this.email, required this.onSignOut, super.key});

  final String? email;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mail = email ?? '';
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.s4),
          child: Column(
            children: [
              const Spacer(),
              EmptyState(
                icon: Icons.apartment_outlined,
                title: l10n.noCompanyTitle,
                subtitle: l10n.noCompanyBody,
              ),
              const SizedBox(height: Tokens.s4),
              if (mail.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.signedInAs, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                    const SizedBox(width: Tokens.s1),
                    // الإيميل لاتيني: اتجاهه LTR جوّه سطر عربي.
                    Flexible(
                      child: Text(
                        mail,
                        textDirection: TextDirection.ltr,
                        overflow: TextOverflow.ellipsis,
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: Tokens.s2),
              Text(
                l10n.noCompanyHint,
                textAlign: TextAlign.center,
                style: Tokens.caption.copyWith(color: Tokens.inkFaint),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onSignOut,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(l10n.logout),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
