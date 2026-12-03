import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/orders_repository.dart';
import '../model/order.dart';

class OrderDetailState extends Equatable {
  const OrderDetailState({this.loading = true, this.order, this.error});

  final bool loading;
  final Order? order;
  final ApiException? error;

  @override
  List<Object?> get props => <Object?>[loading, order, error];
}

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit(this._repository, this._orderId) : super(const OrderDetailState());

  final OrdersRepository _repository;
  final String _orderId;

  Future<void> load() async {
    emit(const OrderDetailState(loading: true));
    final result = await _repository.byId(_orderId);
    if (isClosed) return;
    result.fold(
      (order) => emit(OrderDetailState(loading: false, order: order)),
      (error) => emit(OrderDetailState(loading: false, error: error)),
    );
  }
}
