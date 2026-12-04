import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/assets/images.dart';
import '../../../core/brand/logo_mark.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/login_cubit.dart';
import 'forgot_password_page.dart';
import 'partner_signup_page.dart';
import 'signup_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginCubit>(
      create: (_) => LoginCubit(locator()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final heroHeight = (size.height * 0.44).clamp(240.0, 400.0);

    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: BlocBuilder<LoginCubit, LoginState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1) صورة حقيقية بعمق: طريق سريع عند الغروب + تعتيم تدريجي
                SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        ZcImages.heroTerminal,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: Tokens.darkCanvas),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xD90F1117), Color(0x330F1117), Color(0xFA0F1117)],
                            stops: [0, 0.30, 0.92],
                          ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s4, Tokens.s5, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const ZcLogoMark(
                                    size: 44,
                                    background: Tokens.brand,
                                    radiusFactor: Tokens.rMd / 44,
                                  ),
                                  const SizedBox(width: Tokens.s3),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.appTitle,
                                        style: Tokens.h2.copyWith(color: Colors.white),
                                      ),
                                      Text(
                                        'نقل ثقيل · تتبع مباشر · تحصيل',
                                        style: Tokens.caption.copyWith(
                                          color: Colors.white70,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: Tokens.s5),
                              Text(
                                'شحنتك في أيدٍ أمينة',
                                style: Tokens.h1.copyWith(color: Colors.white, height: 1.25),
                              ),
                              const SizedBox(height: Tokens.s1),
                              Text(
                                'تتبّع وتحصيل وأسطول، من أول تحميل لآخر تسليم.',
                                style: Tokens.caption.copyWith(color: Colors.white70),
                              ),
                              const Spacer(),
                              const SizedBox(height: Tokens.s8 + Tokens.s4),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2) كارت النموذج يتداخل مع الصورة (عمق، لا صفّ مسطّح)
                Transform.translate(
                  offset: const Offset(0, -32),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s5, Tokens.s5, Tokens.s4),
                      decoration: BoxDecoration(
                        color: Tokens.surface,
                        borderRadius: BorderRadius.circular(Tokens.rXl),
                        border: Border.all(color: Tokens.line),
                        boxShadow: Tokens.shadowLifted,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(l10n.signIn, style: Tokens.h1),
                                      const SizedBox(height: 2),
                                      Text(
                                        'بيانات حساب الشركة',
                                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                                      ),
                                    ],
                                  ),
                                ),
                                const ZcIconTile(icon: Icons.lock_outline, tone: IconTone.neutral),
                              ],
                            ),
                            const SizedBox(height: Tokens.s5),
                            _FieldLabel(text: l10n.email),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(
                                hintText: 'name@company.com',
                                prefixIcon: const Icon(Icons.alternate_email, size: 20),
                              ),
                              validator: (v) =>
                                  (v == null || !v.contains('@')) ? l10n.invalidEmail : null,
                            ),
                            const SizedBox(height: Tokens.s4),
                            _FieldLabel(text: l10n.password),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 20,
                                  ),
                                ),
                              ),
                              validator: (v) =>
                                  (v == null || v.length < 6) ? l10n.invalidPassword : null,
                            ),
                            if (state.error != null) ...[
                              const SizedBox(height: Tokens.s4),
                              ZcStateStrip(
                                title: l10n.signIn,
                                message: state.error!.code == 'auth_not_configured'
                                    ? l10n.notConfigured
                                    : state.error!.message,
                                icon: Icons.error_outline,
                                tone: IconTone.danger,
                              ),
                            ],
                            const SizedBox(height: Tokens.s5),
                            SizedBox(
                              height: 52,
                              child: FilledButton(
                                onPressed: state.loading
                                    ? null
                                    : () {
                                        if (_formKey.currentState?.validate() ?? false) {
                                          context.read<LoginCubit>().submit(
                                                email: _email.text,
                                                password: _password.text,
                                              );
                                        }
                                      },
                                child: state.loading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2, color: Colors.white),
                                      )
                                    : Text(l10n.signIn),
                              ),
                            ),
                            const SizedBox(height: Tokens.s2),
                            const Divider(height: Tokens.s6),
                            SizedBox(
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(builder: (_) => const PartnerSignupPage()),
                                ),
                                icon: const Icon(Icons.local_shipping_outlined, size: 20),
                                label: const Text('سجّل كشريك — سواق'),
                              ),
                            ),
                            const SizedBox(height: Tokens.s2),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(builder: (_) => const SignupPage()),
                              ),
                              child: const Text('ماعندكش حساب؟ أنشئ حساب عميل'),
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(builder: (_) => const ForgotPasswordPage()),
                                ),
                                child: const Text('نسيت كلمة السر؟'),
                              ),
                            ),

                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: Tokens.s6),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Tokens.s2),
      child: Text(text, style: Tokens.overline.copyWith(color: Tokens.inkSoft)),
    );
  }
}
