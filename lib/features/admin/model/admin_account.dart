import '../../../core/api/json_util.dart';

/// حساب شركة/سائق/عميل من `GET /v1/accounts`.
class AdminAccount {
  const AdminAccount({
    required this.id,
    required this.name,
    required this.ownerType,
    this.code,
    this.creditLimit,
    this.receivable,
    this.overLimit = false,
    this.status,
    this.createdAt,
  });

  final String id;
  final String name;
  final String ownerType;
  final String? code;
  final double? creditLimit;
  final double? receivable;

  /// تجاوز حد الائتمان كما يحسبه الخادم في `GET /v1/finance/receivables`.
  final bool overLimit;
  final String? status;
  final DateTime? createdAt;

  bool get isActive => status == null || status == 'active';

  /// نسبة استخدام حد الائتمان (0..1) أو null إذا لا يوجد حد.
  double? get creditUsage {
    final limit = creditLimit;
    final used = receivable;
    if (limit == null || limit <= 0 || used == null) return null;
    return (used / limit).clamp(0, 1);
  }

  factory AdminAccount.fromJson(Map<String, dynamic> json) => AdminAccount(
        id: asString(json, ['id', 'account_id']) ?? '',
        name: asString(json, ['name', 'account_name']) ?? '—',
        ownerType: asString(json, ['owner_type', 'ownerType']) ?? 'company',
        code: asString(json, ['code', 'account_code']),
        creditLimit: asDouble(json, ['credit_limit', 'creditLimit']),
        receivable: asDouble(json, ['receivable', 'balance_due', 'outstanding']),
        overLimit: json['over_limit'] == true,
        status: asString(json, ['status']),
        createdAt: asDate(json, ['created_at', 'createdAt']),
      );
}
