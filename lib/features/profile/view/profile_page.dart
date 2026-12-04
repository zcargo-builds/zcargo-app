import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/auth/user_role.dart';
import '../../uploads/view/upload_cards.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../client/data/client_repository.dart';
import '../../client/model/client_models.dart';
import '../../client/view/client_brand_header.dart';
import '../../client/view/client_greeting.dart';
import 'app_guide_page.dart';
import 'edit_profile_page.dart';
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
    final state = context.watch<SessionCubit>().state;
    final session = state is SessionActive ? state : null;
    final email = _profile?.email ?? session?.email ?? '';
    final displayName = (_profile?.fullName ?? '').trim();
    final initials = displayName.isNotEmpty
        ? String.fromCharCodes(displayName.runes.take(2))
        : (email.isEmpty ? 'ZC' : email.substring(0, 2).toUpperCase());

    final isClient = session?.effectiveRole == UserRole.client;
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: isClient ? null : AppBar(title: Text(l10n.profile)),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          if (isClient)
            ClientBrandHeader(
              title: l10n.profile,
              subtitleWidget: ClientGreeting(
                fallback: 'أهلاً بك',
                style: Tokens.caption.copyWith(color: const Color(0xFFB9C7DA)),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(Tokens.s4, isClient ? Tokens.s4 : Tokens.s2, Tokens.s4, Tokens.s8),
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
                        displayName.isNotEmpty ? displayName : (session?.effectiveRole.labelAr ?? '—'),
                        style: Tokens.h2,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayName.isNotEmpty
                            ? (session?.effectiveRole == UserRole.client
                                ? 'عميل'
                                : '${session?.effectiveRole.labelAr ?? ''} · ${_profile?.phone ?? email}')
                            : email,
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                        textDirection: displayName.isNotEmpty && session?.effectiveRole == UserRole.client
                            ? TextDirection.rtl
                            : TextDirection.ltr,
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
          if (_accessLabelAr(session) != null)
            _tile(
              icon: Icons.verified_user_outlined,
              title: 'نوع الحساب',
              subtitle: _accessLabelAr(session)!,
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
                  Text('مستنداتي', style: Tokens.h3),
                  const SizedBox(height: Tokens.s3),
                  const DriverDocumentsCard(),
                ],
              ),
            ),
          ],
          _tile(
            icon: Icons.edit_outlined,
            title: 'تعديل الملف الشخصي',
            subtitle: 'الاسم ورقم الهاتف',
            onTap: () async {
              await Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const EditProfilePage()));
              _load();
            },
          ),
          _tile(
            icon: Icons.settings_outlined,
            title: 'الإعدادات',
            subtitle: 'الحساب، العناوين، الإشعارات، الدعم',
            onTap: () async {
              await Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
              _load();
            },
          ),
          _tile(icon: Icons.language_outlined, title: l10n.language, subtitle: l10n.arabic),
          _tile(icon: Icons.notifications_none_rounded, title: l10n.notifications, subtitle: l10n.notificationsOn),
          _tile(
            icon: Icons.menu_book_outlined,
            title: 'دليل التطبيق',
            subtitle: 'كيف يعمل، والصور وتراخيصها',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AppGuidePage()),
            ),
          ),
          const SizedBox(height: Tokens.s5),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.read<SessionCubit>().signOut(),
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

  /// وصف عربي مقروء لنوع الحساب بدل أكواد الصلاحيات الخام.
  /// العميل العادي مالوش صف أصلاً؛ بيظهر لمدير الشركة أو موظفها أو الأدمن أو السواق.
  static String? _accessLabelAr(SessionActive? session) {
    if (session == null) return null;
    switch (session.effectiveRole) {
      case UserRole.platformAdmin:
        return 'مشغّل المنصة';
      case UserRole.driver:
        return 'سائق شريك';
      case UserRole.client:
        const elevated = <String>{'drivers.manage', 'pricing.manage', 'users.manage', 'orders.assign'};
        final has = session.permissions.any(elevated.contains);
        return has ? 'مدير شركة' : null;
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _tileBody(icon: icon, title: title, subtitle: subtitle, ltr: ltr),
    );
  }

  Widget _tileBody({
    required IconData icon,
    required String title,
    required String subtitle,
    bool ltr = false,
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
          const Icon(Icons.chevron_left, size: 18, color: Tokens.inkFaint),
        ],
      ),
    );
  }
}
