import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../cubit/admin_pricing_cubit.dart';
import '../data/admin_repository.dart';
import '../model/company_pricing.dart';
import 'admin_scope.dart';

/// أسعار الشركات: الشركة تختار من القائمة، والقيم اللي بتتحفظ هي اللي هتتسعّر بيها
/// رحلاتها من هنا ورايح. مفيش صف للشركة = قيم المنصة، والشاشة بتقول كده صريح.
class AdminPricingPage extends StatelessWidget {
  const AdminPricingPage({this.repository, super.key});

  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminPricingCubit>(
      create: (_) => AdminPricingCubit(repository ?? AdminScope.of(context))..load(),
      child: const _PricingView(),
    );
  }
}

class _PricingView extends StatefulWidget {
  const _PricingView();

  @override
  State<_PricingView> createState() => _PricingViewState();
}

class _PricingViewState extends State<_PricingView> {
  final _base = TextEditingController();
  final _perTon = TextEditingController();
  final _cooling = TextEditingController();
  final _waiting = TextEditingController();
  final _tax = TextEditingController();
  final Map<String, TextEditingController> _perKm = {
    for (final code in CompanyPricing.truckCodes) code: TextEditingController(),
  };

  String? _syncedKey;

  @override
  void dispose() {
    for (final c in [_base, _perTon, _cooling, _waiting, _tax, ..._perKm.values]) {
      c.dispose();
    }
    super.dispose();
  }

  void _sync(AdminPricingState state) {
    final key = '${state.companyId}:${state.rules.hashCode}:${state.savedAt}';
    if (_syncedKey == key) return;
    _syncedKey = key;
    final r = state.rules;
    _base.text = _fmt(r.baseFare);
    _perTon.text = _fmt(r.perTonOverFirst);
    _cooling.text = _fmt(r.coolingFee);
    _waiting.text = _fmt(r.waitingPerHour);
    _tax.text = _fmt(r.taxPercent);
    for (final entry in _perKm.entries) {
      final value = r.perKm(entry.key);
      entry.value.text = value == null ? '' : _fmt(value);
    }
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  CompanyPricing _edited(CompanyPricing base) {
    double read(TextEditingController c, double fallback) => double.tryParse(c.text.trim()) ?? fallback;
    final overrides = <String, double>{};
    for (final entry in _perKm.entries) {
      final parsed = double.tryParse(entry.value.text.trim());
      if (parsed != null) overrides[entry.key] = parsed;
    }
    return base.copyWith(
      baseFare: read(_base, base.baseFare),
      perTonOverFirst: read(_perTon, base.perTonOverFirst),
      coolingFee: read(_cooling, base.coolingFee),
      waitingPerHour: read(_waiting, base.waitingPerHour),
      taxPercent: read(_tax, base.taxPercent),
      perKmOverrides: overrides,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: AppBar(title: const Text('أسعار الشحن'), backgroundColor: Tokens.surface),
      body: BlocConsumer<AdminPricingCubit, AdminPricingState>(
        listener: (context, state) {
          if (state.savedAt != null && !state.saving) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم حفظ الأسعار')),
            );
          }
        },
        builder: (context, state) {
          if (state.loading && state.companies.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.companies.isEmpty) {
            return EmptyState(
              icon: Icons.apartment_outlined,
              title: 'لا توجد شركات',
              subtitle: state.error?.message ?? 'أنشئ شركة أولاً من لوحة التحكم.',
            );
          }
          _sync(state);
          final cubit = context.read<AdminPricingCubit>();
          return ListView(
            padding: Tokens.pagePadding,
            children: [
              DropdownButtonFormField<String>(
                initialValue: state.companyId,
                decoration: const InputDecoration(labelText: 'الشركة'),
                items: [
                  for (final c in state.companies)
                    DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (id) {
                  if (id != null) cubit.select(id);
                },
              ),
              const SizedBox(height: Tokens.s3),
              Text(
                state.rules.hasRow
                    ? 'الشركة ليها أسعار محفوظة، والتعديل هنا بيسري على تسعير رحلاتها الجديدة.'
                    : 'الشركة لسه على قيم المنصة (250 أساس، 120 للطن الزيادة، 400 تبريد، 75/ساعة انتظار، ضريبة 0%).',
                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
              ),
              const SizedBox(height: Tokens.s4),
              _field(_base, 'الأساس (ج.م)'),
              _field(_perTon, 'كل طن فوق الأول (ج.م)'),
              _field(_cooling, 'التبريد (ج.م)'),
              _field(_waiting, 'الانتظار لكل ساعة (ج.م)'),
              _field(_tax, 'ضريبة القيمة المضافة %'),
              const SizedBox(height: Tokens.s3),
              Text('سعر الكيلومتر لكل فئة', style: Tokens.h3),
              const SizedBox(height: Tokens.s1),
              Text(
                'سيبه فاضي عشان الفئة تاخد سعر المنصة.',
                style: Tokens.caption.copyWith(color: Tokens.inkFaint),
              ),
              const SizedBox(height: Tokens.s2),
              for (final code in CompanyPricing.truckCodes)
                _field(_perKm[code]!, '${_truckLabel(code)} (ج.م/كم)'),
              const SizedBox(height: Tokens.s4),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: state.saving
                      ? null
                      : () {
                          cubit.edit(_edited(state.rules));
                          cubit.save().then((ok) {
                            if (!ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('الحفظ لم يكتمل، جرّب تاني')),
                              );
                            }
                          });
                        },
                  child: state.saving
                      ? const SizedBox(
                          width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('حفظ الأسعار'),
                ),
              ),
              if (state.error != null) ...[
                const SizedBox(height: Tokens.s2),
                Text(state.error!.message, style: Tokens.caption.copyWith(color: Tokens.danger)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) => Padding(
        padding: const EdgeInsets.only(bottom: Tokens.s2),
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
        ),
      );

  static String _truckLabel(String code) => switch (code) {
        'quarter' => 'ربع نقل',
        'jumbo' => 'جامبو',
        'truck_5t' => 'نقل 5 طن',
        'truck_10t' => 'نقل 10 طن',
        'trailer' => 'تريلا',
        _ => code,
      };
}
