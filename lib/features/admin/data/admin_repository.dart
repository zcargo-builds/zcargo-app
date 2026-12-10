import 'dart:typed_data';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/api/json_util.dart';
import '../../../core/result/result.dart';
import '../model/admin_account.dart';
import '../model/admin_order.dart';
import '../model/admin_summary.dart';
import '../model/order_pii.dart';
import '../model/company_pricing.dart';
import '../model/cod_collection.dart';
import '../model/document.dart';
import '../model/rbac.dart';
import '../model/support_ticket.dart';
import '../model/fleet.dart';
import '../model/intl_pricing.dart';
import '../model/partner_application.dart';
import '../model/broadcast.dart';
import '../../orders/data/orders_repository.dart' show isoWithOffset;
import 'admin_endpoints.dart';

/// كل قراءات وكتابات مكتب العمليات. لا منطق مالي هنا: كل رقم يأتي من الـAPI.
abstract class AdminRepository {
  Future<Result<AdminSummary>> overview();
  Future<Result<List<DailyPoint>>> daily({int days = 7});
  Future<Result<List<AdminOrder>>> orders({String? status, int limit = 100});
  Future<Result<List<TruckType>>> truckTypes();
  Future<Result<List<FleetTruck>>> fleet();
  Future<Result<List<DriverRow>>> drivers();

  /// السائقون مع شاحناتهم وشركاتهم (للتعيين).
  Future<Result<List<AssignableDriver>>> assignableDrivers();

  /// اقتراح السواق للطلب: الترتيب في الخادم، والقرار النهائي للمشغّل
  /// عن طريق التعيين العادي بعد ما يختار.
  Future<Result<List<DriverSuggestion>>> driverSuggestions(String orderId);

  /// قائمة أسعار النقل الدولي المبرد (بيانات قابلة للتعديل) وقيمة الورقة
  /// لكل عملة وسعر الصرف المسجّل.
  Future<Result<List<IntlTariff>>> intlTariffs();
  Future<Result<void>> setIntlTariffAmount(String id, double amount);
  Future<Result<List<CurrencyNote>>> currencyNotes();
  Future<Result<void>> setCurrencyNote(String code, double noteValue);
  Future<Result<List<CurrencyRate>>> currencyRates();
  Future<Result<void>> setCurrencyRate(
    String code,
    double egpPerUnit, {
    bool? convertToEgp,
    String? source,
    bool override = false,
  });

  /// جلب أسعار البنك المركزي دلوقتي بدل ما نستنى الجلب اليومي.
  Future<Result<CurrencyRateRefresh>> refreshCurrencyRates();

  /// يجهّز رحلة للطلب (لازم قبل التعيين). يرجع رقم الرحلة.
  Future<Result<String>> createTrip(String orderId);
  Future<Result<List<AdminAccount>>> accounts();
  Future<Result<List<CodCollection>>> cod({String? status});
  Future<Result<void>> assignTrip({
    required String tripId,
    required String truckId,
    required String driverId,
  });
  /// معاينة إذاعة: عدد المستلمين قبل ما يتبعت أي شيء.
  Future<Result<BroadcastPreview>> previewBroadcast({
    required String audience,
    required String title,
    required String body,
  });

  /// إرسال إذاعة (صندوق + بوش) بحد أقصى للمستلمين وحد للمعدل على الخادم.
  Future<Result<void>> sendBroadcast({
    required String audience,
    required String title,
    required String body,
  });

  /// سجل الإذاعات السابقة مع عدد المستلمين واللي اتسلّم فعلًا.
  Future<Result<List<AdminBroadcast>>> broadcasts({int limit = 50});

  /// تأجيل شحنة: نافذة جديدة وسبب، والخادم بيحفظ القديم والجديد في التاريخ.
  Future<Result<void>> postponeOrder({
    required String orderId,
    required DateTime windowStart,
    required DateTime windowEnd,
    required String reason,
  });

  Future<Result<void>> overrideTrip({
    required String tripId,
    required String status,
    required String reason,
  });
  Future<Result<void>> setDriverStatus({
    required String driverId,
    required String status,
    required String reason,
  });
  Future<Result<void>> setAccountStatus({
    required String accountId,
    required String status,
    required String reason,
  });
  Future<Result<void>> settleCod(String collectionId);

  /// مستندات السواقين/الشاحنات. [status] يفلتر على حالة الملف في الخادم.
  Future<Result<List<AdminDocument>>> documents({String? status});

  /// قرار مشغّل على مستند: قبول أو رفض مع سبب.
  Future<Result<void>> reviewDocument(String documentId, {required bool accept, String? note});

  /// رابط قراءة موقّت لعرض المستند نفسه.
  Future<Result<String>> documentUrl(String documentId);

  /// كتالوج الأدوار.
  Future<Result<List<RbacRole>>> rbacRoles();

  /// الأشخاص اللي ممكن ياخدوا دوراً.
  Future<Result<List<RbacProfile>>> rbacProfiles();

  /// الأدوار الممنوحة لشخص.
  Future<Result<List<RbacGrant>>> rbacGrants(String profileId);

  /// منح دور لشخص بسبب إداري (الخادم يرفض بلا سبب).
  Future<Result<void>> grantRole({
    required String profileId,
    required String roleCode,
    String? companyId,
    required String reason,
  });

  /// صندوق تذاكر الدعم من كل الشركات (تذاكر العملاء ومشاكل السواقين).
  Future<Result<List<AdminTicket>>> supportTickets();

  /// تغيير حالة تذكرة: مفتوحة، تم الرد، مقفولة.
  Future<Result<AdminTicket>> setTicketStatus(String ticketId, String status);

  /// طلبات الشراكة (السواق) في طابور المراجعة.
  Future<Result<List<PartnerApplication>>> partnerApplications({String status = 'pending'});

  /// الطلب كامل: البيانات + الوثائق المرفوعة.
  Future<Result<PartnerApplicationDetails>> partnerApplicationDetails(String applicationId);

  /// رابط موقّع لعرض وثيقة طلب شراكة (للأدمن).
  Future<Result<String>> partnerDocumentUrl(String fileId);

  /// بايتات وثيقة الشريك لعرضها داخل الصفحة (الويب مايرسمش رابط R2 موقّع بسبب CORS).
  Future<Result<Uint8List>> partnerDocumentBytes(String fileId);

  /// الموافقة على طلب شريك: الحساب يتفعّل ويُنشأ له صف سائق.
  Future<Result<void>> approvePartner(String applicationId);

  /// رفض طلب شريك بسبب مكتوب — الرفض يُحفظ ولا يُحذف.
  Future<Result<void>> rejectPartner(String applicationId, String reason);

  /// الشركات المتاحة لاختيار الأسعار.
  Future<Result<List<PricingCompany>>> pricingCompanies();

  /// أسعار شركة (null = لسه على قيم المنصة).
  Future<Result<CompanyPricing?>> pricingRules(String companyId);

  /// حفظ أسعار شركة، والرد هو الصف المحفوظ من الخادم.
  Future<Result<CompanyPricing>> savePricingRules(String companyId, CompanyPricing rules);

  /// اسم ورقم عميل الطلب — بتُقرأ عند الحاجة فقط وبتتسجل في سجل الوصول.
  Future<Result<OrderPii>> orderPii(String orderId);

  Future<Result<void>> revokeRole({
    required String profileId,
    required String roleCode,
    String? companyId,
    required String reason,
  });
}

class ApiAdminRepository implements AdminRepository {
  @override
  Future<Result<OrderPii>> orderPii(String orderId) async {
    final result = await _api.getJson(
      Endpoints.orderPii(orderId),
      query: {'reason': 'admin_call_customer'},
    );
    return result.fold(
      (json) => Success(OrderPii.fromJson(json)),
      (error) => Err<OrderPii>(error),
    );
  }

  ApiAdminRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<AdminSummary>> overview() async {
    final result = await _api.getJson(AdminEndpoints.financeOverview);
    return result.fold(
      (json) => Success(AdminSummary.fromJson(json)),
      (error) => Err<AdminSummary>(error),
    );
  }

  @override
  Future<Result<List<DailyPoint>>> daily({int days = 7}) async {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day).subtract(Duration(days: days - 1));
    final to = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final result = await _api.getJson(AdminEndpoints.analyticsDaily, query: {
      'from': from.toUtc().toIso8601String(),
      'to': to.toUtc().toIso8601String(),
    });
    return result.fold(
      (json) => Success(asList(json, ['days'])
          .map(DailyPoint.fromJson)
          .whereType<DailyPoint>()
          .toList(growable: false)),
      (error) => Err<List<DailyPoint>>(error),
    );
  }

  @override
  Future<Result<List<AdminOrder>>> orders({String? status, int limit = 100}) async {
    final result = await _api.getJson(AdminEndpoints.adminOrders, query: {'limit': limit});
    return result.fold(
      (json) {
        final rows = asList(json, ['orders']).map(AdminOrder.fromJson);
        final filtered = status == null || status == 'all'
            ? rows
            : rows.where((o) => o.status == status);
        return Success(filtered.toList(growable: false));
      },
      (error) => Err<List<AdminOrder>>(error),
    );
  }

  @override
  Future<Result<List<TruckType>>> truckTypes() async {
    final result = await _api.getJson(AdminEndpoints.truckTypes);
    if (!result.isSuccess) return Err<List<TruckType>>(result.errorOrNull!);
    var types = asList(result.valueOrNull!, ['truckTypes', 'truck_types'])
        .map(TruckType.fromJson)
        .toList(growable: false);

    // قواعد التسعير تُدمج في نفس الفئة حتى يحمل الكتالوج السعر لا السعة فقط.
    final rules = await _api.getJson(AdminEndpoints.pricingRules);
    final ruleJson = rules.valueOrNull;
    if (ruleJson != null) {
      final byCode = <String, Map<String, dynamic>>{};
      for (final row in asList(ruleJson, ['rules'])) {
        final code = asString(row, ['truck_type_code', 'truckTypeCode', 'code']);
        if (code != null) byCode[code] = row;
      }
      types = types
          .map((type) => byCode.containsKey(type.code) ? type.withPricing(byCode[type.code]!) : type)
          .toList(growable: false);
    }
    return Success(types);
  }

  @override
  Future<Result<List<FleetTruck>>> fleet() async {
    final result = await _api.getJson(AdminEndpoints.analyticsFleet);
    return result.fold(
      (json) => Success(asList(json, ['trucks'])
          .map(FleetTruck.fromJson)
          .toList(growable: false)),
      (error) => Err<List<FleetTruck>>(error),
    );
  }

  @override
  Future<Result<List<DriverRow>>> drivers() async {
    final result = await _api.getJson(AdminEndpoints.analyticsDrivers);
    final json = result.valueOrNull;
    if (json == null) return Err<List<DriverRow>>(result.errorOrNull!);
    final rows =
        asList(json, ['drivers']).map(DriverRow.fromJson).toList(growable: false);
    // حالة السائق (نشط/موقوف) ليست في التحليلات، فتقرأ من قائمة الأسطول إن أمكن.
    final statuses = await _driverStatuses();
    if (statuses.isEmpty) return Success(rows);
    return Success(
      rows.map((d) => d.withStatus(statuses[d.id] ?? d.status)).toList(growable: false),
    );
  }

  @override
  Future<Result<List<AssignableDriver>>> assignableDrivers() async {
    final d = await _api.getJson(AdminEndpoints.fleetDrivers);
    final dj = d.valueOrNull;
    if (dj == null) return Err<List<AssignableDriver>>(d.errorOrNull!);
    final t = await _api.getJson(AdminEndpoints.fleetTrucks);
    final trucks = <String, Map<String, dynamic>>{};
    for (final row in asList(t.valueOrNull ?? const <String, dynamic>{}, ['trucks'])) {
      final id = asString(row, ['id']);
      if (id != null) trucks[id] = row;
    }
    final out = <AssignableDriver>[];
    for (final row in asList(dj, ['drivers'])) {
      final id = asString(row, ['id']);
      if (id == null) continue;
      final truckId = asString(row, ['current_truck_id']);
      final truck = truckId == null ? null : trucks[truckId];
      out.add(AssignableDriver(
        id: id,
        name: asString(row, ['full_name', 'name']) ?? '—',
        status: asString(row, ['status']) ?? 'pending',
        companyId: asString(row, ['company_id']),
        companyName: asString(row, ['company_name']),
        truckId: truck == null ? null : truckId,
        truckPlate: truck == null ? null : asString(truck, ['plate_no']),
        truckStatus: truck == null ? null : asString(truck, ['status']),
        truckTypeName: truck == null ? null : asString(truck, ['truck_type_name_ar']),
      ));
    }
    return Success(out);
  }

  @override
  Future<Result<String>> createTrip(String orderId) async {
    final r = await _api.postJson('/v1/orders/$orderId/trips', body: const <String, dynamic>{});
    return r.fold(
      (json) {
        final id = asString(json, ['id']);
        return id == null
            ? Err<String>(const ApiException(code: 'trip_missing', message: 'تعذّر تجهيز الرحلة'))
            : Success(id);
      },
      (e) => Err<String>(e),
    );
  }

  @override
  Future<Result<List<DriverSuggestion>>> driverSuggestions(String orderId) async {
    final result = await _api.getJson(AdminEndpoints.driverSuggestions(orderId));
    return result.fold(
      (json) => Success(asList(json, ['candidates']).map(DriverSuggestion.fromJson).toList()),
      (error) => Err<List<DriverSuggestion>>(error),
    );
  }

  @override
  Future<Result<List<IntlTariff>>> intlTariffs() async {
    final result = await _api.getJson(AdminEndpoints.intlTariffs);
    return result.fold(
      (json) => Success(asList(json, ['tariffs']).map(IntlTariff.fromJson).toList()),
      (error) => Err<List<IntlTariff>>(error),
    );
  }

  @override
  Future<Result<void>> setIntlTariffAmount(String id, double amount) async {
    final result = await _api.patchJson(AdminEndpoints.intlTariff(id), body: {'amount': amount});
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<List<CurrencyNote>>> currencyNotes() async {
    final result = await _api.getJson(AdminEndpoints.currencyNotes);
    return result.fold(
      (json) => Success(asList(json, ['notes']).map(CurrencyNote.fromJson).toList()),
      (error) => Err<List<CurrencyNote>>(error),
    );
  }

  @override
  Future<Result<void>> setCurrencyNote(String code, double noteValue) async {
    final result = await _api.putJson(AdminEndpoints.currencyNote(code), body: {'noteValue': noteValue});
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<List<CurrencyRate>>> currencyRates() async {
    final result = await _api.getJson(AdminEndpoints.currencyRates);
    return result.fold(
      (json) => Success(asList(json, ['rates']).map(CurrencyRate.fromJson).toList()),
      (error) => Err<List<CurrencyRate>>(error),
    );
  }

  @override
  Future<Result<void>> setCurrencyRate(
    String code,
    double egpPerUnit, {
    bool? convertToEgp,
    String? source,
    bool override = false,
  }) async {
    final result = await _api.putJson(
      AdminEndpoints.currencyRate(code),
      body: {
        'egpPerUnit': egpPerUnit,
        if (convertToEgp != null) 'convertToEgp': convertToEgp,
        if (source != null) 'source': source,
        if (override) 'override': true,
      },
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<CurrencyRateRefresh>> refreshCurrencyRates() async {
    final result = await _api.postJson(AdminEndpoints.currencyRatesRefresh);
    return result.fold(
      (json) => Success(CurrencyRateRefresh.fromJson(json)),
      (error) => Err<CurrencyRateRefresh>(error),
    );
  }

  Future<Map<String, String>> _driverStatuses() async {    final result = await _api.getJson(AdminEndpoints.fleetDrivers);
    final json = result.valueOrNull;
    if (json == null) return const <String, String>{};
    final map = <String, String>{};
    for (final row in asList(json, ['drivers'])) {
      final id = asString(row, ['id', 'driver_id', 'profile_id']);
      final status = asString(row, ['status']);
      if (id != null && status != null) map[id] = status;
    }
    return map;
  }

  @override
  Future<Result<List<AdminAccount>>> accounts() async {
    final result = await _api.getJson(AdminEndpoints.receivables);
    return result.fold(
      (json) => Success(asList(json, ['rows', 'receivables', 'accounts'])
          .map(AdminAccount.fromJson)
          .toList(growable: false)),
      (error) => Err<List<AdminAccount>>(error),
    );
  }

  @override
  Future<Result<List<CodCollection>>> cod({String? status}) async {
    final result = await _api.getJson(AdminEndpoints.cod, query: {
      'limit': 100,
      if (status != null && status != 'all') 'status': status,
    });
    return result.fold(
      (json) => Success(asList(json, ['collections', 'cod'])
          .map(CodCollection.fromJson)
          .toList(growable: false)),
      (error) => Err<List<CodCollection>>(error),
    );
  }

  @override
  Future<Result<void>> assignTrip({    required String tripId,
    required String truckId,
    required String driverId,
  }) async {
    final result = await _api.postJson(
      AdminEndpoints.tripAssign(tripId),
      body: {'truckId': truckId, 'driverId': driverId},
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<BroadcastPreview>> previewBroadcast({
    required String audience,
    required String title,
    required String body,
  }) async {
    final result = await _api.postJson(
      AdminEndpoints.broadcastPreview,
      body: {'audience': audience, 'title': title, 'body': body},
    );
    return result.fold(
      (json) => Success(BroadcastPreview.fromJson(json)),
      (error) => Err<BroadcastPreview>(error),
    );
  }

  @override
  Future<Result<void>> sendBroadcast({
    required String audience,
    required String title,
    required String body,
  }) async {
    final result = await _api.postJson(
      AdminEndpoints.broadcasts,
      body: {'audience': audience, 'title': title, 'body': body},
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<List<AdminBroadcast>>> broadcasts({int limit = 50}) async {
    final result = await _api.getJson(AdminEndpoints.broadcasts, query: {'limit': limit});
    return result.fold(
      (json) => Success(asList(json, ['broadcasts']).map(AdminBroadcast.fromJson).toList(growable: false)),
      (error) => Err<List<AdminBroadcast>>(error),
    );
  }

  @override
  Future<Result<void>> postponeOrder({
    required String orderId,
    required DateTime windowStart,
    required DateTime windowEnd,
    required String reason,
  }) async {
    final result = await _api.postJson(
      AdminEndpoints.postponeOrder(orderId),
      body: {
        'windowStart': isoWithOffset(windowStart),
        'windowEnd': isoWithOffset(windowEnd),
        'reason': reason,
      },
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<void>> overrideTrip({
    required String tripId,
    required String status,
    required String reason,
  }) async {
    final result = await _api.postJson(
      AdminEndpoints.tripOverride(tripId),
      body: {'status': status, 'reason': reason},
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<void>> setDriverStatus({
    required String driverId,
    required String status,
    required String reason,
  }) async {
    final result = await _api.postJson(
      AdminEndpoints.driverStatus(driverId),
      body: {'status': status, 'reason': reason},
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<void>> setAccountStatus({
    required String accountId,
    required String status,
    required String reason,
  }) async {
    final result = await _api.postJson(
      AdminEndpoints.accountStatus(accountId),
      body: {'status': status, 'reason': reason},
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }

  @override
  Future<Result<List<AdminDocument>>> documents({String? status}) async {
    final result = await _api.getJson(AdminEndpoints.documents, query: {
      if (status != null) 'status': status,
    });
    return result.fold(
      (json) => Success(asList(json, ['files']).map(AdminDocument.fromJson).toList(growable: false)),
      (error) => Err<List<AdminDocument>>(error),
    );
  }

  @override
  Future<Result<void>> reviewDocument(String documentId, {required bool accept, String? note}) async {
    final result = await _api.postJson(
      AdminEndpoints.documentReview(documentId),
      body: {
        'decision': accept ? 'accepted' : 'rejected',
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
    return switch (result) {
      Success() => const Success(null),
      Err(error: final e) => Err<void>(e),
    };
  }

  @override
  Future<Result<List<AdminTicket>>> supportTickets() async {
    final result = await _api.getJson(AdminEndpoints.supportTickets);
    return result.fold(
      (json) => Success(asList(json, ['tickets']).map(AdminTicket.fromJson).toList(growable: false)),
      (error) => Err<List<AdminTicket>>(error),
    );
  }

  @override
  Future<Result<List<PartnerApplication>>> partnerApplications({String status = 'pending'}) async {
    final result = await _api.getJson('${AdminEndpoints.partnerApplications}?status=$status');
    return result.fold(
      (json) => Success(asList(json, ['applications']).map(PartnerApplication.fromJson).toList(growable: false)),
      (error) => Err<List<PartnerApplication>>(error),
    );
  }

  @override
  Future<Result<PartnerApplicationDetails>> partnerApplicationDetails(String applicationId) async {
    final result = await _api.getJson('${AdminEndpoints.partnerApplications}/$applicationId');
    return result.fold(
      (json) => Success(PartnerApplicationDetails.fromJson(json)),
      (error) => Err<PartnerApplicationDetails>(error),
    );
  }

  @override
  @override
  Future<Result<Uint8List>> partnerDocumentBytes(String fileId) =>
      _api.getBytes('/v1/uploads/$fileId/content');

  @override
  Future<Result<String>> partnerDocumentUrl(String fileId) async {
    final result = await _api.getJson('/v1/uploads/$fileId/url');
    return result.fold(
      (json) => Success('${json['url']}'),
      (error) => Err<String>(error),
    );
  }

  @override
  Future<Result<void>> approvePartner(String applicationId) async {
    final result = await _api.postJson(AdminEndpoints.partnerApprove(applicationId), body: const <String, dynamic>{});
    return result.fold((_) => const Success(null), (error) => Err<void>(error));
  }

  @override
  Future<Result<void>> rejectPartner(String applicationId, String reason) async {
    final result = await _api.postJson(AdminEndpoints.partnerReject(applicationId), body: <String, dynamic>{'reason': reason});
    return result.fold((_) => const Success(null), (error) => Err<void>(error));
  }

  @override
  Future<Result<List<PricingCompany>>> pricingCompanies() async {
    final result = await _api.getJson(AdminEndpoints.pricingCompanies);
    return result.fold(
      (json) => Success(asList(json, ['companies']).map(PricingCompany.fromJson).toList(growable: false)),
      (error) => Err<List<PricingCompany>>(error),
    );
  }

  @override
  Future<Result<CompanyPricing?>> pricingRules(String companyId) async {
    final result = await _api.getJson(AdminEndpoints.pricingRulesFor(companyId));
    return result.fold(
      (json) {
        final rules = json['rules'];
        if (rules is! Map) return const Success<CompanyPricing?>(null);
        return Success<CompanyPricing?>(CompanyPricing.fromJson(Map<String, dynamic>.from(rules)));
      },
      (error) => Err<CompanyPricing?>(error),
    );
  }

  @override
  Future<Result<CompanyPricing>> savePricingRules(String companyId, CompanyPricing rules) async {
    final result = await _api.putJson(
      AdminEndpoints.pricingRulesFor(companyId),
      body: rules.toJson(),
    );
    return result.fold(
      (json) {
        final saved = json['rules'];
        if (saved is! Map) {
          return Err<CompanyPricing>(ApiException(code: 'rules_missing', message: 'الخادم لم يرجع الأسعار المحفوظة'));
        }
        return Success(CompanyPricing.fromJson(Map<String, dynamic>.from(saved)));
      },
      (error) => Err<CompanyPricing>(error),
    );
  }

  @override
  Future<Result<AdminTicket>> setTicketStatus(String ticketId, String status) async {
    final result = await _api.postJson(
      AdminEndpoints.supportTicketStatus(ticketId),
      body: {'status': status},
    );
    return result.fold(
      (json) => Success(AdminTicket.fromJson(json)),
      (error) => Err<AdminTicket>(error),
    );
  }

  @override
  Future<Result<String>> documentUrl(String documentId) async {
    final result = await _api.getJson(AdminEndpoints.documentUrl(documentId));
    return switch (result) {
      Success(value: final v) => Success('${v['url'] ?? ''}'),
      Err(error: final e) => Err<String>(e),
    };
  }

  @override
  Future<Result<List<RbacRole>>> rbacRoles() async {
    final result = await _api.getJson(AdminEndpoints.rbacRoles);
    return result.fold(
      (json) => Success(asList(json, ['roles']).map(RbacRole.fromJson).toList(growable: false)),
      (error) => Err<List<RbacRole>>(error),
    );
  }

  @override
  Future<Result<List<RbacProfile>>> rbacProfiles() async {
    final result = await _api.getJson(AdminEndpoints.rbacProfiles);
    return result.fold(
      (json) => Success(asList(json, ['profiles']).map(RbacProfile.fromJson).toList(growable: false)),
      (error) => Err<List<RbacProfile>>(error),
    );
  }

  @override
  Future<Result<List<RbacGrant>>> rbacGrants(String profileId) async {
    final result = await _api.getJson(AdminEndpoints.rbacGrantsOf(profileId));
    return result.fold(
      (json) => Success(asList(json, ['grants']).map(RbacGrant.fromJson).toList(growable: false)),
      (error) => Err<List<RbacGrant>>(error),
    );
  }

  @override
  Future<Result<void>> grantRole({
    required String profileId,
    required String roleCode,
    String? companyId,
    required String reason,
  }) async {
    final result = await _api.postJson(AdminEndpoints.rbacGrants, body: {
      'profileId': profileId,
      'roleCode': roleCode,
      if (companyId != null) 'companyId': companyId,
      'reason': reason,
    });
    return switch (result) {
      Success() => const Success(null),
      Err(error: final e) => Err<void>(e),
    };
  }

  @override
  Future<Result<void>> revokeRole({
    required String profileId,
    required String roleCode,
    String? companyId,
    required String reason,
  }) async {
    final result = await _api.postJson(AdminEndpoints.rbacRevoke, body: {
      'profileId': profileId,
      'roleCode': roleCode,
      if (companyId != null) 'companyId': companyId,
      'reason': reason,
    });
    return switch (result) {
      Success() => const Success(null),
      Err(error: final e) => Err<void>(e),
    };
  }

  @override
  Future<Result<void>> settleCod(String collectionId) async {
    final result = await _api.postJson(
      AdminEndpoints.codSettle(collectionId),
      body: const <String, dynamic>{},
      idempotencyKey: 'cod-settle-$collectionId',
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }
}
