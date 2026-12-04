import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/state_strip.dart';
import '../cubit/admin_accounts_cubit.dart';
import '../model/admin_account.dart';
import 'admin_format.dart';
import 'admin_reason_dialog.dart';
import 'admin_scope.dart';
import '../../../l10n/app_localizations.dart';

/// العملاء: حدود الائتمان، المستحقات، والتجاوزات — مع تعليق/تفعيل بسبب مسجَّل.
class AdminCustomersPage extends StatelessWidget {
  const AdminCustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminAccountsCubit>(
      create: (_) => AdminAccountsCubit(AdminScope.of(context))..load(),
      child: const _CustomersView(),
    );
  }
}

class _CustomersView extends StatelessWidget {
  const _CustomersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<AdminAccountsCubit, AdminAccountsState>(
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<AdminAccountsCubit>().refresh(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${state.accounts.length} حساب',
                                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                              ),
                              const SizedBox(height: 2),
                              Text(l10n.adminCustomers, style: Tokens.display),
                            ],
                          ),
                        ),
                        const SizedBox(height: Tokens.s4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Tokens.s4,
                              vertical: Tokens.s3,
                            ),
                            decoration: BoxDecoration(
                              color: Tokens.surfaceMuted,
                              borderRadius: BorderRadius.circular(Tokens.rMd),
                              border: Border.all(color: Tokens.line),
                            ),
                            child: ZcStatStrip(
                              stats: [
                                ZcStat(
                                  value: AdminFormat.thousands(state.totalReceivable),
                                  label: l10n.adminTotalReceivable,
                                ),
                                ZcStat(
                                  value: '${state.overLimitCount}',
                                  label: l10n.adminOverLimit,
                                ),
                                ZcStat(
                                  value: '${state.accounts.length}',
                                  label: 'حساب',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: Tokens.s3),
                        if (state.loading && state.accounts.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: Tokens.s8),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (state.error != null && state.accounts.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                            child: ZcStateStrip(
                              title: 'تعذّر تحميل الحسابات',
                              message: state.error!.message,
                              icon: Icons.cloud_off_rounded,
                              tone: IconTone.danger,
                              actionLabel: l10n.adminRefresh,
                              onAction: () => context.read<AdminAccountsCubit>().refresh(),
                            ),
                          ),
                        if (!state.loading && state.error == null && state.accounts.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: Tokens.s6),
                            child: EmptyState(
                              icon: Icons.business_outlined,
                              title: l10n.adminNoCustomers,
                              subtitle: 'تظهر الحسابات بعد فتح حساب لشركة أو عميل',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s6),
                  sliver: SliverList.separated(
                    itemCount: state.accounts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Tokens.s3),
                    itemBuilder: (context, index) =>
                        _AccountCard(account: state.accounts[index]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account});

  final AdminAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final usage = account.creditUsage;
    final active = account.isActive;
    return Container(
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ZcIconTile(
                icon: account.ownerType == 'client'
                    ? Icons.person_outline
                    : Icons.business_outlined,
                tone: account.overLimit ? IconTone.danger : IconTone.success,
                size: 38,
                iconSize: 18,
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.name, style: Tokens.h3),
                    const SizedBox(height: 2),
                    Text(
                      '${_ownerLabel(l10n, account.ownerType)}'
                      '${account.code == null ? '' : ' · ${account.code}'}'
                      ' · ${active ? 'نشط' : 'موقوف'}',
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          ZcStatStrip(
            stats: [
              ZcStat(
                value: AdminFormat.thousands(account.receivable ?? 0),
                label: l10n.adminReceivable,
              ),
              ZcStat(
                value: account.creditLimit == null
                    ? '—'
                    : AdminFormat.thousands(account.creditLimit!),
                label: l10n.adminCreditLimit,
              ),
              ZcStat(
                value: usage == null ? '—' : AdminFormat.percent(usage * 100),
                label: 'الاستخدام',
              ),
            ],
          ),
          if (usage != null) ...[
            const SizedBox(height: Tokens.s3),
            ClipRRect(
              borderRadius: BorderRadius.circular(Tokens.rPill),
              child: LinearProgressIndicator(
                value: usage,
                minHeight: 6,
                backgroundColor: Tokens.line,
                valueColor: AlwaysStoppedAnimation<Color>(
                  account.overLimit ? Tokens.danger : Tokens.brand,
                ),
              ),
            ),
          ],
          if (account.overLimit) ...[
            const SizedBox(height: Tokens.s3),
            ZcStateStrip(
              title: l10n.adminOverLimit,
              message: 'المستحق تجاوز حد الائتمان المتفق عليه — أوقف الطلبات الجديدة أو ارفع الحد',
              icon: Icons.warning_amber_rounded,
              tone: IconTone.danger,
            ),
          ],
          const SizedBox(height: Tokens.s3),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton(
              onPressed: () => _changeStatus(context),
              child: Text(active ? l10n.adminSuspend : l10n.adminActivate),
            ),
          ),
        ],
      ),
    );
  }

  String _ownerLabel(AppLocalizations l10n, String type) => switch (type) {
        'client' => l10n.adminOwnerClient,
        'driver' => l10n.adminOwnerDriver,
        'platform' => l10n.adminOwnerPlatform,
        _ => l10n.adminOwnerCompany,
      };

  Future<void> _changeStatus(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AdminAccountsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final next = account.isActive ? 'suspended' : 'active';
    final reason = await askAdminReason(
      context,
      title: '${account.isActive ? l10n.adminSuspend : l10n.adminActivate} ${account.name}',
      actionLabel: account.isActive ? l10n.adminSuspend : l10n.adminActivate,
    );
    if (reason == null) return;
    final error = await cubit.setStatus(account, next, reason);
    messenger.showSnackBar(
      SnackBar(content: Text(error == null ? 'تم تحديث حالة الحساب' : error.message)),
    );
  }
}
