import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/result/result.dart';
import '../model/trip_tracking.dart';

abstract class TrackingRepository {
  Future<Result<TripTracking>> tracking(String tripId);
  Future<Result<List<TripPosition>>> positions(String tripId, {int limit = 200});
  Future<Result<TripRoute>> route(String tripId);
}

class ApiTrackingRepository implements TrackingRepository {
  ApiTrackingRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<TripTracking>> tracking(String tripId) async {
    final result = await _api.getJson(Endpoints.tripTracking(tripId));
    return result.fold(
      (json) => Success(TripTracking.fromJson(json)),
      (error) => Err<TripTracking>(error),
    );
  }

  @override
  Future<Result<TripRoute>> route(String tripId) async {
    final result = await _api.getJson(Endpoints.tripRoute(tripId));
    return result.fold(
      (json) => Success(TripRoute.fromJson(json)),
      (error) => Err<TripRoute>(error),
    );
  }

  @override
  Future<Result<List<TripPosition>>> positions(String tripId, {int limit = 200}) async {
    final result = await _api.getJson(
      Endpoints.tripPositions(tripId),
      query: {'limit': limit},
    );
    return result.fold(
      (json) {
        final raw = json['positions'];
        final list = raw is List ? raw : const <dynamic>[];
        return Success(list
            .whereType<Map>()
            .map((e) => TripPosition.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false));
      },
      (error) => Err<List<TripPosition>>(error),
    );
  }
}
