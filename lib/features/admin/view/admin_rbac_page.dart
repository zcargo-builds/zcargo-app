import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../cubit/admin_rbac_cubit.dart';
import '../data/admin_repository.dart';
import '../model/rbac.dart';
import 'admin_reason_dialog.dart';
import 'admin_scope.dart';

/// الأدوار والصلاحيات: كل شخص، وأدواره، ومنح أو سحب دور بسبب مكتوب.
class AdminRbacPage extends StatelessWidget {
  const AdminRbacPage({this.repository, super.key});

  /// يُمرَّر من الشاشة الأم لأن الشاشة تُفتح كمسار جديد فوق الـNavigator،
  /// والمسار الجديد مش جوه AdminScope.
  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminRbacCubit>(
      create: (_) => AdminRbacCubit(repository ?? AdminScope.of(context))..load(),
      child: const _RbacView(),
    );
  }
}

class _RbacView extends StatelessWidget {
  const _RbacView();

  Future<void> _openPerson(BuildContext context, RbacProfile profile) async {
    final cubit = context.read<AdminRbacCubit>();
    await cubit.select(profile);
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.rXl)),
      ),
      builder: (_) => BlocProvider<AdminRbacCubit>.value(
        value: cubit,
        child: _PersonSheet(profile: profile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: 'الأدوار والصلاحيات', showBack: true, height: 96),
      ),
      body: BlocBuilder<AdminRbacCubit, AdminRbacState>(
        builder: (context, state) {
          if (state.loading && state.profiles.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && state.profiles.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(Tokens.s4),
              child: ZcStateStrip(
                title: 'تعذر تحميل الصلاحيات',
                message: 'الخادم رفض الطلب (${state.error!.code}). الشاشة تحتاج صلاحية إدارة الصلاحيات.',
                icon: Icons.lock_outline,
                tone: IconTone.danger,
              ),
            );
          }
          if (state.profiles.isEmpty) {
            return const EmptyState(
              icon: Icons.shield_outlined,
              title: 'مفيش أشخاص',
              subtitle: 'أضف مستخدمين للشركة الأول عشان تمنحهم أدواراً',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s6),
            itemCount: state.profiles.length,
            separatorBuilder: (_, __) => const SizedBox(height: Tokens.s2),
            itemBuilder: (context, index) {
              final profile = state.profiles[index];
              return GestureDetector(
                onTap: () => _openPerson(context, profile),
                child: Container(
                  padding: Tokens.cardPadding,
                  decoration: BoxDecoration(
                    color: Tokens.surface,
                    borderRadius: BorderRadius.circular(Tokens.rLg),
                    border: Border.all(color: Tokens.line),
                  ),
                  child: Row(
                    children: [
                      const ZcIconTile(icon: Icons.person_outline, tone: IconTone.neutral),
                      const SizedBox(width: Tokens.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profile.label, style: Tokens.h3, overflow: TextOverflow.ellipsis),
                            Text(
                              [profile.roleLabelAr, if (profile.companyName != null) profile.companyName!].join(' · '),
                              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_left, color: Tokens.inkFaint),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _PersonSheet extends StatelessWidget {
  const _PersonSheet({required this.profile});

  final RbacProfile profile;

  Future<void> _grant(BuildContext context) async {
    final cubit = context.read<AdminRbacCubit>();
    final state = cubit.state;
    final available = state.roles
        .where((r) => !state.activeGrants.any((g) => g.roleCode == r.code))
        .toList(growable: false);
    if (available.isEmpty) return;
    final picked = await showModalBottomSheet<RbacRole>(
      context: context,
      backgroundColor: Tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.rXl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: Tokens.s3),
            Text('اختار الدور', style: Tokens.h2),
            const SizedBox(height: Tokens.s2),
            for (final role in available)
              ListTile(
                title: Text(role.label, style: Tokens.body),
                subtitle: role.scope == null ? null : Text(role.scope!, style: Tokens.caption),
                onTap: () => Navigator.of(sheetContext).pop(role),
              ),
            const SizedBox(height: Tokens.s3),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    final reason = await askAdminReason(
      context,
      title: 'منح دور «${picked.label}»',
      actionLabel: 'منح الدور',
    );
    if (reason == null) return;
    final error = await cubit.grant(picked.code, reason);
    if (!context.mounted) return;
    _report(context, error, 'تم منح الدور');
  }

  Future<void> _revoke(BuildContext context, RbacGrant grant) async {
    final cubit = context.read<AdminRbacCubit>();
    final reason = await askAdminReason(
      context,
      title: 'سحب دور «${cubit.state.roleLabel(grant.roleCode)}»',
      actionLabel: 'سحب الدور',
    );
    if (reason == null) return;
    final error = await cubit.revoke(grant, reason);
    if (!context.mounted) return;
    _report(context, error, 'تم سحب الدور');
  }

  void _report(BuildContext context, Object? error, String ok) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error == null ? ok : 'تعذر تنفيذ الطلب (${(error as dynamic).code})'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s4),
        child: BlocBuilder<AdminRbacCubit, AdminRbacState>(
          builder: (context, state) {
            final grants = state.activeGrants;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.label, style: Tokens.h2),
                Text(
                  [profile.roleLabelAr, if (profile.companyName != null) profile.companyName!].join(' · '),
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                ),
                const SizedBox(height: Tokens.s3),
                if (state.loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: Tokens.s3),
                    child: LinearProgressIndicator(minHeight: 3),
                  )
                else if (grants.isEmpty)
                  Text('مفيش أدوار ممنوحة غير الدور الأساسي', style: Tokens.body.copyWith(color: Tokens.inkSoft))
                else
                  for (final grant in grants)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Tokens.s2),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_outlined, size: 18, color: Tokens.success),
                          const SizedBox(width: Tokens.s2),
                          Expanded(child: Text(state.roleLabel(grant.roleCode), style: Tokens.body)),
                          TextButton(
                            onPressed: () => _revoke(context, grant),
                            child: const Text('سحب'),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: Tokens.s3),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _grant(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('منح دور'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
