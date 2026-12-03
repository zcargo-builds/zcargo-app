import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/assets/photos.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/wallet_cubit.dart';
import '../model/wallet.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WalletCubit>(
      create: (_) => locator<WalletCubit>()..load(),
      child: const _WalletView(),
    );
  }
}

class _WalletView extends StatefulWidget {
  const _WalletView();

  @override
  State<_WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<_WalletView> {
  static const double _heroHeight = 184;
  static const List<(String, String?)> _filters = [
    ('الكل', null),
    ('إيداع', 'topup'),
    ('خصم', 'charge'),
    ('تحصيل', 'cod_settlement'),
  ];

  String? _kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator(color: Tokens.brand));
          }
          if (state.error != null && state.wallet == null) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: l10n.errorGeneric,
              subtitle: state.error!.message,
              actionLabel: l10n.retry,
              onAction: () => context.read<WalletCubit>().load(),
            );
          }
          if (state.noAccount) {
            return EmptyState(icon: Icons.account_balance_wallet_outlined, title: l10n.noAccount);
          }

          final wallet = state.wallet;
          final visible = _kind == null
              ? state.transactions
              : state.transactions.where((t) => t.kind == _kind).toList(growable: false);

          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<WalletCubit>().load(),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: _heroHeight,
                      child: _Hero(wallet: wallet, l10n: l10n),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          Tokens.s4, _heroHeight - 30, Tokens.s4, Tokens.s8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (wallet != null) _balanceCard(wallet, l10n),
                          const SizedBox(height: Tokens.s5),
                          Row(
                            children: [
                              Text(l10n.transactions, style: Tokens.h3),
                              const Spacer(),
                              Text(
                                '${state.transactions.length}',
                                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                              ),
                            ],
                          ),
                          const SizedBox(height: Tokens.s2),
                          _filtersRow(),
                          const SizedBox(height: Tokens.s3),
                          if (state.transactions.isEmpty)
                            EmptyState(icon: Icons.receipt_long_outlined, title: l10n.noTransactions)
                          else if (visible.isEmpty)
                            const ZcStateStrip(
                              title: 'لا حركة من هذا النوع',
                              message: 'اختر «الكل» لعرض كل حركات الحساب.',
                              icon: Icons.filter_alt_off_outlined,
                              tone: IconTone.neutral,
                            )
                          else
                            _txCard(visible, wallet),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _filtersRow() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: Tokens.s2),
        itemBuilder: (context, i) {
          final (label, kind) = _filters[i];
          final selected = _kind == kind;
          return GestureDetector(
            onTap: () => setState(() => _kind = kind),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? Tokens.ink : Tokens.surface,
                borderRadius: BorderRadius.circular(Tokens.rPill),
                border: Border.all(color: selected ? Tokens.ink : Tokens.line),
              ),
              child: Text(
                label,
                style: Tokens.caption.copyWith(
                  color: selected ? Colors.white : Tokens.inkSoft,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _balanceCard(Wallet wallet, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(Tokens.s5),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rXl),
        border: Border.all(color: Tokens.line),
        boxShadow: Tokens.shadowLifted,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l10n.available, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(Tokens.rPill),
                  border: Border.all(color: Tokens.line),
                ),
                child: Text(
                  wallet.currency,
                  style: Tokens.overline.copyWith(color: Tokens.inkSoft),
                  textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          MoneyText(
            amount: wallet.available,
            currency: '',
            style: Tokens.display.copyWith(fontSize: 30, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: Tokens.s4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s3),
            decoration: BoxDecoration(
              color: Tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(Tokens.rMd),
              border: Border.all(color: Tokens.line),
            ),
            child: Row(
              children: [
                Expanded(child: _metric(l10n.held, wallet.held, wallet.currency)),
                Container(width: 1, height: 30, color: Tokens.line),
                const SizedBox(width: Tokens.s3),
                Expanded(child: _metric(l10n.creditLimit, wallet.creditLimit, wallet.currency)),
              ],
            ),
          ),
          const SizedBox(height: Tokens.s4),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton.icon(
              onPressed: () => _topUp(wallet),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('شحن الرصيد'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, double value, String currency) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Tokens.overline.copyWith(color: Tokens.inkSoft)),
          const SizedBox(height: 2),
          MoneyText(amount: value, currency: currency, style: Tokens.h3),
        ],
      );

  Widget _txCard(List<WalletTransaction> items, Wallet? wallet) {
    return Container(
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: Tokens.s4, endIndent: Tokens.s4),
            _txTile(items[i], wallet),
          ],
        ],
      ),
    );
  }

  Widget _txTile(WalletTransaction tx, Wallet? wallet) {
    final positive = tx.amount >= 0;
    final (icon, tone, label) = switch (tx.kind) {
      'topup' => (Icons.south_west_rounded, IconTone.success, 'إيداع'),
      'cod_settlement' => (Icons.payments_outlined, IconTone.info, 'تحصيل'),
      _ => (Icons.north_east_rounded, IconTone.danger, 'خصم'),
    };
    return Padding(
      padding: const EdgeInsets.all(Tokens.s3),
      child: Row(
        children: [
          ZcIconTile(icon: icon, tone: tone, size: 38, iconSize: 18),
          const SizedBox(width: Tokens.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.reference ?? label,
                  style: Tokens.body.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  ' · ${_date(tx.createdAt)}',
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                ),
              ],
            ),
          ),
          const SizedBox(width: Tokens.s2),
          MoneyText(
            amount: tx.amount,
            currency: wallet?.currency ?? 'EGP',
            showSign: positive,
            style: Tokens.h3,
            color: positive ? Tokens.success : Tokens.danger,
          ),
        ],
      ),
    );
  }

  Future<void> _topUp(Wallet wallet) async {
    final controller = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('شحن الرصيد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المبلغ يُضاف إلى الرصيد المتاح بعد تأكيد التحويل.',
              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
            ),
            const SizedBox(height: Tokens.s3),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(labelText: 'المبلغ', hintText: '0.00'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(double.tryParse(controller.text.trim())),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (amount == null || amount <= 0 || !mounted) return;
    await context.read<WalletCubit>().topUp(amount);
  }

  String _date(DateTime? d) {
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}  ${two(d.hour)}:${two(d.minute)}';
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.wallet, required this.l10n});

  final Wallet? wallet;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          ZcPhotos.routeDawn,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(color: Tokens.darkCanvas),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xB30F1117), Color(0x4D0F1117), Color(0xF20F1117)],
              stops: [0, 0.45, 1],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s4, Tokens.s5, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(l10n.wallet, style: Tokens.h1.copyWith(color: Colors.white)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(Tokens.rPill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.account_balance_outlined, size: 13, color: Colors.white),
                          const SizedBox(width: 5),
                          Text(
                            wallet?.accountName ?? '—',
                            style: Tokens.overline.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Tokens.s1),
                Text(
                  'الرصيد والحركة المالية للحساب',
                  style: Tokens.caption.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
