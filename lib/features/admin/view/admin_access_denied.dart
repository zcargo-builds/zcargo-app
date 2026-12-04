import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';

/// تُعرض حين لا يكون دور المستخدم أدمن منصة حسب الـAPI.
/// لا يوجد مفتاح محلي يفتح هذا السطح: الدور يأتي من التوكين وحده.
class AdminAccessDenied extends StatelessWidget {
  const AdminAccessDenied({this.roleLabel, super.key});

  final String? roleLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: SafeArea(
        child: EmptyState(
          icon: Icons.lock_outline_rounded,
          title: l10n.adminAccessDenied,
          subtitle: roleLabel == null
              ? l10n.adminAccessDeniedHint
              : 'دور حسابك الحالي: $roleLabel. ${l10n.adminAccessDeniedHint}',
        ),
      ),
    );
  }
}
