import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/wallet_repository.dart';
import '../model/wallet.dart';

class WalletState extends Equatable {
  const WalletState({
    this.loading = true,
    this.wallet,
    this.transactions = const <WalletTransaction>[],
    this.error,
    this.accountId,
    this.noAccount = false,
  });

  final bool loading;
  final Wallet? wallet;
  final List<WalletTransaction> transactions;
  final ApiException? error;
  final String? accountId;
  final bool noAccount;

  WalletState copyWith({
    bool? loading,
    Wallet? wallet,
    List<WalletTransaction>? transactions,
    ApiException? error,
    bool clearError = false,
    String? accountId,
    bool? noAccount,
  }) =>
      WalletState(
        loading: loading ?? this.loading,
        wallet: wallet ?? this.wallet,
        transactions: transactions ?? this.transactions,
        error: clearError ? null : (error ?? this.error),
        accountId: accountId ?? this.accountId,
        noAccount: noAccount ?? this.noAccount,
      );

  @override
  List<Object?> get props => <Object?>[loading, wallet, transactions, error, accountId, noAccount];
}

class WalletCubit extends Cubit<WalletState> {
  WalletCubit(this._repository) : super(const WalletState());

  final WalletRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    final accounts = await _repository.accountIds();
    final accountError = accounts.errorOrNull;
    if (accountError != null) {
      if (!isClosed) emit(state.copyWith(loading: false, error: accountError));
      return;
    }
    final ids = accounts.valueOrNull ?? const <String>[];
    if (ids.isEmpty) {
      if (!isClosed) emit(state.copyWith(loading: false, noAccount: true));
      return;
    }
    final accountId = ids.first;
    final walletResult = await _repository.wallet(accountId);
    final txResult = await _repository.transactions(accountId);
    if (isClosed) return;
    emit(WalletState(
      loading: false,
      accountId: accountId,
      wallet: walletResult.valueOrNull,
      transactions: txResult.valueOrNull ?? const <WalletTransaction>[],
      error: walletResult.errorOrNull ?? txResult.errorOrNull,
    ));
  }
  /// شحن الرصيد — POST /v1/wallets/:accountId/topup
  Future<bool> topUp(double amount) async {
    final accountId = state.accountId;
    if (accountId == null || amount <= 0) return false;
    final result = await _repository.topUp(accountId, amount);
    if (isClosed) return false;
    final error = result.errorOrNull;
    if (error != null) {
      emit(state.copyWith(error: error));
      return false;
    }
    await load();
    return true;
  }

}
