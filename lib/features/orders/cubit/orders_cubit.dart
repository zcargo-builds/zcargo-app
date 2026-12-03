import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/orders_repository.dart';
import '../model/order.dart';

class OrdersState extends Equatable {
  const OrdersState({
    this.loading = false,
    this.orders = const <Order>[],
    this.error,
    this.statusFilter,
  });

  final bool loading;
  final List<Order> orders;
  final ApiException? error;
  final String? statusFilter;

  OrdersState copyWith({
    bool? loading,
    List<Order>? orders,
    ApiException? error,
    bool clearError = false,
    String? statusFilter,
    bool clearFilter = false,
  }) =>
      OrdersState(
        loading: loading ?? this.loading,
        orders: orders ?? this.orders,
        error: clearError ? null : (error ?? this.error),
        statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
      );

  @override
  List<Object?> get props => <Object?>[loading, orders, error, statusFilter];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository) : super(const OrdersState());

  final OrdersRepository _repository;

  Future<void> load({String? status, bool keepFilter = false}) async {
    final filter = keepFilter ? state.statusFilter : status;
    emit(state.copyWith(loading: true, clearError: true, statusFilter: filter));
    final result = await _repository.list(status: filter);
    if (isClosed) return;
    result.fold(
      (orders) => emit(state.copyWith(loading: false, orders: orders)),
      (error) => emit(state.copyWith(loading: false, error: error)),
    );
  }

  Future<void> refresh() => load(keepFilter: true);
}
