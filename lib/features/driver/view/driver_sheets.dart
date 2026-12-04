import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../l10n/app_localizations.dart';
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

/// نتيجة شيت إثبات التسليم: نص الملاحظة، وصورة التسليم لو اتالتقطت
/// (بتفضل على الجهاز لحد ما تترفع).
class DeliveryProof {
  const DeliveryProof({required this.note, this.photoPath, this.photoName, this.photoBytes = 0});

  final String note;
  final String? photoPath;
  final String? photoName;
  final int photoBytes;
}

/// إثبات التسليم: اسم المستلم، ملاحظة، وصورة من كاميرا الجهاز.
Future<DeliveryProof?> showDeliveryProofSheet(BuildContext context, {String? reference}) =>
    _sheet<DeliveryProof>(context, DeliveryProofSheet(reference: reference));

class DeliveryProofSheet extends StatefulWidget {
  const DeliveryProofSheet({this.reference, super.key});

  final String? reference;

  @override
  State<DeliveryProofSheet> createState() => _DeliveryProofSheetState();
}

class _DeliveryProofSheetState extends State<DeliveryProofSheet> {
  final _name = TextEditingController();
  final _note = TextEditingController();
  XFile? _photo;
  bool _picking = false;

  Future<void> _pickPhoto() async {
    setState(() => _picking = true);
    XFile? file;
    try {
      file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85, maxWidth: 2048);
    } catch (_) {
      file = null;
    }
    if (!mounted) return;
    setState(() {
      _picking = false;
      if (file != null) _photo = file;
    });
  }

  Future<void> _confirm() async {
    final extra = _note.text.trim();
    final note = 'تسليم لـ ${_name.text.trim()}${extra.isEmpty ? '' : ' - $extra'}';
    final photo = _photo;
    if (photo == null) {
      Navigator.of(context).pop(DeliveryProof(note: note));
      return;
    }
    var size = 0;
    try {
      size = await photo.length();
    } catch (_) {
      size = 0;
    }
    if (!mounted) return;
    Navigator.of(context).pop(DeliveryProof(note: note, photoPath: photo.path, photoName: photo.name, photoBytes: size));
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                    Text(l10n.sheetDeliveryProof, style: Tokens.h2),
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
            decoration: InputDecoration(labelText: l10n.sheetReceiverName, prefixIcon: const Icon(Icons.person_outline)),
          ),
          const SizedBox(height: Tokens.s3),
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.sheetNoteOptional, prefixIcon: const Icon(Icons.notes_outlined)),
          ),
          const SizedBox(height: Tokens.s3),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _picking ? null : _pickPhoto,
                  icon: Icon(_photo == null ? Icons.photo_camera_outlined : Icons.check_circle_outline, size: 18),
                  label: Text(
                    _picking
                        ? l10n.sheetOpeningCamera
                        : _photo == null
                            ? l10n.sheetTakePhoto
                            : l10n.sheetPhotoTaken,
                  ),
                ),
              ),
            ],
          ),
          if (_photo != null) ...[
            const SizedBox(height: Tokens.s2),
            Text(
              _photo!.name,
              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
              textDirection: TextDirection.ltr,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: Tokens.s4),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: ready ? _confirm : null,
              child: Text(l10n.sheetConfirmDelivery),
            ),
          ),
        ],
      ),
    );
  }
}

/// مشكلة في الطريق: سبب جاهز + ملاحظة، بتتحول لتذكرة دعم مربوطة بالرحلة.
class TripIssue {
  const TripIssue({required this.reason, this.note});

  final String reason;
  final String? note;
}

const tripIssueReasons = <String>[
  'عطل في الشاحنة',
  'حادث على الطريق',
  'الطريق مقفول',
  'ظرف أمني',
  'تأخير من العميل',
  'سبب آخر',
];

/// عنوان ونص تذكرة الدعم لمشكلة في الطريق — دالة نقية عشان تتختبر لوحدها.
({String subject, String body}) tripIssueTicket({
  required TripIssue issue,
  String? reference,
  String? tripId,
}) {
  final ref = (reference != null && reference.trim().isNotEmpty) ? reference.trim() : (tripId ?? '');
  final note = issue.note?.trim() ?? '';
  return (
    subject: 'مشكلة في الطريق — $ref',
    body: [
      'السبب: ${issue.reason}',
      if (note.isNotEmpty) 'ملاحظة السائق: $note',
      if (tripId != null) 'الرحلة: $tripId',
    ].join('\n'),
  );
}

Future<TripIssue?> showTripIssueSheet(BuildContext context, {String? reference}) =>
    _sheet<TripIssue>(context, _TripIssueSheet(reference: reference));

class _TripIssueSheet extends StatefulWidget {
  const _TripIssueSheet({this.reference});

  final String? reference;

  @override
  State<_TripIssueSheet> createState() => _TripIssueSheetState();
}

class _TripIssueSheetState extends State<_TripIssueSheet> {
  final _note = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Grip(),
          Row(
            children: [
              const ZcIconTile(icon: Icons.report_problem_outlined, tone: IconTone.warning),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.sheetRoadIssue, style: Tokens.h2),
                    Text(
                      widget.reference ?? '',
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          Wrap(
            spacing: Tokens.s2,
            runSpacing: Tokens.s2,
            children: [
              for (final reason in tripIssueReasons)
                ChoiceChip(
                  label: Text(reason, style: Tokens.caption),
                  selected: _reason == reason,
                  onSelected: (_) => setState(() => _reason = reason),
                ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.sheetDetailsOptional, prefixIcon: const Icon(Icons.notes_outlined)),
          ),
          const SizedBox(height: Tokens.s4),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _reason == null
                  ? null
                  : () => Navigator.of(context).pop(TripIssue(reason: _reason!, note: _note.text)),
              child: Text(l10n.sheetSendOperator),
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
    final l10n = AppLocalizations.of(context);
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
              Text(l10n.sheetTripFailed, style: Tokens.h2),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          Text(l10n.sheetPickReason,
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
              child: Text(l10n.sheetConfirmFailure),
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
    final l10n = AppLocalizations.of(context);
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
                    Text(l10n.sheetCashCollection, style: Tokens.h2),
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
                Expanded(child: Text(l10n.sheetAmountDue, style: Tokens.body.copyWith(color: Tokens.inkSoft))),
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
            decoration: InputDecoration(labelText: l10n.sheetAmountReceived, prefixIcon: const Icon(Icons.edit_outlined)),
          ),
          const SizedBox(height: Tokens.s3),
          if (diff != null && diff.abs() < 0.005)
            ZcStateStrip(
                title: l10n.sheetAmountMatches, icon: Icons.check_circle_outline, tone: IconTone.success)
          else if (diff != null && diff < 0)
            ZcStateStrip(
              title: l10n.sheetShortTitle(fmtMoney(-diff)),
              message: l10n.sheetShortMsg,
              icon: Icons.warning_amber_rounded,
              tone: IconTone.danger,
            )
          else if (diff != null)
            ZcStateStrip(
              title: l10n.sheetOverTitle(fmtMoney(diff)),
              message: l10n.sheetOverMsg,
              icon: Icons.block,
              tone: IconTone.danger,
            ),
          const SizedBox(height: Tokens.s4),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: v == null || v <= 0 || (diff ?? 0) > 0.005 ? null : () => Navigator.of(context).pop(v),
              child: Text(l10n.sheetConfirmCollection),
            ),
          ),
        ],
      ),
    );
  }
}
