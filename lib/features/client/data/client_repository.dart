import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/result/result.dart';
import '../model/client_models.dart';
import '../model/intl_lane.dart';
import '../model/notification_prefs.dart';

/// كل نداءات سطح العميل الجديدة: العناوين، الإشعارات، الدعم، والملف.
class ClientRepository {
  ClientRepository(this._api);

  final ApiClient _api;

  Future<Result<List<SavedAddress>>> addresses() async {
    final r = await _api.getJson(Endpoints.addresses);
    return r.fold(
      (json) => Success(_list(json['addresses'], SavedAddress.fromJson)),
      (e) => Err<List<SavedAddress>>(e),
    );
  }

  Future<Result<SavedAddress>> addAddress({
    required String label,
    required String address,
    double? lat,
    double? lng,
    String? contactName,
    String? contactPhone,
    bool isDefault = false,
  }) async {
    final r = await _api.postJson(Endpoints.addresses, body: {
      'label': label,
      'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (contactName != null) 'contactName': contactName,
      if (contactPhone != null) 'contactPhone': contactPhone,
      'isDefault': isDefault,
    });
    return r.fold(
      (json) => Success(SavedAddress.fromJson(json)),
      (e) => Err<SavedAddress>(e),
    );
  }

  /// تعديل عنوان محفوظ: بيتبعت الحقول اللي اتغيرت بس، والباقي بيفضل زي ما هو.
  Future<Result<SavedAddress>> updateAddress({
    required String id,
    String? label,
    String? address,
    double? lat,
    double? lng,
    String? contactPhone,
    bool? isDefault,
  }) async {
    final r = await _api.patchJson(Endpoints.address(id), body: {
      if (label != null) 'label': label,
      if (address != null) 'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (contactPhone != null) 'contactPhone': contactPhone,
      if (isDefault != null) 'isDefault': isDefault,
    });
    return r.fold(
      (json) => Success(SavedAddress.fromJson(json)),
      (e) => Err<SavedAddress>(e),
    );
  }

  Future<Result<void>> deleteAddress(String id) async {
    final r = await _api.deleteJson(Endpoints.address(id));
    return r.fold((_) => const Success(null), (e) => Err<void>(e));
  }

  Future<Result<List<AppNotification>>> notifications() async {
    final r = await _api.getJson(Endpoints.notifications);
    return r.fold(
      (json) => Success(_list(json['notifications'], AppNotification.fromJson)),
      (e) => Err<List<AppNotification>>(e),
    );
  }

  /// تفضيلات الإشعارات: فئة × قناة، والافتراضي مفعّل.
  Future<Result<List<NotificationCategoryPref>>> notificationPreferences() async {
    final r = await _api.getJson(Endpoints.notificationPreferences);
    return r.fold(
      (json) => Success(_list(json['categories'], NotificationCategoryPref.fromJson)),
      (e) => Err<List<NotificationCategoryPref>>(e),
    );
  }

  Future<Result<void>> setNotificationPreference({
    required String category,
    required String channel,
    required bool enabled,
  }) async {
    final r = await _api.putJson(
      Endpoints.notificationPreferences,
      body: {'category': category, 'channel': channel, 'enabled': enabled},
    );
    return r.fold((_) => const Success(null), (e) => Err<void>(e));
  }

  Future<Result<void>> markNotificationRead(String id) async {
    final r = await _api.postJson(Endpoints.notificationRead(id), body: const {});
    return r.fold((_) => const Success(null), (e) => Err<void>(e));
  }

  Future<Result<List<SupportTicket>>> tickets() async {
    final r = await _api.getJson(Endpoints.supportTickets);
    return r.fold(
      (json) => Success(_list(json['tickets'], SupportTicket.fromJson)),
      (e) => Err<List<SupportTicket>>(e),
    );
  }

  Future<Result<SupportTicket>> createTicket({
    required String subject,
    required String body,
    String? orderId,
  }) async {
    final r = await _api.postJson(Endpoints.supportTickets, body: {
      'subject': subject,
      'body': body,
      if (orderId != null) 'orderId': orderId,
    });
    return r.fold(
      (json) => Success(SupportTicket.fromJson(json)),
      (e) => Err<SupportTicket>(e),
    );
  }

  Future<Result<List<TruckTypeOption>>> truckTypes() async {
    final r = await _api.getJson(Endpoints.truckTypes);
    return r.fold(
      (json) => Success(_list(json['truckTypes'], TruckTypeOption.fromJson)),
      (e) => Err<List<TruckTypeOption>>(e),
    );
  }

  /// وجهات النقل الدولي بأسعارها: التسعير الدولي بيتحسب على السطر مش على الوزن.
  Future<Result<List<IntlLane>>> intlLanes() async {
    final r = await _api.getJson(Endpoints.intlTariffs);
    return r.fold(
      (json) => Success(_list(json['tariffs'], IntlLane.fromJson)),
      (e) => Err<List<IntlLane>>(e),
    );
  }

  Future<Result<ClientProfile>> profile() async {
    final r = await _api.getJson(Endpoints.profile);
    return r.fold(
      (json) => Success(ClientProfile.fromJson(Map<String, dynamic>.from(json['profile'] as Map? ?? const {}))),
      (e) => Err<ClientProfile>(e),
    );
  }

  Future<Result<ClientProfile>> updateProfile({
    String? fullName,
    String? phone,
    String? language,
  }) async {
    final r = await _api.putJson(Endpoints.profile, body: {
      if (fullName != null) 'fullName': fullName,
      if (phone != null) 'phone': phone,
      if (language != null) 'language': language,
    });
    return r.fold(
      (json) => Success(ClientProfile.fromJson(Map<String, dynamic>.from(json['profile'] as Map? ?? const {}))),
      (e) => Err<ClientProfile>(e),
    );
  }

  /// يطلب حذف حساب التطبيق على الخادم (بيانات الملف/العناوين المرتبطة).
  Future<Result<void>> deleteAccount() async {
    final r = await _api.deleteJson(Endpoints.deleteAccount);
    return r.fold((_) => const Success(null), (e) => Err<void>(e));
  }

  static List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) parse) {
    final list = raw is List ? raw : const <dynamic>[];
    return list.whereType<Map>().map((e) => parse(Map<String, dynamic>.from(e))).toList(growable: false);
  }
}
