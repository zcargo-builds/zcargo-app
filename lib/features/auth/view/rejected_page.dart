import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';

/// طلب شراكة مرفوض: السبب معروض، وإعادة التقديم متاحة — الرفض ليس حذفاً.
class RejectedPage extends StatefulWidget {
  const RejectedPage({super.key, this.email, this.reason});

  final String? email;
  final String? reason;

  @override
  State<RejectedPage> createState() => _RejectedPageState();
}

class _RejectedPageState extends State<RejectedPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _reapply() async {
    if (_name.text.trim().length < 3 || _phone.text.trim().length < 8) {
      setState(() => _error = 'اكتب الاسم والموبايل.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await context.read<SessionCubit>().reapplyAsPartner(
          fullName: _name.text.trim(),
          phone: _phone.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err == null ? null : 'تعذر إرسال الطلب. جرّب تاني.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Tokens.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Tokens.s6),
              const ZcIconTile(icon: Icons.gpp_bad_outlined, tone: IconTone.danger),
              const SizedBox(height: Tokens.s4),
              Text('طلب الشراكة مرفوض', style: Tokens.h1),
              const SizedBox(height: Tokens.s2),
              ZcStateStrip(
                title: 'سبب الرفض',
                message: (widget.reason == null || widget.reason!.isEmpty) ? 'مفيش سبب مسجّل' : widget.reason!,
                icon: Icons.info_outline,
                tone: IconTone.danger,
              ),
              const SizedBox(height: Tokens.s5),
              Text('تقديم تاني', style: Tokens.h2),
              const SizedBox(height: Tokens.s2),
              Text(
                'صحّح البيانات وأعد التقديم، والطلب الجديد بيرجع للمراجعة من أول وجديد.',
                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
              ),
              const SizedBox(height: Tokens.s3),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline, size: 20)),
              ),
              const SizedBox(height: Tokens.s3),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'الموبايل', prefixIcon: Icon(Icons.phone_outlined, size: 20)),
              ),
              if (_error != null) ...[
                const SizedBox(height: Tokens.s3),
                Text(_error!, style: Tokens.caption.copyWith(color: Tokens.danger)),
              ],
              const SizedBox(height: Tokens.s4),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _busy ? null : _reapply,
                  child: _busy
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('إعادة التقديم'),
                ),
              ),
              const SizedBox(height: Tokens.s2),
              TextButton(
                onPressed: () => context.read<SessionCubit>().signOut(),
                child: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
