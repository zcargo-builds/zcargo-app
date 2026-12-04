/// طلب شراكة سائق كما يرجعه الخادم: الحالة والقرار بسبب محفوظ.
class PartnerApplication {
  const PartnerApplication({
    required this.id,
    required this.status,
    this.fullName,
    this.phone,
    this.email,
    this.vehicleType,
    this.plateNo,
    this.licenseNo,
    this.note,
    this.rejectReason,
    this.createdAt,
  });

  final String id;
  final String status; // pending | approved | rejected
  final String? fullName;
  final String? phone;
  final String? email;
  final String? vehicleType;
  final String? plateNo;
  final String? licenseNo;
  final String? note;
  final String? rejectReason;
  final DateTime? createdAt;

  bool get isPending => status == 'pending';

  static PartnerApplication fromJson(Map<String, dynamic> json) => PartnerApplication(
        id: '${json['id']}',
        status: '${json['status'] ?? 'pending'}',
        fullName: json['full_name'] as String?,
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        vehicleType: json['vehicle_type'] as String?,
        plateNo: json['plate_no'] as String?,
        licenseNo: json['license_no'] as String?,
        note: json['note'] as String?,
        rejectReason: json['reject_reason'] as String?,
        createdAt: DateTime.tryParse('${json['created_at']}'),
      );
}
