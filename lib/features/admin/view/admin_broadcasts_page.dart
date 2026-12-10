import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/section_header.dart';
import '../data/admin_repository.dart';
import '../model/broadcast.dart';
import 'admin_scope.dart';

/// إشعار مخصص من الأدمن: نص واحد لصندوق العملاء + بوش، بمعاينة عدد المستلمين
/// قبل الإرسال وسجل بالإذاعات السابقة. الإرسال فعل لا رجعة فيه، فالمعاينة
/// والعدد إجباريين قبل الزر النهائي.
class AdminBroadcastsPage extends StatefulWidget {
  const AdminBroadcastsPage({this.repository, super.key});

  final AdminRepository? repository;

  @override
  State<AdminBroadcastsPage> createState() => _AdminBroadcastsPageState();
}

class _AdminBroadcastsPageState extends State<AdminBroadcastsPage> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _audience = 'company_clients';
  BroadcastPreview? _preview;
  bool _busy = false;
  String? _error;
  String? _notice;
  List<AdminBroadcast> _history = const [];
  bool _loadingHistory = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadHistory());
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  /// جمع «عميل» بالعربي: عميل واحد، عميلين، 3-10 عملاء، وبعدها عميل.
  static String _clients(int n) {
    if (n == 1) return 'عميل واحد';
    if (n == 2) return 'عميلين';
    if (n <= 10) return '$n عملاء';
    return '$n عميل';
  }

  /// المستودع بييجي من اللي فتح الصفحة، ولو ماجاش بناخده من AdminScope
  /// بدل ما الصفحة تقع على null.
  AdminRepository get _repo => widget.repository ?? AdminScope.of(context);

  Future<void> _loadHistory() async {
    final result = await _repo.broadcasts();
    if (!mounted) return;
    setState(() {
      _loadingHistory = false;
      _history = result.valueOrNull ?? const [];
      _error = result.errorOrNull?.message;
    });
  }

  Future<void> _runPreview() async {
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.length < 3 || body.length < 3) {
      setState(() => _error = 'العنوان والنص لازم ٣ حروف على الأقل.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final result = await _repo.previewBroadcast(
      audience: _audience,
      title: title,
      body: body,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _preview = result.valueOrNull;
      _error = result.errorOrNull?.message;
    });
  }

  Future<void> _send() async {
    final preview = _preview;
    if (preview == null) {
      setState(() => _error = 'اعمل معاينة الأول عشان تعرف عدد المستلمين.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الإرسال'),
        content: Text('هيوصل الإشعار لـ ${preview.count} عميل في صندوقهم وبوش. مفيش تراجع بعد الإرسال.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('إرسال')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await _repo.sendBroadcast(
      audience: _audience,
      title: _title.text.trim(),
      body: _body.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = result.errorOrNull?.message;
      _notice = result.isSuccess ? 'اتبعتت لـ ${preview.count} عميل.' : null;
      if (result.isSuccess) {
        _title.clear();
        _body.clear();
        _preview = null;
      }
    });
    if (result.isSuccess) await _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SafeArea(bottom: false, child: BrandHeader(title: 'إشعار مخصص', subtitle: 'يوصل للعميل في صندوقه وبوش')),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, Tokens.s6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: 'المستلمون'),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'company_clients', label: Text('عملاء الشركة')),
                    ButtonSegment(value: 'all_clients', label: Text('كل المنصة')),
                  ],
                  selected: {_audience},
                  onSelectionChanged: (v) => setState(() {
                    _audience = v.first;
                    _preview = null;
                  }),
                ),
                const SizedBox(height: Tokens.s4),
                TextField(
                  controller: _title,
                  maxLength: 120,
                  decoration: const InputDecoration(labelText: 'العنوان'),
                ),
                TextField(
                  controller: _body,
                  maxLength: 1000,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'النص'),
                ),
                const SizedBox(height: Tokens.s2),
                if (_preview != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Tokens.s3),
                    decoration: BoxDecoration(
                      color: Tokens.brandSoft,
                      borderRadius: BorderRadius.circular(Tokens.rMd),
                    ),
                    child: Text(
                      _preview!.overLimit
                          ? 'هيوصل لـ ${_clients(_preview!.count)} من ${_clients(_preview!.total)} (الحد الأقصى للدُفعة).'
                          : 'هيوصل لـ ${_clients(_preview!.count)}.',
                      style: Tokens.body.copyWith(color: Tokens.brand),
                    ),
                  ),
                  const SizedBox(height: Tokens.s2),
                ],
                if (_error != null) ...[
                  Text(_error!, style: Tokens.caption.copyWith(color: Tokens.danger)),
                  const SizedBox(height: Tokens.s2),
                ],
                if (_notice != null) ...[
                  Text(_notice!, style: Tokens.caption.copyWith(color: Tokens.success)),
                  const SizedBox(height: Tokens.s2),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _busy ? null : _runPreview,
                        child: const Text('معاينة العدد'),
                      ),
                    ),
                    const SizedBox(width: Tokens.s2),
                    Expanded(
                      child: FilledButton(
                        onPressed: _busy || _preview == null ? null : _send,
                        child: const Text('إرسال'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Tokens.s5),
                SectionHeader(title: 'الإذاعات السابقة'),
                if (_loadingHistory)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: Tokens.s3),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_history.isEmpty)
                  Text('لسه مفيش إذاعات.', style: Tokens.caption.copyWith(color: Tokens.inkFaint))
                else
                  ..._history.map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: Tokens.s3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.title, style: Tokens.h3),
                          Text(
                            '${b.audienceLabel} · ${b.recipientCount} مستلم · ${b.delivered} اتسلّم',
                            style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                          ),
                          if (b.sentAt != null)
                            Text(
                              '${b.sentAt!.year}-${b.sentAt!.month.toString().padLeft(2, '0')}-${b.sentAt!.day.toString().padLeft(2, '0')} ${b.sentAt!.hour.toString().padLeft(2, '0')}:${b.sentAt!.minute.toString().padLeft(2, '0')}',
                              style: Tokens.caption.copyWith(color: Tokens.inkFaint),
                            ),
                        ],
                      ),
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
