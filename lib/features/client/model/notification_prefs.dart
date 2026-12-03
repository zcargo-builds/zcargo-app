/// تفضيل إشعار لفئة واحدة (GET /v1/notification-preferences).
class NotificationCategoryPref {
  const NotificationCategoryPref({required this.category, required this.channels});

  final String category;

  /// channel -> enabled
  final Map<String, bool> channels;

  String get labelAr => switch (category) {
        'trips' => 'الرحلات والتسليم',
        'dispatch' => 'عروض التحميل',
        'finance' => 'المدفوعات والفواتير',
        'marketing' => 'عروض وتسويق',
        _ => category,
      };

  bool get allEnabled => channels.values.every((v) => v);

  bool get anyEnabled => channels.values.any((v) => v);

  factory NotificationCategoryPref.fromJson(Map<String, dynamic> json) {
    final raw = json['channels'];
    final channels = <String, bool>{};
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          final channel = '${item['channel'] ?? ''}';
          if (channel.isNotEmpty) channels[channel] = item['enabled'] != false;
        }
      }
    }
    return NotificationCategoryPref(category: '${json['category'] ?? ''}', channels: channels);
  }
}
