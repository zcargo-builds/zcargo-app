import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../../profile/view/profile_page.dart';
import '../data/admin_repository.dart';
import 'admin_broadcasts_page.dart';
import 'admin_money_page.dart';
import 'admin_partners_page.dart';
import 'admin_intl_pricing_page.dart';
import 'admin_pricing_page.dart';
import 'admin_rbac_page.dart';
import 'admin_scope.dart';
import 'admin_support_page.dart';

/// تبويب "المزيد": كل ما لا يستحق تبويبًا في الشريط السفلي.
/// يُجمَّع في مجموعتين واضحتين بدل شبكة أدوات مزدحمة فوق اللوحة.
class AdminMorePage extends StatelessWidget {
  const AdminMorePage({this.repository, super.key});

  final AdminRepository? repository;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? AdminScope.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SafeArea(
            bottom: false,
            child: BrandHeader(title: 'المزيد', subtitle: 'العمليات والإعدادات'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, Tokens.s6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: 'العمليات اليومية'),
                _MoreRow(
                  icon: Icons.payments_outlined,
                  tone: IconTone.warning,
                  title: 'النقدية والتحصيل',
                  subtitle: 'تحصيلات COD، النقص عند السائقين، والتسوية',
                  onTap: () => _open(context, AdminScope(repository: repo, child: const AdminMoneyPage())),
                ),
                const SizedBox(height: Tokens.s2),
                _MoreRow(
                  icon: Icons.support_agent_outlined,
                  tone: IconTone.info,
                  title: 'الدعم',
                  subtitle: 'تذاكر العملاء ومشاكل السواقين في صندوق واحد',
                  onTap: () => _open(context, AdminSupportPage(repository: repo)),
                ),
                const SizedBox(height: Tokens.s2),
                _MoreRow(
                  icon: Icons.how_to_reg_outlined,
                  tone: IconTone.success,
                  title: 'طلبات الشراكة',
                  subtitle: 'السواقين الجدد: موافقة تفعّل الحساب، ورفض محفوظ بسببه',
                  onTap: () => _open(context, AdminPartnersPage(repository: repo)),
                ),
                const SizedBox(height: Tokens.s2),
                _MoreRow(
                  icon: Icons.campaign_outlined,
                  tone: IconTone.brand,
                  title: 'إشعار مخصص',
                  subtitle: 'إذاعة لعملاء الشركة أو المنصة، بمعاينة العدد وسجل بالإرسال',
                  onTap: () => _open(context, AdminBroadcastsPage(repository: repo)),
                ),
                const SizedBox(height: Tokens.s5),
                SectionHeader(title: 'الإعدادات'),
                _MoreRow(
                  icon: Icons.price_change_outlined,
                  tone: IconTone.brand,
                  title: 'أسعار الشحن',
                  subtitle: 'أساس الرحلة، الكيلومتر لكل فئة، الانتظار، والضريبة — لكل شركة',
                  onTap: () => _open(context, AdminPricingPage(repository: repo)),
                ),
                const SizedBox(height: Tokens.s2),
                _MoreRow(
                  icon: Icons.public_outlined,
                  tone: IconTone.brand,
                  title: 'أسعار النقل الدولي',
                  subtitle: 'الوجهات بعملتها، الورقات للمجمد والجاف، وسعر الدولار',
                  onTap: () => _open(context, AdminIntlPricingPage(repository: repo)),
                ),
                const SizedBox(height: Tokens.s2),
                _MoreRow(
                  icon: Icons.shield_outlined,
                  tone: IconTone.neutral,
                  title: 'الأدوار والصلاحيات',
                  subtitle: 'مين عنده أي دور، ومنح أو سحب دور بسبب مكتوب',
                  onTap: () => _open(context, AdminRbacPage(repository: repo)),
                ),
                const SizedBox(height: Tokens.s5),
                SectionHeader(title: 'الحساب'),
                _MoreRow(
                  icon: Icons.person_outline,
                  tone: IconTone.neutral,
                  title: 'حسابي',
                  subtitle: 'بياناتك، اللغة، وتسجيل الخروج',
                  onTap: () => _open(context, const ProfilePage()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final IconTone tone;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surfaceMuted,
      borderRadius: BorderRadius.circular(Tokens.rMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(Tokens.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rMd),
            border: Border.all(color: Tokens.line),
          ),
          child: Row(
            children: [
              ZcIconTile(icon: icon, tone: tone, size: 38, iconSize: 18),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Tokens.h3),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: Tokens.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}
