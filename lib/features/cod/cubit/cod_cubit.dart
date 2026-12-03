import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/cod_repository.dart';
import '../model/cod.dart';

class CodState extends Equatable {
  const CodState({
    this.loading = true,
    this.collections = const <CodCollection>[],
    this.error,
    this.busy = false,
    this.message,
  });

  final bool loading;
  final List<CodCollection> collections;
  final ApiException? error;
  final bool busy;
  final String? message;

  CodState copyWith({
    bool? loading,
    List<CodCollection>? collections,
    ApiException? error,
    bool clearError = false,
    bool? busy,
    String? message,
    bool clearMessage = false,
  }) =>
      CodState(
        loading: loading ?? this.loading,
        collections: collections ?? this.collections,
        error: clearError ? null : (error ?? this.error),
        busy: busy ?? this.busy,
        message: clearMessage ? null : (message ?? this.message),
      );

  @override
  List<Object?> get props => <Object?>[loading, collections, error, busy, message];
}

class CodCubit extends Cubit<CodState> {
  CodCubit(this._repository) : super(const CodState());

  final CodRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    final result = await _repository.list();
    if (isClosed) return;
    result.fold(
      (items) => emit(state.copyWith(loading: false, collections: items)),
      (error) => emit(state.copyWith(loading: false, error: error)),
    );
  }

  Future<CodPreview?> preview(String id) async {
    final result = await _repository.preview(id);
    if (result.errorOrNull != null) {
      emit(state.copyWith(error: result.errorOrNull));
      return null;
    }
    return result.valueOrNull;
  }

  Future<bool> collect(String id, double amount) async {
    emit(state.copyWith(busy: true, clearMessage: true));
    final result = await _repository.collect(id, amount);
    if (isClosed) return false;
    final error = result.errorOrNull;
    if (error != null) {
      emit(state.copyWith(busy: false, error: error));
      return false;
    }
    await load();
    if (isClosed) return true;
    emit(state.copyWith(busy: false, message: 'تم تسجيل التحصيل'));
    return true;
  }

  Future<bool> settle(String id) async {
    emit(state.copyWith(busy: true, clearMessage: true));
    final result = await _repository.settle(id);
    if (isClosed) return false;
    final error = result.errorOrNull;
    if (error != null) {
      emit(state.copyWith(busy: false, error: error));
      return false;
    }
    await load();
    if (isClosed) return true;
    emit(state.copyWith(busy: false, message: 'تم تسليم النقدية'));
    return true;
  }
}
