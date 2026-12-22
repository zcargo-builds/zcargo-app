import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../navigation/app_navigator.dart';
import '../theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'session_cubit.dart';

/// خروج بعد تأكيد.
///
/// زر الخروج في صفحة الحساب وفي الإعدادات كان بيقفل الجلسة من أول ضغطة،
/// وأي لمسة بالغلط على الموبايل كانت هتطلع العميل بره التطبيق.
///
/// بعد تأكيد الخروج لازم نرجّع الملاح للجذر: الإعدادات وصفحات تانية
/// بتتفتح فوق بوابة الجلسة، فلو فضلت في الـstack المستخدم يفضل شايفها
/// فوق شاشة الدخول وكأن زر الخروج «مش شغال».
Future<void> confirmSignOut(BuildContext context, {required String actionLabel}) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.signOutTitle),
      content: Text(l10n.signOutBody),
      actionsOverflowButtonSpacing: Tokens.s2,
      actions: [
        // عمود صريح عشان الزرين يفضلوا بعرض كامل وقابلين للضغط
        // (OverflowBar الأفقي مع width: infinity كان بيكسر التخطيط على الشاشات العريضة).
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.of(c).pop(false),
              style: OutlinedButton.styleFrom(
                foregroundColor: Tokens.ink,
                side: const BorderSide(color: Tokens.line),
                padding: const EdgeInsets.symmetric(vertical: Tokens.s3),
              ),
              child: Text(l10n.cancel),
            ),
            const SizedBox(height: Tokens.s2),
            FilledButton(
              onPressed: () => Navigator.of(c).pop(true),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: Tokens.s3),
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  await context.read<SessionCubit>().signOut();
  AppNavigator.key.currentState?.popUntil((route) => route.isFirst);
}
