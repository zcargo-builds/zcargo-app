import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/assets/photos.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/format/refs.dart';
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

class _CodView extends StatefulWidget {
  const _CodView();

  @override
  State<_CodView> createState() => _CodViewState();
}

class _CodViewState extends State<_CodView> {
  static const double _heroHeight = 184;
  static const List<(String, String?)> _filters = [
    ('الكل', null),
    ('معلّق', 'pending'),
    ('محصّل', 'collected'),
    ('مسوّى', 'settled'),
  ];

  String? _status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocConsumer<CodCubit, CodState>(
        listener: (context, state) {
          final message = state.message;
          if (message != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator(color: Tokens.brand));
          }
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

          final pending = state.collections
              .where((c) => c.status != 'collected' && c.status != 'settled')
              .toList(growable: false);
          final pendingTotal = pending.fold<double>(0, (sum, c) => sum + c.expectedAmount);
          final collectedTotal = state.collections.fold<double>(
            0,
            (sum, c) => sum + (c.collectedAmount ?? 0),
          );
          final visible = _status == null
              ? state.collections
              : state.collections.where((c) => c.status == _status).toList(growable: false);

          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<CodCubit>().load(),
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
                      child: _Hero(l10n: l10n, pendingCount: pending.length),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          Tokens.s4, _heroHeight - 30, Tokens.s4, Tokens.s8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _summaryCard(
                            l10n: l10n,
                            expected: pendingTotal,
                            collected: collectedTotal,
                            currency: state.collections.first.currency,
                            pendingCount: pending.length,
                          ),
                          const SizedBox(height: Tokens.s5),
                          Row(
                            children: [
                              const Text('التحصيلات', style: Tokens.h3),
                              const Spacer(),
                              Text(
                                l10n.collectionsCount(state.collections.length),
                                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                              ),
                            ],
                          ),
                          const SizedBox(height: Tokens.s2),
                          _filtersRow(),
                          const SizedBox(height: Tokens.s3),
                          if (visible.isEmpty)
                            const ZcStateStrip(
                              title: 'لا تحصيل بهذه الحالة',
                              message: 'اختر «الكل» لعرض كل التحصيلات.',
                              icon: Icons.filter_alt_off_outlined,
                              tone: IconTone.neutral,
                            )
                          else
                            for (final c in visible) ...[
                              _CodCard(collection: c),
                              const SizedBox(height: Tokens.s3),
                            ],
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
          final (label, status) = _filters[i];
          final selected = _status == status;
          return GestureDetector(
            onTap: () => setState(() => _status = status),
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

  Widget _summaryCard({
    required AppLocalizations l10n,
    required double expected,
    required double collected,
    required String currency,
    required int pendingCount,
  }) {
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
              Text(l10n.expectedToCollect, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(Tokens.rPill),
                  border: Border.all(color: Tokens.line),
                ),
                child: Text(
                  currency,
                  style: Tokens.overline.copyWith(color: Tokens.inkSoft),
                  textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          MoneyText(
            amount: expected,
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l10n.collectionUnit} معلّقة',
                          style: Tokens.overline.copyWith(color: Tokens.inkSoft)),
                      const SizedBox(height: 2),
                      Text('$pendingCount', style: Tokens.h3),
                    ],
                  ),
                ),
                Container(width: 1, height: 30, color: Tokens.line),
                const SizedBox(width: Tokens.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.collected, style: Tokens.overline.copyWith(color: Tokens.inkSoft)),
                      const SizedBox(height: 2),
                      MoneyText(amount: collected, currency: currency, style: Tokens.h3),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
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
    final settled = collection.status == 'settled';
    final collected = collection.status == 'collected';

    return Container(
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surface,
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
                  collection.orderReference ?? shortRef(collection.id),
                  style: Tokens.h3,
                  textDirection: TextDirection.ltr,
                ),
              ),
              StatusBadge(status: collection.status),
            ],
          ),
          const SizedBox(height: Tokens.s1),
          Text(
            [
              if (collection.tripId != null) 'رحلة ${shortRef(collection.tripId!)}',
              if (collection.holdUntil != null) 'حتى ${_date(collection.holdUntil!)}',
            ].join(' · '),
            style: Tokens.caption.copyWith(color: Tokens.inkSoft),
          ),
          const SizedBox(height: Tokens.s3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s3),
            decoration: BoxDecoration(
              color: Tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(Tokens.rMd),
              border: Border.all(color: Tokens.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _amount(l10n.expected, collection.expectedAmount, collection.currency),
                ),
                Container(width: 1, height: 30, color: Tokens.line),
                const SizedBox(width: Tokens.s3),
                Expanded(
                  child: _amount(
                    l10n.collected,
                    collection.collectedAmount ?? 0,
                    collection.currency,
                    color: collection.collectedAmount == null ? Tokens.inkFaint : Tokens.success,
                  ),
                ),
              ],
            ),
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
              if (!settled)
                Expanded(
                  child: FilledButton(
                    onPressed: collected
                        ? () => cubit.settle(collection.id)
                        : () => _collect(context, cubit),
                    child: Text(collected ? l10n.handover : l10n.collect),
                  ),
                ),
            ],
          ),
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

  static String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  Future<void> _showPreview(BuildContext context, CodCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    final preview = await cubit.preview(collection.id);
    if (preview == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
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
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.collect),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.collected),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(double.tryParse(controller.text)),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (amount != null) await cubit.collect(collection.id, amount);
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.l10n, required this.pendingCount});

  final AppLocalizations l10n;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          ZcPhotos.truckTrailer,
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
                    Text(l10n.cod, style: Tokens.h1.copyWith(color: Colors.white)),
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
                          const Icon(Icons.payments_outlined, size: 13, color: Colors.white),
                          const SizedBox(width: 5),
                          Text(
                            '$pendingCount ${l10n.collectionUnit}',
                            style: Tokens.overline.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Tokens.s1),
                Text(
                  'تحصيل الدفع عند التسليم وتسويته',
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
