import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../client/data/client_repository.dart';
import '../../client/model/client_models.dart';
import '../../client/view/addresses_page.dart';
import '../../orders/data/orders_repository.dart';
import '../../orders/model/quote.dart';
import '../../orders/view/order_detail_page.dart';

/// إنشاء طلب شحن: داخلي (بمسافة على الخريطة) أو دولي (وزن حجمي + رسوم).
/// التسعير يتم على الخادم بعد إنشاء الطلب، ولا تظهر أي أرقام من العميل.
class CreateOrderPage extends StatefulWidget {
  const CreateOrderPage({
    super.key,
    this.international = false,
    this.truckTypeCode,
    this.cargoHint,
  });

  /// يفتح النموذج على الشحن الدولي مباشرة (من بلاطة «شحن دولي»).
  final bool international;

  /// فئة الشاحنة المقترحة (كود الخادم: quarter/jumbo/truck_5t/truck_10t/trailer).
  final String? truckTypeCode;

  /// وصف مبدئي للحمولة حسب الخدمة المختارة — المستخدم يقدر يغيّره.
  final String? cargoHint;

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  static const _incoterms = <String>['EXW', 'FOB', 'CIF', 'DAP', 'DDP'];

  final _formKey = GlobalKey<FormState>();
  final _weight = TextEditingController();
  final _volume = TextEditingController();
  final _cargo = TextEditingController();
  final _reference = TextEditingController();
  final _originCountry = TextEditingController(text: 'مصر');
  final _destinationCountry = TextEditingController();
  final _originCity = TextEditingController();
  final _destinationCity = TextEditingController();

  late bool _international = false;
  String _mode = 'sea';
  String _incoterm = 'CIF';
  bool _cooling = false;
  bool _busy = false;
  String? _error;

  String? _pickupId;
  String? _dropoffId;
  String? _truckTypeId;
  List<SavedAddress> _addresses = const [];
  List<TruckTypeOption> _truckTypes = const [];

  @override
  void initState() {
    super.initState();
    _international = widget.international;
    final hint = widget.cargoHint;
    if (hint != null && hint.isNotEmpty) _cargo.text = hint;
    _loadOptions();
  }

  @override
  void dispose() {
    for (final c in [_weight, _volume, _cargo, _reference, _originCountry, _destinationCountry, _originCity, _destinationCity]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOptions() async {
    final client = locator<ClientRepository>();
    final addresses = await client.addresses();
    final trucks = await client.truckTypes();
    if (!mounted) return;
    setState(() {
      _addresses = addresses.valueOrNull ?? const [];
      _truckTypes = trucks.valueOrNull ?? const [];
      final def = _addresses.where((a) => a.isDefault).toList();
      if (def.isNotEmpty) _pickupId ??= def.first.id;
      if (_pickupId == null && _addresses.isNotEmpty) _pickupId = _addresses.first.id;
      if (_truckTypeId == null && _truckTypes.isNotEmpty) {
        final wanted = widget.truckTypeCode;
        final match = wanted == null
            ? null
            : _truckTypes.where((t) => t.code == wanted).toList(growable: false);
        _truckTypeId = (match != null && match.isNotEmpty) ? match.first.id : _truckTypes.first.id;
      }
    });
  }

  SavedAddress? _addr(String? id) {
    for (final a in _addresses) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final repo = locator<OrdersRepository>();
    final pickup = _addr(_pickupId);
    final dropoff = _addr(_dropoffId);

    final result = await repo.create(
      pickupAddress: _international ? '${_originCity.text.trim()}، ${_originCountry.text.trim()}' : (pickup?.address ?? ''),
      dropoffAddress:
          _international ? '${_destinationCity.text.trim()}، ${_destinationCountry.text.trim()}' : (dropoff?.address ?? ''),
      weightKg: double.parse(_weight.text.trim()),
      volumeM3: double.parse(_volume.text.trim()),
      cargoDescription: _cargo.text.trim(),
      requiresCooling: _cooling,
      truckTypeId: _international ? null : _truckTypeId,
      clientReference: _reference.text.trim(),
      scope: _international ? 'international' : 'domestic',
      originCountry: _international ? _originCountry.text.trim() : null,
      destinationCountry: _international ? _destinationCountry.text.trim() : null,
      incoterm: _international ? _incoterm : null,
      mode: _international ? _mode : null,
    );

    if (!mounted) return;
    setState(() => _busy = false);

    final created = result.valueOrNull;
    if (created == null) {
      setState(() => _error = _message(result.errorOrNull));
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ResultSheet(result: created, international: _international),
    );
    if (!mounted) return;
    Navigator.of(context).pop(created.order);
  }

  String _message(ApiException? e) {
    switch (e?.code) {
      case 'distance_unavailable':
        return 'المسافة غير متاحة: العنوان المحفوظ لا يحتوي إحداثيات. أضف العنوان بإحداثياته من صفحة العناوين.';
      case 'cargo_must_have_weight_and_volume':
        return 'الوزن والحجم مطلوبان وأكبر من صفر.';
      case 'network_unavailable':
        return 'لا يوجد اتصال بالخادم. تحقق من الشبكة وأعد المحاولة.';
      default:
        return 'تعذر إنشاء الطلب (${e?.code ?? 'unknown_error'}).';
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPickAddresses = _addresses.isNotEmpty;
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: AppBar(title: const Text('طلب شحن جديد'), backgroundColor: Tokens.surface),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: Tokens.pagePadding,
          children: [
            _ScopeToggle(
              international: _international,
              onChanged: (v) => setState(() => _international = v),
            ),
            const SizedBox(height: Tokens.s4),
            _Card(
              title: _international ? 'مسار الشحنة' : 'الاستلام والتسليم',
              child: _international ? _intlRoute() : _domesticRoute(canPickAddresses),
            ),
            const SizedBox(height: Tokens.s3),
            _Card(title: 'الحمولة', child: _cargoFields()),
            const SizedBox(height: Tokens.s3),
            if (_international)
              _Card(
                title: 'الشحن الدولي',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('طريقة الشحن', style: Tokens.caption),
                    const SizedBox(height: Tokens.s2),
                    Row(
                      children: [
                        Expanded(
                          child: _ModeChip(
                            label: 'بحري',
                            hint: '45 ج.م/كجم',
                            selected: _mode == 'sea',
                            onTap: () => setState(() => _mode = 'sea'),
                          ),
                        ),
                        const SizedBox(width: Tokens.s2),
                        Expanded(
                          child: _ModeChip(
                            label: 'جوي',
                            hint: '320 ج.م/كجم',
                            selected: _mode == 'air',
                            onTap: () => setState(() => _mode = 'air'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Tokens.s4),
                    DropdownButtonFormField<String>(
                      initialValue: _incoterm,
                      decoration: const InputDecoration(labelText: 'شرط التسليم (Incoterm)'),
                      items: _incoterms
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(growable: false),
                      onChanged: (v) => setState(() => _incoterm = v ?? 'CIF'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: Tokens.s3),
            _Card(
              title: 'بيانات إضافية',
              child: Column(
                children: [
                  TextFormField(
                    controller: _reference,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'مرجع داخلي (اختياري)', hintText: 'PO-2026-014'),
                  ),
                  const SizedBox(height: Tokens.s3),
                  TextFormField(
                    controller: _cargo,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'وصف البضاعة (اختياري)', hintText: 'أثاث مكتبي مفكك'),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: Tokens.s3),
              Container(
                padding: Tokens.cardPadding,
                decoration: BoxDecoration(color: Tokens.dangerSoft, borderRadius: BorderRadius.circular(Tokens.rMd)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline, color: Tokens.danger, size: 18),
                    const SizedBox(width: Tokens.s2),
                    Expanded(child: Text(_error!, style: Tokens.body.copyWith(color: Tokens.danger))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: Tokens.s4),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('إنشاء الطلب وتسعيره'),
              ),
            ),
            const SizedBox(height: Tokens.s3),
            Text(
              _international
                  ? 'التسعير على الخادم: الوزن الحجمي (167 كجم/م³) + الشحن + الجمارك + المستندات.'
                  : 'التسعير على الخادم: أجرة أساس + مسافة الطريق الفعلية + وزن الحمولة + التبريد + الضريبة.',
              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Tokens.s6),
          ],
        ),
      ),
    );
  }

  Widget _domesticRoute(bool canPickAddresses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!canPickAddresses)
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.s3),
            child: Row(
              children: [
                Expanded(
                  child: Text('لا توجد عناوين محفوظة. أضف عنواناً بإحداثياته ليُحسب المسار.',
                      style: Tokens.caption.copyWith(color: Tokens.warning)),
                ),
                TextButton(
                  onPressed: () async {
                    await Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const AddressesPage()));
                    await _loadOptions();
                  },
                  child: const Text('إضافة عنوان'),
                ),
              ],
            ),
          ),
        DropdownButtonFormField<String>(
          initialValue: _pickupId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'عنوان الاستلام'),
          items: _addresses
              .map((a) => DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.label} — ${a.address}', overflow: TextOverflow.ellipsis),
                  ))
              .toList(growable: false),
          validator: (v) => v == null ? 'اختر عنوان الاستلام' : null,
          onChanged: (v) => setState(() => _pickupId = v),
        ),
        const SizedBox(height: Tokens.s3),
        DropdownButtonFormField<String>(
          initialValue: _dropoffId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'عنوان التسليم'),
          items: _addresses
              .where((a) => a.id != _pickupId)
              .map((a) => DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.label} — ${a.address}', overflow: TextOverflow.ellipsis),
                  ))
              .toList(growable: false),
          validator: (v) => v == null ? 'اختر عنوان التسليم' : null,
          onChanged: (v) => setState(() => _dropoffId = v),
        ),
        const SizedBox(height: Tokens.s3),
        DropdownButtonFormField<String>(
          initialValue: _truckTypeId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'فئة الشاحنة'),
          items: _truckTypes
              .map((t) => DropdownMenuItem(value: t.id, child: Text(t.nameAr)))
              .toList(growable: false),
          validator: (v) => v == null ? 'اختر فئة الشاحنة' : null,
          onChanged: (v) => setState(() => _truckTypeId = v),
        ),
      ],
    );
  }

  Widget _intlRoute() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _originCountry,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'بلد المنشأ'),
                validator: (v) => (v == null || v.trim().length < 2) ? 'مطلوب' : null,
              ),
            ),
            const SizedBox(width: Tokens.s2),
            Expanded(
              child: TextFormField(
                controller: _destinationCountry,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'بلد الوصول', hintText: 'السعودية'),
                validator: (v) => (v == null || v.trim().length < 2) ? 'مطلوب' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: Tokens.s3),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _originCity,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'مدينة الشحن', hintText: 'الإسكندرية'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
              ),
            ),
            const SizedBox(width: Tokens.s2),
            Expanded(
              child: TextFormField(
                controller: _destinationCity,
                decoration: const InputDecoration(labelText: 'مدينة الوصول', hintText: 'جدة'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cargoFields() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                decoration: const InputDecoration(labelText: 'الوزن (كجم)'),
                validator: (v) {
                  final d = double.tryParse((v ?? '').trim());
                  return (d == null || d <= 0) ? 'وزن غير صحيح' : null;
                },
              ),
            ),
            const SizedBox(width: Tokens.s2),
            Expanded(
              child: TextFormField(
                controller: _volume,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                decoration: const InputDecoration(labelText: 'الحجم (م³)'),
                validator: (v) {
                  final d = double.tryParse((v ?? '').trim());
                  return (d == null || d <= 0) ? 'حجم غير صحيح' : null;
                },
              ),
            ),
          ],
        ),
        if (!_international) ...[
          const SizedBox(height: Tokens.s2),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _cooling,
            onChanged: (v) => setState(() => _cooling = v),
            title: const Text('يحتاج تبريد'),
            subtitle: const Text('شاحنة مبردة ورسوم تبريد', style: Tokens.caption),
          ),
        ],
      ],
    );
  }
}

class _ScopeToggle extends StatelessWidget {
  const _ScopeToggle({required this.international, required this.onChanged});

  final bool international;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Tokens.s1),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rPill),
        border: Border.all(color: Tokens.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Pill(
              label: 'داخل مصر',
              selected: !international,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _Pill(
              label: 'شحن دولي',
              selected: international,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Tokens.brand : Colors.transparent,
      borderRadius: BorderRadius.circular(Tokens.rPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rPill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Tokens.s2 + 2),
          child: Center(
            child: Text(
              label,
              style: Tokens.body.copyWith(
                color: selected ? Colors.white : Tokens.inkSoft,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.label, required this.hint, required this.selected, required this.onTap});

  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Tokens.brandSoft : Tokens.surfaceMuted,
      borderRadius: BorderRadius.circular(Tokens.rMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(Tokens.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rMd),
            border: Border.all(color: selected ? Tokens.brand : Tokens.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Tokens.h3.copyWith(color: selected ? Tokens.brandDeep : Tokens.ink)),
              const SizedBox(height: 2),
              Text(hint, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Tokens.h3),
          const SizedBox(height: Tokens.s3),
          child,
        ],
      ),
    );
  }
}

class _ResultSheet extends StatelessWidget {
  const _ResultSheet({required this.result, required this.international});

  final OrderQuoteResult result;
  final bool international;

  @override
  Widget build(BuildContext context) {
    final q = result.quote;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Tokens.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: Tokens.success),
                const SizedBox(width: Tokens.s2),
                Expanded(child: Text('تم إنشاء الطلب', style: Tokens.h2)),
              ],
            ),
            const SizedBox(height: Tokens.s3),
            _kv('رقم الطلب', _shortId(result.order.id)),
            if (result.order.clientReference != null && result.order.clientReference!.isNotEmpty)
              _kv('المرجع', result.order.clientReference!),
            if (q != null) ...[
              const Divider(height: Tokens.s5),
              if (international) ...[
                _kv('الوزن الحجمي', '${q.chargeableWeightKg?.toStringAsFixed(1) ?? '-'} كجم'),
                _kv('الشحن', _money(q.freight)),
                _kv('الجمارك', _money(q.customsFee)),
                _kv('المستندات', _money(q.docsFee)),
                _kv('الطريقة', q.mode == 'air' ? 'جوي' : 'بحري'),
              ] else ...[
                _kv('المسافة', '${q.distanceKm?.toStringAsFixed(1) ?? '-'} كم'),
                _kv('أجرة أساس', _money(q.baseFare)),
                _kv('أجرة المسافة', _money(q.distanceFare)),
                _kv('أجرة الوزن', _money(q.weightFare)),
                if ((q.coolingFee ?? 0) > 0) _kv('تبريد', _money(q.coolingFee)),
                if ((q.taxAmount ?? 0) > 0) _kv('ضريبة (${q.taxPercent?.toStringAsFixed(0) ?? '0'}%)', _money(q.taxAmount)),
              ],
              const Divider(height: Tokens.s5),
              Row(
                children: [
                  Expanded(child: Text('الإجمالي', style: Tokens.h3)),
                  Text(_money(q.total), style: Tokens.h2.copyWith(color: Tokens.brandDeep)),
                ],
              ),
            ] else
              Container(
                padding: const EdgeInsets.all(Tokens.s3),
                decoration: BoxDecoration(color: Tokens.warningSoft, borderRadius: BorderRadius.circular(Tokens.rMd)),
                child: Text(
                  'أُنشئ الطلب لكن التسعير لم يكتمل (${result.quoteError ?? 'unknown'}). راجع العناوين ثم أعد التسعير من صفحة الطلب.',
                  style: Tokens.caption.copyWith(color: Tokens.warning),
                ),
              ),
            const SizedBox(height: Tokens.s4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('إغلاق'),
                  ),
                ),
                const SizedBox(width: Tokens.s2),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final nav = Navigator.of(context);
                      nav.pop();
                      nav.push(MaterialPageRoute(
                        builder: (_) => OrderDetailPage(orderId: result.order.id, initial: result.order),
                      ));
                    },
                    child: const Text('عرض الطلب'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(child: Text(k, style: Tokens.body.copyWith(color: Tokens.inkSoft))),
            Text(v, style: Tokens.body.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      );

  String _money(double? v) => v == null ? '-' : '${v.toStringAsFixed(2)} ج.م';

  String _shortId(String id) => id.length <= 8 ? id : 'ZC-${id.substring(0, 8).toUpperCase()}';
}
