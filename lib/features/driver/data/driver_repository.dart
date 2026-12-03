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

class ApiDriverRepository implements DriverRepository {
  ApiDriverRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<DriverTrip>>> trips({bool activeOnly = false}) async {
    final result = await _api.getJson(Endpoints.driverTrips, query: {
      if (activeOnly) 'activeOnly': true,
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
      (json) => Success(asList(json, ['actions'])
          .map(TripAction.fromJson)
          .toList(growable: false)),
      (error) => Err<List<TripAction>>(error),
    );
  }

  @override
  Future<Result<void>> transition(String tripId, String action, {double? lat, double? lng}) async {
    final result = await _api.postJson(
      Endpoints.tripTransition(tripId),
      body: {
        'action': action,
        if (lat != null && lng != null) 'position': {'lat': lat, 'lng': lng},
      },
      idempotencyKey: 'trip-$tripId-$action-${DateTime.now().millisecondsSinceEpoch}',
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }
}
