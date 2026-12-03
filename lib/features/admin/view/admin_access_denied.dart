import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import 'admin_strings.dart';

/// تُعرض حين لا يكون دور المستخدم أدمن منصة حسب الـAPI.
/// لا يوجد مفتاح محلي يفتح هذا السطح: الدور يأتي من التوكين وحده.
class AdminAccessDenied extends StatelessWidget {
  const AdminAccessDenied({this.roleLabel, super.key});

  final String? roleLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: SafeArea(
        child: EmptyState(
          icon: Icons.lock_outline_rounded,
          title: AdminStrings.accessDenied,
          subtitle: roleLabel == null
              ? AdminStrings.accessDeniedHint
              : 'دور حسابك الحالي: $roleLabel. ${AdminStrings.accessDeniedHint}',
        ),
      ),
    );
  }
}
