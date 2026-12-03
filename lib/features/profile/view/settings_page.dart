import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../client/data/client_repository.dart';
import '../../client/model/client_models.dart';
import '../../client/view/addresses_page.dart';
import '../../client/view/notifications_page.dart';
import '../../client/view/support_page.dart';
import 'app_guide_page.dart';
import 'notification_preferences_page.dart';
import 'edit_profile_page.dart';

/// الإعدادات: الحساب، العناوين، الإشعارات، الدعم، عن التطبيق، والخروج.
/// كل بند هنا مربوط بشيء حقيقي في الخادم أو التطبيق — لا مفاتيح صورية.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  ClientProfile? _profile;
  int _unread = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final client = locator<ClientRepository>();
    final profile = await client.profile();
    final notifications = await client.notifications();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _profile = profile.valueOrNull;
      final list = notifications.valueOrNull;
      _unread = list == null ? 0 : list.where((n) => n.unread).length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final email = session is SessionActive ? (session.email ?? '') : '';
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: AppBar(title: const Text('الإعدادات'), backgroundColor: Tokens.surface),
      body: ListView(
        padding: Tokens.pagePadding,
        children: [
          _section('الحساب'),
          _row(
            icon: Icons.person_outline,
            title: 'الملف الشخصي',
            subtitle: _loading ? '…' : (_profile?.fullName.isNotEmpty == true ? _profile!.fullName : 'لم يُحدد الاسم'),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfilePage()));
              _load();
            },
          ),
          _row(
            icon: Icons.alternate_email,
            title: 'البريد الإلكتروني',
            subtitle: email.isEmpty ? '—' : email,
            ltr: true,
          ),
          _row(
            icon: Icons.phone_outlined,
            title: 'رقم الهاتف',
            subtitle: (_profile?.phone ?? '').isEmpty ? 'لم يُضف' : _profile!.phone!,
            ltr: true,
          ),
          const SizedBox(height: Tokens.s4),
          _section('الخدمة'),
          _row(
            icon: Icons.place_outlined,
            title: 'العناوين المحفوظة',
            subtitle: 'الاستلام والتسليم',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddressesPage())),
          ),
          _row(
            icon: Icons.notifications_none_rounded,
            title: 'الإشعارات',
            subtitle: _unread > 0 ? '$_unread غير مقروء' : 'لا جديد',
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsPage()));
              _load();
            },
          ),
          _row(
            icon: Icons.tune_rounded,
            title: 'تفضيلات الإشعارات',
            subtitle: 'اختار اللي يوصلك وإيه لأ',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationPreferencesPage()),
            ),
          ),
          _row(
            icon: Icons.support_agent_outlined,
            title: 'الدعم',
            subtitle: 'تذاكر ومتابعة',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupportPage())),
          ),
          const SizedBox(height: Tokens.s4),
          _section('التطبيق'),
          _row(
            icon: Icons.menu_book_outlined,
            title: 'دليل التطبيق',
            subtitle: 'كيف يعمل، والصور وتراخيصها',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppGuidePage())),
          ),
          _row(
            icon: Icons.language_outlined,
            title: 'اللغة',
            subtitle: 'العربية',
          ),
          _row(
            icon: Icons.info_outline,
            title: 'عن زد كارجو',
            subtitle: 'الإصدار 1.0.0',
          ),
          const SizedBox(height: Tokens.s5),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.read<SessionCubit>().signOut(),
              icon: const Icon(Icons.logout_rounded, size: 18, color: Tokens.danger),
              label: Text('تسجيل الخروج', style: Tokens.h3.copyWith(color: Tokens.danger)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Tokens.line)),
            ),
          ),
          const SizedBox(height: Tokens.s4),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: Tokens.s2, top: Tokens.s2),
        child: Text(title, style: Tokens.caption.copyWith(color: Tokens.inkSoft, fontWeight: FontWeight.w600)),
      );

  Widget _row({
    required IconData icon,
    required String title,
    required String subtitle,
    bool ltr = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: Tokens.s2),
        padding: const EdgeInsets.all(Tokens.s3),
        decoration: BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.rMd),
          border: Border.all(color: Tokens.line),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: Tokens.brandSoft, borderRadius: BorderRadius.circular(Tokens.rSm)),
              child: Icon(icon, size: 18, color: Tokens.brandDeep),
            ),
            const SizedBox(width: Tokens.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Tokens.body.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    textDirection: ltr ? TextDirection.ltr : null,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onTap != null) const Icon(Icons.chevron_left, size: 18, color: Tokens.inkFaint),
          ],
        ),
      ),
    );
  }
}
