import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/admin/cubit/admin_support_cubit.dart';
import '../support/admin_demo.dart';

void main() {
  test('loads every ticket into one inbox', () async {
    final cubit = AdminSupportCubit(DemoAdminRepository());
    await cubit.load();

    expect(cubit.state.tickets.length, 2);
    expect(cubit.state.openCount, 1);
    expect(cubit.state.error, isNull);
  });

  test('filters by status without dropping the rest', () async {
    final cubit = AdminSupportCubit(DemoAdminRepository());
    await cubit.load();
    cubit.setFilter('answered');

    expect(cubit.state.visible.map((t) => t.id), ['t-2']);
    expect(cubit.state.tickets.length, 2);
  });

  test('answering a ticket updates its row in place', () async {
    final cubit = AdminSupportCubit(DemoAdminRepository());
    await cubit.load();
    final open = cubit.state.tickets.firstWhere((t) => t.isOpen);

    final error = await cubit.setStatus(open, 'answered');

    expect(error, isNull);
    expect(cubit.state.tickets.firstWhere((t) => t.id == open.id).status, 'answered');
    expect(cubit.state.openCount, 0);
  });
}
