import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/client_repository.dart';
import '../model/client_models.dart';

/// الدعم: تذاكر المستخدم وإنشاء تذكرة جديدة.
class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  late Future<List<SupportTicket>> _future = _load();

  Future<List<SupportTicket>> _load() async {
    final r = await locator<ClientRepository>().tickets();
    final v = r.valueOrNull;
    if (v == null) throw StateError('load failed');
    return v;
  }

  void _reload() {
    final next = _load();
    setState(() {
      _future = next;
    });
  }

  Future<void> _newTicket() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _TicketSheet(),
    );
    if (ok == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: 'الدعم', showBack: true, height: 96),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newTicket,
        icon: const Icon(Icons.support_agent_outlined),
        label: const Text('تذكرة جديدة'),
      ),
      body: FutureBuilder<List<SupportTicket>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'تعذّر التحميل',
              subtitle: 'تأكد من الاتصال بالإنترنت ثم حاول مرة أخرى.',
              actionLabel: 'إعادة المحاولة',
              onAction: _reload,
            );
          }
          final list = snap.data ?? const <SupportTicket>[];
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.support_agent_outlined,
              title: 'لا توجد تذاكر',
              subtitle: 'افتح تذكرة وسيرد عليك فريق زد كارجو.',
              actionLabel: 'تذكرة جديدة',
              onAction: _newTicket,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(Tokens.s4),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: Tokens.s2),
            itemBuilder: (context, i) {
              final t = list[i];
              return Container(
                decoration: BoxDecoration(
                  color: Tokens.surface,
                  borderRadius: BorderRadius.circular(Tokens.rLg),
                ),
                child: ListTile(
                  leading: Icon(
                    t.status == 'closed' ? Icons.task_alt : Icons.chat_bubble_outline,
                    color: t.status == 'closed' ? Tokens.success : Tokens.brand,
                  ),
                  title: Text(t.subject, style: Tokens.h3),
                  subtitle: Text(t.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Text(
                    switch (t.status) {
                      'answered' => 'تم الرد',
                      'closed' => 'مغلقة',
                      _ => 'مفتوحة',
                    },
                    style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _TicketSheet extends StatefulWidget {
  const _TicketSheet();

  @override
  State<_TicketSheet> createState() => _TicketSheetState();
}

class _TicketSheetState extends State<_TicketSheet> {
  final _subject = TextEditingController();
  final _body = TextEditingController();
  bool _busy = false;

  bool get _valid => _subject.text.trim().length >= 3 && _body.text.trim().length >= 5;

  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_valid) return;
    setState(() => _busy = true);
    final r = await locator<ClientRepository>().createTicket(
      subject: _subject.text.trim(),
      body: _body.text.trim(),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.isSuccess) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال التذكرة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: Tokens.s4,
        right: Tokens.s4,
        top: Tokens.s4,
        bottom: MediaQuery.of(context).viewInsets.bottom + Tokens.s4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تذكرة دعم', style: Tokens.h2),
          const SizedBox(height: Tokens.s3),
          TextField(
            controller: _subject,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'الموضوع',
              helperText: '3 أحرف على الأقل',
            ),
          ),
          const SizedBox(height: Tokens.s3),
          TextField(
            controller: _body,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'التفاصيل',
              helperText: '5 أحرف على الأقل',
            ),
          ),
          const SizedBox(height: Tokens.s4),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _busy || !_valid ? null : _send,
              child: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('إرسال'),
            ),
          ),
        ],
      ),
    );
  }
}
