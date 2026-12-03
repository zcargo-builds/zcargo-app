import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/admin_account.dart';

class AdminAccountsState extends Equatable {
  const AdminAccountsState({
    this.loading = false,
    this.accounts = const <AdminAccount>[],
    this.error,
  });

  final bool loading;
  final List<AdminAccount> accounts;
  final ApiException? error;

  double get totalReceivable =>
      accounts.fold<double>(0, (sum, a) => sum + (a.receivable ?? 0));

  int get overLimitCount => accounts.where((a) => a.overLimit).length;

  @override
  List<Object?> get props => <Object?>[loading, accounts, error];
}

class AdminAccountsCubit extends Cubit<AdminAccountsState> {
  AdminAccountsCubit(this._repository) : super(const AdminAccountsState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(const AdminAccountsState(loading: true));
    final result = await _repository.accounts();
    if (isClosed) return;
    result.fold(
      (accounts) => emit(AdminAccountsState(accounts: accounts)),
      (error) => emit(AdminAccountsState(error: error)),
    );
  }

  Future<void> refresh() => load();

  Future<ApiException?> setStatus(AdminAccount account, String status, String reason) async {
    final result = await _repository.setAccountStatus(
      accountId: account.id,
      status: status,
      reason: reason,
    );
    if (result.isSuccess) await load();
    return result.errorOrNull;
  }
}
