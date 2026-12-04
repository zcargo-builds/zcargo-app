import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/admin/cubit/admin_partners_cubit.dart';
import 'package:zcargo_app/features/admin/data/admin_repository.dart';
import 'package:zcargo_app/features/admin/model/partner_application.dart';

class _Repo implements AdminRepository {
  _Repo({this.failApprove = false});

  final bool failApprove;
  final List<String> calls = <String>[];
  String? lastReason;

  @override
  Future<Result<List<PartnerApplication>>> partnerApplications({String status = 'pending'}) async {
    calls.add('list:$status');
    return Success(<PartnerApplication>[
      PartnerApplication(id: 'a1', status: status, fullName: 'سواق'),
    ]);
  }

  @override
  Future<Result<void>> approvePartner(String applicationId) async {
    calls.add('approve:$applicationId');
    return failApprove ? Err<void>(const ApiException(code: 'application_not_pending', message: 'x')) : const Success(null);
  }

  @override
  Future<Result<void>> rejectPartner(String applicationId, String reason) async {
    calls.add('reject:$applicationId');
    lastReason = reason;
    return const Success(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('load يقرأ طلبات الحالة المطلوبة', () async {
    final repo = _Repo();
    final cubit = AdminPartnersCubit(repo);
    await cubit.load();
    expect(repo.calls, <String>['list:pending']);
    expect(cubit.state.applications.single.id, 'a1');
    await cubit.load(status: 'rejected');
    expect(cubit.state.status, 'rejected');
  });

  test('approve يرسل الطلب ثم يعيد القراءة ويعلن القرار', () async {
    final repo = _Repo();
    final cubit = AdminPartnersCubit(repo);
    await cubit.load();
    await cubit.approve(const PartnerApplication(id: 'a1', status: 'pending', fullName: 'سواق'));
    expect(repo.calls, <String>['list:pending', 'approve:a1', 'list:pending']);
    expect(cubit.state.done, contains('تم تفعيل'));
  });

  test('فشل الموافقة يظهر كخطأ ولا يعلن نجاحاً', () async {
    final repo = _Repo(failApprove: true);
    final cubit = AdminPartnersCubit(repo);
    await cubit.load();
    await cubit.approve(const PartnerApplication(id: 'a1', status: 'pending'));
    expect(cubit.state.error?.code, 'application_not_pending');
    expect(cubit.state.done, isNull);
  });

  test('reject يمرر السبب للخادم', () async {
    final repo = _Repo();
    final cubit = AdminPartnersCubit(repo);
    await cubit.load();
    await cubit.reject(const PartnerApplication(id: 'a1', status: 'pending'), 'رخصة منتهية');
    expect(repo.lastReason, 'رخصة منتهية');
    expect(cubit.state.done, contains('رخصة منتهية'));
  });
}
