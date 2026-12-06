/// نماذج سطح العميل: العناوين، الإشعارات، تذاكر الدعم، والملف الشخصي.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.address,
    this.lat,
    this.lng,
    this.contactName,
    this.contactPhone,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String address;
  final double? lat;
  final double? lng;
  final String? contactName;
  final String? contactPhone;
  final bool isDefault;

  factory SavedAddress.fromJson(Map<String, dynamic> json) => SavedAddress(
        id: '${json['id'] ?? ''}',
        label: '${json['label'] ?? ''}',
        address: '${json['address'] ?? ''}',
        lat: _d(json['lat']),
        lng: _d(json['lng']),
        contactName: json['contact_name'] as String? ?? json['contactName'] as String?,
        contactPhone: json['contact_phone'] as String? ?? json['contactPhone'] as String?,
        isDefault: json['is_default'] == true || json['isDefault'] == true,
      );
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.channel,
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String channel;
  final DateTime? readAt;
  final DateTime? createdAt;

  bool get unread => readAt == null;

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: '${json['id'] ?? ''}',
        title: '${json['template'] ?? ''}',
        body: '${json['body'] ?? ''}',
        channel: '${json['channel'] ?? ''}',
        readAt: DateTime.tryParse('${json['read_at'] ?? ''}')?.toLocal(),
        createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
      );
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.subject,
    required this.body,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String subject;
  final String body;
  final String status;
  final DateTime? createdAt;

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
        id: '${json['id'] ?? ''}',
        subject: '${json['subject'] ?? ''}',
        body: '${json['body'] ?? ''}',
        status: '${json['status'] ?? 'open'}',
        createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
      );
}

class ClientProfile {
  const ClientProfile({
    required this.id,
    required this.fullName,
    this.phone,
    this.email,
    this.language = 'ar',
  });

  final String id;
  final String fullName;
  final String? phone;
  final String? email;
  final String language;

  factory ClientProfile.fromJson(Map<String, dynamic> json) => ClientProfile(
        id: '${json['id'] ?? ''}',
        fullName: '${json['full_name'] ?? json['fullName'] ?? ''}',
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        language: '${json['language'] ?? 'ar'}',
      );
}

double? _d(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

/// فئة شاحنة للاختيار عند إنشاء الطلب.
class TruckTypeOption {
  const TruckTypeOption({
    required this.id,
    required this.code,
    required this.nameAr,
    this.maxWeightKg,
    this.maxVolumeM3,
    this.isRefrigerated = false,
    this.sortOrder = 0,
  });

  final String id;
  final String code;
  final String nameAr;
  final double? maxWeightKg;
  final double? maxVolumeM3;
  final bool isRefrigerated;
  final int sortOrder;

  factory TruckTypeOption.fromJson(Map<String, dynamic> json) => TruckTypeOption(
        id: '${json['id'] ?? ''}',
        code: '${json['code'] ?? ''}',
        nameAr: '${json['name_ar'] ?? json['nameAr'] ?? json['code'] ?? ''}',
        maxWeightKg: _d(json['max_weight_kg']),
        maxVolumeM3: _d(json['max_volume_m3']),
        isRefrigerated: json['is_refrigerated'] == true,
        sortOrder: (json['sort_order'] is num) ? (json['sort_order'] as num).toInt() : 0,
      );
}
