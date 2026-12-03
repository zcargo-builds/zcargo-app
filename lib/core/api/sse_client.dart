import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/env.dart';

class SseEvent {
  const SseEvent(this.event, this.data);

  final String event;
  final Map<String, dynamic> data;
}

/// عميل SSE خفيف فوق Dio: يفتح البث ويحلّل أسطر event:/data:.
/// الرابط موقّع أو محمي بالتوكين على حسب [token].
class SseClient {
  SseClient({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  /// يبث الأحداث حتى يقطع السيرفر (event: done) أو يُلغى الاشتراك.
  Stream<SseEvent> open(String path, {String? token}) {
    late StreamController<SseEvent> controller;
    CancelToken? cancel;

    controller = StreamController<SseEvent>(
      onListen: () async {
        cancel = CancelToken();
        try {
          final res = await _dio.get<ResponseBody>(
            '${Env.apiBaseUrl}$path',
            options: Options(
              responseType: ResponseType.stream,
              headers: {
                'accept': 'text/event-stream',
                if (token != null) 'authorization': 'Bearer $token',
              },
              receiveTimeout: Duration.zero,
            ),
            cancelToken: cancel,
          );
          final stream = res.data!.stream;
          var eventName = 'message';
          final dataLines = <String>[];
          await for (final chunk in stream) {
            for (final line in const Utf8Decoder().convert(chunk).split('\n')) {
              if (line.startsWith(':')) continue; // heartbeat
              if (line.startsWith('event:')) {
                eventName = line.substring(6).trim();
              } else if (line.startsWith('data:')) {
                dataLines.add(line.substring(5).trim());
              } else if (line.trim().isEmpty && dataLines.isNotEmpty) {
                final raw = dataLines.join('\n');
                dataLines.clear();
                final parsed = jsonDecode(raw);
                if (parsed is Map<String, dynamic>) {
                  final ev = SseEvent(eventName, parsed);
                  eventName = 'message';
                  controller.add(ev);
                  if (ev.event == 'done') {
                    await controller.close();
                    return;
                  }
                }
              }
            }
          }
          await controller.close();
        } catch (e) {
          final cancelled = e is DioException && e.type == DioExceptionType.cancel;
          if (!cancelled) controller.addError(e);
          await controller.close();
        }
      },
      onCancel: () => cancel?.cancel(),
    );
    return controller.stream;
  }
}
