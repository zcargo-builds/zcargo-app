import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/assets/images.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/brand/logo_mark.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../wallet/view/wallet_page.dart';
import '../data/client_repository.dart';
import '../model/client_models.dart';
import 'addresses_page.dart';
import 'create_order_page.dart';
import 'notifications_page.dart';
import 'support_page.dart';

/// كحلي زد كارجو — لون الهيدر والشريط السفلي.
const Color zNavy = Color(0xFF0E1B2C);
const Color zNavySoft = Color(0xFF1B2E47);
const Color zNavyLine = Color(0xFFB9C7DA);

/// الصفحة الرئيسية للعميل: هيدر كحلي منحني فيه الشعار والاسم، بانر، خدمات، ونداء طلب شحنة.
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
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, 0),
            child: _HeroBanner(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s5, Tokens.s4, 0),
            child: _ServicesGrid(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
            child: _InternationalTile(onTap: () => _openOrder(context, international: true)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s5, Tokens.s4, 0),
            child: _CtaButton(onTap: () => _openOrder(context)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, Tokens.s8 + Tokens.s4),
            child: _QuickLinks(),
          ),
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

/// هيدر كحلي بحافة بيضاء منحنية: الشعار، الاسم الحقيقي من الخادم، وجرس الإشعارات.
class _Header extends StatelessWidget {
  const _Header({required this.email});

  final String? email;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipPath(
      clipper: _CurvedHeaderClipper(),
      child: Container(
        padding: EdgeInsets.fromLTRB(Tokens.s4, top + Tokens.s3, Tokens.s4, Tokens.s6 + Tokens.s4),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [zNavySoft, zNavy],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Tokens.rMd),
                          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))],
                        ),
                        child: const ZcLogoMark(size: 38, background: Tokens.brand, radiusFactor: 0.22),
                      ),
                      const SizedBox(width: Tokens.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ZCargo',
                                style: Tokens.h2.copyWith(
                                    color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
                            Text('نقل ثقيل · تتبع مباشر',
                                style: Tokens.caption.copyWith(color: zNavyLine, fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Tokens.s2),
                const _BellButton(),
              ],
            ),
            const SizedBox(height: Tokens.s5),
            _GreetingName(email: email),
          ],
        ),
      ),
    );
  }
}

class _CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 30)
      ..quadraticBezierTo(size.width / 2, size.height + 26, size.width, size.height - 30)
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
    final name = _name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name == null ? 'أهلاً بك' : 'أهلاً، $name',
          textAlign: TextAlign.start,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Tokens.h2.copyWith(color: Colors.white, fontWeight: FontWeight.w800, height: 1.2),
        ),
        const SizedBox(height: 4),
        Text('إيه اللي محتاج تشحنه النهاردة؟',
            style: Tokens.body.copyWith(color: zNavyLine), maxLines: 1, overflow: TextOverflow.ellipsis),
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
            InkWell(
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

/// بانر عريض: صورة على اليسار ونص على اليمين فوق تدرّج كحلي.
class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 172,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Tokens.rXl),
        boxShadow: const [BoxShadow(color: Color(0x260E1B2C), blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Tokens.rXl),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              ZcImages.heroTerminal,
              fit: BoxFit.cover,
              alignment: const Alignment(-0.4, 0),
              errorBuilder: (_, __, ___) => const ColoredBox(color: zNavy),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 0.30, 0.68],
                  colors: [Color(0x000E1B2C), Color(0x7A0E1B2C), Color(0xE60E1B2C)],
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(
                width: 232,
                child: Padding(
                  padding: const EdgeInsets.all(Tokens.s4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                        ),
                        child: const Text('خدمة موثوقة',
                            style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: Tokens.s2),
                      Text('خدمات نقل\nوشحن البضائع',
                          maxLines: 2,
                          style: Tokens.h2.copyWith(
                              color: Colors.white, fontWeight: FontWeight.w800, height: 1.2, fontSize: 21)),
                      const SizedBox(height: 6),
                      Text('داخل مصر وخارجها · تتبع لحظي',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Tokens.caption.copyWith(color: const Color(0xFFD3DCE8))),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid();

  /// الخدمات المعتمدة: أثاث، محافظات، طرد، بضائع. كل بلاطة تفتح نموذج الطلب الحقيقي.
  static const List<({IconData icon, String title, String subtitle, String? truck, String? cargo})> _services = [
    (icon: Icons.weekend_outlined, title: 'نقل أثاث', subtitle: 'من وإلى باب البيت', truck: 'truck_5t', cargo: 'أثاث ومعدات'),
    (icon: Icons.alt_route_outlined, title: 'شحن محافظات', subtitle: 'بين كل المحافظات', truck: null, cargo: 'شحنة بين محافظات'),
    (icon: Icons.inventory_2_outlined, title: 'شحن طرد', subtitle: 'طرود صغيرة وسريعة', truck: 'quarter', cargo: 'طرود'),
    (icon: Icons.local_shipping_outlined, title: 'شحن بضائع', subtitle: 'حمولات تجارية', truck: null, cargo: 'بضائع'),
  ];

  @override
  Widget build(BuildContext context) {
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
            Text('الخدمات', style: Tokens.h3.copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: Tokens.s3),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: Tokens.s3,
          crossAxisSpacing: Tokens.s3,
          childAspectRatio: 1.95,
          children: _services
              .map((s) => _ServiceTile(
                    icon: s.icon,
                    title: s.title,
                    subtitle: s.subtitle,
                    onTap: () => ClientHomePage._openOrder(
                      context,
                      truckTypeCode: s.truck,
                      cargoHint: s.cargo,
                    ),
                  ))
              .toList(growable: false),
        ),
      ],
    );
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
          padding: const EdgeInsets.all(Tokens.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rLg),
            border: Border.all(color: Tokens.line),
            boxShadow: const [BoxShadow(color: Color(0x0D0E1B2C), blurRadius: 14, offset: Offset(0, 5))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Tokens.brand, Tokens.brandDeep],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Tokens.brand.withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Tokens.body.copyWith(fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 1),
                  Text(subtitle,
                      style: Tokens.caption.copyWith(color: Tokens.inkSoft, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s3),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft, colors: [zNavySoft, zNavy]),
            borderRadius: BorderRadius.circular(Tokens.rLg),
            boxShadow: const [BoxShadow(color: Color(0x330E1B2C), blurRadius: 16, offset: Offset(0, 8))],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Tokens.brand, Tokens.brandDeep]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.public, color: Colors.white, size: 22),
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('شحن دولي', style: Tokens.body.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                    Text('من وإلى مصر — إنكوترمز ومدة متوقعة',
                        style: Tokens.caption.copyWith(color: zNavyLine, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: zNavyLine),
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
    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Tokens.rLg),
          gradient: const LinearGradient(colors: [Tokens.brand, Tokens.brandDeep]),
          boxShadow: [BoxShadow(color: Tokens.brand.withValues(alpha: 0.38), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(Tokens.rLg),
            onTap: onTap,
            child: const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('لطلب شحنة الآن',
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

/// المحفظة والعناوين والدعم: المحفظة خرجت من شريط التبويبات حسب الموكاب، فمدخلها هنا.
class _QuickLinks extends StatelessWidget {
  const _QuickLinks();

  @override
  Widget build(BuildContext context) {
    final links = <({IconData icon, String title, Widget page})>[
      (icon: Icons.account_balance_wallet_outlined, title: 'المحفظة', page: const WalletPage()),
      (icon: Icons.place_outlined, title: 'العناوين', page: const AddressesPage()),
      (icon: Icons.support_agent_outlined, title: 'الدعم', page: const SupportPage()),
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
