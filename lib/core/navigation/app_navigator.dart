import 'package:flutter/material.dart';

import '../../features/orders/view/order_detail_page.dart';

/// مفتاح الملاح العام: بيدي إشعارات الدفع طريقًا لفتح الطلب حتى لو الإشعار
/// وصل والتطبيق مقفول أو في الخلفية، من غير ما نبني سياق واجهة وهمي.
class AppNavigator {
  const AppNavigator._();

  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  /// يفتح تفاصيل الطلب لو التطبيق جاهز. لو لسه بيرسم، بيستنى أول إطار.
  static void openOrder(String orderId) {
    void push() {
      final nav = key.currentState;
      if (nav == null) return;
      nav.push(MaterialPageRoute<void>(builder: (_) => OrderDetailPage(orderId: orderId)));
    }

    if (key.currentState != null) {
      push();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => push());
    }
  }
}
