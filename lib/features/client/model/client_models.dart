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
    this.template = '',
    this.payload = const {},
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String channel;

  /// مفتاح القالب من الخادم (order.created...) — بيحدد شكل الإشعار.
  final String template;

  /// بيانات القالب: مرجع الطلب، الموعد، السبب... تُستخدم للانتقال للطلب.
  final Map<String, dynamic> payload;
  final DateTime? readAt;
  final DateTime? createdAt;

  bool get unread => readAt == null;

  /// عنوان الإشعار بالعربي حسب نوعه. الخادم بيبعت مفتاح القالب مش عنوان،
  /// وعرض المفتاح الخام ("order.created") في الصندوق مش مقروء للعميل.
  static const Map<String, String> _titles = {
    'order.created': 'طلب جديد',
    'order.confirmed': 'تأكيد الطلب',
    'order.assigned': 'تم تعيين سائق',
    'order.scheduled': 'موعد التحميل',
    'order.postponed': 'تأجيل الشحنة',
    'order.cancelled': 'إلغاء الطلب',
    'order.updated': 'تحديث على الطلب',
    'support.replied': 'رد على تذكرتك',
    'cod.settled': 'تسوية تحصيل',
    'cod.collected': 'تحصيل',
    'cod.refused': 'رفض دفع',
    'wallet.entry': 'حركة محفظة',
    'driver.shortfall': 'فرق تحصيل',
    'driver.new_trip': 'شحنة جديدة',
    'trip.assigned': 'تعيين شحنة',
    'trip.picked_up': 'استلام الشحنة',
    'trip.delivered': 'تسليم الشحنة',
    'trip.arrived': 'وصول الشحنة',
    'trip.failed': 'تعذّر التسليم',
    'match.proposed': 'رحلة عودة',
    'admin.custom': 'رسالة من الإدارة',
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final template = '${json['template'] ?? ''}';
    final payload = json['payload'];
    return AppNotification(
      id: '${json['id'] ?? ''}',
      title: _titles[template] ?? 'تنبيه',
      body: '${json['body'] ?? ''}',
      channel: '${json['channel'] ?? ''}',
      template: template,
      payload: payload is Map<String, dynamic> ? payload : const {},
      readAt: DateTime.tryParse('${json['read_at'] ?? ''}')?.toLocal(),
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
    );
  }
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
