import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/di/locator.dart';
import '../../../core/geo/egypt_locations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../data/client_repository.dart';
import '../model/client_models.dart';
import '../../../core/geo/governorate_locator.dart';
import 'location_picker_page.dart';

/// إضافة عنوان منظّم: المحافظة، ثم المنطقة (تتحمّل من المحافظة المختارة)،
/// ثم التفاصيل (شارع/عمارة)، وموبايل إضافي اختياري، ودبوس على الخريطة.
/// بيرجع [SavedAddress] المحفوظ على الخادم.
class AddressFormPage extends StatefulWidget {
  const AddressFormPage({super.key, this.firstAddress = false, this.showTiles = true, this.initialPin, this.initialPicked, this.locator});

  /// أول عنوان للعميل: يتحدد كافتراضي.
  final bool firstAddress;
  final bool showTiles;
  final GovernorateLocator? locator;

  /// موقع محدد مسبقاً (مثلاً من «موقعي الحالي»).
  final LatLng? initialPin;

  /// نتيجة اختيار من الخريطة: بتملا المحافظة والمنطقة والدبوس تلقائي.
  final PickedLocation? initialPicked;

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _label = TextEditingController();
  final _details = TextEditingController();
  final _phone = TextEditingController();
  late EgyptGovernorate? _gov = widget.initialPicked?.governorate == null ? null : governorateByName(widget.initialPicked!.governorate!);
  late EgyptArea? _area = widget.initialPicked?.area;
  late LatLng? _pin = widget.initialPicked?.point ?? widget.initialPin;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    _details.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickPin() async {
    final start = _pin ?? (_area != null ? LatLng(_area!.lat, _area!.lng) : (_gov != null ? LatLng(_gov!.lat, _gov!.lng) : null));
    final res = await Navigator.of(context).push<PickedLocation>(MaterialPageRoute(
      builder: (_) => LocationPickerPage(initial: start, showTiles: widget.showTiles, lockGovernorate: _gov?.name, locator: widget.locator),
    ));
    if (res == null || !mounted) return;
    setState(() {
      _pin = res.point;
      final g = res.governorate == null ? null : governorateByName(res.governorate!);
      if (g != null) {
        _gov = g;
        if (_area == null || !g.areas.contains(_area)) _area = res.area;
      }
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final gov = _gov!;
    final area = _area!;
    setState(() {
      _busy = true;
      _error = null;
    });
    // الدبوس أدق؛ لو مفيش نستخدم مركز المنطقة عشان المسافة تتحسب.
    final lat = _pin?.latitude ?? area.lat;
    final lng = _pin?.longitude ?? area.lng;
    final r = await locator<ClientRepository>().addAddress(
      label: _label.text.trim(),
      address: '${gov.name} - ${area.name} - ${_details.text.trim()}',
      lat: lat,
      lng: lng,
      contactPhone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      isDefault: widget.firstAddress,
    );
    if (!mounted) return;
    final saved = r.valueOrNull;
    if (saved == null) {
      setState(() {
        _busy = false;
        _error = 'تعذر حفظ العنوان. اتأكد من الاتصال وجرّب تاني.';
      });
      return;
    }
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: Column(
        children: [
          const BrandHeader(title: 'عنوان جديد', showBack: true, height: 96),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: Tokens.pagePadding,
                children: [
                  TextFormField(
                    controller: _label,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'اسم العنوان (البيت، الشغل، المخزن)'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'اكتب اسم للعنوان' : null,
                  ),
                  const SizedBox(height: Tokens.s3),
                  DropdownButtonFormField<EgyptGovernorate>(
                    key: ValueKey('gov-${_gov?.name}'),
                    initialValue: _gov,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'المحافظة'),
                    items: [for (final g in egyptGovernorates) DropdownMenuItem(value: g, child: Text(g.name))],
                    validator: (v) => v == null ? 'اختار المحافظة' : null,
                    onChanged: (g) => setState(() {
                      _gov = g;
                      _area = null;
                      _pin = null;
                    }),
                  ),
                  const SizedBox(height: Tokens.s3),
                  DropdownButtonFormField<EgyptArea>(
                    key: ValueKey('${_gov?.name}-${_area?.name}'),
                    initialValue: _area,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'المنطقة',
                      helperText: _gov == null ? 'اختار المحافظة الأول' : null,
                    ),
                    items: [for (final a in _gov?.areas ?? const <EgyptArea>[]) DropdownMenuItem(value: a, child: Text(a.name))],
                    validator: (v) => v == null ? 'اختار المنطقة' : null,
                    onChanged: _gov == null ? null : (a) => setState(() {
                      _area = a;
                    }),
                  ),
                  const SizedBox(height: Tokens.s3),
                  TextFormField(
                    controller: _details,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'العنوان بالتفصيل (الشارع، رقم العمارة، الدور)'),
                    validator: (v) => (v == null || v.trim().length < 3) ? 'اكتب الشارع ورقم العمارة' : null,
                  ),
                  const SizedBox(height: Tokens.s3),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'رقم موبايل إضافي (اختياري)',
                      helperText: 'رقم حد يقدر السواق يتصل بيه في العنوان ده',
                    ),
                  ),
                  const SizedBox(height: Tokens.s4),
                  OutlinedButton.icon(
                    onPressed: _pickPin,
                    icon: Icon(_pin == null ? Icons.add_location_alt_outlined : Icons.check_circle_outline),
                    label: Text(_pin == null ? 'حدد الموقع على الخريطة' : 'تم تحديد الموقع على الخريطة (تعديل)'),
                  ),
                  const SizedBox(height: Tokens.s2),
                  Text(
                    _gov != null
                        ? 'الدبوس لازم يكون جوه محافظة ${_gov!.name}.'
                        : (_pin == null
                            ? 'من غير دبوس هنستخدم مركز المنطقة لحساب المسافة. الدبوس بيدي سعر أدق.'
                            : 'هنستخدم موقع الدبوس لحساب المسافة.'),
                    style: Tokens.caption,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: Tokens.s3),
                    Text(_error!, style: Tokens.body.copyWith(color: Tokens.danger)),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s3 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(color: Tokens.surface, border: Border(top: BorderSide(color: Tokens.line))),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('حفظ العنوان'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
