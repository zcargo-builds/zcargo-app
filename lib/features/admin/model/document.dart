/// مستند سائق/شاحنة كما يراه مشغّل الشركة (GET /v1/uploads).
class AdminDocument {
  const AdminDocument({
    required this.id,
    required this.kind,
    required this.status,
    this.fileName,
    this.mimeType,
    this.driverId,
    this.docType,
    this.reviewNote,
    this.createdAt,
    this.reviewedAt,
  });

  final String id;
  final String kind;
  final String status;
  final String? fileName;
  final String? mimeType;
  final String? driverId;
  final String? docType;
  final String? reviewNote;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  /// اترفع فعلاً ولسه محتاج قرار مشغّل.
  bool get awaitingReview => status == 'confirmed' && reviewedAt == null;

  bool get isRejected => status == 'rejected';

  String get kindLabel => switch (kind) {
        'driver_document' => 'مستند سائق',
        'truck_document' => 'مستند شاحنة',
        'pickup_photo' => 'صورة استلام',
        'pickup_video' => 'فيديو استلام',
        _ => kind,
      };

  String get docTypeLabel => switch (docType) {
        'license' => 'رخصة القيادة',
        'registration' => 'رخصة السيارة',
        'insurance' => 'التأمين',
        'permit' => 'التصريح',
        'inspection' => 'الفحص',
        _ => docType ?? '—',
      };

  AdminDocument withReview(String status, {String? note}) => AdminDocument(
        id: id,
        kind: kind,
        status: status,
        fileName: fileName,
        mimeType: mimeType,
        driverId: driverId,
        docType: docType,
        reviewNote: note ?? reviewNote,
        createdAt: createdAt,
        reviewedAt: DateTime.now(),
      );

  factory AdminDocument.fromJson(Map<String, dynamic> json) => AdminDocument(
        id: '${json['id'] ?? ''}',
        kind: '${json['kind'] ?? ''}',
        status: '${json['status'] ?? ''}',
        fileName: json['file_name'] as String? ?? json['fileName'] as String?,
        mimeType: json['mime_type'] as String? ?? json['mimeType'] as String?,
        driverId: json['driver_id'] as String? ?? json['driverId'] as String?,
        docType: json['doc_type'] as String? ?? json['docType'] as String?,
        reviewNote: json['review_note'] as String? ?? json['reviewNote'] as String?,
        createdAt: DateTime.tryParse('${json['created_at'] ?? json['createdAt'] ?? ''}')?.toLocal(),
        reviewedAt: DateTime.tryParse('${json['reviewed_at'] ?? json['reviewedAt'] ?? ''}')?.toLocal(),
      );
}
