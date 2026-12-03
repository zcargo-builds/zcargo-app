import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/offline/offline_queue.dart';
import '../../../core/result/result.dart';

/// يربط طابور الأوفلاين بنداءات السواق الحقيقية.
/// كل إجراء بيتسجل بمفتاح idempotency، فالخادم ماينفذوش مرتين لو الشبكة قطعت
/// في نص الإرسال ورجعنا بعتناه تاني.
/// يرفع إثباتاً محفوظاً على الجهاز ويرجع معرّف الملف بعد التأكيد.
typedef AttachmentUploader = Future<Result<String>> Function(QueuedAttachment attachment);

class DriverActionSync {
  DriverActionSync(this._api, this._queue, {AttachmentUploader? uploader}) : _uploader = uploader;

  final ApiClient _api;
  final OfflineQueue _queue;
  final AttachmentUploader? _uploader;

  /// يسجّل انتقال رحلة (loaded / in_transit / delivered ...) في الطابور.
  /// المفتاح مطابق للمفتاح اللي بيستخدمه [ApiDriverRepository] عشان إعادة
  /// الإرسال من الطابور ما تنفّذش نفس الانتقال مرتين.
  Future<QueuedAction> enqueueTransition(
    String tripId,
    String to, {
    String? note,
    QueuedAttachment? proof,
  }) =>
      _queue.add(
        method: 'POST',
        path: Endpoints.tripTransition(tripId),
        body: {
          'to': to,
          if (note != null && note.trim().isNotEmpty)
            'note': note.trim().length > 500 ? note.trim().substring(0, 500) : note.trim(),
        },
        idempotencyKey: 'trip-$tripId-$to',
        attachment: proof,
      );

  /// يفرّغ الطابور. يرجع تقريراً بعدد ما تم وعدد المتبقي.
  Future<FlushReport> flush() => _queue.flush(_send);

  Future<FlushOutcome> _send(QueuedAction action) async {
    final proof = action.attachment;
    if (proof != null && !proof.confirmed) {
      final uploader = _uploader;
      // مفيش رافع متسجل: نسيب الإجراء في الطابور بدل ما نضيّع الإثبات.
      if (uploader == null) return FlushOutcome.retryLater;
      final uploaded = await uploader(proof);
      final error = uploaded.errorOrNull;
      if (error != null) return outcomeForApiError(error);
      // نسجّل إن الرفع تم فوراً، فإعادة المحاولة ما ترفعش الصورة تاني.
      await _queue.replace(action.withAttachment(proof.copyWith(uploadId: uploaded.valueOrNull, confirmed: true)));
    }
    final result = await _api.postJson(
      action.path,
      body: action.body,
      idempotencyKey: action.idempotencyKey,
    );
    final error = result.errorOrNull;
    if (error == null) return FlushOutcome.sent;
    return outcomeForApiError(error);
  }
}

/// 409 = الخادم شاف نفس المفتاح قبل كده، فالإجراء متطبق بالفعل → يُزال.
/// 4xx تانية = الإجراء نفسه غلط، مش الشبكة → يُزال كذلك.
/// 401/403/429 = مش صلاحية أو ضغط دلوقتي؛ 5xx أو شبكة = نعيد لاحقاً.
FlushOutcome outcomeForApiError(ApiException error) {
  final status = error.statusCode;
  if (status == null) return FlushOutcome.retryLater; // شبكة
  if (status == 409) return FlushOutcome.duplicate;
  if (status >= 500) return FlushOutcome.retryLater;
  if (status == 401 || status == 403 || status == 429) return FlushOutcome.retryLater;
  if (status >= 400) return FlushOutcome.duplicate;
  return FlushOutcome.retryLater;
}
