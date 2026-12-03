import 'package:flutter/widgets.dart';

import '../data/admin_repository.dart';

/// يوصل مستودع مكتب العمليات إلى الشاشات بدون تعديل `core/di/locator.dart`
/// (الملف مملوك لعضو آخر في نفس الريبو).
class AdminScope extends InheritedWidget {
  const AdminScope({required this.repository, required super.child, super.key});

  final AdminRepository repository;

  static AdminRepository of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AdminScope>();
    assert(scope != null, 'AdminScope غير موجود فوق هذه الشاشة');
    return scope!.repository;
  }

  @override
  bool updateShouldNotify(AdminScope oldWidget) => oldWidget.repository != repository;
}
