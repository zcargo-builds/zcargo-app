import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../orders/model/quote.dart';
import '../../orders/view/order_detail_page.dart';
import '../../orders/view/shipment_data_card.dart';

String _egp(double? v) => v == null ? '-' : '${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2)} ج.م';
String _num(double v) => v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 1);

/// صفحة التسعير: كل سطر في السعر مع طريقة حسابه، من غير إجمالي مبهم.
class QuoteBreakdownPage extends StatelessWidget {
  const QuoteBreakdownPage({super.key, required this.result, this.truckName, this.loadSummary});

  final OrderQuoteResult result;
  final String? truckName;
  final String? loadSummary;

  @override
  Widget build(BuildContext context) {
    final q = result.quote;
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: Column(
        children: [
          const BrandHeader(title: 'تم إنشاء طلبك', height: 96),
          Expanded(
            child: ListView(
              padding: Tokens.pagePadding,
              children: [
                _Box(title: 'تفاصيل الطلب', children: [
                  _Row('رقم الطلب', result.order.id.length > 8 ? result.order.id.substring(0, 8).toUpperCase() : result.order.id),
                  if (truckName != null) _Row('المركبة (اختارها التطبيق)', truckName!),
                  if (loadSummary != null) _Row('الحمولة', loadSummary!),
                  if (result.order.pickupAddress != null) _Row('من', result.order.pickupAddress!),
                  if (result.order.dropoffAddress != null) _Row('إلى', result.order.dropoffAddress!),
                ]),
                const SizedBox(height: Tokens.s3),
                if (q == null)
                  _Box(title: 'السعر', children: [
                    Text(
                      'الطلب اتسجل، لكن السعر لسه ما اتحسبش (${result.quoteError ?? 'سبب غير معروف'}). فريق التشغيل هيراجعه معاك.',
                      style: Tokens.body.copyWith(color: Tokens.warning),
                    ),
                  ])
                else ...[
                  if (q.volumetricWeightKg != null || q.chargeableWeightKg != null) ...[
                    _Box(title: 'الوزن اللي السعر اتحسب عليه', children: [
                      WeightFigures(
                        actualKg: q.actualWeightKg,
                        volumetricKg: q.volumetricWeightKg,
                        chargeableKg: q.chargeableWeightKg,
                        basis: q.chargeableBasis,
                        divisor: q.volumetricDivisor,
                      ),
                    ]),
                    const SizedBox(height: Tokens.s3),
                  ],
                  _Box(title: 'إزاي اتحسب السعر', children: [
                    _Row('رسوم فتح الطلب', _egp(q.baseFare)),
                    if (q.distanceKm != null)
                      _Row(
                        'المسافة: ${_num(q.distanceKm!)} كم${q.perKm != null ? ' × ${_num(q.perKm!)} ج.م/كم' : ''}',
                        _egp(q.distanceFare),
                      ),
                    if ((q.weightFare ?? 0) > 0) _Row('زيادة الوزن', _egp(q.weightFare)),
                    if ((q.coolingFee ?? 0) > 0) _Row('رسوم التبريد', _egp(q.coolingFee)),
                    if ((q.waitingFee ?? 0) > 0) _Row('وقت الانتظار', _egp(q.waitingFee)),
                    if ((q.taxAmount ?? 0) > 0) _Row('ضريبة ${_num(q.taxPercent ?? 0)}٪', _egp(q.taxAmount)),
                    const Divider(height: Tokens.s5),
                    _Row('الإجمالي', _egp(q.total), strong: true),
                    const SizedBox(height: Tokens.s2),
                    Text(
                      'المسافة محسوبة بين عنوان الاستلام وعنوان التسليم. السعر النهائي بيتأكد من التشغيل.',
                      style: Tokens.caption,
                    ),
                  ]),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s3 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(color: Tokens.surface, border: Border(top: BorderSide(color: Tokens.line))),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('تمام'),
                    ),
                  ),
                  const SizedBox(width: Tokens.s2),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => OrderDetailPage(orderId: result.order.id, initial: result.order),
                        ),
                      ),
                      child: const Text('تتبع الطلب'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: Tokens.cardPadding,
        decoration: BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.rLg),
          border: Border.all(color: Tokens.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Tokens.h3),
          const SizedBox(height: Tokens.s3),
          ...children,
        ]),
      );
}

class _Row extends StatelessWidget {
  const _Row(this.k, this.v, {this.strong = false});
  final String k;
  final String v;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(k, style: strong ? Tokens.h3 : Tokens.body.copyWith(color: Tokens.inkSoft))),
          const SizedBox(width: Tokens.s3),
          Flexible(
            child: Text(v, textAlign: TextAlign.end, style: strong ? Tokens.h2.copyWith(color: Tokens.brandDeep) : Tokens.body.copyWith(fontWeight: FontWeight.w700)),
          ),
        ]),
      );
}
