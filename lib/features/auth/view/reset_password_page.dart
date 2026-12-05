import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import 'auth_widgets.dart';

/// إعادة تعيين كلمة السر: الكود المرسل على البريد + كلمة السر الجديدة.
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({required this.email, super.key});

  final String email;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  bool _done = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = locator<AuthRepository>();
    final verified = await auth.verifyRecovery(email: widget.email, token: _code.text.trim());
    if (!mounted) return;
    final session = verified.valueOrNull;
    if (session == null) {
      setState(() {
        _busy = false;
        _error = _message(verified.errorOrNull, codeStep: true);
      });
      return;
    }
    final updated = await auth.updatePassword(accessToken: session.accessToken, password: _password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _done = updated.isSuccess;
      if (!updated.isSuccess) _error = _message(updated.errorOrNull, codeStep: false);
    });
  }

  String _message(ApiException? e, {required bool codeStep}) {
    if (codeStep) {
      return switch (e?.code) {
        'otp_expired' || 'token_has_expired' => 'الكود انتهت صلاحيته. اطلب كوداً جديداً.',
        'invalid_otp' || 'otp_disabled' => 'الكود غير صحيح.',
        _ => 'تعذر التحقق من الكود (${e?.code ?? 'unknown_error'}).',
      };
    }
    return switch (e?.code) {
      'weak_password' => 'كلمة السر ضعيفة. استخدم 8 أحرف على الأقل.',
      'same_password' => 'الكلمة الجديدة مطابقة للقديمة.',
      _ => 'تعذر حفظ كلمة السر (${e?.code ?? 'unknown_error'}).',
    };
  }

  @override
  Widget build(BuildContext context) {
    return _done
        ? AuthScaffold(
            title: 'تم تغيير كلمة السر',
            subtitle: 'ادخل بالكلمة الجديدة.',
            showBack: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.check_circle_outline, size: 56, color: Tokens.success),
                const SizedBox(height: Tokens.s5),
                AuthPrimaryButton(
                  label: 'رجوع لتسجيل الدخول',
                  onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                ),
              ],
            ),
          )
        : AuthScaffold(
            centered: true,
            title: 'كلمة سر جديدة',
            subtitle: 'بعتنا كود على ${widget.email}. اكتبه هنا مع كلمة السر الجديدة.',
            child: _form(),
          );
  }

  Widget _form() => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _code,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'الكود',
                hintText: '123456',
                prefixIcon: Icon(Icons.pin_outlined, size: 20),
              ),
              validator: (v) => ((v ?? '').trim().length < 4) ? 'كود غير صحيح' : null,
            ),
            const SizedBox(height: Tokens.s3),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'كلمة السر الجديدة',
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                ),
              ),
              validator: (v) => ((v ?? '').length < 8) ? '٨ أحرف على الأقل' : null,
            ),
            const SizedBox(height: Tokens.s3),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              decoration: const InputDecoration(
                labelText: 'تأكيد كلمة السر',
                prefixIcon: Icon(Icons.lock_outline, size: 20),
              ),
              validator: (v) => v != _password.text ? 'الكلمتان غير متطابقتين' : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: Tokens.s3),
              Text(_error!, style: Tokens.body.copyWith(color: Tokens.danger)),
            ],
            const SizedBox(height: Tokens.s5),
            AuthPrimaryButton(label: 'حفظ كلمة السر', busy: _busy, onPressed: _submit),
          ],
        ),
      );
}
