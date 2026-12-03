import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/admin/cubit/admin_fleet_cubit.dart';
import '../support/admin_demo.dart';

void main() {
  test('lists only the documents still waiting for a decision', () async {
    final cubit = AdminFleetCubit(DemoAdminRepository());
    await cubit.load();

    expect(cubit.state.documents.length, 3);
    expect(cubit.state.awaitingReview.map((d) => d.id), ['doc-1', 'doc-2']);
    expect(cubit.state.error, isNull);
  });

  test('rejecting records the reason and clears it from the queue', () async {
    final cubit = AdminFleetCubit(DemoAdminRepository());
    await cubit.load();
    final target = cubit.state.awaitingReview.first;

    final error = await cubit.reviewDocument(target, accept: false, note: 'الصورة غير واضحة');

    expect(error, isNull);
    expect(cubit.state.awaitingReview.map((d) => d.id), ['doc-2']);
    final rejected = cubit.state.documents.firstWhere((d) => d.id == 'doc-1');
    expect(rejected.status, 'rejected');
    expect(rejected.reviewNote, 'الصورة غير واضحة');
  });

  test('accepting keeps the document and drops it from the queue', () async {
    final cubit = AdminFleetCubit(DemoAdminRepository());
    await cubit.load();
    final target = cubit.state.awaitingReview.last;

    final error = await cubit.reviewDocument(target, accept: true);

    expect(error, isNull);
    expect(cubit.state.awaitingReview.map((d) => d.id), ['doc-1']);
  });
}
