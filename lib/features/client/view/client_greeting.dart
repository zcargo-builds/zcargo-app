import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../data/client_repository.dart';

/// ترحيب بالاسم الحقيقي من الخادم — نفس المصدر في الرئيسية والطلبات.
/// لو الجلب فشل (شبكة أو حساب جديد) بيرجع للنص الافتراضي بدل ما يعرض بريد مقصوص.
class ClientGreeting extends StatefulWidget {
  const ClientGreeting({
    super.key,
    required this.fallback,
    this.style,
    this.maxLines = 1,
  });

  final String fallback;
  final TextStyle? style;
  final int maxLines;

  @override
  State<ClientGreeting> createState() => _ClientGreetingState();
}

class _ClientGreetingState extends State<ClientGreeting> {
  String? _name;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await locator<ClientRepository>().profile();
      final name = (r.valueOrNull?.fullName ?? '').trim();
      if (!mounted || name.isEmpty) return;
      setState(() => _name = name);
    } catch (_) {
      // الترحيب تحسين لا شرط.
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _name;
    return Text(
      name == null ? widget.fallback : 'أهلاً، $name',
      maxLines: widget.maxLines,
      overflow: TextOverflow.ellipsis,
      style: widget.style,
    );
  }
}
