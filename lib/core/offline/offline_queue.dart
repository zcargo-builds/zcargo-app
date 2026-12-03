/// طابور عمليات محلي للسواق: كل إجراء بيتسجل الأول على الجهاز،
/// وبيتبعت للخادم بمفتاح idempotency ثابت، فلما الشبكة ترجع مايتكررش.
library;

/// إجراء مستني الإرسال.
class QueuedAction {
  const QueuedAction({
    required this.id,
    required this.method,
    required this.path,
    required this.body,
    required this.idempotencyKey,
    required this.createdAt,
  });

  final String id;
  final String method;
  final String path;
  final Map<String, dynamic> body;

  /// مفتاح ثابت لنفس الإجراء: إعادة الإرسال بنفس المفتاح لا تُنشئ نسخة ثانية.
  final String idempotencyKey;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'method': method,
        'path': path,
        'body': body,
        'idempotencyKey': idempotencyKey,
        'createdAt': createdAt.toIso8601String(),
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
    );
    final items = <Map<String, dynamic>>[...await _storage.read(), action.toJson()];
    await _storage.write(items);
    return action;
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
    final remaining = items.sublist(index);
    await _storage.write(remaining.map((a) => a.toJson()).toList());
    return FlushReport(sent: sent, duplicates: duplicates, remaining: remaining.length);
  }
}
