import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/auth/sign_out.dart';
import '../../../core/auth/user_role.dart';
import '../../uploads/view/upload_cards.dart';
import '../../../core/di/locator.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../client/data/client_repository.dart';
import '../../client/model/client_models.dart';
import '../../client/view/client_brand_header.dart';
import '../../client/view/client_greeting.dart';
import '../../client/view/notifications_page.dart';
import 'app_guide_page.dart';
import 'edit_profile_page.dart';
import 'language_sheet.dart';
import 'settings_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  ClientProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // الملف الشخصي تحسين لا شرط: لو تعذر الجلب (شبكة أو انقطاع) تظل الصفحة تعمل ببيانات الجلسة.
    try {
      final r = await locator<ClientRepository>().profile();
      if (!mounted) return;
      setState(() => _profile = r.valueOrNull);
    } catch (_) {
      if (!mounted) return;
      setState(() => _profile = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = context.watch<LocaleCubit>().state.languageCode;
    final state = context.watch<SessionCubit>().state;
    final session = state is SessionActive ? state : null;
    final email = _profile?.email ?? session?.email ?? '';
    final displayName = (_profile?.fullName ?? '').trim();
    final initials = displayName.isNotEmpty
        ? String.fromCharCodes(displayName.runes.take(2))
        : (email.isEmpty ? 'ZC' : email.substring(0, 2).toUpperCase());
    final roleLabel = session?.effectiveRole.labelForLang(lang) ?? '—';
    final accessLabel = _accessLabel(session, l10n);

    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ClientBrandHeader(
              title: l10n.profile,
              subtitleWidget: ClientGreeting(
                fallback: l10n.welcomeFallback,
                style: Tokens.caption.copyWith(color: const Color(0xFFB9C7DA)),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, Tokens.s8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          Container(
            padding: const EdgeInsets.all(Tokens.s4),
            decoration: BoxDecoration(
              color: Tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(Tokens.rLg),
              border: Border.all(color: Tokens.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [Tokens.brand, Tokens.brandDeep],
                    ),
                    borderRadius: BorderRadius.circular(Tokens.rLg),
                  ),
                  child: Text(initials, style: Tokens.h2.copyWith(color: Colors.white)),
                ),
                const SizedBox(width: Tokens.s4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName.isNotEmpty ? displayName : roleLabel,
                        style: Tokens.h2,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayName.isNotEmpty
                            ? (session?.effectiveRole == UserRole.client
                                ? l10n.roleClient
                                : '$roleLabel · ${_profile?.phone ?? email}')
                            : email,
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                        textDirection: email.contains('@') && displayName.isEmpty
                            ? TextDirection.ltr
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Tokens.s5),
          if (session?.companyId != null)
            _tile(
              icon: Icons.business_outlined,
              title: l10n.company,
              subtitle: session!.companyName ?? '—',
            ),
          if (accessLabel != null)
            _tile(
              icon: Icons.verified_user_outlined,
              title: l10n.accountType,
              subtitle: accessLabel,
            ),
          if (session?.effectiveRole == UserRole.driver) ...[
            const SizedBox(height: Tokens.s2),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Tokens.s4),
              decoration: BoxDecoration(
                color: Tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(Tokens.rLg),
                border: Border.all(color: Tokens.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.myDocuments, style: Tokens.h3),
                  const SizedBox(height: Tokens.s3),
                  const DriverDocumentsCard(),
                ],
              ),
            ),
          ],
          _tile(
            icon: Icons.edit_outlined,
            title: l10n.editProfile,
            subtitle: l10n.editProfileSubtitle,
            onTap: () async {
              await Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const EditProfilePage()));
              _load();
            },
          ),
          _tile(
            icon: Icons.settings_outlined,
            title: l10n.settingsTitle,
            subtitle: l10n.settingsSubtitle,
            onTap: () async {
              await Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
              _load();
            },
          ),
          _tile(
            icon: Icons.language_outlined,
            title: l10n.language,
            subtitle: lang == 'en' ? l10n.english : l10n.arabic,
            onTap: () => showLanguageSheet(context),
          ),
          _tile(
            icon: Icons.notifications_none_rounded,
            title: l10n.notifications,
            subtitle: l10n.notificationsOn,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const NotificationsPage()),
            ),
          ),
          _tile(
            icon: Icons.menu_book_outlined,
            title: l10n.appGuide,
            subtitle: l10n.appGuideSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AppGuidePage()),
            ),
          ),
          const SizedBox(height: Tokens.s5),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => confirmSignOut(context, actionLabel: l10n.logout),
              icon: const Icon(Icons.logout_rounded, size: 18, color: Tokens.danger),
              label: Text(l10n.logout, style: Tokens.h3.copyWith(color: Tokens.danger)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Tokens.line)),
            ),
          ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// وصف مقروء لنوع الحساب بدل أكواد الصلاحيات الخام.
  static String? _accessLabel(SessionActive? session, AppLocalizations l10n) {
    if (session == null) return null;
    switch (session.effectiveRole) {
      case UserRole.platformAdmin:
        return l10n.rolePlatformOperator;
      case UserRole.driver:
        return l10n.rolePartnerDriver;
      case UserRole.client:
        const elevated = <String>{'drivers.manage', 'pricing.manage', 'users.manage', 'orders.assign'};
        final has = session.permissions.any(elevated.contains);
        return has ? l10n.roleCompanyManager : null;
      default:
        return null;
    }
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    bool ltr = false,
    VoidCallback? onTap,
  }) {
    final body = _tileBody(
      icon: icon,
      title: title,
      subtitle: subtitle,
      ltr: ltr,
      showChevron: onTap != null,
    );
    if (onTap == null) return body;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: body,
    );
  }

  Widget _tileBody({
    required IconData icon,
    required String title,
    required String subtitle,
    bool ltr = false,
    bool showChevron = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: Tokens.s3),
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Tokens.rSm)),
            child: Icon(icon, size: 19, color: Tokens.brand),
          ),
          const SizedBox(width: Tokens.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                Text(
                  subtitle,
                  style: Tokens.body.copyWith(fontWeight: FontWeight.w600),
                  textDirection: ltr ? TextDirection.ltr : null,
                ),
              ],
            ),
          ),
          // chevron_right + matchTextDirection → points left in RTL (forward).
          if (showChevron) const Icon(Icons.chevron_right, size: 18, color: Tokens.inkFaint),
        ],
      ),
    );
  }
}
