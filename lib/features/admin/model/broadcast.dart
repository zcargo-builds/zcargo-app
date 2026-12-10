/// إذاعة إشعار مخصص من الأدمن: نص واحد بيوصل لصندوق العملاء وللبوش.
class AdminBroadcast {
  const AdminBroadcast({
    required this.id,
    required this.audience,
    required this.title,
    required this.body,
    required this.recipientCount,
    required this.delivered,
    required this.sentAt,
    this.sentByName,
  });

  factory AdminBroadcast.fromJson(Map<String, dynamic> json) => AdminBroadcast(
        id: json['id'] as String,
        audience: (json['audience'] as String?) ?? 'company_clients',
        title: (json['title'] as String?) ?? '',
        body: (json['body'] as String?) ?? '',
        recipientCount: (json['recipient_count'] as num?)?.toInt() ?? 0,
        delivered: (json['delivered'] as num?)?.toInt() ?? 0,
        sentAt: DateTime.tryParse((json['created_at'] as String?) ?? '')?.toLocal(),
        sentByName: json['sent_by_name'] as String?,
      );

  final String id;
  final String audience;
  final String title;
  final String body;
  final int recipientCount;
  final int delivered;
  final DateTime? sentAt;
  final String? sentByName;

  String get audienceLabel => switch (audience) {
        'all_clients' => 'كل عملاء المنصة',
        'selected' => 'عملاء مختارين',
        _ => 'عملاء الشركة',
      };
}

/// نتيجة المعاينة قبل الإرسال: كام واحد هيوصله فعلًا، وشكل النص.
class BroadcastPreview {
  const BroadcastPreview({
    required this.count,
    required this.total,
    required this.overLimit,
  });

  factory BroadcastPreview.fromJson(Map<String, dynamic> json) => BroadcastPreview(
        count: (json['count'] as num?)?.toInt() ?? 0,
        total: (json['total'] as num?)?.toInt() ?? 0,
        overLimit: (json['overLimit'] as bool?) ?? false,
      );

  final int count;
  final int total;
  final bool overLimit;
}
