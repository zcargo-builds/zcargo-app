import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../model/order.dart';
import '../model/shipment_box.dart';

String _kg(double? v) {
  if (v == null) return '—';
  return '${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 1)} كجم';
}

/// الأوزان التلاتة جنب بعض: الفعلي، الحجمي، والمحتسب — وبنقول مين اللي اتغلب.
class WeightFigures extends StatelessWidget {
  const WeightFigures({
    required this.actualKg,
    required this.volumetricKg,
    required this.chargeableKg,
    this.basis,
    this.divisor,
    super.key,
  });

  final double? actualKg;
  final double? volumetricKg;
  final double? chargeableKg;

  /// 'actual' أو 'volumetric' أو null لو مش معروف.
  final String? basis;
  final int? divisor;

  @override
  Widget build(BuildContext context) {
    final charged = basis == 'volumetric'
        ? volumetricKg
        : basis == 'actual'
            ? actualKg
            : chargeableKg;
    return Column(
      children: [
        _Line(
          label: 'الوزن الفعلي (من وزن الكراتين)',
          value: _kg(actualKg),
          winning: basis == 'actual',
        ),
        _Line(
          label: divisor == null ? 'الوزن الحجمي' : 'الوزن الحجمي (÷ $divisor)',
          value: _kg(volumetricKg),
          winning: basis == 'volumetric',
        ),
        const Divider(height: 20),
        _Line(
          label: 'الوزن المحتسب',
          value: _kg(charged ?? chargeableKg),
          strong: true,
          highlighted: true,
        ),
        const SizedBox(height: Tokens.s2),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'الوزن المحتسب هو الأكبر بين الفعلي والحجمي، والسعر بيتحسب عليه.',
            style: Tokens.caption,
          ),
        ),
      ],
    );
  }
}

/// كارت بيانات الشحنة في صفحة الطلب: عدد الكراتين وأبعادها والوزن اللي اتحاسب عليه.
class ShipmentDataCard extends StatelessWidget {
  const ShipmentDataCard({required this.order, super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final content = ShipmentDataContent(order: order);
    if (!content.hasData) return const SizedBox.shrink();
    return Container(
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: content,
    );
  }
}

/// نفس محتوى الكارت من غير الإطار، عشان يتحط جوه كارت بيانات الشحنة الموجود.
class ShipmentDataContent extends StatelessWidget {
  const ShipmentDataContent({required this.order, super.key});

  final Order order;

  bool get hasData =>
      order.boxes.isNotEmpty ||
      order.actualWeightKg != null ||
      order.volumetricWeightKg != null ||
      order.chargeableWeightKg != null;

  @override
  Widget build(BuildContext context) {
    final boxes = order.boxes;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (boxes.isNotEmpty) ...[
            Row(
              children: [
                const Icon(Icons.inventory_2_outlined, size: 20, color: Tokens.inkSoft),
                const SizedBox(width: Tokens.s2),
                Text('عدد الكراتين', style: Tokens.body.copyWith(color: Tokens.inkSoft)),
                const Spacer(),
                Text('${order.boxCount}', style: Tokens.h3),
              ],
            ),
            const Divider(height: 20),
            for (final box in boxes) ...[
              _BoxLine(box: box),
              if (box != boxes.last) const Divider(height: 16),
            ],
            const Divider(height: 20),
          ],
          WeightFigures(
            actualKg: order.actualWeightKg,
            volumetricKg: order.volumetricWeightKg,
            chargeableKg: order.chargeableWeightKg,
            basis: order.chargeableBasis,
          ),
        ],
    );
  }
}

class _BoxLine extends StatelessWidget {
  const _BoxLine({required this.box});

  final ShipmentBox box;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              box.dimensionsLabel,
              style: Tokens.body.copyWith(fontWeight: FontWeight.w700),
              textDirection: TextDirection.ltr,
            ),
          ),
          const SizedBox(width: Tokens.s3),
          Text(
            box.quantity > 1 ? '× ${box.quantity} · ${_kg(box.weightKg)}' : _kg(box.weightKg),
            style: Tokens.body.copyWith(color: Tokens.inkSoft),
          ),
        ],
      );
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    this.strong = false,
    this.highlighted = false,
    this.winning = false,
  });

  final String label;
  final String value;
  final bool strong;
  final bool highlighted;

  /// السطر اللي الوزن المحتسب طلع منه: قيمته بلون البراند بدل شيب مكرر.
  final bool winning;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: strong
                          ? Tokens.h3
                          : Tokens.body.copyWith(color: Tokens.inkSoft),
                    ),
                  ),
                  if (highlighted) ...[
                    const SizedBox(width: Tokens.s2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Tokens.brandSoft,
                        borderRadius: BorderRadius.circular(Tokens.rSm),
                      ),
                      child: Text(
                        'بيتحاسب عليه',
                        style: Tokens.caption.copyWith(
                          color: Tokens.brandDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Tokens.s3),
            Text(
              value,
              textAlign: TextAlign.end,
              style: strong
                  ? Tokens.h3.copyWith(color: Tokens.brandDeep)
                  : Tokens.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: winning ? Tokens.brandDeep : Tokens.ink,
                    ),
            ),
          ],
        ),
      );
}
