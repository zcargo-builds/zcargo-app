import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/admin/cubit/admin_pricing_cubit.dart';
import 'package:zcargo_app/features/admin/model/company_pricing.dart';
import '../support/admin_demo.dart';

void main() {
  test('loads companies and the first company rules', () async {
    final cubit = AdminPricingCubit(DemoAdminRepository());
    await cubit.load();

    expect(cubit.state.companies.length, 2);
    expect(cubit.state.companyId, 'co-1');
    // مفيش صف للشركة الأولى → قيم المنصة الافتراضية
    expect(cubit.state.rules.hasRow, isFalse);
    expect(cubit.state.rules.baseFare, 250);
  });

  test('switching company loads its own row', () async {
    final cubit = AdminPricingCubit(DemoAdminRepository());
    await cubit.load();
    await cubit.select('co-2');

    expect(cubit.state.rules.baseFare, 300);
    expect(cubit.state.rules.perKm('truck_10t'), 20);
    expect(cubit.state.rules.taxPercent, 14);
  });

  test('saving sends the edited values and keeps what the server returned', () async {
    final cubit = AdminPricingCubit(DemoAdminRepository());
    await cubit.load();
    await cubit.select('co-2');
    cubit.edit(cubit.state.rules.copyWith(baseFare: 320, taxPercent: 15));

    final ok = await cubit.save();

    expect(ok, isTrue);
    expect(cubit.state.rules.baseFare, 320);
    expect(cubit.state.rules.taxPercent, 15);
    expect(cubit.state.savedAt, isNotNull);
    expect(cubit.state.error, isNull);
  });

  test('per-km overrides travel through the payload', () {
    const rules = CompanyPricing(baseFare: 260, perKmOverrides: <String, double>{'jumbo': 14}, taxPercent: 14);
    final json = rules.toJson();
    expect(json['baseFare'], 260);
    expect((json['perKmOverrides'] as Map)['jumbo'], 14);
    expect(json['taxPercent'], 14);
  });
}
