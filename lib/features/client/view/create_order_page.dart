import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../l10n/app_localizations.dart';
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
  final _originCountry = TextEditingController();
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

  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    _international = widget.international;
    final hint = widget.cargoHint;
    if (hint != null && hint.isNotEmpty) _cargo.text = hint;
    _loadOptions();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    // بلد المنشأ الافتراضي حسب لغة التطبيق (مصر / Egypt)
    _originCountry.text = AppLocalizations.of(context)
        .createOriginCountryDefault;
  }

  @override
  void dispose() {
    for (final c in [
      _weight,
      _volume,
      _cargo,
      _reference,
      _originCountry,
      _destinationCountry,
      _originCity,
      _destinationCity,
    ]) {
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
      if (_pickupId == null && _addresses.isNotEmpty) {
        _pickupId = _addresses.first.id;
      }
      if (_truckTypeId == null && _truckTypes.isNotEmpty) {
        final wanted = widget.truckTypeCode;
        final match = wanted == null
            ? null
            : _truckTypes
                  .where((t) => t.code == wanted)
                  .toList(growable: false);
        _truckTypeId = (match != null && match.isNotEmpty)
            ? match.first.id
            : _truckTypes.first.id;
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
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });

    final repo = locator<OrdersRepository>();
    final pickup = _addr(_pickupId);
    final dropoff = _addr(_dropoffId);

    final result = await repo.create(
      pickupAddress: _international
          ? l10n.createAddressJoin(
              _originCity.text.trim(),
              _originCountry.text.trim(),
            )
          : (pickup?.address ?? ''),
      dropoffAddress: _international
          ? l10n.createAddressJoin(
              _destinationCity.text.trim(),
              _destinationCountry.text.trim(),
            )
          : (dropoff?.address ?? ''),
      pickupLat: pickup?.lat,
      pickupLng: pickup?.lng,
      dropoffLat: dropoff?.lat,
      dropoffLng: dropoff?.lng,
      weightKg: double.parse(_weight.text.trim()),
      volumeM3: double.parse(_volume.text.trim()),
      cargoDescription: _cargo.text.trim(),
      requiresCooling: _cooling,
      truckTypeId: _international ? null : _truckTypeId,
      clientReference: _reference.text.trim(),
      scope: _international ? 'international' : 'domestic',
      originCountry: _international ? _originCountry.text.trim() : null,
      destinationCountry: _international
          ? _destinationCountry.text.trim()
          : null,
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
        return l10n.createErrCargo;
      case 'network_unavailable':
        return l10n.createErrNetwork;
      case 'weight_exceeds_truck_capacity':
        return l10n.createErrWeight;
      case 'volume_exceeds_truck_capacity':
        return l10n.createErrVolume;
      case 'truck_type_cannot_carry_cooled_cargo':
        return l10n.createErrCooling;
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
                  _Card(title: l10n.createCargoSection, child: _cargoFields()),
                  const SizedBox(height: Tokens.s3),
                  if (_international)
                    _Card(
                      title: l10n.createIntlSection,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.createShippingMode, style: Tokens.caption),
                          const SizedBox(height: Tokens.s2),
                          Row(
                            children: [
                              Expanded(
                                child: _ModeChip(
                                  label: l10n.modeSea,
                                  hint: l10n.createSeaRate,
                                  selected: _mode == 'sea',
                                  onTap: () => setState(() => _mode = 'sea'),
                                ),
                              ),
                              const SizedBox(width: Tokens.s2),
                              Expanded(
                                child: _ModeChip(
                                  label: l10n.modeAir,
                                  hint: l10n.createAirRate,
                                  selected: _mode == 'air',
                                  onTap: () => setState(() => _mode = 'air'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: Tokens.s4),
                          DropdownButtonFormField<String>(
                            initialValue: _incoterm,
                            decoration: InputDecoration(
                              labelText: l10n.createIncoterm,
                            ),
                            items: _incoterms
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (v) =>
                                setState(() => _incoterm = v ?? 'CIF'),
                          ),
                        ],
                      ),
                    ),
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
              .map((t) => DropdownMenuItem(value: t.id, child: Text(t.nameAr)))
              .toList(growable: false),
          validator: (v) => v == null ? l10n.createTruckClassRequired : null,
          onChanged: (v) => setState(() => _truckTypeId = v),
        ),
      ],
    );
  }

  Widget _intlRoute() {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _originCountry,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.createOriginCountry,
                ),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? l10n.requiredField
                    : null,
              ),
            ),
            const SizedBox(width: Tokens.s2),
            Expanded(
              child: TextFormField(
                controller: _destinationCountry,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.createDestCountry,
                  hintText: l10n.createDestCountryHint,
                ),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? l10n.requiredField
                    : null,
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
                decoration: InputDecoration(
                  labelText: l10n.createOriginCity,
                  hintText: l10n.createOriginCityHint,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
            ),
            const SizedBox(width: Tokens.s2),
            Expanded(
              child: TextFormField(
                controller: _destinationCity,
                decoration: InputDecoration(
                  labelText: l10n.createDestCity,
                  hintText: l10n.createDestCityHint,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
            ),
          ],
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
                decoration: InputDecoration(labelText: l10n.volumeM3),
                validator: (v) {
                  final d = double.tryParse((v ?? '').trim());
                  return (d == null || d <= 0)
                      ? l10n.createVolumeInvalid
                      : null;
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

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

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
              Text(
                label,
                style: Tokens.h3.copyWith(
                  color: selected ? Tokens.brandDeep : Tokens.ink,
                ),
              ),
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
              if (international) ...[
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
