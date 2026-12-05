import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// كحلي زد كارجو — نفس لون هيدر الرئيسية.
const Color zNavy = Color(0xFF0E1B2C);
const Color zNavySoft = Color(0xFF1B2E47);

/// صور الهيدر: كل شاشة بصورة مختلفة من صور البراند، وفوقها تدرّج كحلي لقراءة العنوان.
class BrandPhotos {
  static const List<String> all = <String>[
    'assets/images/hero_terminal.jpg',
    'assets/images/suez_canal.jpg',
    'assets/images/reach_stacker.jpg',
    'assets/images/terminal_bay.jpg',
    'assets/images/distribution_center.jpg',
    'assets/photos/routes/route_desert_highway.jpg',
    'assets/photos/routes/route_dawn_road.jpg',
  ];

  static const Map<String, int> _byTitle = <String, int>{
    'الطلبات': 0,
    'تتبع الشحنة': 5,
    'حسابي': 4,
    'لوحة العمليات': 2,
    'رحلاتي': 6,
    'الدعم': 3,
    'طلبات الشراكة': 1,
    'أسعار الشحن': 4,
  };

  static String forTitle(String title) {
    final i =
        _byTitle[title] ??
        (title.codeUnits.fold<int>(0, (a, b) => a + b) % all.length);
    return all[i];
  }
}

/// هيدر كحلي منحني موحّد لكل الشاشات: تبويبات العميل ولوحات الإدارة.
class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.action,
    this.showBack = false,
    this.photo,
    this.height = 128,
  });

  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? action;
  final bool showBack;

  /// صورة خلفية؛ لو فاضية تتختار صورة من مكتبة البراند حسب العنوان.
  final String? photo;
  final double height;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipPath(
      clipper: _HeaderClipper(),
      child: Container(
        height: height + top,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [zNavySoft, zNavy],
          ),
          image: photo == null
              ? null
              : DecorationImage(image: AssetImage(photo!), fit: BoxFit.cover),
        ),
        child: Stack(
          children: [
            if (photo != null)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: zNavy.withValues(alpha: 0.78)),
                ),
              ),
            // لمسة العلامة: قوس برتقالي خفيف في الزاوية، موحّد في كل الشاشات.
            const Positioned(
              top: -46,
              left: -34,
              child: _BrandArc(),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                Tokens.s4,
                top + Tokens.s3,
                Tokens.s4,
                Tokens.s4,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (showBack) ...[
                    GlassIconAction(
                      icon: Icons.arrow_forward_rounded,
                      tooltip: 'رجوع',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: Tokens.s3),
                  ],
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Tokens.h1.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (subtitleWidget != null) ...[
                          const SizedBox(height: 2),
                          subtitleWidget!,
                        ] else if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Tokens.caption.copyWith(
                              color: const Color(0xFFB9C7DA),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (action != null) action!,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// خلفية البراند الموحّدة: تدرّج كحلي + القوس البرتقالي. بتملا مساحتها.
class BrandBackdrop extends StatelessWidget {
  const BrandBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [zNavySoft, zNavy],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(top: -46, left: -34, child: _BrandArc()),
        ],
      ),
    );
  }
}

class _BrandArc extends StatelessWidget {
  const _BrandArc();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Tokens.brand.withValues(alpha: 0.28), width: 18),
        ),
      ),
    );
  }
}

/// زر زجاجي دائري على الهيدر الكحلي.
class GlassIconAction extends StatelessWidget {
  const GlassIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 22)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 18,
        size.width,
        size.height - 22,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// صفحة كاملة بهيدر البراند الكحلي: نفس لغة تبويبات العميل على الشاشات الداخلية.
class BrandScaffold extends StatelessWidget {
  const BrandScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    required this.body,
  });

  final String title;
  final String? subtitle;
  final Widget? action;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: Column(
        children: [
          BrandHeader(
            title: title,
            subtitle: subtitle,
            action: action,
            showBack: Navigator.of(context).canPop(),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
