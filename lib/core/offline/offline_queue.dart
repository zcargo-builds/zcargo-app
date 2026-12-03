/// طابور عمليات محلي للسواق: كل إجراء بيتسجل الأول على الجهاز،
/// وبيتبعت للخادم بمفتاح idempotency ثابت، فلما الشبكة ترجع مايتكررش.
library;

/// صورة/فيديو إثبات محفوظ على الجهاز ولسه ما اترفعش.
/// البايتات بتفضل في ملف محلي؛ [uploadId] بيتسجل بعد أول presign عشان
/// إعادة المحاولة تكمّل نفس الرفع بدل ما تنشئ ملفاً جديداً.
class QueuedAttachment {
  const QueuedAttachment({
    required this.kind,
    required this.contentType,
    required this.sizeBytes,
    required this.localPath,
    this.fileName,
    this.tripId,
    this.docType,
    this.uploadId,
    this.confirmed = false,
  });

  /// driver_document / truck_document / pickup_photo / pickup_video
  final String kind;
  final String contentType;
  final int sizeBytes;

  /// مسار الملف على الجهاز (مش بيروح للسيرفر).
  final String localPath;
  final String? fileName;
  final String? tripId;
  final String? docType;

  /// معرّف الرفع بعد presign — يُحفظ فوراً حتى لا يتكرر الرفع.
  final String? uploadId;
  final bool confirmed;

  QueuedAttachment copyWith({String? uploadId, bool? confirmed}) => QueuedAttachment(
        kind: kind,
        contentType: contentType,
        sizeBytes: sizeBytes,
        localPath: localPath,
        fileName: fileName,
        tripId: tripId,
        docType: docType,
        uploadId: uploadId ?? this.uploadId,
        confirmed: confirmed ?? this.confirmed,
      );

  Map<String, dynamic> toJson() => {
        'kind': kind,
        'contentType': contentType,
        'sizeBytes': sizeBytes,
        'localPath': localPath,
        if (fileName != null) 'fileName': fileName,
        if (tripId != null) 'tripId': tripId,
        if (docType != null) 'docType': docType,
        if (uploadId != null) 'uploadId': uploadId,
        'confirmed': confirmed,
      };

  static QueuedAttachment? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final kind = raw['kind'];
    final contentType = raw['contentType'];
    final size = raw['sizeBytes'];
    final path = raw['localPath'];
    if (kind is! String || contentType is! String || path is! String || size is! num) return null;
    return QueuedAttachment(
      kind: kind,
      contentType: contentType,
      sizeBytes: size.toInt(),
      localPath: path,
      fileName: raw['fileName'] as String?,
      tripId: raw['tripId'] as String?,
      docType: raw['docType'] as String?,
      uploadId: raw['uploadId'] as String?,
      confirmed: raw['confirmed'] == true,
    );
  }
}

/// إجراء مستني الإرسال.
class QueuedAction {
  const QueuedAction({
    required this.id,
    required this.method,
    required this.path,
    required this.body,
    required this.idempotencyKey,
    required this.createdAt,
    this.attachment,
  });

  final String id;
  final String method;
  final String path;
  final Map<String, dynamic> body;

  /// مفتاح ثابت لنفس الإجراء: إعادة الإرسال بنفس المفتاح لا تُنشئ نسخة ثانية.
  final String idempotencyKey;
  final DateTime createdAt;

  /// إثبات (صورة/فيديو) لازم يترفع قبل ما الإجراء يتبعت.
  final QueuedAttachment? attachment;

  QueuedAction withAttachment(QueuedAttachment next) => QueuedAction(
        id: id,
        method: method,
        path: path,
        body: body,
        idempotencyKey: idempotencyKey,
        createdAt: createdAt,
        attachment: next,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'method': method,
        'path': path,
        'body': body,
        'idempotencyKey': idempotencyKey,
        'createdAt': createdAt.toIso8601String(),
        if (attachment != null) 'attachment': attachment!.toJson(),
      };

  static QueuedAction? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final method = json['method'];
    final path = json['path'];
    final key = json['idempotencyKey'];
    final created = DateTime.tryParse('${json['createdAt'] ?? ''}');
    if (id is! String || method is! String || path is! String || key is! String || created == null) {
      return null;
    }
    final body = json['body'];
    return QueuedAction(
      id: id,
      method: method,
      path: path,
      body: body is Map ? Map<String, dynamic>.from(body) : const <String, dynamic>{},
      idempotencyKey: key,
      createdAt: created,
      attachment: QueuedAttachment.fromJson(json['attachment']),
    );
  }
}

/// نتيجة محاولة إرسال إجراء واحد.
enum FlushOutcome {
  /// وصل الخادم ونُفِّذ.
  sent,

  /// الخادم قال إن الإجراء مُطبَّق بالفعل (إعادة إرسال) — يُزال من الطابور.
  duplicate,

  /// الشبكة أو الخادم مش جاهز — يفضل في الطابور ويُعاد لاحقاً.
  retryLater,
}

class FlushReport {
  const FlushReport({this.sent = 0, this.duplicates = 0, this.remaining = 0});

  final int sent;
  final int duplicates;
  final int remaining;

  bool get isComplete => remaining == 0;

  FlushReport merge(FlushReport other) => FlushReport(
        sent: sent + other.sent,
        duplicates: duplicates + other.duplicates,
        remaining: other.remaining,
      );
}

/// مكان تخزين الطابور. التطبيق بيستخدم تخزيناً دائماً، والاختبارات تخزيناً في الذاكرة.
abstract class QueueStorage {
  Future<List<Map<String, dynamic>>> read();
  Future<void> write(List<Map<String, dynamic>> items);
}

class MemoryQueueStorage implements QueueStorage {
  MemoryQueueStorage([List<Map<String, dynamic>>? initial]) : _items = initial ?? [];

  List<Map<String, dynamic>> _items;

  @override
  Future<List<Map<String, dynamic>>> read() async =>
      _items.map((e) => Map<String, dynamic>.from(e)).toList(growable: false);

  @override
  Future<void> write(List<Map<String, dynamic>> items) async {
    _items = items.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}

/// طابور FIFO: الإجراءات بتتبعت بترتيب تسجيلها، ولو واحدة فشلت لأسباب شبكة
/// بيتوقف الإرسال لحد المرة الجاية (ما ينفعش نبعته اللي بعدها قبلها).
class OfflineQueue {
  OfflineQueue({required QueueStorage storage, DateTime Function()? clock})
      : _storage = storage,
        _clock = clock ?? DateTime.now;

  final QueueStorage _storage;
  final DateTime Function() _clock;
  int _counter = 0;

  Future<List<QueuedAction>> pending() async {
    final raw = await _storage.read();
    return raw
        .map(QueuedAction.fromJson)
        .whereType<QueuedAction>()
        .toList(growable: false);
  }

  Future<int> get length async => (await pending()).length;

  /// يضيف إجراء للطابور. لو مفيش مفتاح idempotency، بيتولّد واحد ثابت له.
  Future<QueuedAction> add({
    required String method,
    required String path,
    Map<String, dynamic> body = const <String, dynamic>{},
    String? idempotencyKey,
    QueuedAttachment? attachment,
  }) async {
    final now = _clock();
    _counter++;
    final action = QueuedAction(
      id: 'q-${now.microsecondsSinceEpoch}-$_counter',
      method: method.toUpperCase(),
      path: path,
      body: body,
      idempotencyKey: idempotencyKey ?? 'zc-${now.microsecondsSinceEpoch}-$_counter',
      createdAt: now,
      attachment: attachment,
    );
    final items = <Map<String, dynamic>>[...await _storage.read(), action.toJson()];
    await _storage.write(items);
    return action;
  }

  /// يستبدل إجراء بنسخة محدثة (مثلاً بعد تسجيل uploadId أو تأكيد الرفع).
  Future<void> replace(QueuedAction action) async {
    final items = await _storage.read();
    final next = <Map<String, dynamic>>[
      for (final item in items) item['id'] == action.id ? action.toJson() : item,
    ];
    await _storage.write(next);
  }

  Future<void> remove(String id) async {
    final items = (await _storage.read()).where((e) => e['id'] != id).toList();
    await _storage.write(items);
  }

  /// يفرّغ الطابور بالترتيب. [send] بترجع نتيجة كل إجراء.
  Future<FlushReport> flush(Future<FlushOutcome> Function(QueuedAction action) send) async {
    final items = await pending();
    var sent = 0;
    var duplicates = 0;
    var index = 0;
    for (; index < items.length; index++) {
      final action = items[index];
      final outcome = await send(action);
      if (outcome == FlushOutcome.retryLater) break;
      if (outcome == FlushOutcome.sent) sent++;
      if (outcome == FlushOutcome.duplicate) duplicates++;
    }
    final done = items.take(index).map((a) => a.id).toSet();
    final remaining = items.skip(index).length;
    // بنقرأ الطابور تاني بدل ما نكتب لقطة قديمة: [send] ممكن تكون حدّثت
    // إجراء (زي ما تسجّل إن الصورة اترفعت) أو ضافت إجراء جديد في النص.
    final current = await _storage.read();
    await _storage.write([
      for (final item in current)
        if (!done.contains(item['id'])) item,
    ]);
    return FlushReport(sent: sent, duplicates: duplicates, remaining: remaining);
  }
}
