import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../client/data/client_repository.dart';
import '../../client/model/notification_prefs.dart';

/// تفضيلات الإشعارات: مفتاح لكل فئة، بيتحكم في كل قنواتها مرة واحدة.
/// المفتاح بيتحفظ على الخادم فوراً، ولو الحفظ فشل بيرجع لحاله.
class NotificationPreferencesPage extends StatefulWidget {
  const NotificationPreferencesPage({super.key});

  @override
  State<NotificationPreferencesPage> createState() => _NotificationPreferencesPageState();
}

class _NotificationPreferencesPageState extends State<NotificationPreferencesPage> {
  List<NotificationCategoryPref> _items = const <NotificationCategoryPref>[];
  bool _loading = true;
  String? _error;
  String? _saving;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await locator<ClientRepository>().notificationPreferences();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _items = r.valueOrNull ?? const <NotificationCategoryPref>[];
      _error = r.errorOrNull?.code;
    });
  }

  Future<void> _toggle(NotificationCategoryPref item, bool on) async {
    final repo = locator<ClientRepository>();
    setState(() => _saving = item.category);
    String? failure;
    // بنحفظ القنوات المتاحة بس: القناة اللي مفيش لها مزوّد مالهاش تفضيل يُحفظ.
    for (final channel in item.availableChannels) {
      final r = await repo.setNotificationPreference(category: item.category, channel: channel, enabled: on);
      failure ??= r.errorOrNull?.code;
    }
    if (!mounted) return;
    setState(() => _saving = null);
    if (failure != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر حفظ التفضيل ($failure)')));
      await _load();
      return;
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: 'تفضيلات الإشعارات', showBack: true, height: 96),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Padding(
                  padding: Tokens.pagePadding,
                  child: ZcStateStrip(
                    title: 'تعذر تحميل التفضيلات',
                    message: _error == null ? 'لا توجد فئات' : 'تعذّر تحميل الإعدادات. جرّب تاني.',
                    icon: Icons.notifications_off_outlined,
                    tone: IconTone.danger,
                  ),
                )
              : ListView(
                  padding: Tokens.pagePadding,
                  children: [
                    Text(
                      'لو قفلت فئة، مفيش إشعار منها هيتسجل ولا هيتبعت على أي قناة.',
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    ),
                    if (_items.any((i) => i.unavailableChannels.isNotEmpty)) ...[
                      const SizedBox(height: Tokens.s2),
                      Text(
                        'واتساب والرسائل مش متاحين حالياً: مفيش مزوّد مربوط بيهم، فمش هتوصلك رسالة عليهم لحد ما يتفعّلوا.',
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                      ),
                    ],
                    const SizedBox(height: Tokens.s3),
                    for (final item in _items)
                      Container(
                        margin: const EdgeInsets.only(bottom: Tokens.s2),
                        padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s2),
                        decoration: BoxDecoration(
                          color: Tokens.surface,
                          borderRadius: BorderRadius.circular(Tokens.rLg),
                          border: Border.all(color: Tokens.line),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.labelAr, style: Tokens.h3),
                                  Text(
                                    item.channels.keys
                                        .map((c) => isAvailable(item, c) ? _channelAr(c) : '${_channelAr(c)} (مش متاح)')
                                        .join(' · '),
                                    style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                                  ),
                                ],
                              ),
                            ),
                            if (_saving == item.category)
                              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            else
                              Switch(
                                value: item.allEnabled,
                                onChanged: (v) => _toggle(item, v),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }

  bool isAvailable(NotificationCategoryPref item, String channel) => item.isAvailable(channel);

  String _channelAr(String channel) => switch (channel) {
        'whatsapp' => 'واتساب',
        'sms' => 'رسائل',
        'push' => 'إشعارات فورية',
        'email' => 'بريد',
        _ => channel,
      };
}
