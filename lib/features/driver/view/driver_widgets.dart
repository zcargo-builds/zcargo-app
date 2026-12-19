import 'package:flutter/material.dart';

import '../../../core/format/order_number.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/status_badge.dart';
import '../model/driver_stage.dart';
import '../model/driver_trip.dart';

String fmtMoney(double? v) {
  if (v == null) return '—';
  final whole = v.truncateToDouble() == v;
  final s = whole ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  final parts = s.split('.');
  final digits = parts.first;
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  return '$buf${parts.length > 1 ? '.${parts[1]}' : ''} ج.م';
}

String fmtWeight(double? kg) {
  if (kg == null) return '—';
  if (kg >= 1000) {
    final t = kg / 1000;
    return '${t.toStringAsFixed(t.truncateToDouble() == t ? 0 : 1)} طن';
  }
  return '${kg.toStringAsFixed(0)} كجم';
}

String fmtKm(double? km) => km == null ? '—' : '${km.toStringAsFixed(0)} كم';

/// شارة الحالة للسائق: تستخدم StatusBadge المشترك (يغطي كل حالات الرحلة).
class DriverStatusChip extends StatelessWidget {
  const DriverStatusChip({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) => StatusBadge(status: status);
}

/// لوحة الشاحنة: نص LTR داخل حبة بحدّ خفيف.
class PlateChip extends StatelessWidget {
  const PlateChip({required this.plate, super.key});

  final String plate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s2, vertical: 2),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rSm),
        border: Border.all(color: Tokens.line),
      ),
      child: Text(plate, style: Tokens.caption.copyWith(color: Tokens.ink, fontWeight: FontWeight.w700)),
    );
  }
}

/// أربعة أرقام للرحلة: الوزن، المسافة، الأجرة، التحصيل (أو الأجرة فقط إن لم يكن هناك تحصيل).
List<ZcStat> tripStats(DriverTrip t) => [
      ZcStat(value: fmtWeight(t.weightKg), label: 'الحمولة', icon: Icons.scale_outlined),
      ZcStat(value: fmtKm(t.distanceKm), label: 'المسافة', icon: Icons.route_outlined),
      ZcStat(value: fmtMoney(t.fareAmount), label: 'الأجرة', icon: Icons.payments_outlined),
      if (t.hasCod)
        ZcStat(value: fmtMoney(t.codAmount), label: 'تحصيل نقدي', icon: Icons.account_balance_wallet_outlined),
    ];

/// كارت رحلة: مرجع الطلب + الشاحنة واللوحة + الحالة، المسار، شريط أرقام، ثم الإجراء الأساسي.
class TripCard extends StatelessWidget {
  const TripCard({
    required this.trip,
    required this.onOpen,
    this.onAction,
    this.compact = false,
    super.key,
  });

  final DriverTrip trip;
  final VoidCallback onOpen;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final next = DriverStage.next(trip.status);
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: onOpen,
        child: Container(
          padding: Tokens.cardPadding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rLg),
            border: Border.all(color: Tokens.line),
            boxShadow: Tokens.shadowSoft,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ZcIconTile(icon: DriverStage.icon(trip.status), tone: DriverStage.tone(trip.status)),
                  const SizedBox(width: Tokens.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          orderNumber(trip.orderId ?? trip.id,
                              clientReference: trip.orderReference),
                          style: Tokens.h3,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (trip.truckClass != null)
                              Flexible(
                                child: Text(
                                  trip.truckClass!,
                                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            if (trip.truckClass != null && trip.truckPlate != null)
                              const SizedBox(width: Tokens.s2),
                            if (trip.truckPlate != null) PlateChip(plate: trip.truckPlate!),
                          ],
                        ),
                      ],
                    ),
                  ),
                  DriverStatusChip(status: trip.status),
                ],
              ),
              if (!compact) ...[
                const SizedBox(height: Tokens.s4),
                RouteLine(
                  pickup: trip.pickupAddress ?? '—',
                  dropoff: trip.dropoffAddress ?? '—',
                  compact: true,
                ),
              ] else ...[
                const SizedBox(height: Tokens.s3),
                Text(
                  '${trip.pickupAddress ?? '—'}  ←  ${trip.dropoffAddress ?? '—'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Tokens.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: Tokens.s4),
              ZcStatStrip(stats: tripStats(trip)),
              if (next != null && onAction != null) ...[
                const SizedBox(height: Tokens.s4),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(onPressed: onAction, child: Text(DriverStage.actionLabel(AppLocalizations.of(context), next))),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// المراحل الست بعد الإسناد على خط رأسي: منجزة، الحالية، القادمة.
class StageStepper extends StatelessWidget {
  const StageStepper({required this.status, super.key});

  final String status;

  static const List<String> _steps = [
    'driver_en_route',
    'at_pickup',
    'loaded',
    'in_transit',
    'at_dropoff',
    'delivered',
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cur = DriverStage.order.indexOf(status);
    final done = status == 'completed' || status == 'closed';
    return Column(
      children: [
        for (var i = 0; i < _steps.length; i++)
          _row(
            _steps[i],
            l10n: l10n,
            isLast: i == _steps.length - 1,
            state: done || DriverStage.order.indexOf(_steps[i]) < cur
                ? _S.done
                : DriverStage.order.indexOf(_steps[i]) == cur
                    ? _S.current
                    : _S.todo,
          ),
      ],
    );
  }

  Widget _row(String step, {required bool isLast, required _S state, required AppLocalizations l10n}) {
    final color = switch (state) {
      _S.done => Tokens.success,
      _S.current => Tokens.ink,
      _S.todo => Tokens.line,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: state == _S.todo ? Colors.white : color,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: state == _S.done ? const Icon(Icons.check, size: 11, color: Colors.white) : null,
                ),
                if (!isLast) Expanded(child: Container(width: 2, color: state == _S.done ? Tokens.success : Tokens.line)),
              ],
            ),
          ),
          const SizedBox(width: Tokens.s3),
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.s4),
            child: Text(
              DriverStage.label(l10n, step),
              style: Tokens.body.copyWith(
                fontWeight: state == _S.current ? FontWeight.w700 : FontWeight.w500,
                color: state == _S.todo ? Tokens.inkFaint : Tokens.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _S { done, current, todo }

/// بطاقة فوق الخريطة في وضع الملاحة: السواق بيشوف رايح لمين وبكام من غير ما
/// يقفل الخريطة ويرجع للتفاصيل.
class DriverNavInfoCard extends StatelessWidget {
  const DriverNavInfoCard({
    super.key,
    this.reference,
    this.recipientName,
    this.recipientPhone,
    this.address,
    this.cargo,
    this.price,
    this.window,
  });

  final String? reference;
  final String? recipientName;
  final String? recipientPhone;
  final String? address;
  final String? cargo;
  final double? price;
  final String? window;

  @override
  Widget build(BuildContext context) {
    final who = [recipientName, recipientPhone]
        .whereType<String>()
        .where((s) => s.trim().isNotEmpty)
        .join(' · ');
    final rows = <Widget>[
      if (who.isNotEmpty)
        _row(Icons.person_pin_circle_outlined, who, bold: true),
      if (address != null && address!.trim().isNotEmpty)
        _row(Icons.place_outlined, address!),
      if (window != null && window!.trim().isNotEmpty)
        _row(Icons.event_outlined, window!),
      if (cargo != null && cargo!.trim().isNotEmpty)
        _row(Icons.inventory_2_outlined, cargo!),
      if (price != null)
        _row(Icons.payments_outlined, fmtMoney(price!), bold: true),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
        boxShadow: Tokens.shadowSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (reference != null && reference!.trim().isNotEmpty) ...[
            Text(reference!, style: Tokens.caption.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: Tokens.s2),
          ],
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text, {bool bold = false}) => Row(
        children: [
          Icon(icon, size: 16, color: Tokens.inkSoft),
          const SizedBox(width: Tokens.s2),
          Expanded(
            child: Text(
              text,
              style: bold ? Tokens.body.copyWith(fontWeight: FontWeight.w700) : Tokens.body,
            ),
          ),
        ],
      );
}
