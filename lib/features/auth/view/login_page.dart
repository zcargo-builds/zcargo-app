import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/login_cubit.dart';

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
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LoginCubit, LoginState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Tokens.s6, Tokens.s8, Tokens.s6, Tokens.s6),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: [Tokens.brand, Tokens.brandDeep],
                          ),
                          borderRadius: BorderRadius.circular(Tokens.rXl),
                          boxShadow: Tokens.shadowLifted,
                        ),
                        child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 36),
                      ),
                    ),
                    const SizedBox(height: Tokens.s5),
                    Text(l10n.appTitle, textAlign: TextAlign.center, style: Tokens.display),
                    const SizedBox(height: Tokens.s2),
                    Text(
                      l10n.loginSubtitle,
                      textAlign: TextAlign.center,
                      style: Tokens.body.copyWith(color: Tokens.inkSoft),
                    ),
                    const SizedBox(height: Tokens.s8),
                    Text(l10n.email, style: Tokens.overline.copyWith(color: Tokens.inkSoft)),
                    const SizedBox(height: Tokens.s2),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        hintText: 'name@company.com',
                        prefixIcon: const Icon(Icons.alternate_email, size: 20),
                        errorText: null,
                      ),
                      validator: (v) => (v == null || !v.contains('@')) ? l10n.invalidEmail : null,
                    ),
                    const SizedBox(height: Tokens.s4),
                    Text(l10n.password, style: Tokens.overline.copyWith(color: Tokens.inkSoft)),
                    const SizedBox(height: Tokens.s2),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        prefixIcon: const Icon(Icons.lock_outline, size: 20),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6) ? l10n.invalidPassword : null,
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: Tokens.s4),
                      Container(
                        padding: const EdgeInsets.all(Tokens.s3),
                        decoration: BoxDecoration(
                          color: Tokens.dangerSoft,
                          borderRadius: BorderRadius.circular(Tokens.rMd),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, size: 18, color: Tokens.danger),
                            const SizedBox(width: Tokens.s2),
                            Expanded(
                              child: Text(
                                state.error!.code == 'auth_not_configured'
                                    ? l10n.notConfigured
                                    : state.error!.message,
                                style: Tokens.caption.copyWith(color: Tokens.danger),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: Tokens.s6),
                    FilledButton(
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
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(l10n.signIn),
                    ),
                    const SizedBox(height: Tokens.s6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.shield_outlined, size: 14, color: Tokens.inkFaint),
                        const SizedBox(width: Tokens.s1),
                        Text(
                          l10n.secureLogin,
                          style: Tokens.caption.copyWith(color: Tokens.inkFaint),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
