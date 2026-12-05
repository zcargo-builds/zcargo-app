import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../client/data/client_repository.dart';
import '../../client/model/client_models.dart';

/// تعديل الملف الشخصي: الاسم ورقم الهاتف — يُحفظ في الخادم (PUT /v1/profile).
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  ClientProfile? _profile;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final r = await locator<ClientRepository>().profile();
    if (!mounted) return;
    final p = r.valueOrNull;
    setState(() {
      _loading = false;
      _profile = p;
      _loadError = p == null ? (r.errorOrNull?.code ?? 'unknown_error') : null;
      if (p != null) {
        _name.text = p.fullName;
        _phone.text = p.phone ?? '';
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final r = await locator<ClientRepository>().updateProfile(
      fullName: _name.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (r.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ البيانات')));
      Navigator.of(context).pop(r.valueOrNull);
    } else {
      setState(() => _error = 'تعذر الحفظ (${r.errorOrNull?.code ?? 'unknown_error'})');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: 'تعديل الملف الشخصي', showBack: true, height: 96),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: Tokens.pagePadding,
                    child: Text('تعذر تحميل الملف ($_loadError)', style: Tokens.body),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: Tokens.pagePadding,
                    children: [
                      Container(
                        padding: Tokens.cardPadding,
                        decoration: BoxDecoration(
                          color: Tokens.surface,
                          borderRadius: BorderRadius.circular(Tokens.rLg),
                          border: Border.all(color: Tokens.line),
                        ),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _name,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(labelText: 'الاسم بالكامل'),
                              validator: (v) {
                                final t = (v ?? '').trim();
                                if (t.length < 2) return 'اكتب الاسم (حرفان على الأقل)';
                                if (t.length > 120) return 'الاسم طويل جداً';
                                return null;
                              },
                            ),
                            const SizedBox(height: Tokens.s3),
                            TextFormField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(
                                labelText: 'رقم الهاتف',
                                hintText: '+2010xxxxxxxx',
                              ),
                              validator: (v) {
                                final t = (v ?? '').trim();
                                if (t.isEmpty) return null;
                                if (t.length < 6) return 'رقم غير صحيح';
                                return null;
                              },
                            ),
                            const SizedBox(height: Tokens.s3),
                            _readOnly('البريد الإلكتروني', _profile?.email ?? '—'),
                            const SizedBox(height: Tokens.s2),
                            _readOnly('اللغة', _profile?.language == 'en' ? 'الإنجليزية' : 'العربية'),
                          ],
                        ),
                      ),
                      const SizedBox(height: Tokens.s3),
                      Text(
                        'البريد الإلكتروني مرتبط بحساب الدخول ولا يتغير من هنا. اللغة تُحفظ في حسابك، وواجهة التطبيق عربية حالياً.',
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: Tokens.s3),
                        Text(_error!, style: Tokens.body.copyWith(color: Tokens.danger)),
                      ],
                      const SizedBox(height: Tokens.s5),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('حفظ التعديلات'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _readOnly(String label, String value) => Row(
        children: [
          Expanded(child: Text(label, style: Tokens.caption.copyWith(color: Tokens.inkSoft))),
          Text(value, style: Tokens.body.copyWith(fontWeight: FontWeight.w600), textDirection: TextDirection.ltr),
        ],
      );
}
