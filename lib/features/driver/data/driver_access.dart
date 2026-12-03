import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/api/json_util.dart';
import '../../../core/result/result.dart';

/// الدور كما يؤكده الخادم (من GET /v1/me/permissions على توكين تحقّق منه الباكند)،
/// وليس كما يقرؤه التطبيق محلياً من التوكين.
class DriverAccess {
  const DriverAccess({required this.role});

  final String role;

  bool get isDriver => role == 'driver';
}

abstract class DriverAccessChecker {
  Future<Result<DriverAccess>> check();
}

class ApiDriverAccessChecker implements DriverAccessChecker {
  ApiDriverAccessChecker(this._api);

  final ApiClient _api;

  @override
  Future<Result<DriverAccess>> check() async {
    final result = await _api.getJson(Endpoints.mePermissions);
    return result.fold(
      (json) => Success(DriverAccess(role: asString(json, ['role']) ?? '')),
      (error) => Err<DriverAccess>(error),
    );
  }
}
