import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/uploads_api.dart';
import '../../../core/theme/tokens.dart';

/// وثيقة واحدة في طلب الشراكة.
class PartnerDocType {
  const PartnerDocType(this.code, this.hint, {this.required = true});

  /// نفس الكود اللي الباك اند بيعرفه (partner_document + docType).
  final String code;
  final String hint;
  final bool required;

  /// الاسم من القائمة الوحيدة المعرّفة في [partnerDocTypes] (uploads_api).
  String get label => partnerDocTypes[code] ?? code;
}

/// نفس مجموعة الوثائق المعرّفة على الخادم لطلب الشراكة، مفيش قائمة جديدة.
const List<PartnerDocType> partnerDocFields = <PartnerDocType>[
  PartnerDocType('license', 'صفحة البيانات والصورة'),
  PartnerDocType('national_id', 'الوش والضهر لو ممكن'),
  PartnerDocType('registration', 'الرخصة أو عقد الملكية'),
  PartnerDocType('vehicle_photo', 'من قدام وبيبان اللوحة', required: false),
];

/// صورة اتاختارت واتقرت في الذاكرة: بنرفعها بعد إنشاء الطلب.
class PickedDoc {
  const PickedDoc({required this.bytes, required this.name, required this.mimeType});

  final Uint8List bytes;
  final String name;
  final String mimeType;
}

/// خطوة الوثائق: كاميرا أو معرض لكل وثيقة، مع معاينة وإمكانية التغيير.
class PartnerDocsPicker extends StatelessWidget {
  const PartnerDocsPicker({
    super.key,
    required this.picked,
    required this.onChanged,
    this.enabled = true,
  });

  final Map<String, PickedDoc> picked;
  final void Function(String code, PickedDoc? doc) onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context, PartnerDocType doc, ImageSource source) async {
    try {
      final f = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1600,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (f == null) return;
      final bytes = await f.readAsBytes();
      onChanged(doc.code, PickedDoc(bytes: bytes, name: f.name, mimeType: f.mimeType ?? 'image/jpeg'));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(const SnackBar(content: Text('تعذر فتح الكاميرا أو المعرض. جرّب تاني.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final doc in partnerDocFields) ...[
          _DocTile(
            doc: doc,
            file: picked[doc.code],
            enabled: enabled,
            onCamera: () => _pick(context, doc, ImageSource.camera),
            onGallery: () => _pick(context, doc, ImageSource.gallery),
            onRemove: () => onChanged(doc.code, null),
          ),
          const SizedBox(height: Tokens.s2),
        ],
        const SizedBox(height: Tokens.s1),
        Text(
          'الصور بتوصل لفريق التشغيل مع الطلب، وبتتشاف من لوحة الإدارة. صوّر في نور كويس وخلي كل البيانات واضحة.',
          style: Tokens.caption.copyWith(color: Tokens.inkSoft),
        ),
      ],
    );
  }
}

class _DocTile extends StatelessWidget {
  const _DocTile({
    required this.doc,
    required this.file,
    required this.enabled,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
  });

  final PartnerDocType doc;
  final PickedDoc? file;
  final bool enabled;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final added = file != null;
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rMd),
        border: Border.all(color: added ? Tokens.brand : Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(Tokens.rSm),
                ),
                child: added
                    ? Image.memory(file!.bytes, fit: BoxFit.cover)
                    : Icon(
                        Icons.photo_camera_outlined,
                        color: added ? Tokens.brand : Tokens.inkSoft,
                        size: 20,
                      ),
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${doc.label}${doc.required ? '' : ' (اختياري)'}', style: Tokens.h3),
                    Text(
                      added ? 'تمت الإضافة' : doc.hint,
                      style: Tokens.caption.copyWith(color: added ? Tokens.brandDeep : Tokens.inkSoft),
                    ),
                  ],
                ),
              ),
              if (added)
                IconButton(
                  tooltip: 'حذف الصورة',
                  onPressed: enabled ? onRemove : null,
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: enabled ? onCamera : null,
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: Text(added ? 'تصوير تاني' : 'تصوير'),
                ),
              ),
              const SizedBox(width: Tokens.s2),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: enabled ? onGallery : null,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('من المعرض'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
