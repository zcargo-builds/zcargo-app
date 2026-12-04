import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/state_strip.dart';
import 'admin_status_badge.dart';
import '../cubit/admin_cod_cubit.dart';
import '../model/cod_collection.dart';
import 'admin_format.dart';
import '../../../core/format/refs.dart';
import 'admin_scope.dart';
import 'admin_strings.dart';

/// النقدية: تعرّض COD، النقص، وتسوية التحصيلات إلى محفظة الشاحن.
class AdminMoneyPage extends StatelessWidget {
  const AdminMoneyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminCodCubit>(
      create: (_) => AdminCodCubit(AdminScope.of(context))..load(),
      child: const _MoneyView(),
    );
  }
}

class _MoneyView extends StatelessWidget {
  const _MoneyView();

  static const List<(String, String)> _filters = [
    ('all', AdminStrings.all),
    ('pending', AdminStrings.pending),
    ('collected', AdminStrings.collectedStatus),
    ('short', AdminStrings.shortStatus),
    ('settled', AdminStrings.settled),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<AdminCodCubit, AdminCodState>(
        builder: (context, state) {
          final visible = state.visible;
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<AdminCodCubit>().refresh(),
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
                                '${state.collections.length} ${state.collections.length == 1 ? 'تحصيل' : 'تحصيلات'} · ${state.shortCount} بنقص',
                                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                              ),
                              const SizedBox(height: 2),
                              Text(AdminStrings.money, style: Tokens.display),
                            ],
                          ),
                        ),
                        const SizedBox(height: Tokens.s4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                          child: Container(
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
                                    const ZcIconTile(
                                      icon: Icons.account_balance_wallet_outlined,
                                      tone: IconTone.warning,
                                      size: 34,
                                      iconSize: 17,
                                    ),
                                    const SizedBox(width: Tokens.s2),
                                    Text('تعرّض النقدية', style: Tokens.h3),
                                  ],
                                ),
                                const SizedBox(height: Tokens.s3),
                                ZcStatStrip(
                                  stats: [
                                    ZcStat(
                                      value: AdminFormat.thousands(
                                        state.exposure.owedToShippers,
                                      ),
                                      label: AdminStrings.owedToShippers,
                                    ),
                                    ZcStat(
                                      value: AdminFormat.thousands(
                                        state.exposure.awaitingSettlement,
                                      ),
                                      label: AdminStrings.awaitingSettlement,
                                    ),
                                    ZcStat(
                                      value: AdminFormat.thousands(
                                        state.exposure.driverShortages,
                                      ),
                                      label: AdminStrings.driverShortages,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: Tokens.s3),
                                ZcStateStrip(
                                  title: state.shortCount > 0
                                      ? '${state.shortCount} تحصيل بنقص ${AdminFormat.money(state.totalShortfall)}'
                                      : 'لا يوجد نقص نقدية',
                                  message: state.shortCount > 0
                                      ? 'النقص يبقى على ذمة السائق حتى يورّد الفرق'
                                      : 'كل التحصيلات مطابقة للمبلغ المتوقع',
                                  icon: state.shortCount > 0
                                      ? Icons.report_gmailerrorred_rounded
                                      : Icons.verified_outlined,
                                  tone: state.shortCount > 0 ? IconTone.danger : IconTone.success,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: Tokens.s4),
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                            itemCount: _filters.length,
                            separatorBuilder: (_, _) => const SizedBox(width: Tokens.s2),
                            itemBuilder: (context, i) {
                              final (value, label) = _filters[i];
                              final selected = state.statusFilter == value;
                              return GestureDetector(
                                onTap: () => context.read<AdminCodCubit>().setStatus(value),
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                                  decoration: BoxDecoration(
                                    color: selected ? Tokens.brand : Tokens.surface,
                                    borderRadius: BorderRadius.circular(Tokens.rPill),
                                    border: Border.all(
                                      color: selected ? Tokens.brand : Tokens.line,
                                    ),
                                  ),
                                  child: Text(
                                    label,
                                    style: Tokens.caption.copyWith(
                                      color: selected ? Colors.white : Tokens.ink,
                                      fontWeight:
                                          selected ? FontWeight.w700 : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: Tokens.s3),
                        if (state.loading && state.collections.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: Tokens.s8),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (state.error != null && state.collections.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                            child: ZcStateStrip(
                              title: 'تعذّر تحميل التحصيلات',
                              message: state.error!.message,
                              icon: Icons.cloud_off_rounded,
                              tone: IconTone.danger,
                              actionLabel: AdminStrings.refresh,
                              onAction: () => context.read<AdminCodCubit>().refresh(),
                            ),
                          ),
                        if (!state.loading && state.error == null && visible.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: Tokens.s6),
                            child: EmptyState(
                              icon: Icons.payments_outlined,
                              title: AdminStrings.noCollections,
                              subtitle: 'تظهر التحصيلات بعد أول طلب دفع عند الاستلام',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s6),
                  sliver: SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Tokens.s3),
                    itemBuilder: (context, index) => _CollectionCard(
                      collection: visible[index],
                      busy: state.settlingId == visible[index].id,
                    ),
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

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection, required this.busy});

  final CodCollection collection;
  final bool busy;

  @override
  Widget build(BuildContext context) {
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
                icon: collection.hasShortfall
                    ? Icons.money_off_rounded
                    : Icons.payments_outlined,
                tone: collection.hasShortfall ? IconTone.danger : IconTone.neutral,
                size: 34,
                iconSize: 17,
              ),
              const SizedBox(width: Tokens.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      collection.tripId != null ? shortRef(collection.tripId!) : shortRef(collection.id),
                      textDirection: TextDirection.ltr,
                      style: Tokens.h3,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'الرحلة: ${AdminStatusBadge.label(AppLocalizations.of(context), collection.tripStatus ?? '—')} · ${AdminFormat.time(collection.createdAt)}',
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    ),
                  ],
                ),
              ),
              AdminStatusBadge(status: collection.status),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          ZcStatStrip(
            stats: [
              ZcStat(
                value: AdminFormat.thousands(collection.expectedAmount),
                label: AdminStrings.expected,
              ),
              ZcStat(
                value: collection.collectedAmount == null
                    ? '—'
                    : AdminFormat.thousands(collection.collectedAmount!),
                label: AdminStrings.collected,
              ),
              ZcStat(
                value: collection.netPayable == null
                    ? '—'
                    : AdminFormat.thousands(collection.netPayable!),
                label: AdminStrings.net,
              ),
            ],
          ),
          if (collection.hasShortfall) ...[
            const SizedBox(height: Tokens.s3),
            ZcStateStrip(
              title: '${AdminStrings.shortfall} ${AdminFormat.money(collection.shortfall)}',
              message: 'العمولة ${AdminFormat.thousands(collection.commission ?? 0)} '
                  'ورسوم المناولة ${AdminFormat.thousands(collection.handlingFee ?? 0)}',
              icon: Icons.warning_amber_rounded,
              tone: IconTone.danger,
            ),
          ],
          if (collection.isSettleable) ...[
            const SizedBox(height: Tokens.s3),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: busy ? null : () => _settle(context),
                child: Text(busy ? '...' : AdminStrings.settle),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _settle(BuildContext context) async {
    final cubit = context.read<AdminCodCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Tokens.canvas,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rLg)),
        title: Text(AdminStrings.settle, style: Tokens.h2),
        content: Text(
          '${AdminStrings.settleConfirm}\n'
          'الصافي ${AdminFormat.money(collection.netPayable ?? 0)}',
          style: Tokens.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AdminStrings.cancel, style: Tokens.caption),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AdminStrings.settle),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final error = await cubit.settle(collection);
    messenger.showSnackBar(
      SnackBar(content: Text(error == null ? 'تمت التسوية' : error.message)),
    );
  }
}
