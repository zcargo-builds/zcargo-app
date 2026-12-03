import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/admin_order.dart';

enum AdminOrderSort { newest, amount }

class AdminOrdersState extends Equatable {
  const AdminOrdersState({
    this.loading = false,
    this.orders = const <AdminOrder>[],
    this.error,
    this.statusFilter = 'all',
    this.query = '',
    this.sort = AdminOrderSort.newest,
    this.compact = false,
  });

  final bool loading;
  final List<AdminOrder> orders;
  final ApiException? error;
  final String statusFilter;
  final String query;
  final AdminOrderSort sort;
  final bool compact;

  /// ما يُعرض فعلًا بعد البحث والتصفية والترتيب.
  List<AdminOrder> get visible {
    final term = query.trim().toLowerCase();
    final rows = orders.where((o) {
      final matchesStatus = statusFilter == 'all' || o.status == statusFilter;
      if (!matchesStatus) return false;
      if (term.isEmpty) return true;
      final haystack = [
        o.reference ?? '',
        o.id,
        o.pickupAddress ?? '',
        o.dropoffAddress ?? '',
        o.plate ?? '',
        o.driverName ?? '',
        o.companyName ?? '',
      ].join(' ').toLowerCase();
      return haystack.contains(term);
    }).toList();

    switch (sort) {
      case AdminOrderSort.newest:
        rows.sort((a, b) {
          final left = a.createdAt;
          final right = b.createdAt;
          if (left == null && right == null) return 0;
          if (left == null) return 1;
          if (right == null) return -1;
          return right.compareTo(left);
        });
      case AdminOrderSort.amount:
        rows.sort((a, b) => (b.amount ?? 0).compareTo(a.amount ?? 0));
    }
    return rows;
  }

  /// عدد الطلبات التي تحتاج تعيين شاحنة وسائق.
  int get unassignedCount => orders.where((o) => o.needsAssignment && o.isLive).length;

  /// إجمالي قيمة الطلبات الظاهرة.
  double get visibleValue =>
      visible.fold<double>(0, (sum, order) => sum + (order.amount ?? 0));

  AdminOrdersState copyWith({
    bool? loading,
    List<AdminOrder>? orders,
    ApiException? error,
    bool clearError = false,
    String? statusFilter,
    String? query,
    AdminOrderSort? sort,
    bool? compact,
  }) =>
      AdminOrdersState(
        loading: loading ?? this.loading,
        orders: orders ?? this.orders,
        error: clearError ? null : (error ?? this.error),
        statusFilter: statusFilter ?? this.statusFilter,
        query: query ?? this.query,
        sort: sort ?? this.sort,
        compact: compact ?? this.compact,
      );

  @override
  List<Object?> get props => <Object?>[loading, orders, error, statusFilter, query, sort, compact];
}

class AdminOrdersCubit extends Cubit<AdminOrdersState> {
  AdminOrdersCubit(this._repository) : super(const AdminOrdersState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    final result = await _repository.orders(status: null);
    if (isClosed) return;
    result.fold(
      (orders) => emit(state.copyWith(loading: false, orders: orders)),
      (error) => emit(state.copyWith(loading: false, error: error)),
    );
  }

  Future<void> refresh() => load();

  void setStatus(String status) => emit(state.copyWith(statusFilter: status));

  void setQuery(String query) => emit(state.copyWith(query: query));

  void setSort(AdminOrderSort sort) => emit(state.copyWith(sort: sort));

  void toggleDensity() => emit(state.copyWith(compact: !state.compact));
}
