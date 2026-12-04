/// خطوة في سجل الرحلة (GET /v1/trips/:id/events): كل انتقال حالة ووقته.
class TripEvent {
  const TripEvent({required this.id, required this.toStatus, this.fromStatus, this.note, this.createdAt, this.actorName});

  final String id;
  final String toStatus;
  final String? fromStatus;
  final String? note;
  final DateTime? createdAt;
  final String? actorName;

  factory TripEvent.fromJson(Map<String, dynamic> json) => TripEvent(
        id: '${json['id'] ?? ''}',
        toStatus: '${json['to_status'] ?? ''}',
        fromStatus: json['from_status'] as String?,
        note: json['note'] as String?,
        createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
        actorName: json['actor_name'] as String?,
      );
}

/// الحالات اللي بعدها الرحلة مش هتتغير: التحديث التلقائي يقف عندها.
bool isFinalTripStatus(String status) =>
    const {'delivered', 'completed', 'closed', 'failed', 'cancelled'}.contains(status);
