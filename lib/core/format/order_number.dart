/// رقم الطلب اللي العميل يشوفه ويتكلم بيه مع الدعم.
///
/// الـUUID الكامل (36 حرف) مش رقم طلب: محدش يقدر يقوله في التليفون ولا يكتبه
/// في خانة البحث. بنعرض مرجع العميل لو كتبه، وإلا رقم قصير ثابت من نفس الـid
/// (نفس الشكل اللي في شاشة نجاح الطلب: ZC-XXXXXXXX).
String shortOrderNumber(String id) {
  final hex = id.replaceAll('-', '');
  if (hex.length <= 8) return hex.toUpperCase();
  return 'ZC-${hex.substring(0, 8).toUpperCase()}';
}

/// اللي يظهر كعنوان للطلب: مرجع العميل لو موجود، وإلا الرقم القصير.
String orderNumber(String id, {String? clientReference}) {
  final ref = (clientReference ?? '').trim();
  return ref.isEmpty ? shortOrderNumber(id) : ref;
}
