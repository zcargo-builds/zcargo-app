import 'package:flutter/material.dart';

import '../../../core/assets/photo_credits.dart';
import '../../../core/brand/logo_mark.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';

/// دليل التطبيق: كيف يعمل للعميل، ثم مصادر الصور وتراخيصها.
/// هذه هي الصفحة التي يظهر فيها إسناد CC BY / CC BY-SA المطلوب.
class AppGuidePage extends StatelessWidget {
  const AppGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: AppBar(
        title: const Text('دليل التطبيق'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s8),
        children: const [
          _Intro(),
          SizedBox(height: Tokens.s5),
          _SectionTitle(title: 'كيف يعمل التطبيق'),
          SizedBox(height: Tokens.s2),
          _Steps(),
          SizedBox(height: Tokens.s5),
          _SectionTitle(title: 'الشاشات'),
          SizedBox(height: Tokens.s2),
          _ScreenList(),
          SizedBox(height: Tokens.s5),
          _SectionTitle(title: 'المحفظة والتحصيل'),
          SizedBox(height: Tokens.s2),
          _Money(),
          SizedBox(height: Tokens.s5),
          _SectionTitle(title: 'الصور وتراخيصها'),
          SizedBox(height: Tokens.s2),
          _LicenceNote(),
          SizedBox(height: Tokens.s3),
          _CreditList(),
          SizedBox(height: Tokens.s4),
          _LicenceDeeds(),
          SizedBox(height: Tokens.s6),
          _Footer(),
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
                  'تطبيق شحن للشركات: تطلب الشحنة، تتابعها على الخريطة، وتُسوّى من المحفظة أو بالتحصيل عند التسليم.',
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

  static const List<(String, String)> _steps = [
    ('اطلب الشحنة', 'أدخل موقع الاستلام والتسليم، وزن البضاعة ونوعها، ثم أرسل الطلب.'),
    ('استلم السعر', 'يصلك إجمالي السعر قبل التأكيد، ويظهر الطلب في قائمة طلباتك.'),
    ('تُعيَّن الشاحنة', 'تُربط الشحنة بشاحنة وسائق، ويظهر رقم الرحلة في تفاصيل الطلب.'),
    ('تابع على الخريطة', 'موقع الشاحنة يتحدث أولًا بأول مع المحطات والمسافة المتبقية.'),
    ('التسليم والحساب', 'عند التسليم تُخصم قيمة الشحنة من المحفظة أو تُحصَّل نقدًا.'),
  ];

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: [
          for (var i = 0; i < _steps.length; i++) ...[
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
                      Text(_steps[i].$1, style: Tokens.h3),
                      const SizedBox(height: 2),
                      Text(
                        _steps[i].$2,
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i != _steps.length - 1)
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

  static const List<(IconData, String, String)> _screens = [
    (Icons.receipt_long_outlined, 'الطلبات', 'كل شحناتك بحالة كل واحدة، مع بحث وترتيب.'),
    (Icons.description_outlined, 'تفاصيل الطلب', 'المسار، الوزن، التاريخ، المبلغ، والرحلة المرتبطة.'),
    (Icons.my_location_outlined, 'التتبع', 'خريطة حيّة للشاحنة، المحطات، والمسافة المتبقية.'),
    (Icons.account_balance_wallet_outlined, 'المحفظة', 'الرصيد المتاح والمحتجز وحركة الحساب.'),
    (Icons.payments_outlined, 'التحصيل', 'مبالغ التحصيل عند التسليم وحالة تسويتها.'),
    (Icons.person_outline, 'الحساب', 'بيانات الشركة، الصلاحيات، وهذه الصفحة.'),
  ];

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s4, vertical: Tokens.s2),
      child: Column(
        children: [
          for (var i = 0; i < _screens.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Tokens.s3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZcIconTile(icon: _screens[i].$1, tone: IconTone.neutral, size: 34, iconSize: 17),
                  const SizedBox(width: Tokens.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_screens[i].$2, style: Tokens.body.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          _screens[i].$3,
                          style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (i != _screens.length - 1) const Divider(height: 1, color: Tokens.line),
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
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line('الرصيد المتاح', 'ما يمكن استخدامه لدفع الشحنات الآن.'),
          const SizedBox(height: Tokens.s3),
          _line('المحتجز', 'مبالغ محجوزة لشحنات جارية ولم تُسوَّ بعد.'),
          const SizedBox(height: Tokens.s3),
          _line('التحصيل', 'إذا كان الاتفاق تحصيلًا عند التسليم، يظهر المبلغ في شاشة التحصيل حتى تُسجَّل التسوية.'),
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
              'صور التطبيق من ويكيميديا كومنز وPexels. الصور المذكورة أدناه برخصة CC BY أو CC BY-SA وتتطلب ذكر المؤلف والرخصة والمصدر، وهذا ما توثّقه هذه القائمة.',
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
          Text('نصوص الرخص', style: Tokens.body.copyWith(fontWeight: FontWeight.w700)),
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
