import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/admin_summary.dart';

class AdminDashboardState extends Equatable {
  const AdminDashboardState({
    this.loading = false,
    this.summary,
    this.daily = const <DailyPoint>[],
    this.error,
  });

  final bool loading;
  final AdminSummary? summary;
  final List<DailyPoint> daily;
  final ApiException? error;

  /// أعلى قيمة يومية، تُستخدم لتكبير أعمدة الرسم.
  int get peakDay {
    var peak = 0;
    for (final point in daily) {
      if (point.orders > peak) peak = point.orders;
    }
    return peak;
  }

  @override
  List<Object?> get props => <Object?>[loading, summary, daily, error];
}

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  AdminDashboardCubit(this._repository) : super(const AdminDashboardState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(const AdminDashboardState(loading: true));
    final overview = await _repository.overview();
    final daily = await _repository.daily();
    if (isClosed) return;
    final error = overview.errorOrNull ?? daily.errorOrNull;
    emit(AdminDashboardState(
      summary: overview.valueOrNull,
      daily: daily.valueOrNull ?? const <DailyPoint>[],
      error: error,
    ));
  }

  Future<void> refresh() => load();
}
