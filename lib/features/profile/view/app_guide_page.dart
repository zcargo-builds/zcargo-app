import 'package:flutter/material.dart';

import '../../../core/assets/photo_credits.dart';
import '../../../core/brand/logo_mark.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../l10n/app_localizations.dart';

/// دليل التطبيق: كيف يعمل للعميل، ثم مصادر الصور وتراخيصها.
/// هذه هي الصفحة التي يظهر فيها إسناد CC BY / CC BY-SA المطلوب.
class AppGuidePage extends StatelessWidget {
  const AppGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: AppLocalizations.of(context).guideTitle, showBack: true, height: 96),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s8),
        children: [
          const _Intro(),
          const SizedBox(height: Tokens.s5),
          _SectionTitle(title: l.guideHowTitle),
          const SizedBox(height: Tokens.s2),
          const _Steps(),
          const SizedBox(height: Tokens.s5),
          _SectionTitle(title: l.guideScreensTitle),
          const SizedBox(height: Tokens.s2),
          const _ScreenList(),
          const SizedBox(height: Tokens.s5),
          _SectionTitle(title: l.guideMoneyTitle),
          const SizedBox(height: Tokens.s2),
          const _Money(),
          const SizedBox(height: Tokens.s5),
          _SectionTitle(title: l.guidePhotosTitle),
          const SizedBox(height: Tokens.s2),
          const _LicenceNote(),
          const SizedBox(height: Tokens.s3),
          const _CreditList(),
          const SizedBox(height: Tokens.s4),
          const _LicenceDeeds(),
          const SizedBox(height: Tokens.s6),
          const _Footer(),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Tokens.s4),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ZcLogoMark(size: 44, background: Tokens.brand),
          const SizedBox(width: Tokens.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ZCargo', style: Tokens.h2),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context).guideIntro,
                  style: Tokens.body.copyWith(color: Tokens.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Tokens.h3);
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(Tokens.s4)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: child,
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  List<(String, String)> _steps(AppLocalizations l) => [
    (l.guideStep1T, l.guideStep1B),
    (l.guideStep2T, l.guideStep2B),
    (l.guideStep3T, l.guideStep3B),
    (l.guideStep4T, l.guideStep4B),
    (l.guideStep5T, l.guideStep5B),
  ];

  @override
  Widget build(BuildContext context) {
    final steps = _steps(AppLocalizations.of(context));
    return _Card(
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Tokens.brandSoft,
                    borderRadius: BorderRadius.circular(Tokens.rSm),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: Tokens.caption.copyWith(
                      color: Tokens.brandDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: Tokens.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(steps[i].$1, style: Tokens.h3),
                      const SizedBox(height: 2),
                      Text(
                        steps[i].$2,
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i != steps.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: Tokens.s3),
                child: Divider(height: 1, color: Tokens.line),
              ),
          ],
        ],
      ),
    );
  }
}

class _ScreenList extends StatelessWidget {
  const _ScreenList();

  List<(IconData, String, String)> _screens(AppLocalizations l) => [
    (Icons.receipt_long_outlined, l.guideScr1T, l.guideScr1B),
    (Icons.description_outlined, l.guideScr2T, l.guideScr2B),
    (Icons.my_location_outlined, l.guideScr3T, l.guideScr3B),
    (Icons.account_balance_wallet_outlined, l.guideScr4T, l.guideScr4B),
    (Icons.payments_outlined, l.guideScr5T, l.guideScr5B),
    (Icons.person_outline, l.guideScr6T, l.guideScr6B),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = _screens(AppLocalizations.of(context));
    return _Card(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s4, vertical: Tokens.s2),
      child: Column(
        children: [
          for (var i = 0; i < screens.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Tokens.s3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZcIconTile(icon: screens[i].$1, tone: IconTone.neutral, size: 34, iconSize: 17),
                  const SizedBox(width: Tokens.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(screens[i].$2, style: Tokens.body.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          screens[i].$3,
                          style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (i != screens.length - 1) const Divider(height: 1, color: Tokens.line),
          ],
        ],
      ),
    );
  }
}

class _Money extends StatelessWidget {
  const _Money();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(l.guideMoney1T, l.guideMoney1B),
          const SizedBox(height: Tokens.s3),
          _line(l.guideMoney2T, l.guideMoney2B),
          const SizedBox(height: Tokens.s3),
          _line(l.guideMoney3T, l.guideMoney3B),
        ],
      ),
    );
  }

  Widget _line(String title, String body) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(top: 7),
          decoration: const BoxDecoration(color: Tokens.brand, shape: BoxShape.circle),
        ),
        const SizedBox(width: Tokens.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Tokens.body.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(body, style: Tokens.caption.copyWith(color: Tokens.inkSoft, height: 1.6)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LicenceNote extends StatelessWidget {
  const _LicenceNote();

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ZcIconTile(icon: Icons.copyright_outlined, tone: IconTone.neutral, size: 34, iconSize: 17),
          const SizedBox(width: Tokens.s3),
          Expanded(
            child: Text(
              AppLocalizations.of(context).guideLicenceNote,
              style: Tokens.caption.copyWith(color: Tokens.inkSoft, height: 1.7),
            ),
          ),
        ],
      ),
    );
  }
}

/// نصوص الرخص المستخدمة، مرة واحدة بدل تكرارها مع كل صورة.
class _LicenceDeeds extends StatelessWidget {
  const _LicenceDeeds();

  @override
  Widget build(BuildContext context) {
    final deeds = <String, String>{};
    for (final credit in photoCredits) {
      deeds[credit.license] = credit.licenseUrl;
    }
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).guideDeeds, style: Tokens.body.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: Tokens.s2),
          for (final entry in deeds.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: Tokens.s1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key, style: Tokens.caption.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(width: Tokens.s2),
                  Expanded(
                    child: SelectableText(
                      entry.value,
                      style: Tokens.caption.copyWith(color: Tokens.inkFaint),
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CreditList extends StatelessWidget {
  const _CreditList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final credit in photoCredits)
          Container(
            margin: const EdgeInsets.only(bottom: Tokens.s2),
            padding: const EdgeInsets.all(Tokens.s3),
            decoration: BoxDecoration(
              color: Tokens.surface,
              borderRadius: BorderRadius.circular(Tokens.rMd),
              border: Border.all(color: Tokens.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(credit.author, style: Tokens.body.copyWith(fontWeight: FontWeight.w700))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: Tokens.s2, vertical: 3),
                      decoration: BoxDecoration(
                        color: Tokens.surfaceMuted,
                        borderRadius: BorderRadius.circular(Tokens.rPill),
                        border: Border.all(color: Tokens.line),
                      ),
                      child: Text(
                        credit.license,
                        style: Tokens.overline.copyWith(color: Tokens.inkSoft),
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SelectableText(
                  credit.sourceUrl,
                  maxLines: 2,
                  style: Tokens.caption.copyWith(color: Tokens.inkFaint),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ZcLogoMark(size: 34, background: Tokens.surfaceMuted, glyph: Tokens.inkFaint),
        const SizedBox(height: Tokens.s2),
        Text(
          'ZCargo',
          style: Tokens.caption.copyWith(color: Tokens.inkSoft, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
