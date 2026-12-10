import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../orders/model/shipment_box.dart';
import '../flow/service_flow.dart';
import '../widgets/box_editor.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../client/data/client_repository.dart';
import '../../client/model/client_models.dart';
import '../../client/model/intl_lane.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/money_text.dart';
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
  DateTime? _scheduledAt;
  final _recipientName = TextEditingController();
  final _recipientPhone = TextEditingController();
  final _reference = TextEditingController();
  late bool _international = false;
  String _incoterm = 'CIF';
  bool _cooling = false;
  /// التسعير بالوزن والحجم زي الأول، أو بأبعاد كراتين العميل.
  bool _byBoxes = true;
  // كرتونة واحدة فاضية من الأول: الصفحة بتفتح على الكراتين زي أرامكس،
  // فالعميل لازم يلاقي مكان يكتب فيه المقاسات على طول.
  List<ShipmentBox> _boxes = const [
    ShipmentBox(lengthCm: 0, widthCm: 0, heightCm: 0, weightKg: 0),
  ];
  bool _busy = false;
  String? _error;

  String? _pickupId;
  String? _dropoffId;
  String? _truckTypeId;

  /// العميل اختار المركبة بنفسه: بعدها مبنغيّرش اختياره باقتراح.
  bool _truckTouched = false;
  List<SavedAddress> _addresses = const [];
  List<TruckTypeOption> _truckTypes = const [];

  /// وجهات النقل الدولي: التسعير الدولي على سطر الوجهة (تريلا) مش على الوزن.
  String? _laneId;
  List<IntlLane> _lanes = const [];

  IntlLane? get _lane {
    for (final l in _lanes) {
      if (l.id == _laneId) return l;
    }
    return null;
  }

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
    for (final c in [_weight, _volume, _cargo, _reference, _recipientName, _recipientPhone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOptions() async {
    final client = locator<ClientRepository>();
    final addresses = await client.addresses();
    final trucks = await client.truckTypes();
    final lanes = await client.intlLanes();
    if (!mounted) return;
    setState(() {
      _addresses = addresses.valueOrNull ?? const [];
      _truckTypes = trucks.valueOrNull ?? const [];
      _lanes = lanes.valueOrNull ?? const [];
      if (_laneId == null && _lanes.isNotEmpty) _laneId = _lanes.first.id;
      final def = _addresses.where((a) => a.isDefault).toList();
      if (def.isNotEmpty) _pickupId ??= def.first.id;
      if (_pickupId == null && _addresses.isNotEmpty) {
        _pickupId = _addresses.first.id;
      }
      // مبنحطّش أصغر مركبة كافتراضي: العميل اللي حسب ٤٫٥ طن كان بياخد «ربع نقل».
      // الافتراضي بييجي من الحمولة نفسها، أو من الخدمة اللي فتحت الصفحة.
      final wanted = widget.truckTypeCode;
      if (_truckTypeId == null && wanted != null) {
        final match = _truckTypes.where((t) => t.code == wanted).toList(growable: false);
        if (match.isNotEmpty) {
          _truckTypeId = match.first.id;
          _truckTouched = true;
        }
      }
    });
  }

  /// الحمولة اللي العميل كتبها: وزن وحجم. الكراتين بتتحسب من أبعادها.
  LoadEstimate? _loadEstimate() {
    if (_byBoxes) {
      if (_boxes.isEmpty) return null;
      final kg = _boxes.fold<double>(0, (sum, b) => sum + b.totalWeightKg);
      final m3 = _boxes.fold<double>(0, (sum, b) => sum + b.volumeM3);
      if (kg <= 0 || m3 <= 0) return null;
      return LoadEstimate(weightKg: kg, volumeM3: m3);
    }
    final kg = double.tryParse(_weight.text.trim());
    if (kg == null || kg <= 0) return null;
    final m3 = double.tryParse(_volume.text.trim());
    return LoadEstimate(weightKg: kg, volumeM3: (m3 == null || m3 <= 0) ? 0 : m3);
  }

  /// أصغر مركبة تشيل الحمولة بالوزن **والحجم** (الحجمي بيدخل عن طريق سعة الحجم).
  TruckTypeOption? get _suggestedTruck {
    final load = _loadEstimate();
    if (load == null) return null;
    return pickTruck(_truckTypes, load, cooling: _cooling);
  }

  void _syncTruck() {
    if (_truckTouched) return;
    final pick = _suggestedTruck;
    setState(() => _truckTypeId = pick?.id ?? _truckTypeId);
  }

  static String _capacityLabel(TruckTypeOption t) {
    final kg = t.maxWeightKg;
    final m3 = t.maxVolumeM3;
    final w = kg == null
        ? ''
        : kg >= 1000
            ? '${(kg / 1000).toStringAsFixed(kg % 1000 == 0 ? 0 : 1)} طن'
            : '${kg.toStringAsFixed(0)} كجم';
    return [if (w.isNotEmpty) w, if (m3 != null) '${m3.toStringAsFixed(0)} م³'].join(' / ');
  }

  SavedAddress? _addr(String? id) {
    for (final a in _addresses) {
      if (a.id == id) return a;
    }
    return null;
  }

  static String _fmtCm(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  /// كرتونة ناقصة (مقاس أو وزن صفر) مش طلب صالح: بنوقف قبل ما ننده الخادم.
  String? _boxesError() {
    if (_boxes.isEmpty) return 'ضيف كرتونة واحدة على الأقل.';
    for (var i = 0; i < _boxes.length; i++) {
      final b = _boxes[i];
      if (b.lengthCm <= 0 || b.widthCm <= 0 || b.heightCm <= 0) {
        return 'كرتونة ${i + 1}: اكتب الطول والعرض والارتفاع.';
      }
      if (b.weightKg <= 0) return 'كرتونة ${i + 1}: اكتب الوزن.';
      // نفس حدود أرامكس اللي الباك إند بيرفضها، بنقولها قبل الإرسال.
      final sides = [b.lengthCm, b.widthCm, b.heightCm];
      final longest = sides.reduce((a, c) => a > c ? a : c);
      if (longest > kMaxBoxSideCm) {
        return 'كرتونة ${i + 1}: أطول ضلع ${_fmtCm(longest)} سم، '
            'والحد ${kMaxBoxSideCm.toStringAsFixed(0)} سم.';
      }
      final sum = sides.reduce((a, c) => a + c);
      if (sum > kMaxBoxDimensionsSumCm) {
        return 'كرتونة ${i + 1}: مجموع الأبعاد ${_fmtCm(sum)} سم، '
            'والحد ${kMaxBoxDimensionsSumCm.toStringAsFixed(0)} سم.';
      }
    }
    return null;
  }

  Future<void> _submit() async {
    if (_byBoxes) {
      final boxError = _boxesError();
      if (boxError != null) {
        setState(() => _error = boxError);
        return;
      }
    } else if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });

    final repo = locator<OrdersRepository>();
    final pickup = _addr(_pickupId);
    final dropoff = _addr(_dropoffId);

    final result = await repo.create(
      pickupAddress: pickup?.address ?? '',
      dropoffAddress: _international ? (_lane?.laneAr ?? '') : (dropoff?.address ?? ''),
      pickupLat: pickup?.lat,
      pickupLng: pickup?.lng,
      dropoffLat: dropoff?.lat,
      dropoffLng: dropoff?.lng,
      // في وضع الكراتين الوزن والحجم بيتحسبوا من الأبعاد على الخادم.
      weightKg: _byBoxes ? null : double.parse(_weight.text.trim()),
      volumeM3: _byBoxes ? null : double.tryParse(_volume.text.trim()),
      boxes: _byBoxes ? _boxes : null,
      cargoDescription: _cargo.text.trim(),
      requiresCooling: _cooling,
      truckTypeId: _international ? null : _truckTypeId,
      clientReference: _reference.text.trim(),
      recipientName: _recipientName.text.trim(),
      recipientPhone: _recipientPhone.text.trim(),
      pickupWindowStart: _scheduledAt,
      pickupWindowEnd: _scheduledAt?.add(const Duration(hours: 3)),
      scope: _international ? 'international' : 'domestic',
      originCountry: _international ? 'مصر' : null,
      destinationCountry: _international ? _lane?.laneAr : null,
      incoterm: _international ? _incoterm : null,
      intlLaneId: _international ? _laneId : null,
    );

    if (!mounted) return;
    setState(() => _busy = false);

    final created = result.valueOrNull;
    if (created == null) {
      setState(() => _error = _message(result.errorOrNull));
      return;
    }

    // شيت النتيجة مش بيتشال بالسحب ولا بالضغط برّه: ده تأكيد إن الطلب
    // اتسجل، وضياعه بيسيب العميل مش متأكد لو الطلب اتعمل ولا لأ.
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) =>
          _ResultSheet(result: created, international: _international),
    );
    if (!mounted) return;
    Navigator.of(context).pop(created.order);
  }

  String _message(ApiException? e) {
    final l10n = AppLocalizations.of(context);
    switch (e?.code) {
      case 'distance_unavailable':
        return l10n.createErrDistance;
      case 'cargo_must_have_weight_and_volume':
      case 'cargo_must_have_weight':
        return 'اكتب وزن الشحنة.';
      case 'box_side_exceeds_limit':
        return 'أطول ضلع في الكرتونة ${kMaxBoxSideCm.toStringAsFixed(0)} سم بحد أقصى. عدّل المقاسات أو قسّم الشحنة.';
      case 'box_dimensions_sum_exceeds_limit':
        return 'مجموع أبعاد الكرتونة ${kMaxBoxDimensionsSumCm.toStringAsFixed(0)} سم بحد أقصى. عدّل المقاسات أو قسّم الشحنة.';
      case 'network_unavailable':
        return l10n.createErrNetwork;
      case 'weight_exceeds_truck_capacity':
        return l10n.createErrWeight;
      case 'volume_exceeds_truck_capacity':
        return l10n.createErrVolume;
      case 'truck_type_cannot_carry_cooled_cargo':
        return l10n.createErrCooling;
      case 'order_without_truck_type':
        return 'اختار نوع المركبة قبل إرسال الطلب.';
      case 'intl_lane_required':
        return 'اختار وجهة الشحنة من القايمة.';
      case 'intl_tariff_not_found':
        return 'الوجهة دي مش متسجّلة في جدول الأسعار. اختار وجهة تانية أو كلّم الدعم.';
      case 'currency_rate_missing':
        return 'سعر صرف عملة الوجهة دي مش موثّق، فمش بنقدر نحسب السعر بالجنيه. اختار وجهة تانية أو كلّم الدعم.';
      default:
        return l10n.createErrGeneric(e?.code ?? 'unknown_error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canPickAddresses = _addresses.isNotEmpty;
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: Column(
        children: [
          BrandHeader(title: l10n.createOrderTitle, showBack: true, height: 96),
          Expanded(
            child: Form(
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
                    title: _international
                        ? l10n.createRouteIntl
                        : l10n.createRouteDomestic,
                    child: _international
                        ? _intlRoute()
                        : _domesticRoute(canPickAddresses),
                  ),
                  const SizedBox(height: Tokens.s3),
                  _Card(
                    title: l10n.createCargoSection,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text('بالوزن والحجم')),
                            ButtonSegment(value: true, label: Text('بأبعاد الكراتين')),
                          ],
                          selected: {_byBoxes},
                          onSelectionChanged: (v) => setState(() {
                            _byBoxes = v.first;
                            if (_byBoxes && _boxes.isEmpty) {
                              _boxes = const [ShipmentBox(lengthCm: 0, widthCm: 0, heightCm: 0, weightKg: 0)];
                            }
                          }),
                        ),
                        const SizedBox(height: Tokens.s3),
                        if (_byBoxes) ...[
                          BoxEditor(
                            boxes: _boxes,
                            onChanged: (b) {
                              setState(() => _boxes = b);
                              _syncTruck();
                            },
                          ),
                          // خطأ الكرتونة جنب الخانات نفسها، مش فوق الصفحة.
                          if (_boxesError() != null) ...[
                            const SizedBox(height: Tokens.s2),
                            Text(
                              _boxesError()!,
                              style: Tokens.caption.copyWith(color: Tokens.danger),
                            ),
                          ],
                        ] else
                          _cargoFields(),
                      ],
                    ),
                  ),
                  const SizedBox(height: Tokens.s4),
                  _Card(title: l10n.createScheduleTitle, child: _scheduleFields()),
                  const SizedBox(height: Tokens.s4),
                  _Card(
                    title: l10n.createRecipientSection,
                    child: _recipientFields(),
                  ),
                  const SizedBox(height: Tokens.s3),
                  if (_international)
                    _Card(
                      title: l10n.createIntlSection,
                      child: DropdownButtonFormField<String>(
                        initialValue: _incoterm,
                        decoration: InputDecoration(labelText: l10n.createIncoterm),
                        items: _incoterms
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(growable: false),
                        onChanged: (v) => setState(() => _incoterm = v ?? 'CIF'),
                      ),
                    ),
                  if (_international)
                    _Card(title: 'السعر', child: _lanePrice()),
                  const SizedBox(height: Tokens.s3),
                  _Card(
                    title: l10n.createExtraSection,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _reference,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.createClientRef,
                            hintText: 'PO-2026-014',
                          ),
                        ),
                        const SizedBox(height: Tokens.s3),
                        TextFormField(
                          controller: _cargo,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: l10n.createCargoDesc,
                            hintText: l10n.createCargoDescHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: Tokens.s3),
                    Container(
                      padding: Tokens.cardPadding,
                      decoration: BoxDecoration(
                        color: Tokens.dangerSoft,
                        borderRadius: BorderRadius.circular(Tokens.rMd),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Tokens.danger,
                            size: 18,
                          ),
                          const SizedBox(width: Tokens.s2),
                          Expanded(
                            child: Text(
                              _error!,
                              style: Tokens.body.copyWith(color: Tokens.danger),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: Tokens.s4),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              Tokens.s4,
              Tokens.s3,
              Tokens.s4,
              Tokens.s3 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              color: Tokens.surface,
              border: Border(top: BorderSide(color: Tokens.line)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.createSubmit),
                  ),
                ),
                const SizedBox(height: Tokens.s2),
                Text(
                  _international
                      ? l10n.createPricingIntl
                      : l10n.createPricingDomestic,
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _domesticRoute(bool canPickAddresses) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!canPickAddresses)
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.s3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.createNoAddresses,
                    style: Tokens.caption.copyWith(color: Tokens.warning),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddressesPage()),
                    );
                    await _loadOptions();
                  },
                  child: Text(l10n.createAddAddress),
                ),
              ],
            ),
          ),
        DropdownButtonFormField<String>(
          initialValue: _pickupId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.createPickupAddress),
          items: _addresses
              .map(
                (a) => DropdownMenuItem(
                  value: a.id,
                  child: Text(
                    '${a.label} — ${a.address}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          validator: (v) => v == null ? l10n.createPickupRequired : null,
          onChanged: (v) => setState(() => _pickupId = v),
        ),
        const SizedBox(height: Tokens.s3),
        DropdownButtonFormField<String>(
          initialValue: _dropoffId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.createDropoffAddress),
          items: _addresses
              .where((a) => a.id != _pickupId)
              .map(
                (a) => DropdownMenuItem(
                  value: a.id,
                  child: Text(
                    '${a.label} — ${a.address}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          validator: (v) => v == null ? l10n.createDropoffRequired : null,
          onChanged: (v) => setState(() => _dropoffId = v),
        ),
        const SizedBox(height: Tokens.s3),
        DropdownButtonFormField<String>(
          initialValue: _truckTypeId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.createTruckClass),
          items: _truckTypes
              .map((t) => DropdownMenuItem(
                    value: t.id,
                    child: Text(
                      '${t.nameAr} — حتى ${_capacityLabel(t)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ))
              .toList(growable: false),
          validator: (v) => v == null ? l10n.createTruckClassRequired : null,
          onChanged: (v) => setState(() {
            _truckTypeId = v;
            _truckTouched = true;
          }),
        ),
        if (!_international) ...[
          const SizedBox(height: Tokens.s2),
          if (_suggestedTruck != null)
            Text(
              'المركبة المقترحة: ${_suggestedTruck!.nameAr} — أصغر مركبة تشيل ${_loadEstimate() == null ? 'الحمولة' : 'الوزن والحجم دول'}.',
              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
            )
          else if (_loadEstimate() != null && _truckTypes.isNotEmpty)
            Text(
              'الحمولة دي أكبر من أكبر مركبة متاحة. قلّل الحمولة أو كلّم الدعم. الشحن الزائد على مسؤولية العميل دون أدنى مسؤولية على الشركة.',
              style: Tokens.caption.copyWith(color: Tokens.danger),
            ),
        ],
      ],
    );
  }

  Widget _intlRoute() {
    final l10n = AppLocalizations.of(context);
    final lane = _lane;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _pickupId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.createPickupAddress),
          items: _addresses
              .map((a) => DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.label} — ${a.address}', overflow: TextOverflow.ellipsis),
                  ))
              .toList(growable: false),
          validator: (v) => v == null ? l10n.createPickupRequired : null,
          onChanged: (v) => setState(() => _pickupId = v),
        ),
        const SizedBox(height: Tokens.s3),
        DropdownButtonFormField<String>(
          initialValue: _laneId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'وجهة الشحنة'),
          items: _lanes
              .map((l) => DropdownMenuItem(
                    value: l.id,
                    child: Text(l.laneAr, overflow: TextOverflow.ellipsis),
                  ))
              .toList(growable: false),
          validator: (v) => v == null ? 'اختار وجهة الشحنة.' : null,
          onChanged: (v) => setState(() => _laneId = v),
        ),
        if (_lanes.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Tokens.s2),
            child: Text(
              'مفيش وجهات مسجّلة دلوقتي. كلّم الدعم.',
              style: Tokens.caption.copyWith(color: Tokens.warning),
            ),
          )
        else if (lane?.vehicle != null)
          Padding(
            padding: const EdgeInsets.only(top: Tokens.s2),
            child: Text(
              'الحمولة على ${lane!.vehicle!.nameAr}: لحد ${lane.vehicle!.maxWeightKg.toStringAsFixed(0)} كجم و${lane.vehicle!.maxVolumeM3.toStringAsFixed(0)} م³.',
              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
            ),
          ),
      ],
    );
  }

  /// السعر بيظهر قبل الإرسال: العميل مش بيدفع ولا بيرسل طلب وهو مش عارف الرقم.
  Widget _lanePrice() {
    final lane = _lane;
    if (lane == null) {
      return Text(
        'اختار وجهة الشحنة علشان يظهر السعر.',
        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
      );
    }
    final original = '${lane.amount.toStringAsFixed(2)} ${currencySymbol(lane.currency)}';
    if (!lane.priceable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(original, style: Tokens.h2),
          const SizedBox(height: Tokens.s2),
          Container(
            padding: Tokens.cardPadding,
            decoration: BoxDecoration(
              color: Tokens.warningSoft,
              borderRadius: BorderRadius.circular(Tokens.rMd),
            ),
            child: Text(
              'سعر صرف ${currencySymbol(lane.currency)} مش موثّق دلوقتي، فمش بنقدر نحسب السعر بالجنيه. اختار وجهة تانية أو كلّم الدعم.',
              style: Tokens.caption.copyWith(color: Tokens.warning),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(original, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
        const SizedBox(height: 2),
        MoneyText(amount: lane.egpAmount!, style: Tokens.display, color: Tokens.brandDeep),
        const SizedBox(height: Tokens.s2),
        Text(_rateLine(lane), style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
        if (lane.rateStale)
          Padding(
            padding: const EdgeInsets.only(top: Tokens.s1),
            child: Text(
              'سعر الصرف قديم (أكتر من 24 ساعة) — السعر بيتأكد قبل التنفيذ.',
              style: Tokens.caption.copyWith(color: Tokens.warning),
            ),
          ),
      ],
    );
  }

  String _rateLine(IntlLane lane) {
    final src = lane.officialRate
        ? 'سعر البنك المركزي'
        : (lane.rateManual ? 'سعر مُدخل يدويًا من الإدارة' : 'سعر صرف مسجّل');
    final age = lane.rateAgeHours;
    if (age == null) return src;
    if (age < 1) return '$src — محدَّث دلوقتي';
    return '$src — محدَّث قبل ${age.toStringAsFixed(0)} ساعة';
  }

  /// الموعد اللي العميل بيختاره بيتحول لنافذة تحميل: البداية وقته، والنهاية
  /// بعده بثلاث ساعات. الخادم بيرفض أي وقت فات أو نهاية قبل البداية.
  Future<void> _pickSchedule() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 120)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt ?? now.add(const Duration(hours: 3))),
    );
    if (time == null || !mounted) return;
    final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (picked.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.createSchedulePast)));
      return;
    }
    setState(() => _scheduledAt = picked);
  }

  Widget _scheduleFields() {
    final l10n = AppLocalizations.of(context);
    final at = _scheduledAt;
    String two(int v) => v.toString().padLeft(2, '0');
    final label = at == null
        ? l10n.createScheduleNone
        : '${l10n.createSchedulePicked} ${at.day}/${at.month}/${at.year} — ${two(at.hour)}:${two(at.minute)}';
    return Column(
      children: [
        InkWell(
          onTap: _pickSchedule,
          borderRadius: BorderRadius.circular(Tokens.rMd),
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: '',
              suffixIcon: Icon(Icons.event_outlined),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(label, style: Tokens.body),
            ),
          ),
        ),
        if (at != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _scheduledAt = null),
              icon: const Icon(Icons.close, size: 16),
              label: Text(l10n.createScheduleClear),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(l10n.createScheduleHint, style: Tokens.caption),
        ),
      ],
    );
  }

  Widget _recipientFields() {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        TextFormField(
          controller: _recipientName,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.createRecipientName),
        ),
        const SizedBox(height: Tokens.s2),
        TextFormField(
          controller: _recipientPhone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.createRecipientPhone),
        ),
        const SizedBox(height: Tokens.s2),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(l10n.createRecipientHint, style: Tokens.caption),
        ),
      ],
    );
  }

  Widget _cargoFields() {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: InputDecoration(labelText: l10n.weight),
                onChanged: (_) => _syncTruck(),
                validator: (v) {
                  final d = double.tryParse((v ?? '').trim());
                  return (d == null || d <= 0)
                      ? l10n.createWeightInvalid
                      : null;
                },
              ),
            ),
            const SizedBox(width: Tokens.s2),
            Expanded(
              child: TextFormField(
                controller: _volume,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                // الحجم اختياري زي أرامكس: اللي معاه مقاسات يكتبها، واللي مش
                // عارفها بيكمّل بالوزن من غير ما الطلب يتوقف.
                decoration: InputDecoration(labelText: '${l10n.volumeM3} (اختياري)'),
                onChanged: (_) => _syncTruck(),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  final d = double.tryParse(t);
                  return (d == null || d <= 0) ? l10n.createVolumeInvalid : null;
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
            title: Text(l10n.createNeedsCooling),
            subtitle: Text(l10n.createNeedsCoolingHint, style: Tokens.caption),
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
    final l10n = AppLocalizations.of(context);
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
              label: l10n.createScopeDomestic,
              selected: !international,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _Pill(
              label: l10n.createScopeIntl,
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
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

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

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        side: const BorderSide(color: Tokens.line),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: Tokens.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                      color: Tokens.brand, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: Tokens.s2),
                Text(title, style: Tokens.h3),
              ]),
              const SizedBox(height: Tokens.s3),
              child,
            ],
          ),
        ),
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
    final l10n = AppLocalizations.of(context);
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
                Expanded(child: Text(l10n.createResultTitle, style: Tokens.h2)),
              ],
            ),
            const SizedBox(height: Tokens.s3),
            _kv(l10n.createOrderNo, _shortId(result.order.id)),
            if (result.order.clientReference != null &&
                result.order.clientReference!.isNotEmpty)
              _kv(l10n.createReference, result.order.clientReference!),
            if (q != null) ...[
              const Divider(height: Tokens.s5),
              if (international && q.isLanePriced) ...[
                _kv('الوجهة', q.laneAr!),
                if (q.baseAmount != null)
                  _kv('سعر الوجهة', moneyLabel(q.baseAmount!, currency: q.laneCurrency ?? 'EGP')),
                _kv(
                  'سعر الصرف',
                  q.rateManual ? 'مُدخل يدويًا من الإدارة' : 'البنك المركزي',
                ),
              ] else if (international) ...[
                _kv(
                  l10n.createChargeableWeight,
                  l10n.unitKg(q.chargeableWeightKg?.toStringAsFixed(1) ?? '-'),
                ),
                _kv(l10n.createFreight, _money(l10n, q.freight)),
                _kv(l10n.createCustoms, _money(l10n, q.customsFee)),
                _kv(l10n.createDocs, _money(l10n, q.docsFee)),
                _kv(
                  l10n.createModeLabel,
                  q.mode == 'air' ? l10n.modeAir : l10n.modeSea,
                ),
              ] else ...[
                _kv(
                  l10n.createDistance,
                  l10n.unitKm(q.distanceKm?.toStringAsFixed(1) ?? '-'),
                ),
                _kv(l10n.createBaseFare, _money(l10n, q.baseFare)),
                _kv(l10n.createDistanceFare, _money(l10n, q.distanceFare)),
                _kv(l10n.createWeightFare, _money(l10n, q.weightFare)),
                if ((q.coolingFee ?? 0) > 0)
                  _kv(l10n.createCoolingFee, _money(l10n, q.coolingFee)),
                if ((q.taxAmount ?? 0) > 0)
                  _kv(
                    l10n.createTaxPercent(
                      q.taxPercent?.toStringAsFixed(0) ?? '0',
                    ),
                    _money(l10n, q.taxAmount),
                  ),
              ],
              const Divider(height: Tokens.s5),
              Row(
                children: [
                  Expanded(child: Text(l10n.createTotal, style: Tokens.h3)),
                  Text(
                    _money(l10n, q.total),
                    style: Tokens.h2.copyWith(color: Tokens.brandDeep),
                  ),
                ],
              ),
            ] else
              Container(
                padding: const EdgeInsets.all(Tokens.s3),
                decoration: BoxDecoration(
                  color: Tokens.warningSoft,
                  borderRadius: BorderRadius.circular(Tokens.rMd),
                ),
                child: Text(
                  l10n.createQuoteIncomplete(
                    _quoteErrorText(l10n, result.quoteError),
                  ),
                  style: Tokens.caption.copyWith(color: Tokens.warning),
                ),
              ),
            const SizedBox(height: Tokens.s4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.close),
                  ),
                ),
                const SizedBox(width: Tokens.s2),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final nav = Navigator.of(context);
                      nav.pop();
                      nav.push(
                        MaterialPageRoute(
                          builder: (_) => OrderDetailPage(
                            orderId: result.order.id,
                            initial: result.order,
                          ),
                        ),
                      );
                    },
                    child: Text(l10n.createViewOrder),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// سبب فشل التسعير بكلام مفهوم بدل كود الـAPI الخام.
  String _quoteErrorText(AppLocalizations l10n, String? code) => switch (code) {
    'distance_unavailable' => l10n.createErrDistance,
    'weight_exceeds_truck_capacity' => l10n.createErrWeight,
    'volume_exceeds_truck_capacity' => l10n.createErrVolume,
    'truck_type_cannot_carry_cooled_cargo' => l10n.createErrCooling,
    _ => code ?? 'unknown',
  };

  Widget _kv(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(k, style: Tokens.body.copyWith(color: Tokens.inkSoft)),
        ),
        Text(v, style: Tokens.body.copyWith(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  String _money(AppLocalizations l10n, double? v) =>
      v == null ? '-' : l10n.moneyEgp(v.toStringAsFixed(2));

  String _shortId(String id) =>
      id.length <= 8 ? id : 'ZC-${id.substring(0, 8).toUpperCase()}';
}
