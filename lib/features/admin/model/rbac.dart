/// دور في كتالوج الصلاحيات (GET /v1/rbac/roles).
class RbacRole {
  const RbacRole({required this.code, this.nameAr, this.scope});

  final String code;
  final String? nameAr;
  final String? scope;

  String get label => (nameAr != null && nameAr!.trim().isNotEmpty) ? nameAr! : code;

  factory RbacRole.fromJson(Map<String, dynamic> json) => RbacRole(
        code: '${json['code'] ?? ''}',
        nameAr: json['name_ar'] as String?,
        scope: json['scope'] as String?,
      );
}

/// شخص ممكن ياخد دوراً (GET /v1/rbac/profiles).
class RbacProfile {
  const RbacProfile({
    required this.id,
    required this.role,
    this.fullName,
    this.companyName,
    this.companyId,
    this.email,
  });

  final String id;
  final String role;
  final String? fullName;
  final String? companyName;
  final String? companyId;
  final String? email;

  String get label => (fullName != null && fullName!.trim().isNotEmpty) ? fullName! : id;

  String get roleLabelAr => switch (role) {
        'admin' => 'مدير منصة',
        'client' => 'عميل',
        'driver' => 'سائق',
        _ => role,
      };

  factory RbacProfile.fromJson(Map<String, dynamic> json) => RbacProfile(
        id: '${json['id'] ?? ''}',
        role: '${json['role'] ?? ''}',
        fullName: json['full_name'] as String?,
        companyName: json['company_name'] as String?,
        companyId: json['company_id'] as String?,
        email: json['email'] as String?,
      );
}

/// دور ممنوح لشخص (GET /v1/rbac/grants/:profileId).
class RbacGrant {
  const RbacGrant({required this.id, required this.roleCode, this.companyId, this.revokedAt});

  final String id;
  final String roleCode;
  final String? companyId;
  final DateTime? revokedAt;

  bool get isActive => revokedAt == null;

  factory RbacGrant.fromJson(Map<String, dynamic> json) => RbacGrant(
        id: '${json['id'] ?? ''}',
        roleCode: '${json['role_code'] ?? ''}',
        companyId: json['company_id'] as String?,
        revokedAt: DateTime.tryParse('${json['revoked_at'] ?? ''}'),
      );
}
