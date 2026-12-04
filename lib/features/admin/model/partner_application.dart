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

/// وثيقة مرفوعة مع طلب الشراكة.
class PartnerDocument {
  const PartnerDocument({
    required this.id,
    required this.status,
    this.docType,
    this.fileName,
    this.mimeType,
    this.sizeBytes,
  });

  final String id;
  final String status;
  final String? docType;
  final String? fileName;
  final String? mimeType;
  final int? sizeBytes;

  bool get isImage => (mimeType ?? '').startsWith('image/');

  static PartnerDocument fromJson(Map<String, dynamic> json) => PartnerDocument(
        id: '${json['id']}',
        status: '${json['status'] ?? ''}',
        docType: json['doc_type'] as String?,
        fileName: json['file_name'] as String?,
        mimeType: json['mime_type'] as String?,
        sizeBytes: json['size_bytes'] is num
            ? (json['size_bytes'] as num).toInt()
            : int.tryParse('${json['size_bytes'] ?? ''}'),
      );
}

/// الطلب كامل كما يراه الأدمن: البيانات + الوثائق.
class PartnerApplicationDetails {
  const PartnerApplicationDetails({required this.application, required this.documents});

  final PartnerApplication application;
  final List<PartnerDocument> documents;

  static PartnerApplicationDetails fromJson(Map<String, dynamic> json) {
    final app = Map<String, dynamic>.from(json['application'] as Map);
    return PartnerApplicationDetails(
      application: PartnerApplication.fromJson(app),
      documents: (json['documents'] as List? ?? const [])
          .map((d) => PartnerDocument.fromJson(Map<String, dynamic>.from(d as Map)))
          .toList(growable: false),
    );
  }
}
