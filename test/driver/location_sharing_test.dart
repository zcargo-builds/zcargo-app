import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_client.dart';
import 'package:zcargo_app/core/location/location_source.dart';
import 'package:zcargo_app/features/driver/cubit/location_sharing_cubit.dart';

class _Capture implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString(jsonEncode({'ok': true}), 200,
        headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

class _FakeSource implements LocationSource {
  _FakeSource(this.permission);
  LocationPermissionState permission;
  final fixes = <LocationFix>[
    LocationFix(lat: 31.2, lng: 29.9, speedMps: 12.5, heading: 90, accuracy: 5, recordedAt: DateTime.utc(2026, 12, 3, 21)),
  ];

  @override
  Future<LocationPermissionState> ensurePermission() async => permission;

  @override
  Future<LocationFix?> current() async => fixes.first;

  @override
  Future<void> openSettings() async {}

  final controller = StreamController<LocationFix>.broadcast();

  @override
  Stream<LocationFix> positions() => controller.stream;
}

ApiClient _client(_Capture adapter) =>
    ApiClient(baseUrl: 'http://x', tokenProvider: () async => 't', dio: Dio()..httpClientAdapter = adapter);

void main() {
  test('granted permission posts the position to the trip positions endpoint', () async {
    final a = _Capture();
    final cubit = LocationSharingCubit(api: _client(a), source: _FakeSource(LocationPermissionState.granted));
    await cubit.start('t1');
    expect(cubit.state.status, LocationSharingStatus.running);
    expect(cubit.state.sentCount, 1);
    expect(a.requests.single.path, '/v1/trips/t1/positions');
    final body = a.requests.single.data as Map<String, dynamic>;
    expect(body['lat'], 31.2);
    expect(body['lng'], 29.9);
    expect(body['speedMps'], 12.5);
    expect(body['heading'], 90);
    expect(body['recordedAt'], '2026-12-03T21:00:00.000Z');
    await cubit.close();
  });

  test('background mode sends every position the system stream pushes', () async {
    final a = _Capture();
    final source = _FakeSource(LocationPermissionState.granted);
    final cubit = LocationSharingCubit(api: _client(a), source: source);
    await cubit.startInBackground('t1');
    expect(cubit.state.sentCount, 1); // أول قراءة فورية

    source.controller.add(LocationFix(lat: 30.5, lng: 31.1, recordedAt: DateTime.utc(2026, 12, 3, 21, 5)));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(a.requests.length, 2);
    expect((a.requests.last.data as Map<String, dynamic>)['lat'], 30.5);
    expect(cubit.state.sentCount, 2);

    cubit.stop();
    await source.controller.close();
    await cubit.close();
  });

  test('denied permission emits denied and posts nothing', () async {
    final a = _Capture();
    final cubit = LocationSharingCubit(api: _client(a), source: _FakeSource(LocationPermissionState.denied));
    await cubit.start('t1');
    expect(cubit.state.status, LocationSharingStatus.denied);
    expect(a.requests, isEmpty);
    await cubit.close();
  });

  test('permanently denied emits its own state so the UI can open settings', () async {
    final a = _Capture();
    final cubit = LocationSharingCubit(api: _client(a), source: _FakeSource(LocationPermissionState.deniedForever));
    await cubit.start('t1');
    expect(cubit.state.status, LocationSharingStatus.deniedForever);
    expect(a.requests, isEmpty);
    await cubit.close();
  });

  test('stop cancels the stream and returns to off', () async {
    final a = _Capture();
    final cubit = LocationSharingCubit(api: _client(a), source: _FakeSource(LocationPermissionState.granted));
    await cubit.start('t1');
    cubit.stop();
    expect(cubit.state.status, LocationSharingStatus.off);
    await cubit.close();
  });

  test('invalid sensor values are dropped from the payload', () async {
    final fix = LocationFix(
      lat: 1, lng: 2, speedMps: -1, heading: 400, accuracy: -3, recordedAt: DateTime.utc(2026),
    );
    final json = fix.toJson();
    expect(json.containsKey('speedMps'), isFalse);
    expect(json.containsKey('heading'), isFalse);
    expect(json.containsKey('accuracy'), isFalse);
  });
}
