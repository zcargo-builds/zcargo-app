import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/uploads_api.dart';
import '../../../core/result/result.dart';
import '../../../core/theme/tokens.dart';

/// أكثر مدة لفيديو إثبات الاستلام: ٩ ثواني (أقل من ١٠ كما طلب المنتج).
const pickupVideoMaxDuration = Duration(seconds: 9);

String mimeForFileName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.mp4')) return 'video/mp4';
  if (lower.endsWith('.mov')) return 'video/quicktime';
  return 'image/jpeg';
}

/// التقاط/اختيار ملف ورفعه عبر الروابط الموقّعة. ترجع رسالة خطأ أو null عند النجاح.
Future<String?> pickAndUpload({
  required BuildContext context,
  required UploadsApi api,
  required UploadKind kind,
  ImageSource? source,
  String? docType,
  String? tripId,
}) async {
  final picker = ImagePicker();
  XFile? file;
  if (kind == UploadKind.pickupVideo) {
    // الكاميرا فقط: نضبط حد التسجيل ٩ ثواني داخل واجهة الكاميرا نفسها،
    // فلا يمكن أن يصل فيديو أطول. نرسل المدة للـAPI للتسجيل والتحقق.
    file = await picker.pickVideo(source: ImageSource.camera, maxDuration: pickupVideoMaxDuration);
  } else {
    file = await picker.pickImage(source: source ?? ImageSource.camera, imageQuality: 85, maxWidth: 2048);
  }
  if (file == null) return null; // ألغى المستخدم
  final bytes = await file.readAsBytes();
  if (!context.mounted) return null;
  final res = await api.upload(
    kind: kind,
    contentType: mimeForFileName(file.name),
    bytes: bytes,
    fileName: file.name,
    docType: docType,
    tripId: tripId,
    durationSeconds: kind == UploadKind.pickupVideo ? pickupVideoMaxDuration.inMilliseconds / 1000 : null,
  );
  return switch (res) {
    Success() => null,
    Err(error: final e) => switch (e.code) {
        'video_too_long' => 'الفيديو لازم يكون أقل من ١٠ ثواني',
        'file_too_large' => 'الملف أكبر من الحد المسموح',
        'network_unavailable' => 'لا يوجد اتصال بالشبكة',
        _ => 'تعذّر الرفع: ${e.message}',
      },
  };
}

class UploadFileList extends StatelessWidget {
  const UploadFileList({required this.files, super.key});

  final List<UploadedFileInfo> files;

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) {
      return Text('لا توجد ملفات بعد', style: Tokens.body.copyWith(color: Tokens.inkSoft));
    }
    return Column(
      children: [
        for (final f in files)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Tokens.s1),
            child: Row(
              children: [
                Icon(
                  f.status == 'confirmed' ? Icons.check_circle_outline : Icons.schedule,
                  size: 18,
                  color: f.status == 'confirmed' ? Tokens.success : Tokens.inkSoft,
                ),
                const SizedBox(width: Tokens.s2),
                Expanded(
                  child: Text(f.fileName ?? f.id, style: Tokens.body, overflow: TextOverflow.ellipsis),
                ),
                Text(f.status == 'confirmed' ? 'مرفوع' : 'قيد المراجعة', style: Tokens.caption),
              ],
            ),
          ),
      ],
    );
  }
}

class UploadProgressRow extends StatelessWidget {
  const UploadProgressRow({this.error, this.busy = false, super.key});

  final String? error;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    if (busy) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: Tokens.s2),
        child: LinearProgressIndicator(minHeight: 3),
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Tokens.s2),
        child: Text(error!, style: Tokens.body.copyWith(color: Tokens.danger)),
      );
    }
    return const SizedBox.shrink();
  }
}
