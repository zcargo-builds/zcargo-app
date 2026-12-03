import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/widgets/async_view.dart';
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
          return AsyncView(
            loading: state.loading,
            error: state.error,
            onRetry: () => context.read<WalletCubit>().load(),
            child: state.noAccount
                ? Center(child: Text(l10n.noAccount))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (state.wallet != null) _summary(context, state.wallet!, l10n),
                      const SizedBox(height: 16),
                      Text(l10n.transactions, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (state.transactions.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text(l10n.noTransactions)),
                        )
                      else
                        ...state.transactions.map((t) => _txTile(context, t, state.wallet)),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _summary(BuildContext context, Wallet wallet, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.available, style: Theme.of(context).textTheme.labelLarge),
            Text(
              '${wallet.available.toStringAsFixed(2)} ${wallet.currency}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: scheme.primary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _metric(l10n.held, '${wallet.held.toStringAsFixed(2)} ${wallet.currency}')),
                Expanded(
                  child: _metric(l10n.creditLimit,
                      '${wallet.creditLimit.toStringAsFixed(2)} ${wallet.currency}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      );

  Widget _txTile(BuildContext context, WalletTransaction tx, Wallet? wallet) {
    final positive = tx.amount >= 0;
    return ListTile(
      dense: true,
      leading: Icon(
        positive ? Icons.arrow_downward : Icons.arrow_upward,
        color: positive ? Colors.green : Theme.of(context).colorScheme.error,
      ),
      title: Text(tx.reference ?? tx.kind),
      subtitle: Text(_date(tx.createdAt), textDirection: TextDirection.ltr),
      trailing: Text(
        '${tx.amount.toStringAsFixed(2)} ${wallet?.currency ?? 'EGP'}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  String _date(DateTime? d) {
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }
}
