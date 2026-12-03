import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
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

class _WalletView extends StatelessWidget {
  const _WalletView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.wallet)),
      body: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          if (state.error != null) {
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
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<WalletCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s2, Tokens.s4, Tokens.s8),
              children: [
                if (wallet != null) _balance(wallet, l10n),
                const SizedBox(height: Tokens.s5),
                SectionHeader(title: l10n.transactions),
                if (state.transactions.isEmpty)
                  EmptyState(icon: Icons.receipt_long_outlined, title: l10n.noTransactions)
                else
                  Container(
                    decoration: BoxDecoration(
                      color: Tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(Tokens.rLg),
                      border: Border.all(color: Tokens.line),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < state.transactions.length; i++) ...[
                          if (i > 0) const Divider(height: 1, indent: Tokens.s4, endIndent: Tokens.s4),
                          _txTile(context, state.transactions[i], wallet),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _balance(Wallet wallet, AppLocalizations l10n) {
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, size: 18, color: Colors.white70),
              const SizedBox(width: Tokens.s2),
              Text(l10n.available, style: Tokens.caption.copyWith(color: Colors.white70)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(Tokens.rPill),
                ),
                child: Text(wallet.currency, style: Tokens.caption.copyWith(color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          MoneyText(
            amount: wallet.available,
            currency: wallet.currency,
            style: Tokens.display.copyWith(color: Colors.white, fontSize: 32),
          ),
          const SizedBox(height: Tokens.s4),
          Row(
            children: [
              Expanded(child: _miniMetric(l10n.held, wallet.held, wallet.currency)),
              Container(width: 1, height: 34, color: Colors.white24),
              const SizedBox(width: Tokens.s3),
              Expanded(child: _miniMetric(l10n.creditLimit, wallet.creditLimit, wallet.currency)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniMetric(String label, double value, String currency) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Tokens.overline.copyWith(color: Colors.white70)),
          const SizedBox(height: 2),
          MoneyText(
            amount: value,
            currency: currency,
            style: Tokens.h3.copyWith(color: Colors.white),
          ),
        ],
      );

  Widget _txTile(BuildContext context, WalletTransaction tx, Wallet? wallet) {
    final positive = tx.amount >= 0;
    return Padding(
      padding: const EdgeInsets.all(Tokens.s3),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: positive ? Tokens.successSoft : Tokens.dangerSoft,
              borderRadius: BorderRadius.circular(Tokens.rMd),
            ),
            child: Icon(
              positive ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 18,
              color: positive ? Tokens.success : Tokens.danger,
            ),
          ),
          const SizedBox(width: Tokens.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.reference ?? tx.kind, style: Tokens.body.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  _date(tx.createdAt),
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
          MoneyText(
            amount: tx.amount,
            currency: wallet?.currency ?? 'EGP',
            showSign: true,
            style: Tokens.h3,
            color: positive ? Tokens.success : Tokens.danger,
          ),
        ],
      ),
    );
  }

  String _date(DateTime? d) {
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}  ${two(d.hour)}:${two(d.minute)}';
  }
}
