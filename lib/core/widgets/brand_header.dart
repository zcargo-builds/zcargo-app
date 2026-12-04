import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// كحلي زد كارجو — نفس لون هيدر الرئيسية.
const Color zNavy = Color(0xFF0E1B2C);
const Color zNavySoft = Color(0xFF1B2E47);

/// هيدر كحلي منحني موحّد لكل الشاشات: تبويبات العميل ولوحات الإدارة.
class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.action,
    this.height = 128,
  });

  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? action;
  final double height;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipPath(
      clipper: _HeaderClipper(),
      child: Container(
        height: height + top,
        padding: EdgeInsets.fromLTRB(Tokens.s4, top + Tokens.s3, Tokens.s4, Tokens.s4),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [zNavySoft, zNavy],
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Tokens.h1.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                  if (subtitleWidget != null) ...[
                    const SizedBox(height: 2),
                    subtitleWidget!,
                  ] else if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Tokens.caption.copyWith(color: const Color(0xFFB9C7DA))),
                  ],
                ],
              ),
            ),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}

/// زر زجاجي دائري على الهيدر الكحلي.
class GlassIconAction extends StatelessWidget {
  const GlassIconAction({super.key, required this.icon, required this.tooltip, required this.onTap});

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
      ..quadraticBezierTo(size.width / 2, size.height + 18, size.width, size.height - 22)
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
          BrandHeader(title: title, subtitle: subtitle, action: action),
          Expanded(child: body),
        ],
      ),
    );
  }
}
