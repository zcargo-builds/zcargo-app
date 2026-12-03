import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/admin/cubit/admin_orders_cubit.dart';
import 'package:zcargo_app/features/admin/data/admin_demo_data.dart';

void main() {
  test('loads the demo desk orders', () async {
    final cubit = AdminOrdersCubit(DemoAdminRepository());
    await cubit.load();

    expect(cubit.state.orders.length, 6);
    expect(cubit.state.visible.length, 6);
    expect(cubit.state.error, isNull);
  });

  test('filters by status', () async {
    final cubit = AdminOrdersCubit(DemoAdminRepository());
    await cubit.load();
    cubit.setStatus('scheduled');

    expect(cubit.state.visible.map((o) => o.status).toSet(), {'scheduled'});
  });

  test('search matches plate, driver and route', () async {
    final cubit = AdminOrdersCubit(DemoAdminRepository());
    await cubit.load();

    cubit.setQuery('أ ب ج 1284');
    expect(cubit.state.visible.single.reference, 'NILE-4471');

    cubit.setQuery('طنطا');
    expect(cubit.state.visible.single.reference, 'DELTA-2210');

    cubit.setQuery('محمود');
    expect(cubit.state.visible.single.reference, 'NILE-4471');
  });

  test('sorts by amount when asked', () async {
    final cubit = AdminOrdersCubit(DemoAdminRepository());
    await cubit.load();
    cubit.setSort(AdminOrderSort.amount);

    final amounts = cubit.state.visible.map((o) => o.amount ?? 0).toList();
    final sorted = [...amounts]..sort((a, b) => b.compareTo(a));
    expect(amounts, sorted);
  });

  test('counts orders that still need a truck', () async {
    final cubit = AdminOrdersCubit(DemoAdminRepository());
    await cubit.load();

    expect(cubit.state.unassignedCount, 1);
    expect(cubit.state.visibleValue, greaterThan(0));
  });

  test('toggles density', () async {
    final cubit = AdminOrdersCubit(DemoAdminRepository());
    await cubit.load();

    expect(cubit.state.compact, isFalse);
    cubit.toggleDensity();
    expect(cubit.state.compact, isTrue);
  });
}
