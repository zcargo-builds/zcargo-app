import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/info_row.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/state_strip.dart';
import 'admin_status_badge.dart';
import '../data/admin_repository.dart';
import '../model/admin_order.dart';
import '../model/fleet.dart';
import 'admin_format.dart';
import '../../../core/format/refs.dart';
import 'admin_scope.dart';
import '../../../l10n/app_localizations.dart';

/// يفتح ورقة الطلب. ترجع true إذا نُفِّذ تعيين أو تغيير حالة فعليًا.
Future<bool?> showAdminOrderSheet(BuildContext context, AdminOrder order) {
  final repository = AdminScope.of(context);
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Tokens.canvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.rXl)),
    ),
    builder: (_) => _AdminOrderSheet(order: order, repository: repository),
  );
}

class _AdminOrderSheet extends StatefulWidget {
  const _AdminOrderSheet({required this.order, required this.repository});

  final AdminOrder order;
  final AdminRepository repository;

  @override
  State<_AdminOrderSheet> createState() => _AdminOrderSheetState();
}

class _AdminOrderSheetState extends State<_AdminOrderSheet> {
  static List<(String, String)> _statusOptions(AppLocalizations l10n) => [
    ('in_transit', l10n.adminInTransit),
    ('at_dropoff', 'عند التسليم'),
    ('delivered', l10n.adminDelivered),
    ('completed', 'مكتملة'),
    ('failed', 'فاشلة'),
    ('cancelled', l10n.adminCancelled),
  ];

  final TextEditingController _reason = TextEditingController();
  List<FleetTruck> _trucks = const <FleetTruck>[];
  List<DriverRow> _drivers = const <DriverRow>[];
  bool _loadingFleet = true;
  bool _busy = false;
  String? _truckId;
  String? _driverId;
  String _status = 'in_transit';
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _loadFleet();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _loadFleet() async {
    final trucks = await widget.repository.fleet();
    final drivers = await widget.repository.drivers();
    if (!mounted) return;
    setState(() {
      _trucks = trucks.valueOrNull ?? const <FleetTruck>[];
      _drivers = (drivers.valueOrNull ?? const <DriverRow>[])
          .where((d) => d.isActive)
          .toList(growable: false);
      _truckId ??= _trucks.isEmpty ? null : _trucks.first.id;
      _driverId ??= _drivers.isEmpty ? null : _drivers.first.id;
      _loadingFleet = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = widget.order;
    final hasTrip = !order.needsAssignment;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s5),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Tokens.line,
                  borderRadius: BorderRadius.circular(Tokens.rPill),
                ),
              ),
            ),
            const SizedBox(height: Tokens.s4),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.reference ?? shortRef(order.id),
                        textDirection: TextDirection.ltr,
                        style: Tokens.h1,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.companyName ?? '—',
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                      ),
                    ],
                  ),
                ),
                AdminStatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: Tokens.s4),
            Container(
              padding: Tokens.cardPadding,
              decoration: BoxDecoration(
                color: Tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(Tokens.rLg),
                border: Border.all(color: Tokens.line),
              ),
              child: Column(
                children: [
                  ZcStatStrip(
                    stats: [
                      ZcStat(
                        value: AdminFormat.weight(order.weightKg),
                        label: l10n.adminWeight,
                      ),
                      ZcStat(
                        value: AdminFormat.km(order.distanceKm),
                        label: l10n.adminDistance,
                      ),
                      ZcStat(
                        value: order.amount == null ? '—' : AdminFormat.thousands(order.amount!),
                        label: l10n.adminAmount,
                      ),
                    ],
                  ),
                  const SizedBox(height: Tokens.s3),
                  const Divider(height: 1),
                  InfoRow(label: l10n.adminCompany, value: order.companyName ?? '—'),
                  InfoRow(label: l10n.adminTruckClass, value: order.truckClass ?? '—'),
                  InfoRow(label: l10n.adminPlate, value: order.plate ?? '—'),
                  InfoRow(label: l10n.adminDriver, value: order.driverName ?? '—'),
                  InfoRow(
                    label: 'المسار',
                    value: '${order.pickupAddress ?? '—'} إلى ${order.dropoffAddress ?? '—'}',
                  ),
                  InfoRow(label: 'أُنشئ', value: AdminFormat.time(order.createdAt)),
                ],
              ),
            ),
            const SizedBox(height: Tokens.s4),
            if (_error != null) ...[
              ZcStateStrip(
                title: 'لم يُنفَّذ الطلب',
                message: _error,
                icon: Icons.error_outline_rounded,
                tone: IconTone.danger,
              ),
              const SizedBox(height: Tokens.s3),
            ],
            if (_notice != null) ...[
              ZcStateStrip(
                title: _notice!,
                message: 'تم تحديث البيانات من الخادم',
                icon: Icons.check_circle_outline_rounded,
                tone: IconTone.success,
              ),
              const SizedBox(height: Tokens.s3),
            ],
            if (!hasTrip) ...[
              ZcStateStrip(
                title: 'لا توجد رحلة لهذا الطلب',
                message: l10n.adminNoTrip,
                icon: Icons.route_outlined,
                tone: IconTone.warning,
              ),
              const SizedBox(height: Tokens.s4),
            ],
            if (hasTrip) ...[
              Row(
                children: [
                  const ZcIconTile(
                    icon: Icons.local_shipping_outlined,
                    tone: IconTone.brand,
                    size: 34,
                    iconSize: 17,
                  ),
                  const SizedBox(width: Tokens.s2),
                  Text(l10n.adminAssignTitle, style: Tokens.h3),
                ],
              ),
              const SizedBox(height: Tokens.s3),
              if (_loadingFleet)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: Tokens.s4),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                _label('الشاحنة المتاحة'),
                _loadingFleet
                    ? const SizedBox.shrink()
                    : Wrap(
                        spacing: Tokens.s2,
                        runSpacing: Tokens.s2,
                        children: [
                          for (final truck in _trucks)
                            _SelectChip(
                              label: truck.plate,
                              selected: _truckId == truck.id,
                              onTap: () => setState(() => _truckId = truck.id),
                            ),
                        ],
                      ),
                const SizedBox(height: Tokens.s3),
                _label('السائق النشط'),
                Wrap(
                  spacing: Tokens.s2,
                  runSpacing: Tokens.s2,
                  children: [
                    for (final driver in _drivers)
                      _SelectChip(
                        label: driver.name,
                        selected: _driverId == driver.id,
                        onTap: () => setState(() => _driverId = driver.id),
                      ),
                  ],
                ),
                const SizedBox(height: Tokens.s3),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy || _truckId == null || _driverId == null
                        ? null
                        : _assign,
                    child: Text(_busy ? '...' : l10n.adminConfirmAssign),
                  ),
                ),
              ],
              const SizedBox(height: Tokens.s5),
              Row(
                children: [
                  const ZcIconTile(
                    icon: Icons.swap_horiz_rounded,
                    tone: IconTone.warning,
                    size: 34,
                    iconSize: 17,
                  ),
                  const SizedBox(width: Tokens.s2),
                  Text(l10n.adminOverrideTitle, style: Tokens.h3),
                ],
              ),
              const SizedBox(height: Tokens.s3),
              Wrap(
                spacing: Tokens.s2,
                runSpacing: Tokens.s2,
                children: [
                  for (final (value, label) in _statusOptions(l10n))
                    _SelectChip(
                      label: label,
                      selected: _status == value,
                      onTap: () => setState(() => _status = value),
                    ),
                ],
              ),
              const SizedBox(height: Tokens.s3),
              TextField(
                controller: _reason,
                style: Tokens.body,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: l10n.adminReason,
                  hintStyle: Tokens.caption.copyWith(color: Tokens.inkFaint),
                  filled: true,
                  fillColor: Tokens.surfaceMuted,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Tokens.rMd),
                    borderSide: const BorderSide(color: Tokens.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Tokens.rMd),
                    borderSide: const BorderSide(color: Tokens.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Tokens.rMd),
                    borderSide: const BorderSide(color: Tokens.brand, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: Tokens.s2),
              Text(
                'كل تغيير إداري يُسجَّل في audit_log باسمك مع السبب',
                style: Tokens.caption.copyWith(color: Tokens.inkFaint),
              ),
              const SizedBox(height: Tokens.s3),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _busy ? null : _override,
                  child: Text(l10n.adminApply),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: Tokens.s2),
        child: Text(text, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
      );

  Future<void> _assign() async {
    final tripId = widget.order.tripId;
    if (tripId == null || _truckId == null || _driverId == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final result = await widget.repository.assignTrip(
      tripId: tripId,
      truckId: _truckId!,
      driverId: _driverId!,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = result.errorOrNull?.message;
      _notice = result.isSuccess ? 'تم تعيين الشاحنة والسائق' : null;
    });
    if (result.isSuccess) _finish();
  }

  Future<void> _override() async {
    final l10n = AppLocalizations.of(context);
    final tripId = widget.order.tripId;
    if (tripId == null) return;
    final reason = _reason.text.trim();
    if (reason.length < 3) {
      setState(() => _error = l10n.adminReasonRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final result = await widget.repository.overrideTrip(
      tripId: tripId,
      status: _status,
      reason: reason,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = result.errorOrNull?.message;
      _notice = result.isSuccess ? 'تم تغيير حالة الرحلة' : null;
    });
    if (result.isSuccess) _finish();
  }

  void _finish() {
    // إغلاق الورقة بعد لحظة قصيرة حتى يرى المستخدم تأكيد النجاح.
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) Navigator.of(context).pop(true);
    });
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Tokens.brandSoft : Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.rPill),
          border: Border.all(color: selected ? Tokens.brand : Tokens.line),
        ),
        child: Text(
          label,
          style: Tokens.caption.copyWith(
            color: selected ? Tokens.brandDeep : Tokens.ink,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
