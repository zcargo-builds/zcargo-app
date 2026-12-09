import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';

/// بدء التشغيل بلا إنترنت والجلسة محفوظة.
/// لا نعرض شاشة الدخول: الحساب ما زال مسجّلاً، والمطلوب إعادة المحاولة فقط.
class OfflineStartPage extends StatelessWidget {
  const OfflineStartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Expanded(
              child: EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'لا يوجد اتصال بالإنترنت',
                subtitle: 'حسابك ما زال مسجّلاً على هذا الجهاز. تأكد من الاتصال ثم أعد المحاولة.',
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Tokens.s4),
              child: Column(
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.read<SessionCubit>().bootstrap(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.read<SessionCubit>().signOut(),
                    child: const Text('تسجيل الخروج'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
