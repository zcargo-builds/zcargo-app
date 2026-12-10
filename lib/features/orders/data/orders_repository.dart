import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/result/result.dart';
import '../model/order.dart';
import '../model/order_rating.dart';
import '../model/quote.dart';
import '../model/trip_event.dart';
import '../model/shipment_box.dart';

abstract class OrdersRepository {
  Future<Result<List<Order>>> list({String? status, int? limit});
  Future<Result<Order>> byId(String id);

  /// إنشاء طلب جديد ثم تسعيره فوراً — يرجع التسعير مع الطلب.
  Future<Result<OrderQuoteResult>> create({
    required String pickupAddress,
    required String dropoffAddress,
    double? weightKg,
    double? volumeM3,
    double? pickupLat,
    double? pickupLng,
    double? dropoffLat,
    double? dropoffLng,
    String? cargoDescription,
    bool requiresCooling = false,
    String? truckTypeId,
    String? clientReference,
    String? recipientName,
    String? recipientPhone,
    DateTime? pickupWindowStart,
    DateTime? pickupWindowEnd,
    String scope = 'domestic',
    String? originCountry,
    String? destinationCountry,
    String? incoterm,
    String? mode,
    String? intlLaneId,
    List<ShipmentBox>? boxes,
  });

  /// إعادة تسعير طلب موجود (بعد تعديل الحمولة مثلاً).
  Future<Result<Quote>> quote(String orderId, {String? mode});

  /// تقييم الطلب بعد التسليم. الافتراضي يرمي استثناءً حتى لا تُجبر البدائل
  /// المستخدمة في الاختبارات على تنفيذه.
  Future<Result<OrderRating?>> rating(String orderId) async =>
      throw UnimplementedError('rating');

  Future<Result<OrderRating>> rate(String orderId, {required int stars, String? comment}) async =>
      throw UnimplementedError('rate');

  /// سجل حالات الرحلة بالترتيب الزمني، لخط تتبّع الحالة في تفاصيل الطلب.
  Future<Result<List<TripEvent>>> tripEvents(String tripId) async =>
      throw UnimplementedError('tripEvents');
}

class ApiOrdersRepository implements OrdersRepository {
  ApiOrdersRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Order>>> list({String? status, int? limit}) async {
    final result = await _api.getJson(Endpoints.orders, query: {
      if (status != null) 'status': status,
      if (limit != null) 'limit': limit,
    });
    return result.fold(
      (json) {
        final raw = json['orders'];
        final list = raw is List ? raw : const <dynamic>[];
        return Success(list
            .whereType<Map>()
            .map((e) => Order.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false));
      },
      (error) => Err<List<Order>>(error),
    );
  }

  @override
  Future<Result<Order>> byId(String id) async {
    final result = await _api.getJson(Endpoints.order(id));
    return result.fold(
      (json) => Success(Order.fromJson(json)),
      (error) => Err<Order>(error),
    );
  }

  @override
  Future<Result<OrderQuoteResult>> create({
    required String pickupAddress,
    required String dropoffAddress,
    double? weightKg,
    double? volumeM3,
    double? pickupLat,
    double? pickupLng,
    double? dropoffLat,
    double? dropoffLng,
    String? cargoDescription,
    bool requiresCooling = false,
    String? truckTypeId,
    String? clientReference,
    String? recipientName,
    String? recipientPhone,
    DateTime? pickupWindowStart,
    DateTime? pickupWindowEnd,
    String scope = 'domestic',
    String? originCountry,
    String? destinationCountry,
    String? incoterm,
    String? mode,
    String? intlLaneId,
    List<ShipmentBox>? boxes,
  }) async {
    final created = await _api.postJson(Endpoints.orders, body: {
      // إحداثيات العنوان المحفوظ بتتبعت لما تكون معروفة. لو مش معروفة بنسيبها
      // للخادم: بيجيبها من عنوان محفوظ بنفس النص، ولو ملقاهاش بيرجع
      // distance_unavailable بدل ما يحسب مسافة صفر من نقطة (0,0) وهمية.
      'pickup': {
        'address': pickupAddress,
        if (pickupLat != null && pickupLng != null) 'lat': pickupLat,
        if (pickupLat != null && pickupLng != null) 'lng': pickupLng,
        // الموعد بيتقدّم بتوقيت الجهاز مع الأوفست، والخادم بيرفض أي وقت فات.
        if (pickupWindowStart != null) 'windowStart': isoWithOffset(pickupWindowStart),
        if (pickupWindowEnd != null) 'windowEnd': isoWithOffset(pickupWindowEnd),
      },
      'dropoff': {
        'address': dropoffAddress,
        if (dropoffLat != null && dropoffLng != null) 'lat': dropoffLat,
        if (dropoffLat != null && dropoffLng != null) 'lng': dropoffLng,
      },
      if (weightKg != null) 'weightKg': weightKg,
      if (volumeM3 != null) 'volumeM3': volumeM3,
      'requiresCooling': requiresCooling,
      if (cargoDescription != null && cargoDescription.isNotEmpty) 'cargoDescription': cargoDescription,
      if (truckTypeId != null) 'truckTypeId': truckTypeId,
      if (clientReference != null && clientReference.isNotEmpty) 'clientReference': clientReference,
      // بيانات المستلم بتتخزن مشفّرة مع الطلب نفسه (مش نداء تاني)،
      // والسواق بيقراها من /pii بسبب مكتوب.
      if (recipientName != null && recipientName.isNotEmpty) 'recipientName': recipientName,
      if (recipientPhone != null && recipientPhone.isNotEmpty) 'recipientPhone': recipientPhone,
      'shipmentScope': scope,
      if (originCountry != null) 'originCountry': originCountry,
      if (destinationCountry != null) 'destinationCountry': destinationCountry,
      if (incoterm != null) 'incoterm': incoterm,
      // سطر الوجهة الدولي: الخادم بيسعّر عليه وقت الإنشاء.
      if (intlLaneId != null) 'intlLaneId': intlLaneId,
      if (boxes != null && boxes.isNotEmpty) 'boxes': boxes.map((b) => b.toJson()).toList(growable: false),
      'source': 'dashboard',
    });
    final orderJson = created.valueOrNull;
    if (orderJson == null) return Err<OrderQuoteResult>(created.errorOrNull!);
    final order = Order.fromJson(orderJson);

    // الخادم بيسعّر الطلب وقت الإنشاء وبيرجّع التسعير معه. استدعاء التسعير
    // تاني كان بيعيد الحساب بمعادلة الوزن ويلغي تسعير سطر الوجهة.
    final embedded = orderJson['quote'];
    if (embedded is Map) {
      return Success(OrderQuoteResult(
        order: order,
        quote: Quote.fromJson(Map<String, dynamic>.from(embedded)),
      ));
    }

    final quoted = await quote(order.id, mode: mode);
    // خادم قديم بيرجع الطلب من غير تسعير: نسأل عنه.
    return Success(OrderQuoteResult(
      order: order,
      quote: quoted.valueOrNull,
      quoteError: quoted.errorOrNull?.code,
    ));
  }

  @override
  Future<Result<OrderRating?>> rating(String orderId) async {
    final result = await _api.getJson(Endpoints.orderRating(orderId));
    return result.fold(
      (json) {
        final raw = json['rating'];
        return Success(raw is Map ? OrderRating.fromJson(Map<String, dynamic>.from(raw)) : null);
      },
      (error) => Err<OrderRating?>(error),
    );
  }

  @override
  Future<Result<OrderRating>> rate(String orderId, {required int stars, String? comment}) async {
    final result = await _api.postJson(
      Endpoints.orderRating(orderId),
      body: {
        'stars': stars,
        if (comment != null && comment.trim().isNotEmpty) 'comment': comment.trim(),
      },
      idempotencyKey: 'rating-$orderId',
    );
    return result.fold(
      (json) => Success(OrderRating.fromJson(json)),
      (error) => Err<OrderRating>(error),
    );
  }

  @override
  Future<Result<List<TripEvent>>> tripEvents(String tripId) async {
    final result = await _api.getJson(Endpoints.tripEvents(tripId));
    return result.fold(
      (json) {
        final raw = json['events'];
        final list = raw is List ? raw : const <dynamic>[];
        return Success(list
            .whereType<Map>()
            .map((e) => TripEvent.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false));
      },
      (error) => Err<List<TripEvent>>(error),
    );
  }

  @override
  Future<Result<Quote>> quote(String orderId, {String? mode}) async {
    final result = await _api.postJson(Endpoints.orderQuote(orderId), body: {
      if (mode != null) 'mode': mode,
    });
    return result.fold(
      (json) => Success(Quote.fromJson(json)),
      (error) => Err<Quote>(error),
    );
  }
}

/// ISO-8601 مع أوفست المنطقة: الخادم بيرفض الوقت من غير Z أو أوفست،
/// و`toIso8601String()` على وقت محلي بيرجّع من غير أوفست.
String isoWithOffset(DateTime d) {
  final local = d.toLocal();
  final off = local.timeZoneOffset;
  String two(int v) => v.toString().padLeft(2, '0');
  final sign = off.isNegative ? '-' : '+';
  final hh = two(off.inHours.abs());
  final mm = two(off.inMinutes.abs() % 60);
  return '${local.year}-${two(local.month)}-${two(local.day)}'
      'T${two(local.hour)}:${two(local.minute)}:${two(local.second)}$sign$hh:$mm';
}
