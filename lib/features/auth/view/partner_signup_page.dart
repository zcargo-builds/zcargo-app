import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';

/// تسجيل شريك (سواق): الطلب يدخل طابور موافقة الأدمن، والحساب ما بيفتحش قبل الموافقة.
class PartnerSignupPage extends StatelessWidget {
  const PartnerSignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SessionCubit>.value(
      value: locator<SessionCubit>(),
      child: const _PartnerSignupView(),
    );
  }
}

class _PartnerSignupView extends StatefulWidget {
  const _PartnerSignupView();

  @override
  State<_PartnerSignupView> createState() => _PartnerSignupViewState();
}

class _PartnerSignupViewState extends State<_PartnerSignupView> {
  static const List<String> _vehicles = <String>['ربع نقل', 'جامبو', 'نقل 5 طن', 'نقل 10 طن', 'تريلا'];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _plate = TextEditingController();
  final _license = TextEditingController();
  final _password = TextEditingController();
  String _vehicle = _vehicles.first;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _plate.dispose();
    _license.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    final outcome = await context.read<SessionCubit>().signUpPartner(
          email: _email.text.trim(),
          password: _password.text,
          fullName: _name.text.trim(),
          phone: _phone.text.trim(),
          vehicleType: _vehicle,
          plateNo: _plate.text.trim(),
          licenseNo: _license.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (outcome == SignUpOutcome.confirmEmail) {
        _message = 'تم إرسال الطلب. أكّد بريدك من الرسالة، وبعدها سجّل الدخول لمتابعة حالة الطلب.';
      } else if (outcome == SignUpOutcome.rateLimited) {
        _message = 'الخادم مشغول شوية — جرّب إنشاء الحساب بعد دقيقة.';
      } else if (outcome == SignUpOutcome.error) {
        _message = 'تعذر إرسال الطلب. جرّب تاني.';
      }
    });
    if (outcome == SignUpOutcome.pendingReview && mounted) {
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
        title: Text('سجّل كشريك — سواق', style: Tokens.h2),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Tokens.s4),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('انضم كسواق', style: Tokens.h1),
                const SizedBox(height: Tokens.s1),
                Text(
                  'بنراجع بياناتك ورخصة القيادة، وبنبلغك بالقرار. الحساب ما بيفتحش قبل موافقة فريق التشغيل.',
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
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'الموبايل', prefixIcon: Icon(Icons.phone_outlined, size: 20)),
                  validator: (v) => (v == null || v.trim().length < 8) ? 'رقم غير صحيح' : null,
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
                DropdownButtonFormField<String>(
                  initialValue: _vehicle,
                  decoration: const InputDecoration(labelText: 'نوع الشاحنة', prefixIcon: Icon(Icons.local_shipping_outlined, size: 20)),
                  items: _vehicles.map((v) => DropdownMenuItem<String>(value: v, child: Text(v))).toList(),
                  onChanged: (v) => setState(() => _vehicle = v ?? _vehicle),
                ),
                const SizedBox(height: Tokens.s3),
                TextFormField(
                  controller: _plate,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'رقم اللوحة', prefixIcon: Icon(Icons.pin_outlined, size: 20)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'اكتب رقم اللوحة' : null,
                ),
                const SizedBox(height: Tokens.s3),
                TextFormField(
                  controller: _license,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'رقم رخصة القيادة', prefixIcon: Icon(Icons.badge_outlined, size: 20)),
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
                    title: 'طلب الشراكة',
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
                        : const Text('إرسال طلب الشراكة'),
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
