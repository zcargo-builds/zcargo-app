import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/uploads_api.dart';
import '../../../core/auth/session_cubit.dart';
import '../../../core/di/locator.dart';
import '../../../core/result/result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import 'auth_widgets.dart';
import 'partner_docs_picker.dart';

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

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _plate = TextEditingController();
  final _license = TextEditingController();
  final _password = TextEditingController();
  String _vehicle = _vehicles.first;
  bool _busy = false;
  bool _obscure = true;
  String? _message;

  /// صور الوثائق اللي اتاختارت من الكاميرا أو المعرض، بترفع بعد إنشاء الطلب.
  final Map<String, PickedDoc> _docs = <String, PickedDoc>{};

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
    if (_busy) return;
    final missing = partnerDocFields.where((d) => d.required && !_docs.containsKey(d.code)).toList();
    if (missing.isNotEmpty) {
      setState(() => _message = 'ناقص صور: ${missing.map((d) => d.label).join('، ')}. صوّرها من خطوة الوثائق.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    SignUpOutcome outcome;
    try {
      outcome = await context.read<SessionCubit>().signUpPartner(
          email: _email.text.trim(),
          password: _password.text,
          fullName: _name.text.trim(),
          phone: _phone.text.trim(),
          vehicleType: _vehicle,
          plateNo: _plate.text.trim(),
          licenseNo: _license.text.trim(),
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
        _message = 'تعذر إرسال الطلب. ${e == null ? 'جرّب تاني بعد قليل.' : e.authMessageAr}';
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
          title: 'تم إرسال طلبك',
          message: 'بعتنا لك رسالة تأكيد على بريدك. أكّد البريد وبعدها سجّل دخول لمتابعة حالة طلب الشراكة. لو مش لاقيها شوف مجلد Spam.',
        ),
      ));
    }
    if (outcome == SignUpOutcome.pendingReview && mounted) {
      // الحساب بقى موجود بجلسة، فبنرفع الصور على طلب الشراكة قبل مانقفل الشاشة.
      setState(() => _busy = true);
      final uploadError = await _uploadDocs();
      if (!mounted) return;
      setState(() => _busy = false);
      if (uploadError != null) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            content: Text('الطلب اتبعت، بس الصور مش اترفعت: $uploadError. تقدر تضيفها بعد الدخول من حالة الطلب.'),
          ));
      }
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  /// رفع الوثائق واحدة واحدة. بترجع رسالة الخطأ لو حصل، وإلا null.
  Future<String?> _uploadDocs() async {
    final api = locator<UploadsApi>();
    for (final doc in partnerDocFields) {
      final picked = _docs[doc.code];
      if (picked == null) continue;
      final r = await api.upload(
        kind: UploadKind.partnerDocument,
        contentType: picked.mimeType,
        bytes: picked.bytes,
        fileName: picked.name,
        docType: doc.code,
      );
      if (r is Err<String>) return r.error.authMessageAr;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AuthWizard(
      title: 'انضم كسواق',
      subtitle: 'بنراجع بياناتك ووثائقك وبنبلغك بالقرار. الحساب ما بيفتحش قبل موافقة فريق التشغيل.',
      submitLabel: 'إرسال الطلب',
      busy: _busy,
      onSubmit: _submit,
      messageWidget: _message == null
          ? null
          : ZcStateStrip(
              title: 'طلب الشراكة',
              message: _message!,
              icon: Icons.info_outline,
              tone: IconTone.neutral,
            ),
      steps: [
        WizardStep(
          label: 'بياناتك',
          icon: Icons.person_outline,
          title: 'بياناتك الشخصية',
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
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'الموبايل',
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
              validator: (v) => (v == null || v.trim().length < 8) ? 'رقم غير صحيح' : null,
            ),
            const SizedBox(height: Tokens.s3),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                prefixIcon: Icon(Icons.alternate_email, size: 20),
              ),
              validator: (v) => (v == null || !v.contains('@')) ? 'بريد غير صحيح' : null,
            ),
          ],
        ),
        WizardStep(
          label: 'الشاحنة',
          icon: Icons.local_shipping_outlined,
          title: 'بيانات الشاحنة',
          hint: 'اختار نوع الشاحنة واكتب أرقامها.',
          builder: (_) => [
            StatefulBuilder(
              builder: (context, setLocal) => Wrap(
                spacing: Tokens.s2,
                runSpacing: Tokens.s2,
                children: [
                  for (final v in _vehicles)
                    ChoiceChip(
                      label: Text(v),
                      selected: _vehicle == v,
                      showCheckmark: false,
                      selectedColor: Tokens.brandSoft,
                      side: BorderSide(color: _vehicle == v ? Tokens.brand : Tokens.line),
                      labelStyle: Tokens.body.copyWith(
                        color: _vehicle == v ? Tokens.brandDeep : Tokens.ink,
                        fontWeight: _vehicle == v ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) {
                        setLocal(() => _vehicle = v);
                        setState(() {});
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: Tokens.s4),
            TextFormField(
              controller: _plate,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'رقم اللوحة',
                prefixIcon: Icon(Icons.pin_outlined, size: 20),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'اكتب رقم اللوحة' : null,
            ),
            const SizedBox(height: Tokens.s3),
            TextFormField(
              controller: _license,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'رقم رخصة القيادة',
                prefixIcon: Icon(Icons.badge_outlined, size: 20),
              ),
            ),
          ],
        ),
        WizardStep(
          label: 'الوثائق',
          icon: Icons.photo_camera_outlined,
          title: 'صور الوثائق',
          hint: 'صوّر الوثائق من الموبايل. الصور بتروح لفريق التشغيل مع الطلب.',
          builder: (_) => [
            StatefulBuilder(
              builder: (context, setLocal) => PartnerDocsPicker(
                picked: _docs,
                enabled: !_busy,
                onChanged: (code, doc) {
                  setLocal(() {
                    if (doc == null) {
                      _docs.remove(code);
                    } else {
                      _docs[code] = doc;
                    }
                  });
                  setState(() {});
                },
              ),
            ),
          ],
        ),
        WizardStep(
          label: 'الأمان',
          icon: Icons.lock_outline,
          title: 'كلمة السر',
          hint: 'آخر خطوة قبل إرسال الطلب.',
          builder: (_) => [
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
            const SizedBox(height: Tokens.s4),
            Container(
              padding: const EdgeInsets.all(Tokens.s3),
              decoration: BoxDecoration(
                color: Tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(Tokens.rMd),
                border: Border.all(color: Tokens.line),
              ),
              child: Column(
                children: [
                  _SummaryRow(label: 'الاسم', value: _name.text.trim()),
                  _SummaryRow(label: 'الشاحنة', value: _vehicle),
                  _SummaryRow(label: 'اللوحة', value: _plate.text.trim()),
                  _SummaryRow(label: 'الوثائق', value: '${_docs.length} من ${partnerDocFields.length}'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
          const Spacer(),
          Text(value.isEmpty ? '-' : value, style: Tokens.body.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
