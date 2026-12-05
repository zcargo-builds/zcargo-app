import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import 'auth_widgets.dart';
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
    if (e?.isRateLimited ?? false) return 'تم إرسال كود قريباً. جرّب بعد دقيقة.';
    switch (e?.code) {
      case 'auth_not_configured':
        return 'إعدادات الاتصال بالخادم غير مضبوطة.';
      default:
        return 'تعذر إرسال الكود (${e?.code ?? 'unknown_error'}).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      centered: true,
      logoHeight: 84,
      title: 'استعادة كلمة السر',
      subtitle: 'هنبعت كود على بريدك. الكود بيستخدم مرة واحدة ولفترة محدودة.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
            AuthPrimaryButton(label: 'إرسال الكود', busy: _busy, onPressed: _send),
          ],
        ),
      ),
    );
  }
}
