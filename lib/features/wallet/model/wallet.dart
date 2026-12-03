import '../../../core/api/json_util.dart';

/// GET /v1/wallets/:accountId — الرصيد المتاح والمحجوز وحد الائتمان.
class Wallet {
  const Wallet({
    required this.accountId,
    this.available = 0,
    this.held = 0,
    this.creditLimit = 0,
    this.currency = 'EGP',
    this.accountName,
  });

  final String accountId;
  final double available;
  final double held;
  final double creditLimit;
  final String currency;
  final String? accountName;

  /// المتاح للصرف = المتاح + حد الائتمان.
  double get spendable => available + creditLimit;

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
        accountId: asString(json, ['accountId', 'account_id', 'id']) ?? '',
        available: asDouble(json, ['available', 'availableBalance', 'available_balance']) ?? 0,
        held: asDouble(json, ['held', 'heldBalance', 'held_balance']) ?? 0,
        creditLimit: asDouble(json, ['creditLimit', 'credit_limit']) ?? 0,
        currency: asString(json, ['currency']) ?? 'EGP',
        accountName: asString(json, ['accountName', 'account_name', 'name']),
      );
}

/// حركة في المحفظة — GET /v1/wallets/:accountId/transactions.
class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.kind,
    required this.amount,
    this.createdAt,
    this.reference,
    this.balanceAfter,
  });

  final String id;
  final String kind;
  final double amount;
  final DateTime? createdAt;
  final String? reference;
  final double? balanceAfter;

  factory WalletTransaction.fromJson(Map<String, dynamic> json) => WalletTransaction(
        id: asString(json, ['id', 'entryId', 'entry_id', 'transactionId']) ?? '',
        kind: asString(json, ['kind', 'type', 'entryType', 'entry_type']) ?? 'entry',
        amount: asDouble(json, ['amount', 'value']) ?? 0,
        createdAt: asDate(json, ['createdAt', 'created_at', 'postedAt', 'posted_at']),
        reference: asString(json, ['reference', 'memo', 'description']),
        balanceAfter: asDouble(json, ['balanceAfter', 'balance_after']),
      );
}
