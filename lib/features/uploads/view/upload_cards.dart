import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/uploads_api.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import 'upload_widgets.dart';

/// في الاختبارات قد لا يكون الـDI مهيأ: نرجع null بدل ما نكسر الشجرة.
UploadsApi? _tryApi() {
  try {
    return GetIt.I.isRegistered<UploadsApi>() ? GetIt.I<UploadsApi>() : UploadsApi(locator<ApiClient>());
  } catch (_) {
    return null;
  }
}

/// إثبات استلام الشحنة: صورة، أو فيديو أقل من ١٠ ثواني (يُفرض من كاميرا الجهاز).
class PickupProofCard extends StatefulWidget {
  const PickupProofCard({required this.tripId, super.key});

  final String tripId;

  @override
  State<PickupProofCard> createState() => _PickupProofCardState();
}

class _PickupProofCardState extends State<PickupProofCard> {
  List<UploadedFileInfo> _files = const [];
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = _tryApi();
    if (api == null) return;
    final res = await api.list(tripId: widget.tripId);
    if (!mounted) return;
    setState(() => _files = res.valueOrNull ?? const []);
  }

  Future<void> _shoot(UploadKind kind, ImageSource? source) async {
    final api = _tryApi();
    if (api == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await pickAndUpload(
      context: context,
      api: api,
      kind: kind,
      source: source,
      tripId: widget.tripId,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UploadFileList(files: _files),
        const SizedBox(height: Tokens.s2),
        UploadProgressRow(busy: _busy, error: _error),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () async {
                        final source = await showModalBottomSheet<ImageSource>(
                          context: context,
                          builder: (ctx) => SafeArea(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.photo_camera_outlined),
                                  title: const Text('الكاميرا'),
                                  onTap: () => Navigator.pop(ctx, ImageSource.camera),
                                ),
                                ListTile(
                                  leading: const Icon(Icons.photo_library_outlined),
                                  title: const Text('المعرض'),
                                  onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                                ),
                              ],
                            ),
                          ),
                        );
                        if (source != null) await _shoot(UploadKind.pickupPhoto, source);
                      },
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('صورة الشحنة'),
              ),
            ),
            const SizedBox(width: Tokens.s2),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _shoot(UploadKind.pickupVideo, null),
                icon: const Icon(Icons.videocam_outlined, size: 18),
                label: const Text('فيديو أقل من ١٠ ثواني'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// مستندات السائق (رخصة/تأمين/...) في صفحة حسابي.
class DriverDocumentsCard extends StatefulWidget {
  const DriverDocumentsCard({super.key});

  @override
  State<DriverDocumentsCard> createState() => _DriverDocumentsCardState();
}

class _DriverDocumentsCardState extends State<DriverDocumentsCard> {
  List<UploadedFileInfo> _files = const [];
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = _tryApi();
    if (api == null) return;
    final res = await api.list(kind: UploadKind.driverDocument);
    if (!mounted) return;
    setState(() => _files = res.valueOrNull ?? const []);
  }

  Future<void> _add() async {
    final docType = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(Tokens.s4),
              child: Text('نوع المستند', style: Tokens.h3),
            ),
            for (final e in driverDocTypes.entries)
              ListTile(
                title: Text(e.value),
                onTap: () => Navigator.pop(ctx, e.key),
              ),
          ],
        ),
      ),
    );
    if (docType == null || !mounted) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('تصوير المستند'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('من المعرض'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final api = _tryApi();
    if (api == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await pickAndUpload(
      context: context,
      api: api,
      kind: UploadKind.driverDocument,
      source: source,
      docType: docType,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UploadFileList(files: _files),
        const SizedBox(height: Tokens.s2),
        UploadProgressRow(busy: _busy, error: _error),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _add,
            icon: const Icon(Icons.upload_file_outlined, size: 18),
            label: const Text('إضافة مستند'),
          ),
        ),
      ],
    );
  }
}
