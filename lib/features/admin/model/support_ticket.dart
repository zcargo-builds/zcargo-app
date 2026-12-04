/// تذكرة دعم كما يشوفها المشغّل (GET /v1/admin/support/tickets).
class AdminTicket {
  const AdminTicket({
    required this.id,
    required this.subject,
    required this.body,
    required this.status,
    this.requesterName,
    this.companyName,
    this.orderId,
    this.createdAt,
  });

  final String id;
  final String subject;
  final String body;
  final String status;
  final String? requesterName;
  final String? companyName;
  final String? orderId;
  final DateTime? createdAt;

  bool get isOpen => status == 'open';

  String get statusLabelAr => switch (status) {
        'open' => 'مفتوحة',
        'answered' => 'تم الرد',
        'closed' => 'مقفولة',
        _ => status,
      };

  factory AdminTicket.fromJson(Map<String, dynamic> json) => AdminTicket(
        id: '${json['id'] ?? ''}',
        subject: '${json['subject'] ?? ''}',
        body: '${json['body'] ?? ''}',
        status: '${json['status'] ?? 'open'}',
        requesterName: json['requester_name'] as String?,
        companyName: json['company_name'] as String?,
        orderId: json['order_id'] as String?,
        createdAt: DateTime.tryParse('${json['created_at'] ?? ''}'),
      );
}
