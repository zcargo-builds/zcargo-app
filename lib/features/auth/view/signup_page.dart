import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import 'auth_widgets.dart';

/// إنشاء حساب عميل: يتفعّل فوراً بلا موافقة، ويجهّز له شركة شخصية على الخادم.
class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SessionCubit>.value(
      value: locator<SessionCubit>(),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatefulWidget {
  const _SignupView();

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    SignUpOutcome outcome;
    try {
      outcome = await context.read<SessionCubit>().signUpClient(
          email: _email.text.trim(),
          password: _password.text,
          fullName: _name.text.trim(),
          phone: _phone.text.trim(),
        ).timeout(const Duration(seconds: 45));
    } catch (_) {
      outcome = SignUpOutcome.error;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (outcome == SignUpOutcome.rateLimited) {
        _message = 'محاولات كتير. استنى دقيقة وجرّب تاني.';
      } else if (outcome == SignUpOutcome.error) {
        final e = context.read<SessionCubit>().lastSignUpError;
        _message = 'تعذر إنشاء الحساب. ${e == null ? 'جرّب تاني بعد قليل.' : e.authMessageAr}';
      }
    });
    if (_message != null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(_message!)));
    }
    if (outcome == SignUpOutcome.confirmEmail && mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => const AuthResultPage(
          title: 'تم إنشاء حسابك',
          message: 'بعتنا لك رسالة تأكيد على بريدك. افتحها واضغط على الرابط، وبعدها سجّل دخول. لو مش لاقيها شوف مجلد الرسائل غير المرغوبة (Spam).',
        ),
      ));
    }
    if (outcome == SignUpOutcome.active && mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthWizard(
      title: 'حساب عميل جديد',
      subtitle: 'الحساب بيتفعّل فوراً، وتقدر تطلب شحنة وتتابعها من غير شركة مسجّلة.',
      submitLabel: 'إنشاء الحساب',
      busy: _busy,
      onSubmit: _submit,
      messageWidget: _message == null
          ? null
          : ZcStateStrip(
              title: 'إنشاء حساب',
              message: _message!,
              icon: Icons.info_outline,
              tone: IconTone.neutral,
            ),
      steps: [
        WizardStep(
          label: 'بياناتك',
          icon: Icons.person_outline,
          title: 'عرّفنا بيك',
          hint: 'الاسم ورقم الموبايل للتواصل بخصوص الشحنات.',
          builder: (_) => [
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'الاسم',
                prefixIcon: Icon(Icons.person_outline, size: 20),
              ),
              validator: (v) => (v == null || v.trim().length < 3) ? 'اكتب اسمك' : null,
            ),
            const SizedBox(height: Tokens.s3),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'الموبايل (اختياري)',
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
            ),
          ],
        ),
        WizardStep(
          label: 'الحساب',
          icon: Icons.lock_outline,
          title: 'بيانات الدخول',
          hint: 'هتستخدمهم كل مرة تسجّل فيها دخول.',
          builder: (_) => [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                prefixIcon: Icon(Icons.alternate_email, size: 20),
              ),
              validator: (v) => (v == null || !v.contains('@')) ? 'بريد غير صحيح' : null,
            ),
            const SizedBox(height: Tokens.s3),
            StatefulBuilder(
              builder: (context, setLocal) => TextFormField(
                controller: _password,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'كلمة السر',
                  prefixIcon: const Icon(Icons.lock_outline, size: 20),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                    onPressed: () => setLocal(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                    ),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6) ? '٦ أحرف على الأقل' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
