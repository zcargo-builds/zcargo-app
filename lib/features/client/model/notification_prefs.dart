/// تفضيل إشعار لفئة واحدة (GET /v1/notification-preferences).
class NotificationCategoryPref {
  const NotificationCategoryPref({
    required this.category,
    required this.channels,
    this.available = const <String, bool>{},
  });

  final String category;

  /// channel -> enabled
  final Map<String, bool> channels;

  /// channel -> available: واتساب وSMS مفيش لهم مزوّد، فبيظهروا كده بدل
  /// ما المفتاح يوعد برسالة مش هتتبعت.
  final Map<String, bool> available;

  bool isAvailable(String channel) => available[channel] ?? true;

  List<String> get availableChannels => channels.keys.where(isAvailable).toList(growable: false);

  List<String> get unavailableChannels => channels.keys.where((c) => !isAvailable(c)).toList(growable: false);

  String get labelAr => switch (category) {
        'trips' => 'الرحلات والتسليم',
        'dispatch' => 'عروض التحميل',
        'finance' => 'المدفوعات والفواتير',
        'marketing' => 'عروض وتسويق',
        _ => category,
      };

  bool get allEnabled => availableChannels.every((c) => channels[c] != false);

  bool get anyEnabled => availableChannels.any((c) => channels[c] == true);

  factory NotificationCategoryPref.fromJson(Map<String, dynamic> json) {
    final raw = json['channels'];
    final channels = <String, bool>{};
    final available = <String, bool>{};
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          final channel = '${item['channel'] ?? ''}';
          if (channel.isNotEmpty) {
            channels[channel] = item['enabled'] != false;
            available[channel] = item['available'] != false;
          }
        }
      }
    }
    return NotificationCategoryPref(
      category: '${json['category'] ?? ''}',
      channels: channels,
      available: available,
    );
  }
}
