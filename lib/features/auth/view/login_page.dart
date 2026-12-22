import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/view/language_sheet.dart';
import '../cubit/login_cubit.dart';
import 'auth_widgets.dart';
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

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        final lang = context.watch<LocaleCubit>().state.languageCode;
        return AuthScaffold(
          title: l10n.welcomeBack,
          subtitle: l10n.loginHeroSubtitle,
          showBack: false,
          centered: true,
          logoHeight: 104,
          trailing: TextButton(
            onPressed: () => showLanguageSheet(context),
            child: Text(
              lang == 'en' ? 'EN' : 'ع',
              style: Tokens.caption.copyWith(color: Tokens.brand, fontWeight: FontWeight.w800),
            ),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    prefixIcon: const Icon(Icons.alternate_email, size: 20),
                  ),
                  validator: (v) => (v == null || !v.contains('@')) ? l10n.invalidEmail : null,
                ),
                const SizedBox(height: Tokens.s3),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: l10n.password,
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6) ? l10n.invalidPassword : null,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: Tokens.s2),
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _push(const ForgotPasswordPage()),
                    child: Text(l10n.forgotPassword, style: Tokens.caption.copyWith(color: Tokens.brand, fontWeight: FontWeight.w700)),
                  ),
                ),
                if (state.error != null) ...[
                  ZcStateStrip(
                    title: l10n.signIn,
                    message: state.error!.code == 'auth_not_configured'
                        ? l10n.notConfigured
                        : state.error!.authMessageAr,
                    icon: Icons.error_outline,
                    tone: IconTone.danger,
                  ),
                  const SizedBox(height: Tokens.s3),
                ],
                AuthPrimaryButton(
                  label: l10n.signIn,
                  busy: state.loading,
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      context.read<LoginCubit>().submit(
                            email: _email.text,
                            password: _password.text,
                          );
                    }
                  },
                ),
                const SizedBox(height: Tokens.s5),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Tokens.s3),
                      child: Text(l10n.newToZcargo, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: Tokens.s4),
                Row(
                  children: [
                    Expanded(
                      child: _AltAction(
                        icon: Icons.person_add_alt_outlined,
                        label: l10n.clientAccount,
                        onTap: () => _push(const SignupPage()),
                      ),
                    ),
                    const SizedBox(width: Tokens.s3),
                    Expanded(
                      child: _AltAction(
                        icon: Icons.local_shipping_outlined,
                        label: l10n.joinAsDriver,
                        onTap: () => _push(const PartnerSignupPage()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AltAction extends StatelessWidget {
  const _AltAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s3),
      ),
      icon: Icon(icon, size: 18, color: Tokens.brand),
      label: Text(label, style: Tokens.body.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}
