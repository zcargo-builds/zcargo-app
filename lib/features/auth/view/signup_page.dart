import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';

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
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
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
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    final outcome = await context.read<SessionCubit>().signUpClient(
          email: _email.text.trim(),
          password: _password.text,
          fullName: _name.text.trim(),
          phone: _phone.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (outcome == SignUpOutcome.confirmEmail) {
        _message = 'تم إنشاء الحساب. أكّد بريدك من الرسالة اللي وصلتك، وبعدها سجّل الدخول.';
      } else if (outcome == SignUpOutcome.rateLimited) {
        _message = 'الخادم مشغول شوية — جرّب إنشاء الحساب بعد دقيقة.';
      } else if (outcome == SignUpOutcome.error) {
        _message = 'تعذر إنشاء الحساب. جرّب بريداً آخر أو حاول بعد قليل.';
      }
    });
    if (outcome == SignUpOutcome.active && mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: AppBar(
        backgroundColor: Tokens.canvas,
        elevation: 0,
        title: Text('حساب جديد', style: Tokens.h2),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Tokens.s4),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('شحن من غير شركة', style: Tokens.h1),
                const SizedBox(height: Tokens.s1),
                Text(
                  'الحساب بيتفعّل فوراً. تقدر تطلب شحنة وتتابعها من غير ما تحتاج شركة مسجّلة.',
                  style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                ),
                const SizedBox(height: Tokens.s5),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline, size: 20)),
                  validator: (v) => (v == null || v.trim().length < 3) ? 'اكتب اسمك' : null,
                ),
                const SizedBox(height: Tokens.s3),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.alternate_email, size: 20)),
                  validator: (v) => (v == null || !v.contains('@')) ? 'بريد غير صحيح' : null,
                ),
                const SizedBox(height: Tokens.s3),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'الموبايل (اختياري)', prefixIcon: Icon(Icons.phone_outlined, size: 20)),
                ),
                const SizedBox(height: Tokens.s3),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'كلمة السر', prefixIcon: Icon(Icons.lock_outline, size: 20)),
                  validator: (v) => (v == null || v.length < 6) ? '٦ أحرف على الأقل' : null,
                ),
                if (_message != null) ...[
                  const SizedBox(height: Tokens.s4),
                  ZcStateStrip(
                    title: 'إنشاء حساب',
                    message: _message!,
                    icon: Icons.info_outline,
                    tone: IconTone.neutral,
                  ),
                ],
                const SizedBox(height: Tokens.s5),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('إنشاء الحساب'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
