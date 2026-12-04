import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../../client/view/partner_documents_page.dart';

/// حساب الشريك قبل قرار الأدمن: مفيش وصول للتطبيق، ومفيش رفض صامت.
class PendingReviewPage extends StatelessWidget {
  const PendingReviewPage({super.key, this.email});

  final String? email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Tokens.s8),
              const ZcIconTile(icon: Icons.hourglass_top_outlined, tone: IconTone.neutral),
              const SizedBox(height: Tokens.s4),
              Text('طلبك في المراجعة', style: Tokens.h1),
              const SizedBox(height: Tokens.s2),
              Text(
                'استلمنا طلب الشراكة${email == null ? '' : ' لحساب $email'}. فريق التشغيل بيراجع البيانات ورخصة القيادة، وبيوصلك القرار هنا. مفيش وصول لشاشات السواق قبل الموافقة.',
                style: Tokens.body.copyWith(color: Tokens.inkSoft, height: 1.6),
              ),
              const SizedBox(height: Tokens.s5),
              const ZcStateStrip(
                title: 'الحالة',
                message: 'قيد المراجعة',
                icon: Icons.hourglass_top_outlined,
                tone: IconTone.neutral,
              ),
              const Spacer(),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PartnerDocumentsPage()),
                  ),
                  icon: const Icon(Icons.upload_file_outlined, size: 20),
                  label: const Text('ارفع وثائق الطلب'),
                ),
              ),
              const SizedBox(height: Tokens.s2),
              OutlinedButton(
                onPressed: () => context.read<SessionCubit>().recheckRegistration(),
                child: const Text('تحديث الحالة'),
              ),
              const SizedBox(height: Tokens.s2),
              TextButton(
                onPressed: () => context.read<SessionCubit>().signOut(),
                child: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
