import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/uploads_api.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../uploads/view/upload_widgets.dart';

/// وثائق طلب الشراكة: الشريك يرفعها قبل قرار الأدمن، والأدمن يراجعها من شاشة الطلب.
class PartnerDocumentsPage extends StatefulWidget {
  const PartnerDocumentsPage({super.key});

  @override
  State<PartnerDocumentsPage> createState() => _PartnerDocumentsPageState();
}

class _PartnerDocumentsPageState extends State<PartnerDocumentsPage> {
  bool _loading = true;
  String? _busyType;
  String? _error;
  final Map<String, String> _uploaded = <String, String>{}; // docType -> status

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await locator<ApiClient>().getJson('/v1/me/partner-application');
    if (!mounted) return;
    result.fold(
      (json) {
        final docs = (json['documents'] as List? ?? const []);
        _uploaded.clear();
        for (final d in docs) {
          final m = Map<String, dynamic>.from(d as Map);
          final type = '${m['doc_type'] ?? ''}';
          if (type.isNotEmpty) _uploaded[type] = '${m['status'] ?? ''}';
        }
        setState(() {
          _loading = false;
          _error = null;
        });
      },
      (e) => setState(() {
        _loading = false;
        _error = e.message;
      }),
    );
  }

  Future<void> _upload(String docType) async {
    setState(() {
      _busyType = docType;
      _error = null;
    });
    final err = await pickAndUpload(
      context: context,
      api: locator<UploadsApi>(),
      kind: UploadKind.partnerDocument,
      docType: docType,
      source: ImageSource.gallery,
    );
    if (!mounted) return;
    setState(() => _busyType = null);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: const BrandHeader(title: 'وثائق طلب الشراكة', showBack: true, height: 96),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(Tokens.s4),
              children: [
                Text('ارفع صور الوثائق', style: Tokens.h1),
                const SizedBox(height: Tokens.s1),
                Text(
                  'الأدمن بيراجع الوثائق دي قبل ما يفعّل حسابك. صور واضحة، وكل وثيقة على حدة.',
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                ),
                const SizedBox(height: Tokens.s4),
                ...partnerDocTypes.entries.map((e) {
                  final status = _uploaded[e.key];
                  final done = status == 'confirmed' || status == 'pending';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: Tokens.s2),
                    child: Container(
                      padding: const EdgeInsets.all(Tokens.s3),
                      decoration: BoxDecoration(
                        color: Tokens.surface,
                        borderRadius: BorderRadius.circular(Tokens.rMd),
                        border: Border.all(color: done ? Tokens.brand : Tokens.line),
                      ),
                      child: Row(
                        children: [
                          ZcIconTile(
                            icon: done ? Icons.check_circle_outline : Icons.upload_file_outlined,
                            tone: done ? IconTone.success : IconTone.neutral,
                          ),
                          const SizedBox(width: Tokens.s2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.value, style: Tokens.h3),
                                Text(
                                  done ? 'تم الرفع' : 'لسه ما اترفعتش',
                                  style: Tokens.caption.copyWith(
                                    color: done ? Tokens.brand : Tokens.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _busyType == null ? () => _upload(e.key) : null,
                            child: _busyType == e.key
                                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                : Text(done ? 'استبدال' : 'رفع'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (_error != null) ...[
                  const SizedBox(height: Tokens.s3),
                  Text(_error!, style: Tokens.caption.copyWith(color: Tokens.danger)),
                ],
                const SizedBox(height: Tokens.s4),
                Text(
                  'بعد رفع الوثائق، طلبك بيفضل قيد المراجعة لحد قرار فريق التشغيل.',
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                ),
              ],
            ),
    );
  }
}
