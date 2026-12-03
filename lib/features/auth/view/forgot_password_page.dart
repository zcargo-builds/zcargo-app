import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import 'reset_password_page.dart';

/// نسيت كلمة السر: إدخال البريد ثم إرسال كود الاستعادة.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim();
    final r = await locator<AuthRepository>().requestPasswordReset(email);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.isSuccess) {
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ResetPasswordPage(email: email),
      ));
      if (mounted) Navigator.of(context).pop();
    } else {
      setState(() => _error = _message(r.errorOrNull));
    }
  }

  String _message(ApiException? e) {
    switch (e?.code) {
      case 'auth_not_configured':
        return 'إعدادات الاتصال بالخادم غير مضبوطة.';
      case 'over_email_send_rate_limit':
        return 'تم إرسال كود قريباً. جرّب بعد دقيقة.';
      default:
        return 'تعذر إرسال الكود (${e?.code ?? 'unknown_error'}).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: AppBar(title: const Text('استعادة كلمة السر'), backgroundColor: Tokens.canvas),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s4, Tokens.s5, Tokens.s8),
          children: [
            Text('أدخل بريد حسابك', style: Tokens.h1),
            const SizedBox(height: Tokens.s2),
            Text(
              'هنبعت كود مكوّن من أرقام على البريد. الكود بيستخدم مرة واحدة ولفترة محدودة.',
              style: Tokens.body.copyWith(color: Tokens.inkSoft),
            ),
            const SizedBox(height: Tokens.s5),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                hintText: 'name@company.com',
                prefixIcon: Icon(Icons.alternate_email, size: 20),
              ),
              validator: (v) => (v == null || !v.contains('@')) ? 'بريد غير صحيح' : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: Tokens.s3),
              Text(_error!, style: Tokens.body.copyWith(color: Tokens.danger)),
            ],
            const SizedBox(height: Tokens.s5),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _busy ? null : _send,
                child: _busy
                    ? const SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('إرسال الكود'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
