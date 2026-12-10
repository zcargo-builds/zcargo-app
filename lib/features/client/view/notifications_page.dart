import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../../orders/view/order_detail_page.dart';
import '../data/client_repository.dart';
import '../model/client_models.dart';

/// الإشعارات: قائمة من الخادم، والضغط على إشعار يعلّمه مقروءاً.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late Future<List<AppNotification>> _future = _load();

  Future<List<AppNotification>> _load() async {
    final r = await locator<ClientRepository>().notifications();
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

  /// الضغط على إشعار: يتعلّم مقروء، ولو الإشعار مرتبط بطلب بيفتح الطلب نفسه
  /// بدل ما يسب العميل يدور عليه.
  Future<void> _open(AppNotification n) async {
    await _markRead(n);
    final orderId = n.payload['order_id'];
    if (orderId is String && orderId.isNotEmpty && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => OrderDetailPage(orderId: orderId)),
      );
    }
  }

  Future<void> _markRead(AppNotification n) async {
    if (!n.unread) return;
    await locator<ClientRepository>().markNotificationRead(n.id);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return BrandScaffold(
      title: 'الإشعارات',
      subtitle: 'تحديثات شحناتك والتنبيهات',
      body: FutureBuilder<List<AppNotification>>(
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
          final list = snap.data ?? const <AppNotification>[];
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'لا توجد إشعارات',
              subtitle: 'ستظهر هنا تحديثات شحناتك والتنبيهات.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.separated(
              padding: const EdgeInsets.all(Tokens.s4),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: Tokens.s2),
              itemBuilder: (context, i) {
                final n = list[i];
                return Material(
                  color: n.unread ? Tokens.brandSoft : Tokens.surface,
                  borderRadius: BorderRadius.circular(Tokens.rLg),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Tokens.rLg),
                    onTap: () => _open(n),
                    child: Padding(
                      padding: const EdgeInsets.all(Tokens.s3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            n.unread ? Icons.mark_email_unread_outlined : Icons.mark_email_read_outlined,
                            color: n.unread ? Tokens.brand : Tokens.inkFaint,
                          ),
                          const SizedBox(width: Tokens.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(n.title, style: Tokens.body.copyWith(fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(n.body, style: Tokens.body),
                                if (n.createdAt != null) ...[
                                  const SizedBox(height: 4),
                                  Text(_when(n.createdAt!), style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  static String _when(DateTime d) =>
      '${d.day}/${d.month} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
