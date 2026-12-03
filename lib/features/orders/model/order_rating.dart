/// تقييم العميل للشحنة بعد التسليم (POST/GET /v1/orders/:id/rating).
class OrderRating {
  const OrderRating({required this.stars, this.comment, this.createdAt});

  final int stars;
  final String? comment;
  final DateTime? createdAt;

  factory OrderRating.fromJson(Map<String, dynamic> json) => OrderRating(
        stars: (json['stars'] as num?)?.toInt() ?? 0,
        comment: json['comment'] as String?,
        createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
      );
}
