import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../orders/data/orders_repository.dart';
import '../data/client_repository.dart';
import '../data/draft_store.dart';
import '../flow/service_flow.dart';
import '../model/client_models.dart';
import 'address_form_page.dart';
import 'drafts_strip.dart' show draftsRevision;
import 'location_picker_page.dart';
import 'quote_breakdown_page.dart';

/// طلب شحنة: الخطوات والحقول بتتغير حسب الخدمة اللي العميل اختارها.
/// 1) المسار  2) الحمولة (مختلفة لكل خدمة)  3) المراجعة والإرسال.
class ServiceOrderPage extends StatefulWidget {
  const ServiceOrderPage({super.key, required this.kind, this.draft});

  final ServiceKind kind;
  final ShipmentDraft? draft;

  @override
  State<ServiceOrderPage> createState() => _ServiceOrderPageState();
}

class _ServiceOrderPageState extends State<ServiceOrderPage> {
  late final String _draftId = widget.draft?.id ?? 'd${DateTime.now().microsecondsSinceEpoch}';
  int _step = 0;
  bool _loading = true;
  bool _loadFailed = false;
  bool _busy = false;
  String? _error;

  List<SavedAddress> _addresses = const [];
  List<TruckTypeOption> _trucks = const [];
  String? _pickupId;
  String? _dropoffId;

  // الأثاث والطرود: كميات
  final Map<String, int> _qty = {};
  int _floor = 0;
  bool _elevator = false;
  bool _packing = false;
  bool _assembly = false;
  // شحن المحافظات
  String _loadSize = 'small';
  // نقل البضائع
  final _tons = TextEditingController();
  final _volume = TextEditingController();
  bool _cooling = false;
  String? _manualTruckId;
  // مشترك
  final _notes = TextEditingController();
  final _stepErrors = <int, String?>{};

  ServiceKind get kind => widget.kind;

  @override
  void initState() {
    super.initState();
    _restore();
    _load();
  }

  @override
  void dispose() {
    _tons.dispose();
    _volume.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _restore() {
    final d = widget.draft?.data;
    if (d == null) return;
    _step = (d['step'] as num?)?.toInt() ?? 0;
    _pickupId = d['pickupId'] as String?;
    _dropoffId = d['dropoffId'] as String?;
    (d['qty'] as Map?)?.forEach((k, v) => _qty['$k'] = (v as num).toInt());
    _floor = (d['floor'] as num?)?.toInt() ?? 0;
    _elevator = d['elevator'] == true;
    _packing = d['packing'] == true;
    _assembly = d['assembly'] == true;
    _loadSize = d['loadSize'] as String? ?? 'small';
    _tons.text = d['tons'] as String? ?? '';
    _volume.text = d['volume'] as String? ?? '';
    _cooling = d['cooling'] == true;
    _manualTruckId = d['truckId'] as String?;
    _notes.text = d['notes'] as String? ?? '';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    final repo = locator<ClientRepository>();
    final a = await repo.addresses();
    final t = await repo.truckTypes();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (a.valueOrNull == null || t.valueOrNull == null) {
        _loadFailed = true;
        return;
      }
      _addresses = a.valueOrNull!;
      _trucks = t.valueOrNull!;
      if (_addresses.every((x) => x.id != _pickupId)) _pickupId = null;
      if (_addresses.every((x) => x.id != _dropoffId)) _dropoffId = null;
      if (_pickupId == null) {
        final def = _addresses.where((x) => x.isDefault);
        if (def.isNotEmpty) _pickupId = def.first.id;
      }
    });
  }

  SavedAddress? _addr(String? id) {
    for (final a in _addresses) {
      if (a.id == id) return a;
    }
    return null;
  }

  String _govOf(SavedAddress a) => a.address.split(' - ').first.trim();

  // ---- الحمولة والمركبة ----

  LoadEstimate? get _load0 {
    switch (kind) {
      case ServiceKind.furniture:
        return null; // النقل بالمركبة: العميل بيختار العربية، مفيش وزن ولا قطع.
      case ServiceKind.parcel:
        final e = estimateParcels(_qty);
        return e.weightKg == 0 ? null : e;
      case ServiceKind.governorates:
        final s = loadSizes.firstWhere((x) => x.code == _loadSize);
        return LoadEstimate(weightKg: s.kg, volumeM3: s.m3);
      case ServiceKind.freight:
        final t = double.tryParse(_tons.text.trim().replaceAll(',', '.'));
        final v = double.tryParse(_volume.text.trim().replaceAll(',', '.'));
        // الوزن إجباري، والحجم اختياري: من غير مقاسات بنكمّل بالوزن الفعلي.
        if (t == null || t <= 0) return null;
        return LoadEstimate(weightKg: t * 1000, volumeM3: (v == null || v <= 0) ? 0 : v);
    }
  }

  TruckTypeOption? get _truck {
    if (kind == ServiceKind.parcel) {
      final q = _trucks.where((t) => t.code == 'quarter');
      return q.isNotEmpty ? q.first : (_trucks.isNotEmpty ? _trucks.first : null);
    }
    if ((kind == ServiceKind.freight || kind == ServiceKind.furniture) && _manualTruckId != null) {
      final m = _trucks.where((t) => t.id == _manualTruckId);
      if (m.isNotEmpty) return m.first;
    }
    if (kind == ServiceKind.furniture) return null;
    final l = _load0;
    if (l == null) return null;
    return pickTruck(_trucks, l, cooling: _cooling);
  }

  String _loadSummary() {
    switch (kind) {
      case ServiceKind.furniture:
        return _truck?.nameAr ?? '';
      case ServiceKind.parcel:
        return [
          for (final s in parcelSizes)
            if ((_qty[s.code] ?? 0) > 0) '${_qty[s.code]} طرد ${s.name}',
        ].join('، ');
      case ServiceKind.governorates:
        final s = loadSizes.firstWhere((x) => x.code == _loadSize);
        return '${s.name} (${s.hint})';
      case ServiceKind.freight:
        return '${_tons.text.trim()} طن، ${_volume.text.trim()} م³${_cooling ? '، مبرّد' : ''}';
    }
  }

  String _description() {
    final base = '${kind.cargoLabel}: ${_loadSummary()}';
    final extra = kind == ServiceKind.furniture ? '. ${FurnitureOptions(floor: _floor, elevator: _elevator, packing: _packing, assembly: _assembly).describe()}' : '';
    final notes = _notes.text.trim().isEmpty ? '' : '. ملاحظات: ${_notes.text.trim()}';
    return '$base$extra$notes';
  }

  // ---- الخطوات ----

  String? _validate(int step) {
    if (step == 0) {
      final p = _addr(_pickupId);
      final d = _addr(_dropoffId);
      if (p == null) return 'اختار عنوان الاستلام.';
      if (d == null) return 'اختار عنوان التسليم.';
      if (p.id == d.id) return 'عنوان الاستلام والتسليم لازم يكونوا مختلفين.';
      if (kind == ServiceKind.governorates && _govOf(p) == _govOf(d)) {
        return 'الشحن بين المحافظات: اختار عنوانين في محافظتين مختلفتين.';
      }
      return null;
    }
    if (step == 1) {
      switch (kind) {
        case ServiceKind.furniture:
          if (_truck == null) return 'اختار نوع العربية اللي هتنقل بيها.';
        case ServiceKind.parcel:
          if (_qty.values.every((v) => v == 0)) return 'اختار مقاس الطرد وعدده.';
        case ServiceKind.governorates:
          break;
        case ServiceKind.freight:
          if (_load0 == null) return 'اكتب الوزن بالطن. الحجم اختياري.';
      }
      if (kind != ServiceKind.furniture && _load0 != null && _truck == null) {
        return 'الحمولة أكبر من أي مركبة متاحة${_cooling ? ' (أو مفيش مركبة مبرّدة تكفيها)' : ''}. قسّمها على أكتر من طلب أو كلّم الدعم.';
      }
    }
    return null;
  }

  void _next() {
    final err = _validate(_step);
    if (err != null) {
      setState(() => _stepErrors[_step] = err);
      return;
    }
    setState(() {
      _stepErrors[_step] = null;
      _step++;
    });
  }

  Map<String, dynamic> _draftData() => {
        'step': _step,
        'pickupId': _pickupId,
        'dropoffId': _dropoffId,
        'qty': _qty,
        'floor': _floor,
        'elevator': _elevator,
        'packing': _packing,
        'assembly': _assembly,
        'loadSize': _loadSize,
        'tons': _tons.text,
        'volume': _volume.text,
        'cooling': _cooling,
        'truckId': _manualTruckId,
        'notes': _notes.text,
      };

  Future<void> _saveDraft() async {
    await locator<DraftStore>().save(ShipmentDraft(id: _draftId, kind: kind.name, updatedAt: DateTime.now(), data: _draftData()));
    draftsRevision.value++;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('اتحفظت كمسودة. تلاقيها في الرئيسية تحت «مسوداتي».')));
  }

  Future<void> _submit() async {
    final e0 = _validate(0) ?? _validate(1);
    if (e0 != null) {
      setState(() => _error = e0);
      return;
    }
    final p = _addr(_pickupId)!;
    final d = _addr(_dropoffId)!;
    final load = _load0;
    final truck = _truck!;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await locator<OrdersRepository>().create(
      pickupAddress: p.address,
      dropoffAddress: d.address,
      pickupLat: p.lat,
      pickupLng: p.lng,
      dropoffLat: d.lat,
      dropoffLng: d.lng,
      weightKg: load == null ? null : double.parse(load.weightKg.toStringAsFixed(1)),
      volumeM3: load == null ? null : double.parse(load.volumeM3.toStringAsFixed(2)),
      cargoDescription: _description(),
      requiresCooling: _cooling,
      truckTypeId: truck.id,
    );
    if (!mounted) return;
    final created = result.valueOrNull;
    if (created == null) {
      setState(() {
        _busy = false;
        _error = _message(result.errorOrNull);
      });
      return;
    }
    // تنضيف المسودة مش جزء من الطلب: لو التخزين على الجهاز فشل، العميل
    // لازم يشوف نجاح الطلب برضه. قبل كده أي استثناء هنا كان بيبلع الشاشة
    // والطلب يكون اتسجل من غير ما يعرف.
    try {
      await locator<DraftStore>().delete(_draftId);
      draftsRevision.value++;
    } catch (_) {
      // مسودة قديمة على الجهاز مش سبب نخفي نجاح الطلب.
    }
    if (!mounted) return;
    setState(() => _busy = false);
    // الشاشة دي بتحل محل الفورم: الرجوع منها بيرجع للرئيسية، مش لصفحة
    // الإدخال اللي العميل خلصها.
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => QuoteBreakdownPage(result: created, truckName: truck.nameAr, loadSummary: _loadSummary()),
    ));
  }

  String _message(ApiException? e) => switch (e?.code) {
        'distance_unavailable' => 'مقدرناش نحسب المسافة بين العنوانين. افتح العنوان وحدد الموقع على الخريطة.',
        'network_unavailable' => 'مفيش اتصال بالإنترنت. اتأكد منه وجرّب تاني. بياناتك لسه موجودة، وتقدر تحفظها كمسودة.',
        'weight_exceeds_truck_capacity' || 'volume_exceeds_truck_capacity' => 'الحمولة أكبر من سعة المركبة. قلّل الحمولة أو كلّم الدعم. الشحن الزائد على مسؤولية العميل دون أدنى مسؤولية على الشركة.',
        'truck_type_cannot_carry_cooled_cargo' => 'المركبة دي مش مبرّدة. اختار مركبة مبرّدة.',
        _ => 'تعذر إرسال الطلب (${e?.code ?? 'unknown'}). جرّب تاني بعد شوية.',
      };

  // ---- العناوين ----

  Future<void> _pickAddress({required bool pickup}) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _AddressSheet(addresses: _addresses, selectedId: pickup ? _pickupId : _dropoffId, pickup: pickup),
    );
    if (!mounted || chosen == null) return;
    if (chosen == _AddressSheet.addNew || chosen == _AddressSheet.useMyLocation) {
      final saved = await _addNew(fromLocation: chosen == _AddressSheet.useMyLocation);
      if (saved == null || !mounted) return;
      setState(() {
        _addresses = [..._addresses, saved];
        if (pickup) {
          _pickupId = saved.id;
        } else {
          _dropoffId = saved.id;
        }
      });
      return;
    }
    setState(() {
      if (pickup) {
        _pickupId = chosen;
      } else {
        _dropoffId = chosen;
      }
      _stepErrors[0] = null;
    });
  }

  Future<SavedAddress?> _addNew({required bool fromLocation}) async {
    PickedLocation? picked;
    if (fromLocation) {
      picked = await Navigator.of(context).push<PickedLocation>(MaterialPageRoute(
        builder: (_) => const LocationPickerPage(autoLocate: true),
      ));
      if (picked == null || !mounted) return null;
    }
    return Navigator.of(context).push<SavedAddress>(MaterialPageRoute(
      builder: (_) => AddressFormPage(firstAddress: _addresses.isEmpty, initialPicked: picked),
    ));
  }

  // ---- البناء ----

  @override
  Widget build(BuildContext context) {
    final labels = ['المسار', 'الحمولة', 'المراجعة'];
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: Column(
        children: [
          BrandHeader(
            title: kind.title,
            subtitle: 'خطوة ${_step + 1} من 3: ${labels[_step]}',
            showBack: true,
            height: 110,
          ),
          Expanded(child: _body()),
          if (!_loading && !_loadFailed) _footer(),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return Center(
        child: Padding(
          padding: Tokens.pagePadding,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off_rounded, size: 40, color: Tokens.inkSoft),
            const SizedBox(height: Tokens.s3),
            const Text('مقدرناش نحمّل العناوين والمركبات. اتأكد من الإنترنت.', textAlign: TextAlign.center),
            const SizedBox(height: Tokens.s3),
            FilledButton(onPressed: _load, child: const Text('إعادة المحاولة')),
          ]),
        ),
      );
    }
    final err = _stepErrors[_step];
    return ListView(
      padding: Tokens.pagePadding,
      children: [
        if (_step == 0) ..._routeStep(),
        if (_step == 1) ..._cargoStep(),
        if (_step == 2) ..._reviewStep(),
        if (err != null) _ErrorBox(err),
        if (_step == 2 && _error != null) _ErrorBox(_error!),
      ],
    );
  }

  Widget _footer() {
    final last = _step == 2;
    return Container(
      padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s3 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(color: Tokens.surface, border: Border(top: BorderSide(color: Tokens.line))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          if (_step > 0) ...[
            SizedBox(width: 96, height: 52, child: OutlinedButton(onPressed: _busy ? null : () => setState(() => _step--), child: const Text('رجوع'))),
            const SizedBox(width: Tokens.s2),
          ],
          Expanded(
            child: SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _busy ? null : (last ? _submit : _next),
                child: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(last ? 'إرسال الطلب وعرض السعر' : 'التالي'),
              ),
            ),
          ),
        ]),
        TextButton.icon(
          onPressed: _busy ? null : _saveDraft,
          icon: const Icon(Icons.bookmark_add_outlined, size: 18),
          label: const Text('حفظ كمسودة'),
        ),
      ]),
    );
  }

  List<Widget> _routeStep() {
    return [
      if (_addresses.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: Tokens.s3),
          child: Text('لسه ماضفتش عناوين. اضغط على الخانة وضيف عنوان جديد.', style: Tokens.caption.copyWith(color: Tokens.warning)),
        ),
      _AddressTile(label: 'من (الاستلام)', icon: Icons.trip_origin, address: _addr(_pickupId), onTap: () => _pickAddress(pickup: true)),
      const SizedBox(height: Tokens.s3),
      _AddressTile(label: 'إلى (التسليم)', icon: Icons.location_on_outlined, address: _addr(_dropoffId), onTap: () => _pickAddress(pickup: false)),
      const SizedBox(height: Tokens.s3),
      Text(
        kind == ServiceKind.governorates
            ? 'لازم العنوانين يكونوا في محافظتين مختلفتين. السعر بيتحسب من المسافة بين العنوانين.'
            : 'السعر بيتحسب من المسافة بين العنوانين.',
        style: Tokens.caption,
      ),
    ];
  }

  List<Widget> _cargoStep() {
    switch (kind) {
      case ServiceKind.furniture:
        return _furnitureStep();
      case ServiceKind.parcel:
        return _parcelStep();
      case ServiceKind.governorates:
        return _governoratesStep();
      case ServiceKind.freight:
        return _freightStep();
    }
  }

  List<Widget> _vehicleList({String title = 'نوع العربية', String? auto}) => [
        Text(title, style: Tokens.h3),
        const SizedBox(height: Tokens.s2),
        for (final t in _trucks)
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            value: t.id,
            groupValue: _truck?.id,
            title: Text(t.nameAr),
            subtitle: Text('${_capacity(t)}${t.isRefrigerated ? ' • مبرّدة' : ''}${auto == t.id ? ' • المقترحة' : ''}'),
            onChanged: (v) => setState(() => _manualTruckId = v),
          ),
      ];

  String _capacity(TruckTypeOption t) {
    final kg = t.maxWeightKg ?? 0;
    final w = kg >= 1000 ? '${(kg / 1000).toStringAsFixed(kg % 1000 == 0 ? 0 : 1)} طن' : '${kg.toStringAsFixed(0)} كجم';
    final v = t.maxVolumeM3;
    return 'حتى $w${v != null ? ' • ${v.toStringAsFixed(0)} م³' : ''}';
  }

  List<Widget> _furnitureStep() => [
        ..._vehicleList(),
        const SizedBox(height: Tokens.s4),
        Text('تفاصيل المكان', style: Tokens.h3),
        const SizedBox(height: Tokens.s2),
        DropdownButtonFormField<int>(
          initialValue: _floor,
          decoration: const InputDecoration(labelText: 'الدور'),
          items: [for (var f = 0; f <= 12; f++) DropdownMenuItem(value: f, child: Text(f == 0 ? 'الأرضي' : 'الدور $f'))],
          onChanged: (v) => setState(() => _floor = v ?? 0),
        ),
        if (_floor > 0)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('فيه أسانسير'),
            value: _elevator,
            onChanged: (v) => setState(() => _elevator = v),
          ),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('محتاج تغليف'), value: _packing, onChanged: (v) => setState(() => _packing = v)),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('محتاج فك وتركيب'), value: _assembly, onChanged: (v) => setState(() => _assembly = v)),
      ];

  List<Widget> _parcelStep() => [
        Text('مقاس الطرود وعددها', style: Tokens.h3),
        const SizedBox(height: Tokens.s3),
        for (final s in parcelSizes) _QtyRow(label: s.name, hint: s.hint, value: _qty[s.code] ?? 0, onChanged: (v) => setState(() => _qty[s.code] = v)),
        _TruckHint(truck: _truck, load: _load0),
      ];

  List<Widget> _governoratesStep() => [
        Text('حجم الشحنة', style: Tokens.h3),
        const SizedBox(height: Tokens.s2),
        for (final s in loadSizes)
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            value: s.code,
            groupValue: _loadSize,
            title: Text(s.name),
            subtitle: Text(s.hint),
            onChanged: (v) => setState(() => _loadSize = v ?? 'small'),
          ),
        _TruckHint(truck: _truck, load: _load0),
      ];

  List<Widget> _freightStep() {
    final load = _load0;
    final auto = load == null ? null : pickTruck(_trucks, load, cooling: _cooling);
    return [
      Text('بيانات الحمولة', style: Tokens.h3),
      const SizedBox(height: Tokens.s3),
      TextField(
        controller: _tons,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'الوزن بالطن'),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: Tokens.s3),
      TextField(
        controller: _volume,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'الحجم بالمتر المكعب'),
        onChanged: (_) => setState(() {}),
      ),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('محتاج تبريد'), value: _cooling, onChanged: (v) => setState(() => _cooling = v)),
      const SizedBox(height: Tokens.s2),
      ..._vehicleList(title: 'المركبة', auto: auto?.id),
    ];
  }

  List<Widget> _reviewStep() {
    final p = _addr(_pickupId);
    final d = _addr(_dropoffId);
    final t = _truck;
    return [
      _Summary(rows: [
        ('من', p?.address ?? '-'),
        ('إلى', d?.address ?? '-'),
        ('الخدمة', kind.title),
        ('الحمولة', _loadSummary()),
        if (t != null) ('المركبة', t.nameAr),
      ]),
      const SizedBox(height: Tokens.s3),
      TextField(
        controller: _notes,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'ملاحظات للسواق (اختياري)', hintText: 'مثال: كلّمني قبل الوصول بساعة'),
      ),
      const SizedBox(height: Tokens.s3),
      Text('بعد الإرسال هتشوف السعر وطريقة حسابه سطر بسطر: رسوم الفتح + المسافة × سعر الكيلو + أي رسوم إضافية.', style: Tokens.caption),
    ];
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: Tokens.s3),
        padding: Tokens.cardPadding,
        decoration: BoxDecoration(color: Tokens.dangerSoft, borderRadius: BorderRadius.circular(Tokens.rMd)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.error_outline, color: Tokens.danger, size: 18),
          const SizedBox(width: Tokens.s2),
          Expanded(child: Text(text, style: Tokens.body.copyWith(color: Tokens.danger))),
        ]),
      );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.rows});
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Container(
        padding: Tokens.cardPadding,
        decoration: BoxDecoration(color: Tokens.surface, borderRadius: BorderRadius.circular(Tokens.rLg), border: Border.all(color: Tokens.line)),
        child: Column(children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 70, child: Text(r.$1, style: Tokens.caption)),
                Expanded(child: Text(r.$2, style: Tokens.body.copyWith(fontWeight: FontWeight.w700))),
              ]),
            ),
        ]),
      );
}

class _TruckHint extends StatelessWidget {
  const _TruckHint({required this.truck, required this.load});
  final TruckTypeOption? truck;
  final LoadEstimate? load;

  @override
  Widget build(BuildContext context) {
    if (load == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: Tokens.s3),
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(color: Tokens.infoSoft, borderRadius: BorderRadius.circular(Tokens.rMd)),
      child: Row(children: [
        const Icon(Icons.local_shipping_outlined, color: Tokens.info),
        const SizedBox(width: Tokens.s2),
        Expanded(
          child: Text(
            truck == null ? 'الحمولة أكبر من أي مركبة متاحة.' : 'المركبة المناسبة: ${truck!.nameAr}. التطبيق اختارها من حمولتك.',
            style: Tokens.body,
          ),
        ),
      ]),
    );
  }
}

class _QtyRow extends StatelessWidget {
  const _QtyRow({required this.label, required this.value, required this.onChanged, this.hint});
  final String label;
  final String? hint;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: Tokens.s2),
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s1),
        decoration: BoxDecoration(color: Tokens.surface, borderRadius: BorderRadius.circular(Tokens.rMd), border: Border.all(color: value > 0 ? Tokens.brand : Tokens.line)),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: Tokens.body.copyWith(fontWeight: FontWeight.w700)),
              if (hint != null) Text(hint!, style: Tokens.caption),
            ]),
          ),
          IconButton(tooltip: 'نقص $label', onPressed: value == 0 ? null : () => onChanged(value - 1), icon: const Icon(Icons.remove_circle_outline)),
          SizedBox(width: 24, child: Text('$value', textAlign: TextAlign.center, style: Tokens.h3)),
          IconButton(tooltip: 'زوّد $label', onPressed: () => onChanged(min(value + 1, 99)), icon: const Icon(Icons.add_circle_outline, color: Tokens.brand)),
        ]),
      );
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({required this.label, required this.icon, required this.address, required this.onTap});
  final String label;
  final IconData icon;
  final SavedAddress? address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: onTap,
        child: Container(
          padding: Tokens.cardPadding,
          decoration: BoxDecoration(color: Tokens.surface, borderRadius: BorderRadius.circular(Tokens.rLg), border: Border.all(color: Tokens.line)),
          child: Row(children: [
            Icon(icon, color: Tokens.brand),
            const SizedBox(width: Tokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: Tokens.caption),
                const SizedBox(height: 2),
                Text(address == null ? 'اضغط للاختيار أو إضافة عنوان' : address!.label, style: Tokens.body.copyWith(fontWeight: FontWeight.w800)),
                if (address != null) Text(address!.address, style: Tokens.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: Tokens.inkFaint),
          ]),
        ),
      );
}

class _AddressSheet extends StatelessWidget {
  const _AddressSheet({required this.addresses, required this.selectedId, required this.pickup});
  static const addNew = '__add__';
  static const useMyLocation = '__loc__';

  final List<SavedAddress> addresses;
  final String? selectedId;
  final bool pickup;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s4),
            children: [
              Text(pickup ? 'اختار عنوان الاستلام' : 'اختار عنوان التسليم', style: Tokens.h2),
              const SizedBox(height: Tokens.s2),
              for (final a in addresses)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(a.id == selectedId ? Icons.radio_button_checked : Icons.radio_button_off, color: Tokens.brand),
                  title: Text(a.label),
                  subtitle: Text(a.address, maxLines: 2, overflow: TextOverflow.ellipsis),
                  onTap: () => Navigator.of(context).pop(a.id),
                ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.add_location_alt_outlined, color: Tokens.brand),
                title: Text(pickup ? 'إضافة عنوان استلام جديد' : 'إضافة عنوان تسليم جديد'),
                onTap: () => Navigator.of(context).pop(addNew),
              ),
              if (pickup)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.my_location_rounded, color: Tokens.brand),
                  title: const Text('استخدم موقعي الحالي'),
                  onTap: () => Navigator.of(context).pop(useMyLocation),
                ),
            ],
          ),
        ),
      );
}
