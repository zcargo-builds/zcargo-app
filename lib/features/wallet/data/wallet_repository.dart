import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/api/json_util.dart';
import '../../../core/result/result.dart';
import '../model/wallet.dart';

abstract class WalletRepository {
  /// حسابات الشركة المتاحة للمستخدم — GET /v1/accounts
  Future<Result<List<String>>> accountIds();

  Future<Result<Wallet>> wallet(String accountId);
  Future<Result<List<WalletTransaction>>> transactions(String accountId, {int limit = 50});
  Future<Result<Wallet>> topUp(String accountId, double amount, {String? method});
}

class ApiWalletRepository implements WalletRepository {
  ApiWalletRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<String>>> accountIds() async {
    final result = await _api.getJson(Endpoints.accounts);
    return result.fold(
      (json) => Success(asList(json, ['accounts', 'data'])
          .map((e) => asString(e, ['id', 'accountId', 'account_id']) ?? '')
          .where((id) => id.isNotEmpty)
          .toList(growable: false)),
      (error) => Err<List<String>>(error),
    );
  }

  @override
  Future<Result<Wallet>> wallet(String accountId) async {
    final result = await _api.getJson(Endpoints.wallet(accountId));
    return result.fold(
      (json) => Success(Wallet.fromJson(json)),
      (error) => Err<Wallet>(error),
    );
  }

  @override
  Future<Result<List<WalletTransaction>>> transactions(String accountId, {int limit = 50}) async {
    final result = await _api.getJson(
      Endpoints.walletTransactions(accountId),
      query: {'limit': limit},
    );
    return result.fold(
      (json) => Success(asList(json, ['transactions', 'entries'])
          .map(WalletTransaction.fromJson)
          .toList(growable: false)),
      (error) => Err<List<WalletTransaction>>(error),
    );
  }

  @override
  Future<Result<Wallet>> topUp(String accountId, double amount, {String? method}) async {
    final result = await _api.postJson(
      Endpoints.walletTopup(accountId),
      body: {
        'amount': amount,
        if (method != null) 'method': method,
      },
      idempotencyKey: 'topup-$accountId-${DateTime.now().microsecondsSinceEpoch}',
    );
    return result.fold(
      (json) => Success(Wallet.fromJson(json)),
      (error) => Err<Wallet>(error),
    );
  }
}
