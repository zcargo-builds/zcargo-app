import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../data/admin_repository.dart';
import '../model/partner_application.dart';
import 'admin_reason_dialog.dart';

/// تفاصيل طلب شريك: كل ما قدّمه + وثائقه معروضة، والقرار من هنا.
class AdminPartnerDetailsPage extends StatefulWidget {
  const AdminPartnerDetailsPage({super.key, required this.repository, required this.applicationId});

  final AdminRepository repository;
  final String applicationId;

  @override
  State<AdminPartnerDetailsPage> createState() => _AdminPartnerDetailsPageState();
}

class _AdminPartnerDetailsPageState extends State<AdminPartnerDetailsPage> {
  static const Map<String, String> _docAr = <String, String>{
    'license': 'رخصة القيادة',
    'national_id': 'البطاقة الوطنية',
    'registration': 'رخصة/ملكية المركبة',
    'vehicle_photo': 'صور المركبة',
    'insurance': 'تأمين المركبة',
  };

  PartnerApplicationDetails? _details;
  final Map<String, String> _urls = <String, String>{};
  final Map<String, Uint8List> _images = <String, Uint8List>{};
  ApiException? _error;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await widget.repository.partnerApplicationDetails(widget.applicationId);
      if (!mounted) return;
      final details = result.valueOrNull;
      if (details == null) {
        setState(() {
          _loading = false;
          _error = result.errorOrNull ??
              const ApiException(code: 'details_unavailable', message: 'تعذر تحميل تفاصيل الطلب');
        });
        return;
      }
      setState(() {
        _loading = false;
        _details = details;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = ApiException(code: 'details_failed', message: '$e');
      });
    }
    for (final doc in _details?.documents ?? const <PartnerDocument>[]) {
      final url = await widget.repository.partnerDocumentUrl(doc.id);
      final value = url.valueOrNull;
      if (value != null && mounted) setState(() => _urls[doc.id] = value);
      if (doc.isImage) {
        final bytes = await widget.repository.partnerDocumentBytes(doc.id);
        final data = bytes.valueOrNull;
        if (data != null && mounted) setState(() => _images[doc.id] = data);
      }
    }
  }

  Future<void> _approve() async {
    setState(() => _busy = true);
    final result = await widget.repository.approvePartner(widget.applicationId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (result.errorOrNull != null) {
      setState(() => _error = result.errorOrNull);
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _reject() async {
    final reason = await askAdminReason(
      context,
      title: 'رفض طلب ${_details?.application.fullName ?? 'شريك'}',
      actionLabel: 'رفض الطلب',
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    final result = await widget.repository.rejectPartner(widget.applicationId, reason);
    if (!mounted) return;
    setState(() => _busy = false);
    if (result.errorOrNull != null) {
      setState(() => _error = result.errorOrNull);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final d = _details;
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: 'تفاصيل الطلب', showBack: true, height: 96),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : d == null
              ? Center(child: Text(_error?.message ?? 'تعذر التحميل'))
              : ListView(
                  padding: const EdgeInsets.all(Tokens.s4),
                  children: [
                    if (_error != null) ...[
                      ZcStateStrip(
                        title: 'خطأ',
                        message: _error!.message,
                        icon: Icons.error_outline,
                        tone: IconTone.danger,
                      ),
                      const SizedBox(height: Tokens.s3),
                    ],
                    _section('بيانات الشريك', [
                      _kv('الاسم', d.application.fullName),
                      _kv('البريد', d.application.email),
                      _kv('الموبايل', d.application.phone),
                      _kv('نوع الشاحنة', d.application.vehicleType),
                      _kv('رقم اللوحة', d.application.plateNo),
                      _kv('رخصة القيادة', d.application.licenseNo),
                      _kv('الحالة', _statusAr(d.application.status)),
                      if (d.application.rejectReason != null) _kv('سبب الرفض', d.application.rejectReason),
                    ]),
                    const SizedBox(height: Tokens.s4),
                    Text('الوثائق (${d.documents.length})', style: Tokens.h3),
                    const SizedBox(height: Tokens.s2),
                    if (d.documents.isEmpty)
                      Text('مفيش وثائق مرفوعة على الطلب ده.',
                          style: Tokens.caption.copyWith(color: Tokens.inkSoft))
                    else
                      ...d.documents.map((doc) => Padding(
                            padding: const EdgeInsets.only(bottom: Tokens.s2),
                            child: _docTile(doc),
                          )),
                    const SizedBox(height: Tokens.s5),
                    if (d.application.isPending) ...[
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _busy ? null : _approve,
                          child: const Text('موافقة وتفعيل الحساب'),
                        ),
                      ),
                      const SizedBox(height: Tokens.s2),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: _busy ? null : _reject,
                          child: const Text('رفض الطلب بسبب'),
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }

  static String _statusAr(String s) => switch (s) {
        'pending' => 'قيد المراجعة',
        'approved' => 'مقبول',
        'rejected' => 'مرفوض',
        _ => s,
      };

  Widget _section(String title, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Tokens.h3),
          const SizedBox(height: Tokens.s2),
          ...rows,
        ],
      ),
    );
  }

  Widget _kv(String k, String? v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(k, style: Tokens.caption.copyWith(color: Tokens.inkSoft))),
            Expanded(child: Text(v == null || v.isEmpty ? '—' : v, style: Tokens.body)),
          ],
        ),
      );

  Widget _docTile(PartnerDocument doc) {
    final label = _docAr[doc.docType] ?? doc.docType ?? 'وثيقة';
    final url = _urls[doc.id];
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rMd),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ZcIconTile(icon: doc.isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined, tone: IconTone.brand),
              const SizedBox(width: Tokens.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Tokens.h3),
                    Text(doc.fileName ?? '—', style: Tokens.caption.copyWith(color: Tokens.inkSoft), textDirection: TextDirection.ltr),
                  ],
                ),
              ),
              Text(doc.status == 'confirmed' ? 'مؤكدة' : doc.status,
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          if (doc.isImage)
            _images[doc.id] != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(Tokens.rMd),
                    child: Image.memory(_images[doc.id]!, height: 240, fit: BoxFit.contain),
                  )
                : Text('جاري تجهيز الصورة…', style: Tokens.caption.copyWith(color: Tokens.inkSoft))
          else if (url != null)
            Text('PDF مرفوع — افتحه من رابط موقّع على الخادم.',
                style: Tokens.caption.copyWith(color: Tokens.inkSoft))
          else
            Text('جاري تجهيز الرابط…', style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
        ],
      ),
    );
  }
}
