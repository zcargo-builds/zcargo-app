import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/assets/images.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../wallet/view/wallet_page.dart';
import '../data/client_repository.dart';
import '../model/client_models.dart';
import 'addresses_page.dart';
import 'client_tracking_tab.dart';
import 'create_order_page.dart';
import '../flow/service_flow.dart';
import 'drafts_strip.dart';
import 'service_order_page.dart';
import 'notifications_page.dart';
import 'support_page.dart';

/// كحلي زد كارجو — لون الهيدر والشريط السفلي.
const Color zNavy = Color(0xFF0E1B2C);
const Color zNavySoft = Color(0xFF1B2E47);
const Color zNavyLine = Color(0xFFB9C7DA);

/// الصفحة الرئيسية للعميل: هيدر كحلي منحني فيه شعار البراند والاسم، بانر، خدمات، ونداء طلب شحنة.
class ClientHomePage extends StatelessWidget {
  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final email = session is SessionActive ? session.email : null;
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(email: email),
          const Padding(
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s2, Tokens.s4, 0),
            child: _HeroBanner(),
          ),
          const DraftsStrip(),
          const Padding(
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
            child: ClientWalletLinks(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, 0),
            child: _ServicesGrid(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
            child: _InternationalTile(onTap: () => _openOrder(context, international: true)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, 0),
            child: _CtaButton(onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ServiceOrderPage(kind: ServiceKind.freight)))),
          ),
          const SizedBox(height: Tokens.s8 + Tokens.s4),
        ],
      ),
    );
  }

  static void _openOrder(
    BuildContext context, {
    bool international = false,
    String? truckTypeCode,
    String? cargoHint,
  }) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CreateOrderPage(
        international: international,
        truckTypeCode: truckTypeCode,
        cargoHint: cargoHint,
      ),
    ));
  }
}

/// هيدر: شريط كحلي منحن، شعار زد كارجو على المساحة البيضاء، الجرس، والاسم الحقيقي من الخادم.
class _Header extends StatelessWidget {
  const _Header({required this.email});

  final String? email;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: top + 220,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _CurvedHeaderClipper(),
              child: Container(
                height: 164,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [zNavySoft, zNavy],
                  ),
                ),
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Transform.translate(
                    offset: const Offset(-34, -46),
                    child: const _HeaderArc(),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: top + 8,
            left: Tokens.s4,
            right: Tokens.s4,
            child: const Row(
              children: [_BellButton()],
            ),
          ),
          // الشعار على الحافة البيضاء المنحنية كما في الموكاب.
          Positioned(
            top: top + 50,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Color(0x260E1B2C), blurRadius: 20, offset: Offset(0, 10))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(ZcImages.brandLogoFull, height: 96, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Positioned(
            top: top + 164,
            left: Tokens.s4,
            right: Tokens.s4,
            child: _GreetingName(email: email),
          ),
        ],
      ),
    );
  }
}

class _HeaderArc extends StatelessWidget {
  const _HeaderArc();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Tokens.brand.withValues(alpha: 0.28), width: 18),
      ),
    );
  }
}

class _CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 34)
      ..quadraticBezierTo(size.width / 2, size.height + 30, size.width, size.height - 34)
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// الاسم من ملف الحساب على الخادم (نفس مصدر صفحة الحساب).
class _GreetingName extends StatefulWidget {
  const _GreetingName({this.email});

  final String? email;

  @override
  State<_GreetingName> createState() => _GreetingNameState();
}

class _GreetingNameState extends State<_GreetingName> {
  String? _name;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await locator<ClientRepository>().profile();
      final name = (r.valueOrNull?.fullName ?? '').trim();
      if (!mounted) return;
      if (name.isNotEmpty) setState(() => _name = name);
    } catch (_) {
      // الاسم تحسين لا شرط: لو فشل الجلب تظل الصفحة تعمل بترحيب عام.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = _name;
    return Column(
      children: [
        Text(
          name == null ? l10n.clientHomeGreeting : l10n.clientHomeGreetingName(name),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Tokens.h2.copyWith(color: zNavy, fontWeight: FontWeight.w800, fontSize: 19),
        ),
        const SizedBox(height: 2),
        Text(l10n.clientHomePrompt,
            textAlign: TextAlign.center,
            style: Tokens.caption.copyWith(color: Tokens.inkSoft),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

/// جرس الإشعارات مع شارة عدد غير المقروء — الرقم من الخادم، ولا شارة لو مفيش جديد.
class _BellButton extends StatefulWidget {
  const _BellButton();

  @override
  State<_BellButton> createState() => _BellButtonState();
}

class _BellButtonState extends State<_BellButton> {
  late Future<int> _unread = _load();

  Future<int> _load() async {
    try {
      final result = await locator<ClientRepository>().notifications();
      final list = result.valueOrNull ?? const <AppNotification>[];
      return list.where((n) => n.unread).length;
    } catch (_) {
      return 0;
    }
  }

  Future<void> _open() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsPage()),
    );
    if (!mounted) return;
    setState(() => _unread = _load());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: _unread,
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Semantics(
              button: true,
              label: count > 0 ? 'الإشعارات، $count غير مقروء' : 'الإشعارات',
              child: InkWell(
              onTap: _open,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                ),
                child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 22),
              ),
              ),
            ),
            if (count > 0)
              Positioned(
                left: -2,
                top: -3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Tokens.brand,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: zNavy, width: 1.5),
                  ),
                  child: Text(
                    count > 9 ? '٩+' : '$count',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// بانر البراند: صورة الشاحنة مع العنوان المدمج فيها كما في الموكاب.
class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 148,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Tokens.rXl),
        boxShadow: const [BoxShadow(color: Color(0x260E1B2C), blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Tokens.rXl),
        child: Image.asset(
          ZcImages.brandHeroTruck,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (_, __, ___) => Container(
            color: zNavy,
            alignment: Alignment.center,
            child: Text(AppLocalizations.of(context).clientHomeHeroFallback,
                style: const TextStyle(color: Colors.white)),
          ),
        ),
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid();

  /// الخدمات المعتمدة + مدخلين حقيقيين يكملان الشبكة ثلاثية الأعمدة.
  static List<({IconData icon, String title, String subtitle})> _services(AppLocalizations l10n) => [
    (icon: Icons.chair_rounded, title: l10n.clientHomeServiceFurniture, subtitle: l10n.clientHomeServiceFurnitureSub),
    (icon: Icons.alt_route_rounded, title: l10n.clientHomeServiceGovernorates, subtitle: l10n.clientHomeServiceGovernoratesSub),
    (icon: Icons.inventory_2_rounded, title: l10n.clientHomeServiceParcel, subtitle: l10n.clientHomeServiceParcelSub),
    (icon: Icons.local_shipping_rounded, title: l10n.clientHomeServiceFreight, subtitle: l10n.clientHomeServiceFreightSub),
    (icon: Icons.map_rounded, title: l10n.clientHomeServiceTracking, subtitle: l10n.clientHomeServiceTrackingSub),
    (icon: Icons.support_agent_rounded, title: l10n.clientHomeServiceSupport, subtitle: l10n.clientHomeServiceSupportSub),
  ];


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final services = _services(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Tokens.brand, Tokens.brandDeep]),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Text(l10n.clientHomeServices, style: Tokens.h3.copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: Tokens.s3),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: Tokens.s2,
          crossAxisSpacing: Tokens.s2,
          childAspectRatio: 0.92,
          children: [
            for (var i = 0; i < services.length; i++)
              _ServiceTile(
                icon: services[i].icon,
                title: services[i].title,
                subtitle: services[i].subtitle,
                onTap: () => _onTap(context, i),
              ),
          ],
        ),
      ],
    );
  }

  static void _onTap(BuildContext context, int i) {
    final nav = Navigator.of(context);
    switch (i) {
      case 0:
        nav.push(MaterialPageRoute<void>(builder: (_) => const ServiceOrderPage(kind: ServiceKind.furniture)));
      case 1:
        nav.push(MaterialPageRoute<void>(builder: (_) => const ServiceOrderPage(kind: ServiceKind.governorates)));
      case 2:
        nav.push(MaterialPageRoute<void>(builder: (_) => const ServiceOrderPage(kind: ServiceKind.parcel)));
      case 3:
        nav.push(MaterialPageRoute<void>(builder: (_) => const ServiceOrderPage(kind: ServiceKind.freight)));
      case 4:
        nav.push(MaterialPageRoute<void>(builder: (_) => const ClientTrackingTab()));
      default:
        nav.push(MaterialPageRoute<void>(builder: (_) => const SupportPage()));
    }
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: Tokens.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rLg),
            border: Border.all(color: Tokens.line),
            boxShadow: const [BoxShadow(color: Color(0x080E1B2C), blurRadius: 8, offset: Offset(0, 3))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFFFF8A3D), Tokens.brand, Tokens.brandDeep],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Tokens.brand.withValues(alpha: 0.32), blurRadius: 12, offset: const Offset(0, 5)),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Tokens.caption.copyWith(fontWeight: FontWeight.w800, fontSize: 12.5, color: Tokens.ink)),
              const SizedBox(height: 1),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft, fontSize: 9.5)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InternationalTile extends StatelessWidget {
  const _InternationalTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rLg),
            border: Border.all(color: const Color(0x33FF6A00)),
            boxShadow: const [BoxShadow(color: Color(0x140E1B2C), blurRadius: 14, offset: Offset(0, 6))],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(ZcImages.brandIntlTruck, width: 96, height: 66, fit: BoxFit.cover),
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.clientHomeIntlShipping,
                        style: Tokens.body.copyWith(fontWeight: FontWeight.w800, fontSize: 15, color: zNavy)),
                    Text(l10n.clientHomeIntlShippingSub,
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: Tokens.brand),
            ],
          ),
        ),
      ),
    );
  }
}

class _CtaButton extends StatelessWidget {
  const _CtaButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Tokens.rLg),
          gradient: const LinearGradient(colors: [Color(0xFFFF7A2F), Tokens.brand, Tokens.brandDeep]),
          boxShadow: [BoxShadow(color: Tokens.brand.withValues(alpha: 0.38), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(Tokens.rLg),
            onTap: onTap,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.clientHomeOrderNow,
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                  SizedBox(width: Tokens.s2),
                  Icon(Icons.arrow_back, color: Colors.white, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// مدخل المحفظة والعناوين — مكانها هنا بعد ما خرجت من شريط التبويبات حسب الموكاب.
class ClientWalletLinks extends StatelessWidget {
  const ClientWalletLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final links = <({IconData icon, String title, Widget page})>[
      (icon: Icons.account_balance_wallet_outlined, title: 'المحفظة', page: const WalletPage()),
      (icon: Icons.place_outlined, title: 'العناوين', page: const AddressesPage()),
    ];
    return Row(
      children: links
          .map((l) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Material(
                    color: Tokens.surface,
                    borderRadius: BorderRadius.circular(Tokens.rLg),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Tokens.rLg),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => l.page)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: Tokens.s3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Tokens.rLg),
                          border: Border.all(color: Tokens.line),
                        ),
                        child: Column(
                          children: [
                            Icon(l.icon, size: 20, color: Tokens.brand),
                            const SizedBox(height: 6),
                            Text(l.title, style: Tokens.caption.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ))
          .toList(growable: false),
    );
  }
}
