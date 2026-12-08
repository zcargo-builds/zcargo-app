import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'session_cubit.dart';

/// خروج بعد تأكيد.
///
/// زر الخروج في صفحة الحساب وفي الإعدادات كان بيقفل الجلسة من أول ضغطة،
/// وأي لمسة بالغلط على الموبايل كانت هتطلع العميل بره التطبيق.
Future<void> confirmSignOut(BuildContext context, {required String actionLabel}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('تسجيل الخروج؟'),
      content: const Text('هتحتاج تسجل دخول تاني عشان تشوف شحناتك ومحفظتك.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.of(c).pop(true), child: Text(actionLabel)),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  context.read<SessionCubit>().signOut();
}
