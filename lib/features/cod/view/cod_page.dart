import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/cod_cubit.dart';
import '../model/cod.dart';

class CodPage extends StatelessWidget {
  const CodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CodCubit>(
      create: (_) => locator<CodCubit>()..load(),
      child: const _CodView(),
    );
  }
}

class _CodView extends StatelessWidget {
  const _CodView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cod)),
      body: BlocConsumer<CodCubit, CodState>(
        listener: (context, state) {
          final message = state.message;
          if (message != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          if (state.error != null && state.collections.isEmpty) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: l10n.errorGeneric,
              subtitle: state.error!.message,
              actionLabel: l10n.retry,
              onAction: () => context.read<CodCubit>().load(),
            );
          }
          if (state.collections.isEmpty) {
            return EmptyState(icon: Icons.payments_outlined, title: l10n.noCollections);
          }
          final pending = state.collections.where((c) => c.status != 'collected' && c.status != 'settled');
          final total = pending.fold<double>(0, (sum, c) => sum + c.expectedAmount);
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<CodCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s2, Tokens.s4, Tokens.s8),
              children: [
                HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.expectedToCollect, style: Tokens.caption.copyWith(color: Colors.white70)),
                      const SizedBox(height: Tokens.s1),
                      MoneyText(
                        amount: total,
                        color: Colors.white,
                        style: Tokens.display.copyWith(color: Colors.white, fontSize: 30),
                      ),
                      const SizedBox(height: Tokens.s2),
                      Text(
                        '${pending.length} ${l10n.collectionUnit}',
                        style: Tokens.caption.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Tokens.s5),
                for (final c in state.collections) ...[
                  _CodCard(collection: c),
                  const SizedBox(height: Tokens.s3),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CodCard extends StatelessWidget {
  const _CodCard({required this.collection});

  final CodCollection collection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<CodCubit>();
    final shortfall = collection.shortfall;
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
              Expanded(
                child: Text(
                  collection.orderReference ?? collection.id,
                  style: Tokens.h3,
                  textDirection: TextDirection.ltr,
                ),
              ),
              StatusBadge(status: collection.status),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          Row(
            children: [
              Expanded(child: _amount(l10n.expected, collection.expectedAmount, collection.currency)),
              if (collection.collectedAmount != null)
                Expanded(
                  child: _amount(l10n.collected, collection.collectedAmount!, collection.currency,
                      color: Tokens.success),
                ),
            ],
          ),
          if (shortfall != null && shortfall < -0.009) ...[
            const SizedBox(height: Tokens.s3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s2),
              decoration: BoxDecoration(
                color: Tokens.dangerSoft,
                borderRadius: BorderRadius.circular(Tokens.rMd),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 16, color: Tokens.danger),
                  const SizedBox(width: Tokens.s2),
                  Text(
                    '${l10n.shortfall}: ${shortfall.abs().toStringAsFixed(2)} ${collection.currency}',
                    style: Tokens.caption.copyWith(color: Tokens.danger, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Tokens.s4),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showPreview(context, cubit),
                  child: Text(l10n.settlementPreview),
                ),
              ),
              const SizedBox(width: Tokens.s2),
              Expanded(
                child: FilledButton(
                  onPressed: () => _collect(context, cubit),
                  child: Text(l10n.collect),
                ),
              ),
            ],
          ),
          if (collection.status == 'collected') ...[
            const SizedBox(height: Tokens.s2),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => cubit.settle(collection.id),
                icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
                label: Text(l10n.handover),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _amount(String label, double amount, String currency, {Color? color}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Tokens.overline.copyWith(color: Tokens.inkSoft)),
          const SizedBox(height: 2),
          MoneyText(amount: amount, currency: currency, style: Tokens.h3, color: color),
        ],
      );

  Future<void> _showPreview(BuildContext context, CodCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    final preview = await cubit.preview(collection.id);
    if (preview == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.settlementPreview),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(l10n.expected, preview.expectedAmount),
            _row(l10n.commission, preview.commission),
            _row(l10n.handlingFee, preview.handlingFee),
            const Divider(height: 20),
            _row(l10n.netToCompany, preview.netToCompany, bold: true),
            if (preview.holdDays != null) _row(l10n.holdDays, preview.holdDays!.toDouble(), days: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.close)),
        ],
      ),
    );
  }

  Widget _row(String label, double value, {bool bold = false, bool days = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: Tokens.caption.copyWith(color: Tokens.inkSoft))),
            Text(
              days ? '${value.toInt()}' : value.toStringAsFixed(2),
              style: Tokens.body.copyWith(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: bold ? Tokens.brandDeep : Tokens.ink,
              ),
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      );

  Future<void> _collect(BuildContext context, CodCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: collection.expectedAmount.toStringAsFixed(2));
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.collect),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.collected),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.close)),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(double.tryParse(controller.text)),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (amount != null) await cubit.collect(collection.id, amount);
  }
}
