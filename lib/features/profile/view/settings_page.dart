import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/auth/sign_out.dart';
import '../../../core/auth/user_role.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionCubit>().state;
    final email = session is SessionActive ? (session.email ?? '') : '';
    final role = session is SessionActive ? session.effectiveRole : null;
    // العناوين المحفوظة معناها للعميل اللي بيطلب شحنات. السواق والأدمن مالهمش
    // فيها حاجة، وكانت بتظهرلهم كأنها إعداد مطلوب منهم.
    final showsAddresses = role == null ||
        role == UserRole.client ||
        role == UserRole.companyAdmin ||
        role == UserRole.dispatcher;
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: l10n.settingsTitle, showBack: true, height: 96),
      ),
      body: ListView(
        padding: Tokens.pagePadding,
        children: [
          _section(l10n.settingsSectionAccount),
          _row(
            icon: Icons.person_outline,
            title: l10n.settingsProfile,
            subtitle: _loading ? '…' : (_profile?.fullName.isNotEmpty == true ? _profile!.fullName : l10n.settingsNameUnset),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfilePage()));
              _load();
            },
          ),
          _row(
            icon: Icons.alternate_email,
            title: l10n.settingsEmail,
            subtitle: email.isEmpty ? '—' : email,
            ltr: true,
          ),
          _row(
            icon: Icons.phone_outlined,
            title: l10n.settingsPhone,
            subtitle: (_profile?.phone ?? '').isEmpty ? l10n.settingsPhoneMissing : _profile!.phone!,
            ltr: true,
          ),
          _row(
            icon: Icons.badge_outlined,
            title: 'نوع الحساب',
            subtitle: role?.labelAr ?? '—',
          ),
          const SizedBox(height: Tokens.s4),
          _section(l10n.settingsSectionService),
          if (showsAddresses)
            _row(
              icon: Icons.place_outlined,
              title: l10n.settingsAddresses,
              subtitle: l10n.settingsAddressesSubtitle,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddressesPage())),
            ),
          _row(
            icon: Icons.notifications_none_rounded,
            title: l10n.settingsNotifications,
            subtitle: _unread > 0 ? l10n.settingsUnread(_unread) : l10n.settingsNoNew,
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsPage()));
              _load();
            },
          ),
          _row(
            icon: Icons.tune_rounded,
            title: l10n.settingsNotifPrefs,
            subtitle: l10n.settingsNotifPrefsSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationPreferencesPage()),
            ),
          ),
          _row(
            icon: Icons.support_agent_outlined,
            title: l10n.settingsSupport,
            subtitle: l10n.settingsSupportSubtitle,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupportPage())),
          ),
          const SizedBox(height: Tokens.s4),
          _section(l10n.settingsSectionApp),
          _row(
            icon: Icons.menu_book_outlined,
            title: l10n.settingsGuide,
            subtitle: l10n.settingsGuideSubtitle,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppGuidePage())),
          ),
          _row(
            icon: Icons.language_outlined,
            title: l10n.settingsLanguage,
            subtitle: l10n.settingsLanguageValue,
          ),
          _row(
            icon: Icons.info_outline,
            title: l10n.settingsAbout,
            subtitle: l10n.settingsAboutSubtitle,
          ),
          const SizedBox(height: Tokens.s5),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => confirmSignOut(context, actionLabel: l10n.settingsSignOut),
              icon: const Icon(Icons.logout_rounded, size: 18, color: Tokens.danger),
              label: Text(l10n.settingsSignOut, style: Tokens.h3.copyWith(color: Tokens.danger)),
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
