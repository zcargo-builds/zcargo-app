import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/l10n/status_labels.dart';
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
          return AsyncView(
            loading: state.loading,
            error: state.error,
            onRetry: () => context.read<CodCubit>().load(),
            child: state.collections.isEmpty
                ? Center(child: Text(l10n.noCollections))
                : RefreshIndicator(
                    onRefresh: () => context.read<CodCubit>().load(),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: state.collections.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => _CodCard(collection: state.collections[i]),
                    ),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(collection.orderReference ?? collection.id)),
                Chip(label: Text(statusLabelAr(collection.status))),
              ],
            ),
            const SizedBox(height: 6),
            Text('${l10n.expected}: ${collection.expectedAmount.toStringAsFixed(2)} ${collection.currency}'),
            if (collection.collectedAmount != null)
              Text('${l10n.collected}: ${collection.collectedAmount!.toStringAsFixed(2)} ${collection.currency}'),
            if (shortfall != null && shortfall < -0.009)
              Text('${l10n.shortfall}: ${shortfall.abs().toStringAsFixed(2)} ${collection.currency}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () async {
                    final preview = await cubit.preview(collection.id);
                    if (preview == null || !context.mounted) return;
                    await showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(l10n.settlementPreview),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${l10n.expected}: ${preview.expectedAmount.toStringAsFixed(2)}'),
                            Text('${l10n.commission}: ${preview.commission.toStringAsFixed(2)}'),
                            Text('${l10n.handlingFee}: ${preview.handlingFee.toStringAsFixed(2)}'),
                            Text('${l10n.netToCompany}: ${preview.netToCompany.toStringAsFixed(2)}'),
                            if (preview.holdDays != null) Text('${l10n.holdDays}: ${preview.holdDays}'),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(l10n.close),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(l10n.settlementPreview),
                ),
                FilledButton(
                  onPressed: () => _collect(context, cubit),
                  child: Text(l10n.collect),
                ),
                if (collection.status == 'collected')
                  OutlinedButton(
                    onPressed: () => cubit.settle(collection.id),
                    child: Text(l10n.handover),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _collect(BuildContext context, CodCubit cubit) async {
    final controller = TextEditingController(text: collection.expectedAmount.toStringAsFixed(2));
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تأكيد التحصيل'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'المبلغ المحصّل'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(double.tryParse(controller.text)),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (amount != null) await cubit.collect(collection.id, amount);
  }
}
