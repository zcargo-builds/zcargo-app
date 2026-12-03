import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/admin/cubit/admin_rbac_cubit.dart';
import '../support/admin_demo.dart';

void main() {
  test('loads people and the role catalog', () async {
    final cubit = AdminRbacCubit(DemoAdminRepository());
    await cubit.load();

    expect(cubit.state.profiles.length, 2);
    expect(cubit.state.roles.map((r) => r.code), contains('company_admin'));
    expect(cubit.state.roleLabel('company_admin'), 'مدير شركة');
    expect(cubit.state.error, isNull);
  });

  test('selecting a person loads their active roles', () async {
    final cubit = AdminRbacCubit(DemoAdminRepository());
    await cubit.load();
    await cubit.select(cubit.state.profiles.first);

    expect(cubit.state.selected?.fullName, 'أحمد سمير');
    expect(cubit.state.activeGrants.map((g) => g.roleCode), ['company_admin']);
  });

  test('granting a role refreshes the list with the new role', () async {
    final cubit = AdminRbacCubit(DemoAdminRepository());
    await cubit.load();
    await cubit.select(cubit.state.profiles.first);

    final error = await cubit.grant('dispatcher', 'مطلوب للتوزيع');

    expect(error, isNull);
    expect(cubit.state.activeGrants.map((g) => g.roleCode), containsAll(['company_admin', 'dispatcher']));
  });

  test('revoking removes the role', () async {
    final cubit = AdminRbacCubit(DemoAdminRepository());
    await cubit.load();
    await cubit.select(cubit.state.profiles.first);

    final error = await cubit.revoke(cubit.state.activeGrants.first, 'انتهى التكليف');

    expect(error, isNull);
    expect(cubit.state.activeGrants, isEmpty);
  });
}
