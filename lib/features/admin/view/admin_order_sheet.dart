import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/info_row.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/state_strip.dart';
import 'admin_status_badge.dart';
import 'driver_suggestion_card.dart';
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
  List<AssignableDriver> _drivers = const <AssignableDriver>[];
  List<DriverSuggestion> _suggestions = const <DriverSuggestion>[];
  bool _loadingSuggestions = true;
  bool _loadingFleet = true;
  bool _busy = false;
  late String? _tripId = widget.order.tripId;
  String? _driverId;
  String _status = 'in_transit';
  String? _error;
  String? _notice;
  String? _customerPhone;
  bool _loadingCustomer = false;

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
    final drivers = await widget.repository.assignableDrivers();
    final suggestions = await widget.repository.driverSuggestions(widget.order.id);
    if (!mounted) return;
    setState(() {
      _drivers = drivers.valueOrNull ?? const <AssignableDriver>[];
      _suggestions = suggestions.valueOrNull ?? const <DriverSuggestion>[];
      _loadingSuggestions = false;
      final ready = _drivers.where((d) => d.blocker == null);
      _driverId ??= ready.isEmpty ? null : ready.first.id;
      _loadingFleet = false;
    });
  }

  DriverSuggestion? get _suggestion => _suggestions.isEmpty ? null : _suggestions.first;

  AssignableDriver? get _driver {
    for (final d in _drivers) {
      if (d.id == _driverId) return d;
    }
    return null;
  }

  /// الاتصال بعميل الطلب: الرقم مشفر في قاعدة البيانات، فبيتقرأ من
  /// `/v1/orders/:id/pii` بسبب مكتوب وبيتسجل في سجل الوصول، بعدها بيفتح
  /// لوحة الاتصال. الرقم بيظهر على الزرار بعد أول قراءة.
  Future<void> _callCustomer() async {
    setState(() {
      _loadingCustomer = true;
      _error = null;
      _notice = null;
    });
    final r = await widget.repository.orderPii(widget.order.id);
    if (!mounted) return;
    final pii = r.valueOrNull;
    setState(() {
      _loadingCustomer = false;
      _customerPhone = pii?.recipientPhone;
    });
    if (pii == null) {
      setState(() => _notice = 'تعذّر قراءة بيانات العميل.');
      return;
    }
    final phone = (pii.recipientPhone ?? '').trim();
    if (phone.isEmpty) {
      setState(() => _notice = 'مفيش رقم مسجل لعميل الطلب ده.');
      return;
    }
    final launched = await launchUrl(
      Uri(scheme: 'tel', path: phone),
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) return;
    if (!launched) {
      setState(() => _notice = 'مش قادر يفتح لوحة الاتصال. الرقم: $phone');
    }
  }

  Future<void> _createTrip() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await widget.repository.createTrip(widget.order.id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _tripId = r.valueOrNull;
      _error = r.errorOrNull?.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = widget.order;
    final hasTrip = _tripId != null && _tripId!.isNotEmpty;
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
                        value: order.showsRoadDistance ? AdminFormat.km(order.distanceKm) : '—',
                        label: l10n.adminDistance,
                      ),
                      ZcStat(
                        value: order.amount == null ? '—' : AdminFormat.money(order.amount!),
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
                  InfoRow(
                    label: 'موعد التحميل',
                    value: order.pickupWindowStart == null
                        ? 'أقرب وقت متاح'
                        : AdminFormat.time(order.pickupWindowStart),
                  ),
                  InfoRow(label: 'أُنشئ', value: AdminFormat.time(order.createdAt)),
                ],
              ),
            ),
            const SizedBox(height: Tokens.s3),
            SizedBox(
              height: 46,
              child: OutlinedButton.icon(
                onPressed: _loadingCustomer ? null : _callCustomer,
                icon: const Icon(Icons.call_outlined, size: 18),
                label: Text(
                  (_customerPhone ?? '').trim().isEmpty
                      ? 'اتصل بالعميل'
                      : 'اتصل بالعميل · ${_customerPhone!.trim()}',
                  textDirection: TextDirection.rtl,
                ),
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
                message: 'تم تحديث البيانات',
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
              const SizedBox(height: Tokens.s3),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _createTrip,
                  child: Text(_busy ? '...' : 'جهّز الرحلة وابدأ التعيين'),
                ),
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
                if (_loadingSuggestions)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: Tokens.s3),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_suggestion != null) ...[
                  DriverSuggestionCard(
                    suggestion: _suggestion!,
                    onApprove: _busy || !hasTrip ? null : _assignSuggestion,
                    approving: _busy,
                  ),
                  const SizedBox(height: Tokens.s3),
                ] else
                  Padding(
                    padding: const EdgeInsets.only(bottom: Tokens.s2),
                    child: Text(
                      // صفر مرشحين من غير كلام بيخلي الأدمن يدوّر على سبب مش موجود.
                      'مفيش سواق مقترح للطلب ده. أدمن الشركة بيشوف سواقين شركته بس، '
                      'فاختار سواق من القائمة اللي تحت أو راجع إن في سواق فاضي وعربيته مناسبة.',
                      style: Tokens.caption,
                    ),
                  ),
                _label('اختار السائق'),
                if (_drivers.isEmpty)
                  const ZcStateStrip(
                    title: 'مفيش سائقين مسجّلين',
                    message: 'السائقين بيظهروا هنا بعد قبول طلب الانضمام ومعاهم شاحنتهم. راجع تبويب الشركاء.',
                    icon: Icons.person_off_outlined,
                    tone: IconTone.warning,
                  ),
                for (final d in _drivers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Tokens.s2),
                    child: Material(
                      color: Tokens.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Tokens.rMd),
                        side: BorderSide(color: _driverId == d.id ? Tokens.brand : Tokens.line),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        enabled: d.blocker == null,
                        onTap: d.blocker == null ? () => setState(() => _driverId = d.id) : null,
                        leading: Icon(_driverId == d.id ? Icons.radio_button_checked : Icons.radio_button_off, color: d.blocker == null ? Tokens.brand : Tokens.inkFaint),
                        title: Text(d.name, style: Tokens.body.copyWith(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          d.blocker ??
                              [if (d.truckTypeName != null) d.truckTypeName!, if (d.truckPlate != null) d.truckPlate!, if (d.companyName != null) d.companyName!].join(' • '),
                          style: Tokens.caption.copyWith(color: d.blocker == null ? Tokens.inkSoft : Tokens.warning),
                        ),
                        trailing: _suggestion?.driverId == d.id
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Tokens.brandSoft,
                                  borderRadius: BorderRadius.circular(Tokens.rPill),
                                ),
                                child: Text(
                                  'مقترح',
                                  style: Tokens.caption.copyWith(
                                    color: Tokens.brandDeep,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                const SizedBox(height: Tokens.s3),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy || _driver == null || _driver!.blocker != null ? null : _assign,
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
              const SizedBox(height: Tokens.s2),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _postpone,
                  icon: const Icon(Icons.event_repeat_outlined, size: 18),
                  label: const Text('تأجيل الشحنة'),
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

  Future<void> _assignSuggestion() async {
    final tripId = _tripId;
    final suggestion = _suggestion;
    if (tripId == null || suggestion == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final result = await widget.repository.assignTrip(
      tripId: tripId,
      truckId: suggestion.truckId,
      driverId: suggestion.driverId,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = result.errorOrNull?.message;
      _notice = result.isSuccess ? 'تم تعيين السائق المقترح' : null;
    });
    if (result.isSuccess) _finish();
  }

  Future<void> _assign() async {
    final tripId = _tripId;
    final driver = _driver;
    if (tripId == null || driver == null || driver.truckId == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final result = await widget.repository.assignTrip(
      tripId: tripId,
      truckId: driver.truckId!,
      driverId: driver.id,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = result.errorOrNull?.message;
      _notice = result.isSuccess ? 'تم تعيين الشاحنة والسائق' : null;
    });
    if (result.isSuccess) _finish();
  }

  /// تأجيل الشحنة: يوم وساعة وسبب. الخادم بيرفض الوقت اللي فات أو نهاية
  /// قبل البداية، وبيحفظ النافذة القديمة والجديدة في تاريخ الطلب.
  Future<void> _postpone() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 120)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
    if (time == null || !mounted) return;
    final start = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (start.isBefore(DateTime.now())) {
      setState(() => _error = 'الوقت اللي اخترته فات، اختار وقت جاي.');
      return;
    }
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('سبب التأجيل'),
        content: TextField(
          controller: reason,
          maxLength: 500,
          decoration: const InputDecoration(hintText: 'مثال: السواق مش متاح'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('تأجيل')),
        ],
      ),
    );
    final why = reason.text.trim();
    reason.dispose();
    if (confirmed != true || !mounted) return;
    if (why.length < 3) {
      setState(() => _error = 'اكتب سبب التأجيل.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final result = await widget.repository.postponeOrder(
      orderId: widget.order.id,
      windowStart: start,
      windowEnd: start.add(const Duration(hours: 3)),
      reason: why,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = result.errorOrNull?.message;
      _notice = result.isSuccess ? 'تم تأجيل الشحنة والعميل اتبلغ' : null;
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
