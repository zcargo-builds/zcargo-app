import '../../../core/api/json_util.dart';

/// بيانات عميل الطلب (اسم المستلم ورقمه) بعد فك التشفير من الخادم.
/// القراءة بتتسجل في سجل وصول على السيرفر، فبنطلبها بس وقت الحاجة
/// (الاتصال بالعميل) مش مع كل قائمة طلبات.
class OrderPii {
  const OrderPii({this.recipientName, this.recipientPhone, this.dropoffNote});

  final String? recipientName;
  final String? recipientPhone;
  final String? dropoffNote;

  bool get hasPhone => (recipientPhone ?? '').trim().isNotEmpty;

  factory OrderPii.fromJson(Map<String, dynamic> json) => OrderPii(
        recipientName: asString(json, ['recipient_name', 'recipientName']),
        recipientPhone: asString(json, ['recipient_phone', 'recipientPhone']),
        dropoffNote: asString(json, ['dropoff_note', 'dropoffNote']),
      );
}
