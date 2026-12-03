import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import 'driver_widgets.dart';

Future<T?> _sheet<T>(BuildContext context, Widget child) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.rXl)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(child: child),
      ),
    );

class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 42,
          height: 4,
          margin: const EdgeInsets.only(top: Tokens.s3, bottom: Tokens.s4),
          decoration: BoxDecoration(color: Tokens.line, borderRadius: BorderRadius.circular(Tokens.rPill)),
        ),
      );
}

/// إثبات التسليم: اسم المستلم وملاحظة. يرجع نصاً يُرسل كملاحظة للانتقال إلى delivered.
/// الصورة غير مربوطة بعد: الباكند ما عنده مسار رفع صور (انظر تقرير الفروقات).
Future<String?> showDeliveryProofSheet(BuildContext context, {String? reference}) =>
    _sheet<String>(context, DeliveryProofSheet(reference: reference));

class DeliveryProofSheet extends StatefulWidget {
  const DeliveryProofSheet({this.reference, super.key});

  final String? reference;

  @override
  State<DeliveryProofSheet> createState() => _DeliveryProofSheetState();
}

class _DeliveryProofSheetState extends State<DeliveryProofSheet> {
  final _name = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _name.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Grip(),
          Row(
            children: [
              const ZcIconTile(icon: Icons.verified_outlined, tone: IconTone.success),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('إثبات التسليم', style: Tokens.h2),
                    if (widget.reference != null)
                      Text(widget.reference!,
                          style: Tokens.caption.copyWith(color: Tokens.inkSoft), textDirection: TextDirection.ltr),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s4),
          TextField(
            controller: _name,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'اسم المستلم', prefixIcon: Icon(Icons.person_outline)),
          ),
          const SizedBox(height: Tokens.s3),
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)', prefixIcon: Icon(Icons.notes_outlined)),
          ),
          const SizedBox(height: Tokens.s3),
          const ZcStateStrip(
            title: 'صورة التسليم',
            message: 'رفع الصور غير متاح بعد في الخادم. يُسجَّل اسم المستلم والملاحظة مع الرحلة.',
            icon: Icons.photo_camera_outlined,
            tone: IconTone.neutral,
          ),
          const SizedBox(height: Tokens.s4),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: ready
                  ? () {
                      final extra = _note.text.trim();
                      Navigator.of(context).pop('تسليم لـ ${_name.text.trim()}${extra.isEmpty ? '' : ' - $extra'}');
                    }
                  : null,
              child: const Text('تأكيد التسليم'),
            ),
          ),
        ],
      ),
    );
  }
}

/// سبب تعذّر الرحلة (يُرسل ملاحظة للانتقال إلى failed).
Future<String?> showFailureSheet(BuildContext context) => _sheet<String>(context, const _FailureSheet());

class _FailureSheet extends StatefulWidget {
  const _FailureSheet();

  @override
  State<_FailureSheet> createState() => _FailureSheetState();
}

class _FailureSheetState extends State<_FailureSheet> {
  static const _reasons = [
    'العميل لا يرد',
    'العنوان غير صحيح',
    'عطل في الشاحنة',
    'رفض الاستلام',
    'سبب آخر',
  ];
  String? _picked;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Grip(),
          Row(
            children: [
              const ZcIconTile(icon: Icons.report_gmailerrorred_outlined, tone: IconTone.danger),
              const SizedBox(width: Tokens.s3),
              Text('تعذّرت الرحلة', style: Tokens.h2),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          Text('اختر السبب. الإغلاق نهائي ولا يمكن الرجوع عنه من التطبيق.',
              style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
          const SizedBox(height: Tokens.s3),
          for (final r in _reasons)
            RadioListTile<String>(
              value: r,
              groupValue: _picked,
              onChanged: (v) => setState(() => _picked = v),
              title: Text(r, style: Tokens.body),
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: Tokens.ink,
            ),
          const SizedBox(height: Tokens.s3),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(foregroundColor: Tokens.danger, side: const BorderSide(color: Tokens.danger)),
              onPressed: _picked == null ? null : () => Navigator.of(context).pop('تعذّرت: $_picked'),
              child: const Text('تأكيد التعذّر'),
            ),
          ),
        ],
      ),
    );
  }
}

/// تحصيل النقدية: يرجع المبلغ المحصَّل.
Future<double?> showCodCollectSheet(BuildContext context, {required double expected, String? reference}) =>
    _sheet<double>(context, CodCollectSheet(expected: expected, reference: reference));

class CodCollectSheet extends StatefulWidget {
  const CodCollectSheet({required this.expected, this.reference, super.key});

  final double expected;
  final String? reference;

  @override
  State<CodCollectSheet> createState() => _CodCollectSheetState();
}

class _CodCollectSheetState extends State<CodCollectSheet> {
  late final TextEditingController _amount =
      TextEditingController(text: widget.expected.toStringAsFixed(widget.expected % 1 == 0 ? 0 : 2));

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? get _value => double.tryParse(_amount.text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final v = _value;
    final diff = v == null ? null : v - widget.expected;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Grip(),
          Row(
            children: [
              const ZcIconTile(icon: Icons.payments_outlined, tone: IconTone.success),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('تحصيل نقدي', style: Tokens.h2),
                    if (widget.reference != null)
                      Text(widget.reference!,
                          style: Tokens.caption.copyWith(color: Tokens.inkSoft), textDirection: TextDirection.ltr),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s4),
          Container(
            padding: Tokens.cardPadding,
            decoration: BoxDecoration(
              color: Tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(Tokens.rMd),
            ),
            child: Row(
              children: [
                Expanded(child: Text('المطلوب تحصيله', style: Tokens.body.copyWith(color: Tokens.inkSoft))),
                Text(fmtMoney(widget.expected), style: Tokens.h1, textDirection: TextDirection.ltr),
              ],
            ),
          ),
          const SizedBox(height: Tokens.s3),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(labelText: 'المبلغ المستلم (ج.م)', prefixIcon: Icon(Icons.edit_outlined)),
          ),
          const SizedBox(height: Tokens.s3),
          if (diff != null && diff.abs() < 0.005)
            const ZcStateStrip(
                title: 'المبلغ مطابق', icon: Icons.check_circle_outline, tone: IconTone.success)
          else if (diff != null && diff < 0)
            ZcStateStrip(
              title: 'نقص ${fmtMoney(-diff)}',
              message: 'سيُسجَّل التحصيل كنقص في النقدية ويراجعه المشغّل.',
              icon: Icons.warning_amber_rounded,
              tone: IconTone.danger,
            )
          else if (diff != null)
            ZcStateStrip(
              title: 'أكبر من المطلوب بـ ${fmtMoney(diff)}',
              message: 'لا يمكن تسجيل أكثر من المبلغ المطلوب. أعد العدّ.',
              icon: Icons.block,
              tone: IconTone.danger,
            ),
          const SizedBox(height: Tokens.s4),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: v == null || v <= 0 || (diff ?? 0) > 0.005 ? null : () => Navigator.of(context).pop(v),
              child: const Text('تأكيد التحصيل'),
            ),
          ),
        ],
      ),
    );
  }
}
