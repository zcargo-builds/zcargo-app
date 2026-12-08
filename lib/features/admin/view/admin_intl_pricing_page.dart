import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../data/admin_repository.dart';
import '../model/intl_pricing.dart';
import 'admin_format.dart';
import 'admin_scope.dart';

/// أسعار النقل الدولي المبرد: كل الأسعار بيانات في الخادم، والشاشة دي بتعدّلها.
/// السعر الأساسي لكل وجهة بعملة السطر، وتحته نطاق الأحمال المجمدة (زيادة ٣–٥
/// ورقات) والجافة (نقص ٣–٥ ورقات). الورقة = ورقة من عملة السطر، وقيمتها لكل
/// عملة قابلة للتعديل تحت. كل سطر بيتحوّل للجنيه بسعر البنك المركزي لعملته،
/// والأسعار بتتجيب تلقائياً من صفحة البنك.
class AdminIntlPricingPage extends StatefulWidget {
  const AdminIntlPricingPage({this.repository, super.key});

  final AdminRepository? repository;

  @override
  State<AdminIntlPricingPage> createState() => _AdminIntlPricingPageState();
}

class _AdminIntlPricingPageState extends State<AdminIntlPricingPage> {
  AdminRepository? _repo;

  List<IntlTariff> _tariffs = const <IntlTariff>[];
  List<CurrencyNote> _notes = const <CurrencyNote>[];
  List<CurrencyRate> _rates = const <CurrencyRate>[];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  final Map<String, TextEditingController> _noteFields = {
    for (final code in ['USD', 'SAR', 'LYD']) code: TextEditingController(),
  };
  final _usdRate = TextEditingController();

  /// حقول الأسعار اليدوية للعملات اللي البنك المركزي مش بينشرها (زي الدينار الليبي).
  final Map<String, TextEditingController> _manualRates = {
    for (final code in ['LYD']) code: TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _repo = widget.repository;
    if (_repo != null) _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // المستودع من الـscope مش متاح قبل initState؛ بنقراه هنا أول مرة بس.
    if (_repo == null) {
      _repo = AdminScope.of(context);
      _load();
    }
  }

  @override
  void dispose() {
    for (final c in _noteFields.values) {
      c.dispose();
    }
    for (final c in _manualRates.values) {
      c.dispose();
    }
    _usdRate.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final tariffs = await _repo!.intlTariffs();
    final notes = await _repo!.currencyNotes();
    final rates = await _repo!.currencyRates();
    if (!mounted) return;
    setState(() {
      _tariffs = tariffs.valueOrNull ?? const <IntlTariff>[];
      _notes = notes.valueOrNull ?? const <CurrencyNote>[];
      _rates = rates.valueOrNull ?? const <CurrencyRate>[];
      for (final note in _notes) {
        final field = _noteFields[note.code];
        if (field != null && field.text.isEmpty) field.text = AdminFormat.plain(note.noteValue);
      }
      final usd = _rates.where((r) => r.code == 'USD');
      if (usd.isNotEmpty && _usdRate.text.isEmpty) {
        _usdRate.text = AdminFormat.plain(usd.first.egpPerUnit);
      }
      _error = tariffs.errorOrNull?.message;
      _loading = false;
    });
  }

  Future<void> _saveRate() async {
    final value = double.tryParse(_usdRate.text.trim().replaceAll(',', ''));
    if (value == null || value <= 0) {
      setState(() => _error = 'اكتب سعر صرف صحيح للدولار.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    // الدولار بينشره البنك المركزي، فالكتابة اليدوية دي تجاوز صريح (override).
    final r = await _repo!.setCurrencyRate('USD', value, convertToEgp: true, source: 'manual', override: true);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = r.errorOrNull?.message;
      _notice = r.isSuccess ? 'اتحفظ سعر الدولار. التسعيرات الجديدة هتستخدمه.' : null;
    });
    if (r.isSuccess) await _load();
  }

  /// حفظ سعر يدوي لعملة البنك المركزي مش بينشرها.
  Future<void> _saveManualRate(String code) async {
    final field = _manualRates[code];
    final value = double.tryParse((field?.text ?? '').trim().replaceAll(',', ''));
    if (value == null || value <= 0) {
      setState(() => _error = 'اكتب سعر صرف صحيح لعملة $code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final r = await _repo!.setCurrencyRate(code, value, convertToEgp: true, source: 'manual');
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = r.errorOrNull?.message;
      _notice = r.isSuccess
          ? 'اتحفظ سعر $code يدوي. السعر ده مش رسمي من البنك المركزي، وبيخضع لنفس حارس الـ٢٤/٤٨ ساعة.'
          : null;
    });
    if (r.isSuccess) await _load();
  }

  Future<void> _refreshRates() async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final r = await _repo!.refreshCurrencyRates();
    if (!mounted) return;
    final data = r.valueOrNull;
    setState(() {
      _busy = false;
      if (data == null) {
        _error = r.errorOrNull?.message ?? 'الجلب من البنك المركزي فشل، والأسعار القديمة زي ما هي.';
      } else if (!data.ok) {
        _error = 'الجلب من البنك المركزي فشل (${data.error ?? 'خطأ غير معروف'})، والأسعار القديمة زي ما هي.';
      } else {
        final written = data.written.isEmpty ? 'مفيش' : data.written.join('، ');
        final skipped = data.skipped.isEmpty ? '' : ' • البنك مش بينشر: ${data.skipped.join('، ')}';
        _notice = 'اتحدّثت أسعار: $written$skipped';
      }
    });
    if (data?.ok == true) await _load();
  }

  Future<void> _saveNotes() async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    for (final entry in _noteFields.entries) {
      final value = double.tryParse(entry.value.text.trim().replaceAll(',', ''));
      if (value == null || value <= 0) continue;
      final r = await _repo!.setCurrencyNote(entry.key, value);
      if (r.errorOrNull != null) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = r.errorOrNull?.message;
        });
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _notice = 'اتحفظت قيمة الورقة. النطاقات تحت اتحدّثت.';
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final usd = _tariffs.where((t) => t.convertsToEgp);
    final rateExpired = usd.any((t) => t.rateExpired);
    final rateStale = usd.any((t) => t.rateStale);
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SafeArea(
            bottom: false,
            child: BrandHeader(
              title: 'أسعار النقل الدولي',
              subtitle: 'الوجهات، الورقات، وأسعار الصرف',
              showBack: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, Tokens.s6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: Tokens.s6),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  if (_error != null) _banner(_error!, danger: true),
                  if (_notice != null) _banner(_notice!),
                  if (rateExpired) _banner('سعر الصرف أقدم من ٤٨ ساعة، فالتحويل للجنيه متوقف. اضغط "جلب الأسعار الآن".', danger: true)
                  else if (rateStale) _banner('سعر الصرف أقدم من ٢٤ ساعة. التسعيرات الجديدة هتستخدمه لحد ما يتحدّث.', danger: false),
                  _sectionTitle('أسعار البنك المركزي'),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الأسعار بتتجيب تلقائياً من صفحة البنك المركزي مرة كل يوم، وكل سطر بيتحوّل '
                          'للجنيه بسعر عملته. لو الجلب فشل، آخر سعر معروف بيفضل زي ما هو، والتحويل '
                          'بيقف بعد ٤٨ ساعة من غير تحديث. التسعيرة بتقفل السعر وقتها، فإجمالي العميل '
                          'مبيتحركش لما السعر يتغير — التسعيرات الجديدة بس بتاخد السعر الجديد.',
                          style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                        ),
                        const SizedBox(height: Tokens.s3),
                        if (_rates.isEmpty)
                          Text(
                            'مفيش أسعار مسجّلة لسه — اضغط «جلب الأسعار الآن».',
                            style: Tokens.caption.copyWith(color: Tokens.warning),
                          )
                        else
                          for (final rate in _rates) _rateRow(rate),
                        for (final code in _manualRateCodes) _manualRateRow(code),
                        const SizedBox(height: Tokens.s3),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _refreshRates,
                            icon: const Icon(Icons.sync, size: 18),
                            label: Text(_busy ? '...' : 'جلب الأسعار الآن'),
                          ),
                        ),
                        const SizedBox(height: Tokens.s4),
                        Text(
                          'تجاوز يدوي لسعر الدولار (لو الجلب التلقائي فشل):',
                          style: Tokens.caption.copyWith(color: Tokens.inkFaint),
                        ),
                        const SizedBox(height: Tokens.s1),
                        Row(
                          children: [
                            Expanded(child: _field(_usdRate, 'جنيه لكل دولار')),
                            const SizedBox(width: Tokens.s2),
                            SizedBox(
                              height: 52,
                              width: 92,
                              child: OutlinedButton(
                                onPressed: _busy ? null : _saveRate,
                                child: const Text('حفظ'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Tokens.s4),
                  _sectionTitle('قيمة الورقة لكل عملة'),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الورقة = ورقة من عملة السطر نفسه. المجمد والحساس بيزيد ٣–٥ ورقات، '
                          'والجاف بدون تبريد بيقل ٣–٥ ورقات.',
                          style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                        ),
                        const SizedBox(height: Tokens.s3),
                        for (final code in ['USD', 'SAR', 'LYD'])
                          Padding(
                            padding: const EdgeInsets.only(bottom: Tokens.s2),
                            child: _field(_noteFields[code]!, 'قيمة الورقة — $code'),
                          ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: OutlinedButton(
                            onPressed: _busy ? null : _saveNotes,
                            child: const Text('حفظ قيم الورقات'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Tokens.s4),
                  _sectionTitle('أسعار الوجهات'),
                  if (_vehicle != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Tokens.s2),
                      child: Text(
                        'الأسعار دي لشاحنة ${_vehicle!.nameAr} — '
                        '${AdminFormat.thousands(_vehicle!.maxWeightKg.round())} كجم / '
                        '${AdminFormat.thousands(_vehicle!.maxVolumeM3.round())} م³ للسطر الواحد.',
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft, fontWeight: FontWeight.w700),
                      ),
                    ),
                  if (_tariffs.isEmpty)
                    const EmptyState(
                      icon: Icons.public_outlined,
                      title: 'لا توجد وجهات',
                      subtitle: 'الجدول بيتحمّل من الخادم، ولو فاضي يبقى لسه ما اتحمّلش.',
                    )
                  else
                    for (final tariff in _tariffs) _laneCard(tariff),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _laneCard(IntlTariff tariff) {
    final spread = tariff.hasSpread
        ? 'مجمد ${AdminFormat.moneyIn(tariff.frozenMin!, tariff.currency)}'
            ' – ${AdminFormat.moneyIn(tariff.frozenMax!, tariff.currency)}'
            '\nجاف ${AdminFormat.moneyIn(tariff.dryMin!, tariff.currency)}'
            ' – ${AdminFormat.moneyIn(tariff.dryMax!, tariff.currency)}'
        : 'قيمة الورقة مش مسجّلة للعملة دي';
    return Container(
      margin: const EdgeInsets.only(bottom: Tokens.s2),
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ZcIconTile(icon: Icons.local_shipping_outlined, tone: IconTone.brand, size: 32, iconSize: 16),
              const SizedBox(width: Tokens.s2),
              Expanded(child: Text(tariff.laneAr, style: Tokens.body.copyWith(fontWeight: FontWeight.w700))),
              Text(
                AdminFormat.moneyIn(tariff.amount, tariff.currency),
                style: Tokens.body.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          Text(spread, style: Tokens.caption.copyWith(color: Tokens.inkSoft, height: 1.6)),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              tariff.egpAmount == null
                  ? (tariff.rateExpired
                      ? 'بالجنيه: التحويل متوقف — سعر الصرف قديم'
                      : 'بالجنيه: البنك المركزي مش بينشر سعر العملة دي، فالسطر مش بيتسعّر')
                  : 'بالجنيه: ${AdminFormat.money(tariff.egpAmount!)}',
                style: Tokens.caption.copyWith(
                  color: tariff.egpAmount == null ? Tokens.warning : Tokens.brandDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _rateRow(CurrencyRate rate) {
    final at = rate.updatedAt == null ? null : DateTime.tryParse(rate.updatedAt!)?.toLocal();
    return Padding(
      padding: const EdgeInsets.only(bottom: Tokens.s1),
      child: Row(
        children: [
          SizedBox(
            width: 46,
            child: Text(rate.code, style: Tokens.body.copyWith(fontWeight: FontWeight.w800)),
          ),
          Expanded(
            child: Text(
              '${AdminFormat.plain(rate.egpPerUnit)} ج.م',
              style: Tokens.body.copyWith(fontWeight: FontWeight.w700, color: Tokens.brandDeep),
            ),
          ),
          Text(
            '${rate.isAutomatic ? 'تلقائي من البنك' : 'يدوي'}${rate.setByName == null ? '' : ' • ${rate.setByName}'}'
            ' • ${AdminFormat.time(at)}',
            style: Tokens.caption.copyWith(
              color: rate.isAutomatic ? Tokens.inkFaint : Tokens.warning,
              fontWeight: rate.isAutomatic ? FontWeight.w400 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  /// أول شاحنة مسجّلة على سطور الجدول (التريلا).
  IntlVehicle? get _vehicle {
    for (final tariff in _tariffs) {
      if (tariff.vehicle != null) return tariff.vehicle;
    }
    return null;
  }

  /// العملات اللي البنك المركزي مش بينشرها: سعرها إدخال يدوي من هنا.
  List<String> get _manualRateCodes {
    final codes = <String>{};
    for (final tariff in _tariffs) {
      final rate = _rates.where((r) => r.code == tariff.currency);
      final automatic = rate.isNotEmpty && rate.first.isAutomatic;
      if (!automatic) codes.add(tariff.currency);
    }
    for (final code in _manualRates.keys) {
      codes.add(code);
    }
    return codes.toList()..sort();
  }

  Widget _manualRateRow(String code) {
    final existing = _rates.where((r) => r.code == code);
    final rate = existing.isEmpty ? null : existing.first;
    final controller = _manualRates.putIfAbsent(code, () => TextEditingController());
    if (controller.text.isEmpty && rate != null) {
      controller.text = AdminFormat.plain(rate.egpPerUnit);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: Tokens.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'البنك المركزي مش بينشر سعر $code، فالسعر ده إدخال يدوي منك (مش رسمي).',
            style: Tokens.caption.copyWith(color: Tokens.inkFaint),
          ),
          const SizedBox(height: Tokens.s1),
          Row(
            children: [
              Expanded(child: _field(controller, 'جنيه لكل $code')),
              const SizedBox(width: Tokens.s2),
              SizedBox(
                height: 52,
                width: 92,
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _saveManualRate(code),
                  child: const Text('حفظ'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: Tokens.s2),
        child: Text(text, style: Tokens.h3),
      );

  Widget _card({required Widget child}) => Container(
        padding: Tokens.cardPadding,
        decoration: BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.rLg),
          border: Border.all(color: Tokens.line),
        ),
        child: child,
      );

  Widget _banner(String message, {bool danger = false}) => Container(
        margin: const EdgeInsets.only(bottom: Tokens.s3),
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s2),
        decoration: BoxDecoration(
          color: danger ? Tokens.dangerSoft : Tokens.brandSoft,
          borderRadius: BorderRadius.circular(Tokens.rMd),
        ),
        child: Text(
          message,
          style: Tokens.caption.copyWith(color: danger ? Tokens.danger : Tokens.brandDeep),
        ),
      );

  Widget _field(TextEditingController controller, String label) => Padding(
        padding: const EdgeInsets.only(bottom: Tokens.s2),
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: Tokens.body,
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: Tokens.surfaceMuted,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Tokens.rMd),
              borderSide: const BorderSide(color: Tokens.line),
            ),
          ),
        ),
      );
}
