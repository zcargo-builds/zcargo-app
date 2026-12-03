import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/api/json_util.dart';
import '../../../core/result/result.dart';
import '../model/driver_trip.dart';

abstract class DriverRepository {
  Future<Result<List<DriverTrip>>> trips({bool activeOnly = false});
  Future<Result<List<TripAction>>> actions(String tripId);
  Future<Result<void>> transition(String tripId, String action, {double? lat, double? lng});
}

/// تنفيذ اختياري يضيف ملاحظة (إثبات التسليم أو سبب التعذّر) إلى الانتقال.
/// منفصل عن [DriverRepository] حتى لا يتغير العقد الذي ينفّذه غيرنا.
abstract interface class NotedDriverRepository {
  Future<Result<void>> transitionTo(String tripId, String to, {String? note});
}

class ApiDriverRepository implements DriverRepository, NotedDriverRepository {
  ApiDriverRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<DriverTrip>>> trips({bool activeOnly = false}) async {
    // الباكند يقرأ activeOnly بـ z.coerce.boolean: النص "false" يصير true،
    // لذلك نرسل قيمة فارغة لطلب كل الرحلات (Boolean('') == false).
    final result = await _api.getJson(Endpoints.driverTrips, query: {
      'activeOnly': activeOnly ? 'true' : '',
    });
    return result.fold(
      (json) => Success(asList(json, ['trips'])
          .map(DriverTrip.fromJson)
          .toList(growable: false)),
      (error) => Err<List<DriverTrip>>(error),
    );
  }

  @override
  Future<Result<List<TripAction>>> actions(String tripId) async {
    final result = await _api.getJson(Endpoints.tripActions(tripId));
    return result.fold(
      (json) {
        final raw = json['actions'];
        if (raw is! List) return const Success<List<TripAction>>(<TripAction>[]);
        // الباكند يرجع قائمة نصوص (حالات هدف)، ونقبل كائنات أيضاً.
        return Success(raw
            .map((e) => e is String
                ? TripAction.fromStatus(e)
                : e is Map
                    ? TripAction.fromJson(Map<String, dynamic>.from(e))
                    : null)
            .whereType<TripAction>()
            .toList(growable: false));
      },
      (error) => Err<List<TripAction>>(error),
    );
  }

  @override
  Future<Result<void>> transition(String tripId, String action, {double? lat, double? lng}) =>
      transitionTo(tripId, action);

  @override
  Future<Result<void>> transitionTo(String tripId, String to, {String? note}) async {
    final result = await _api.postJson(
      Endpoints.tripTransition(tripId),
      // الباكند: z.object({ to: enum(TRIP_STATUSES), note?: string(max 500) })
      body: {
        'to': to,
        if (note != null && note.trim().isNotEmpty)
          'note': note.trim().length > 500 ? note.trim().substring(0, 500) : note.trim(),
      },
      idempotencyKey: 'trip-$tripId-$to',
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }
}
