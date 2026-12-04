import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/state_strip.dart';
import '../cubit/admin_dashboard_cubit.dart';
import '../model/admin_summary.dart';
import 'admin_format.dart';
import 'admin_rbac_page.dart';
import 'admin_scope.dart';
import 'admin_partners_page.dart';
import 'admin_pricing_page.dart';
import 'admin_support_page.dart';
import 'admin_strings.dart';

/// لوحة العمليات: إيراد اليوم، حجم الأسبوع، تعرّض النقدية، والاستثناءات.
class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({
    this.onOpenOrders,
    this.onOpenFleet,
    this.onOpenMoney,
    this.onOpenCustomers,
    this.today,
    super.key,
  });

  final VoidCallback? onOpenOrders;
  final VoidCallback? onOpenFleet;
  final VoidCallback? onOpenMoney;
  final VoidCallback? onOpenCustomers;

  /// تاريخ الرأس؛ يُثبَّت في الاختبارات حتى لا تتغير الصورة المرجعية كل يوم.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminDashboardCubit>(
      create: (_) => AdminDashboardCubit(AdminScope.of(context))..load(),
      child: _DashboardView(
        onOpenOrders: onOpenOrders,
        onOpenFleet: onOpenFleet,
        onOpenMoney: onOpenMoney,
        onOpenCustomers: onOpenCustomers,
        today: today,
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({
    this.onOpenOrders,
    this.onOpenFleet,
    this.onOpenMoney,
    this.onOpenCustomers,
    this.today,
  });

  final VoidCallback? onOpenOrders;
  final VoidCallback? onOpenFleet;
  final VoidCallback? onOpenMoney;
  final VoidCallback? onOpenCustomers;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
        builder: (context, state) {
          final summary = state.summary;
          return RefreshIndicator(
            color: Tokens.brand,
            onRefresh: () => context.read<AdminDashboardCubit>().refresh(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Header(
                            onRefresh: () => context.read<AdminDashboardCubit>().refresh(),
                            today: today,
                          ),
                          const SizedBox(height: Tokens.s4),
                          if (state.loading && summary == null)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: Tokens.s8),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          if (state.error != null && summary == null)
                            ZcStateStrip(
                              title: 'تعذّر تحميل اللوحة',
                              message: state.error!.message,
                              icon: Icons.cloud_off_rounded,
                              tone: IconTone.danger,
                              actionLabel: AdminStrings.refresh,
                              onAction: () => context.read<AdminDashboardCubit>().refresh(),
                            ),
                          if (summary != null) ...[
                            _RevenueHero(summary: summary),
                            const SizedBox(height: Tokens.s4),
                            _TodayCard(summary: summary),
                            const SizedBox(height: Tokens.s5),
                            const SectionHeader(title: AdminStrings.lastSevenDays),
                            _VolumeCard(daily: state.daily, peak: state.peakDay),
                            const SizedBox(height: Tokens.s5),
                            const SectionHeader(title: AdminStrings.codTitle),
                            _CodCard(exposure: summary.cod, onOpen: onOpenMoney),
                            const SizedBox(height: Tokens.s5),
                            const SectionHeader(title: AdminStrings.needsAttention),
                            _Attention(summary: summary, onOpenMoney: onOpenMoney),
                            const SizedBox(height: Tokens.s5),
                            const SectionHeader(title: AdminStrings.systemState),
                            _Flags(flags: summary.flags),
                            const SizedBox(height: Tokens.s5),
                            const SectionHeader(title: AdminStrings.quickTools),
                            _QuickTools(
                              onOpenOrders: onOpenOrders,
                              onOpenFleet: onOpenFleet,
                              onOpenMoney: onOpenMoney,
                              onOpenCustomers: onOpenCustomers,
                            ),
                            const SizedBox(height: Tokens.s6),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onRefresh, this.today});

  final VoidCallback onRefresh;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AdminFormat.today(today ?? DateTime.now()),
                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
              ),
              const SizedBox(height: 2),
              Text(AdminStrings.dashboard, style: Tokens.display),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: AdminStrings.refresh,
          child: GestureDetector(
            onTap: onRefresh,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Tokens.brandSoft,
                borderRadius: BorderRadius.circular(Tokens.rMd),
              ),
              child: const Icon(Icons.refresh_rounded, color: Tokens.brand, size: 22),
            ),
          ),
        ),
      ],
    );
  }
}

class _RevenueHero extends StatelessWidget {
  const _RevenueHero({required this.summary});

  final AdminSummary summary;

  @override
  Widget build(BuildContext context) {
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AdminStrings.todayRevenue,
            style: Tokens.caption.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: Tokens.s1),
          Text(
            AdminFormat.money(summary.revenue),
            textDirection: TextDirection.rtl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Tokens.display.copyWith(color: Colors.white, fontSize: 30),
          ),
          const SizedBox(height: Tokens.s3),
          Row(
            children: [
              _pill('${summary.trips}', AdminStrings.tripsLabel),
              const SizedBox(width: Tokens.s2),
              _pill('${summary.completedTrips}', AdminStrings.completedLabel),
              const SizedBox(width: Tokens.s2),
              _pill(AdminFormat.thousands(summary.commission), AdminStrings.commissionLabel),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill(String value, String label) => Flexible(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(Tokens.rPill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: Tokens.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: Tokens.s1),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Tokens.caption.copyWith(color: Colors.white70, fontSize: 11.5),
                ),
              ),
            ],
          ),
        ),
      );
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.summary});

  final AdminSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ZcIconTile(
                icon: Icons.insights_outlined,
                tone: IconTone.brand,
                size: 34,
                iconSize: 17,
              ),
              const SizedBox(width: Tokens.s2),
              Text(AdminStrings.todayVolume, style: Tokens.h3),
              const Spacer(),
              Text(
                '${(summary.completionRate * 100).toStringAsFixed(0)}% إنجاز',
                style: Tokens.caption.copyWith(color: Tokens.success, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          ZcStatStrip(
            stats: [
              ZcStat(
                value: AdminFormat.thousands(summary.orders),
                label: AdminStrings.ordersLabel,
              ),
              ZcStat(value: AdminFormat.thousands(summary.trips), label: AdminStrings.tripsLabel),
              ZcStat(
                value: AdminFormat.thousands(summary.completedTrips),
                label: AdminStrings.completedLabel,
              ),
              ZcStat(
                value: '${summary.pendingPayouts}',
                label: AdminStrings.pendingPayoutsLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VolumeCard extends StatelessWidget {
  const _VolumeCard({required this.daily, required this.peak});

  final List<DailyPoint> daily;
  final int peak;

  @override
  Widget build(BuildContext context) {
    if (daily.isEmpty) {
      return const ZcStateStrip(
        title: 'لا توجد بيانات أيام كافية',
        message: 'تظهر الأعمدة بعد أول يوم عمل مسجَّل في الخادم',
        icon: Icons.bar_chart_rounded,
        tone: IconTone.neutral,
      );
    }
    final max = peak == 0 ? 1 : peak;
    return Container(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 128,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < daily.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _Bar(
                        point: daily[i],
                        heightFactor: daily[i].orders / max,
                        isLast: i == daily.length - 1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Tokens.s2),
          Row(
            children: [
              for (final point in daily)
                Expanded(
                  child: Text(
                    AdminFormat.weekdayShort(point.day),
                    textAlign: TextAlign.center,
                    style: Tokens.caption.copyWith(color: Tokens.inkFaint, fontSize: 11),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          Row(
            children: [
              Expanded(
                child: Text(
                  'إجمالي الأسبوع: ${AdminFormat.thousands(daily.fold<int>(0, (sum, d) => sum + d.orders))} طلب',
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                ),
              ),
              Text(
                'في الموعد ${AdminFormat.percent(_onTimeRate())}',
                style: Tokens.caption.copyWith(color: Tokens.success, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double? _onTimeRate() {
    var onTime = 0;
    var late = 0;
    for (final point in daily) {
      onTime += point.onTime;
      late += point.late;
    }
    final total = onTime + late;
    if (total == 0) return null;
    return 100 * onTime / total;
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.point, required this.heightFactor, required this.isLast});

  final DailyPoint point;
  final double heightFactor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final height = (heightFactor.clamp(0.0, 1.0) * 84) + 4;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${point.orders}',
          style: Tokens.caption.copyWith(
            color: isLast ? Tokens.brandDeep : Tokens.inkSoft,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: isLast ? Tokens.brand : Tokens.brandSoft,
            borderRadius: BorderRadius.circular(Tokens.rSm),
          ),
        ),
      ],
    );
  }
}

class _CodCard extends StatelessWidget {
  const _CodCard({required this.exposure, this.onOpen});

  final CodExposure exposure;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ZcIconTile(
                icon: Icons.payments_outlined,
                tone: IconTone.warning,
                size: 34,
                iconSize: 17,
              ),
              const SizedBox(width: Tokens.s2),
              Expanded(child: Text(AdminStrings.codTitle, style: Tokens.h3)),
              if (onOpen != null)
                TextButton(
                  onPressed: onOpen,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: Tokens.s2),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    AdminStrings.details,
                    style: Tokens.caption.copyWith(
                      color: Tokens.brand,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          ZcStatStrip(
            stats: [
              ZcStat(
                value: AdminFormat.thousands(exposure.owedToShippers),
                label: AdminStrings.owedToShippers,
              ),
              ZcStat(
                value: AdminFormat.thousands(exposure.awaitingSettlement),
                label: AdminStrings.awaitingSettlement,
              ),
              ZcStat(
                value: AdminFormat.thousands(exposure.driverShortages),
                label: AdminStrings.driverShortages,
              ),
            ],
          ),
          if (exposure.driverShortages > 0) ...[
            const SizedBox(height: Tokens.s3),
            ZcStateStrip(
              title: AdminStrings.shortfall,
              message: '${AdminFormat.money(exposure.driverShortages)} لم تُورَّد بعد من السائقين',
              icon: Icons.report_gmailerrorred_rounded,
              tone: IconTone.danger,
              actionLabel: AdminStrings.settle,
              onAction: onOpen,
            ),
          ],
        ],
      ),
    );
  }
}

class _Attention extends StatelessWidget {
  const _Attention({required this.summary, this.onOpenMoney});

  final AdminSummary summary;
  final VoidCallback? onOpenMoney;

  @override
  Widget build(BuildContext context) {
    final strips = <Widget>[];
    if (summary.cod.driverShortages > 0) {
      strips.add(ZcStateStrip(
        title: 'نقص نقدية عند السائقين',
        message: '${AdminFormat.money(summary.cod.driverShortages)} مستحقة على السائقين',
        icon: Icons.account_balance_wallet_outlined,
        tone: IconTone.danger,
        actionLabel: AdminStrings.details,
        onAction: onOpenMoney,
      ));
    }
    if (summary.pendingPayouts > 0) {
      strips.add(ZcStateStrip(
        title: '${summary.pendingPayouts} تعويضات معلقة',
        message: 'بقيمة ${AdminFormat.money(summary.pendingPayoutAmount)} بانتظار الصرف',
        icon: Icons.pending_actions_outlined,
        tone: IconTone.warning,
        actionLabel: AdminStrings.details,
        onAction: onOpenMoney,
      ));
    }
    if (summary.ledgerBalance.abs() > 0.005) {
      strips.add(ZcStateStrip(
        title: AdminStrings.ledgerImbalance,
        message: 'فرق ${AdminFormat.money(summary.ledgerBalance.abs())} بين المدين والدائن',
        icon: Icons.balance_outlined,
        tone: IconTone.danger,
      ));
    }
    if (strips.isEmpty) {
      return const ZcStateStrip(
        title: 'لا استثناءات مفتوحة',
        message: 'الدفتر متوازن ولا يوجد نقص نقدية أو تعويضات معلقة',
        icon: Icons.verified_outlined,
        tone: IconTone.success,
      );
    }
    return Column(
      children: [
        for (var i = 0; i < strips.length; i++) ...[
          if (i > 0) const SizedBox(height: Tokens.s2),
          strips[i],
        ],
      ],
    );
  }
}

class _Flags extends StatelessWidget {
  const _Flags({required this.flags});

  final List<FeatureFlag> flags;

  @override
  Widget build(BuildContext context) {
    if (flags.isEmpty) {
      return const ZcStateStrip(
        title: 'لا مفاتيح تشغيل مسجّلة',
        message: 'تُدار من /v1/admin/flags',
        icon: Icons.toggle_off_outlined,
        tone: IconTone.neutral,
      );
    }
    return Wrap(
      spacing: Tokens.s2,
      runSpacing: Tokens.s2,
      children: [
        for (final flag in flags)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: 6),
            decoration: BoxDecoration(
              color: flag.enabled ? Tokens.successSoft : Tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(Tokens.rPill),
              border: Border.all(color: flag.enabled ? Tokens.successSoft : Tokens.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  flag.enabled ? Icons.check_circle_outline : Icons.remove_circle_outline,
                  size: 14,
                  color: flag.enabled ? Tokens.success : Tokens.inkFaint,
                ),
                const SizedBox(width: Tokens.s1),
                Text(
                  flag.key,
                  textDirection: TextDirection.ltr,
                  style: Tokens.caption.copyWith(
                    color: flag.enabled ? Tokens.success : Tokens.inkSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _QuickTools extends StatelessWidget {
  const _QuickTools({
    this.onOpenOrders,
    this.onOpenFleet,
    this.onOpenMoney,
    this.onOpenCustomers,
  });

  final VoidCallback? onOpenOrders;
  final VoidCallback? onOpenFleet;
  final VoidCallback? onOpenMoney;
  final VoidCallback? onOpenCustomers;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row(
          icon: Icons.list_alt_rounded,
          tone: IconTone.brand,
          title: AdminStrings.orders,
          subtitle: 'تصفية بالحالة، تعيين شاحنة وسائق، وتغيير حالة الرحلة',
          onTap: onOpenOrders,
        ),
        const SizedBox(height: Tokens.s2),
        _row(
          icon: Icons.local_shipping_outlined,
          tone: IconTone.info,
          title: AdminStrings.fleet,
          subtitle: 'الشاحنات والسائقون وفئات الشاحنات بأسعارها',
          onTap: onOpenFleet,
        ),
        const SizedBox(height: Tokens.s2),
        _row(
          icon: Icons.business_outlined,
          tone: IconTone.success,
          title: AdminStrings.customers,
          subtitle: 'حدود الائتمان والمستحقات وتجاوزاتها',
          onTap: onOpenCustomers,
        ),
        const SizedBox(height: Tokens.s2),
        _row(
          icon: Icons.payments_outlined,
          tone: IconTone.warning,
          title: AdminStrings.money,
          subtitle: 'تحصيلات COD، النقص، والتسوية',
          onTap: onOpenMoney,
        ),
        const SizedBox(height: Tokens.s2),
        _row(
          icon: Icons.support_agent_outlined,
          tone: IconTone.info,
          title: 'الدعم',
          subtitle: 'تذاكر العملاء ومشاكل السواقين في صندوق واحد',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AdminSupportPage(repository: AdminScope.of(context)),
            ),
          ),
        ),
        const SizedBox(height: Tokens.s2),
        _row(
          icon: Icons.how_to_reg_outlined,
          tone: IconTone.success,
          title: 'طلبات الشراكة',
          subtitle: 'السواقين الجدد: موافقة تفعّل الحساب، ورفض محفوظ بسببه',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AdminPartnersPage(repository: AdminScope.of(context)),
            ),
          ),
        ),
        const SizedBox(height: Tokens.s2),
        _row(
          icon: Icons.price_change_outlined,
          tone: IconTone.brand,
          title: 'أسعار الشحن',
          subtitle: 'أساس الرحلة، الكيلومتر لكل فئة، الانتظار، والضريبة — لكل شركة',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AdminPricingPage(repository: AdminScope.of(context)),
            ),
          ),
        ),
        const SizedBox(height: Tokens.s2),
        _row(
          icon: Icons.shield_outlined,
          tone: IconTone.neutral,
          title: 'الأدوار والصلاحيات',
          subtitle: 'مين عنده أي دور، ومنح أو سحب دور بسبب مكتوب',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AdminRbacPage(repository: AdminScope.of(context)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row({
    required IconData icon,
    required IconTone tone,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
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
                      maxLines: 1,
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
