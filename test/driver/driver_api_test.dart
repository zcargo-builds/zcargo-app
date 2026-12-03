import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_client.dart';
import 'package:zcargo_app/features/driver/data/driver_cod_repository.dart';
import 'package:zcargo_app/features/driver/data/driver_repository.dart';
import 'package:zcargo_app/features/driver/model/driver_trip.dart';

class _Capture implements HttpClientAdapter {
  _Capture(this.responder);
  final Map<String, dynamic> Function(RequestOptions) responder;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString(jsonEncode(responder(options)), 200,
        headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _client(_Capture adapter) =>
    ApiClient(baseUrl: 'http://x', tokenProvider: () async => 't', dio: Dio()..httpClientAdapter = adapter);

void main() {
  test('transition posts {to, note} as the backend schema requires', () async {
    final a = _Capture((_) => {'id': 't1'});
    final repo = ApiDriverRepository(_client(a));
    final r = await repo.transitionTo('t1', 'delivered', note: '  تسليم لـ أحمد  ');
    expect(r.isSuccess, isTrue);
    expect(a.requests.single.path, '/v1/trips/t1/transition');
    expect(a.requests.single.data, {'to': 'delivered', 'note': 'تسليم لـ أحمد'});
  });

  test('actions parses the plain status list the backend returns', () async {
    final a = _Capture((_) => {'actions': ['at_pickup', 'failed']});
    final r = await ApiDriverRepository(_client(a)).actions('t1');
    expect(r.valueOrNull!.map((e) => e.target), ['at_pickup', 'failed']);
  });

  test('trips sends an empty activeOnly to get history (z.coerce.boolean quirk)', () async {
    final a = _Capture((_) => {
          'trips': [
            {'id': 'a', 'status': 'driver_en_route', 'order_id': 'o', 'started_at': null}
          ]
        });
    final r = await ApiDriverRepository(_client(a)).trips();
    expect(a.requests.single.queryParameters['activeOnly'], '');
    expect(r.valueOrNull!.single.status, 'driver_en_route');
    expect(r.valueOrNull!.single.isActive, isTrue);
  });

  test('trip status groups', () {
    expect(const DriverTrip(id: 'x', status: 'failed').isException, isTrue);
    expect(const DriverTrip(id: 'x', status: 'completed').isDone, isTrue);
    expect(const DriverTrip(id: 'x', status: 'at_pickup').isActive, isTrue);
  });

  test('cod collect looks the collection up by trip then posts collected + idempotencyKey', () async {
    final a = _Capture((o) => o.method == 'GET'
        ? {
            'collections': [
              {'id': 'cod-1'}
            ]
          }
        : {'id': 'cod-1'});
    final r = await ApiDriverCodRepository(_client(a)).collect(tripId: 't1', collected: 950);
    expect(r.isSuccess, isTrue);
    expect(a.requests[0].queryParameters['tripId'], 't1');
    expect(a.requests[1].path, '/v1/cod/cod-1/collect');
    final body = a.requests[1].data as Map;
    expect(body['collected'], 950);
    expect((body['idempotencyKey'] as String).length >= 8, isTrue);
  });
}
