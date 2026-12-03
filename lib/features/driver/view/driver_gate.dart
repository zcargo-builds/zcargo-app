import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../data/driver_access.dart';

DriverAccessChecker _checker() => GetIt.I.isRegistered<DriverAccessChecker>()
    ? GetIt.I<DriverAccessChecker>()
    : ApiDriverAccessChecker(locator<ApiClient>());

/// بوابة سطح السائق: لا يُبنى المحتوى ولا يُرسل أي طلب رحلات إلا بعد أن يؤكد
/// الخادم أن دور المستخدم "driver". أي دور آخر يرى رسالة منع، وفشل الشبكة
/// يعرض إعادة المحاولة ولا يفتح الشاشة.
class DriverGate extends StatefulWidget {
  const DriverGate({required this.child, super.key});

  final Widget child;

  @override
  State<DriverGate> createState() => _DriverGateState();
}

class _DriverGateState extends State<DriverGate> {
  bool _loading = true;
  bool _allowed = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await _checker().check();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _allowed = result.valueOrNull?.isDriver ?? false;
      _error = result.errorOrNull;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_allowed) return widget.child;
    final failed = _error != null;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZcIconTile(
                icon: failed ? Icons.cloud_off_outlined : Icons.lock_outline,
                tone: failed ? IconTone.warning : IconTone.danger,
                size: 64,
                iconSize: 30,
              ),
              const SizedBox(height: Tokens.s4),
              Text(failed ? 'تعذّر التحقق من حسابك' : 'هذه الشاشة للسائقين فقط', style: Tokens.h2),
              const SizedBox(height: Tokens.s2),
              Text(
                failed
                    ? 'تأكد من الاتصال بالإنترنت ثم أعد المحاولة.'
                    : 'حسابك الحالي ليس حساب سائق. سجّل الدخول بحساب سائق لعرض الرحلات.',
                style: Tokens.body.copyWith(color: Tokens.inkSoft),
                textAlign: TextAlign.center,
              ),
              if (failed) ...[
                const SizedBox(height: Tokens.s4),
                FilledButton(onPressed: _check, child: const Text('إعادة المحاولة')),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
