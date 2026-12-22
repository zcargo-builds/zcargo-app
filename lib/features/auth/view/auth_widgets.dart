import 'package:flutter/material.dart';

import '../../../core/assets/images.dart';
import '../../../core/theme/tokens.dart';

/// هيكل موحّد لكل شاشات الحساب (دخول، تسجيل، استعادة كلمة السر):
/// خلفية دافئة خفيفة، شعار، عنوان، ثم المحتوى. نفس الإيقاع في كل شاشة.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.title,
    required this.child,
    this.subtitle,
    this.showBack = true,
    this.logoHeight = 56,
    this.centered = false,
    this.bottom,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool showBack;
  final double logoHeight;

  /// يوسّط المحتوى رأسياً (للشاشات القصيرة: دخول، استعادة كلمة السر).
  final bool centered;

  /// شريط ثابت أسفل الشاشة (أزرار التالي/السابق).
  final Widget? bottom;

  /// عنصر في أعلى اليمين/اليسار (مثل زر اللغة على شاشة الدخول).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, child: _WarmBackdrop()),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Tokens.s3, Tokens.s2, Tokens.s3, 0),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        if (showBack && Navigator.of(context).canPop())
                          const _RoundBack()
                        else
                          const SizedBox(width: 44),
                        const Spacer(),
                        if (trailing != null) trailing! else const SizedBox(width: 44),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => SingleChildScrollView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(Tokens.s5, 0, Tokens.s5, Tokens.s5),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: c.maxHeight - Tokens.s5),
                        child: Align(
                          alignment: centered ? const Alignment(0, -0.35) : Alignment.topCenter,
                          child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Image.asset(
                                ZcImages.brandLogoCut,
                                height: logoHeight,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: Tokens.s4),
                            Text(title, style: Tokens.h1, textAlign: TextAlign.center),
                            if (subtitle != null) ...[
                              const SizedBox(height: Tokens.s1),
                              Text(
                                subtitle!,
                                style: Tokens.caption.copyWith(color: Tokens.inkSoft, height: 1.5),
                                textAlign: TextAlign.center,
                              ),
                            ],
                            const SizedBox(height: Tokens.s5),
                            child,
                          ],
                        ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (bottom != null)
                  Container(
                    padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s3, Tokens.s5, Tokens.s4),
                    decoration: const BoxDecoration(
                      color: Tokens.canvas,
                      border: Border(top: BorderSide(color: Tokens.line)),
                    ),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WarmBackdrop extends StatelessWidget {
  const _WarmBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF1EC), Color(0x00FFFFFF)],
        ),
      ),
    );
  }
}

class _RoundBack extends StatelessWidget {
  const _RoundBack();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: Tokens.line)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.of(context).maybePop(),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.arrow_back, size: 20, color: Tokens.ink),
        ),
      ),
    );
  }
}

/// زر أساسي موحّد للشاشات: ارتفاع 52 ومؤشر تحميل.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({required this.label, required this.onPressed, this.busy = false, super.key});

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(label),
      ),
    );
  }
}

/// خطوة في معالج التسجيل.
class WizardStep {
  const WizardStep({
    required this.label,
    required this.icon,
    required this.title,
    required this.builder,
    this.hint,
  });

  /// اسم قصير تحت الدائرة.
  final String label;
  final IconData icon;

  /// عنوان داخل الخطوة.
  final String title;
  final String? hint;
  final List<Widget> Function(BuildContext context) builder;
}

/// معالج خطوات: مؤشر تقدّم، حقول الخطوة الحالية فقط، وأزرار سابق/التالي ثابتة.
/// التحقق بيتم لكل خطوة قبل الانتقال، والإرسال في آخر خطوة.
class AuthWizard extends StatefulWidget {
  const AuthWizard({
    required this.title,
    required this.subtitle,
    required this.steps,
    required this.submitLabel,
    required this.onSubmit,
    this.busy = false,
    this.message,
    this.messageWidget,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<WizardStep> steps;
  final String submitLabel;
  final Future<void> Function() onSubmit;
  final bool busy;
  final String? message;
  final Widget? messageWidget;

  @override
  State<AuthWizard> createState() => _AuthWizardState();
}

class _AuthWizardState extends State<AuthWizard> {
  final List<GlobalKey<FormState>> _keys = [];
  int _index = 0;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.steps.length; i++) {
      _keys.add(GlobalKey<FormState>());
    }
  }

  bool get _last => _index == widget.steps.length - 1;

  Future<void> _next() async {
    if (!(_keys[_index].currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    if (_last) {
      await widget.onSubmit();
    } else {
      setState(() => _index++);
    }
  }

  void _back() {
    FocusScope.of(context).unfocus();
    if (_index == 0) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _index--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_index];
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AuthScaffold(
        title: widget.title,
        subtitle: widget.subtitle,
        logoHeight: 48,
        bottom: Row(
          children: [
            if (_index > 0) ...[
              SizedBox(
                width: 108,
                height: 52,
                child: OutlinedButton(
                  onPressed: widget.busy ? null : _back,
                  style: OutlinedButton.styleFrom(minimumSize: const Size(108, 52)),
                  child: const Text('رجوع'),
                ),
              ),
              const SizedBox(width: Tokens.s3),
            ],
            Expanded(
              child: AuthPrimaryButton(
                label: _last ? widget.submitLabel : 'التالي',
                busy: widget.busy,
                onPressed: _next,
              ),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StepBar(steps: widget.steps, index: _index),
            const SizedBox(height: Tokens.s5),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOut,
              child: Form(
                key: _keys[_index],
                child: Column(
                  key: ValueKey<int>(_index),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(step.title, style: Tokens.h2),
                    if (step.hint != null) ...[
                      const SizedBox(height: 2),
                      Text(step.hint!, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                    ],
                    const SizedBox(height: Tokens.s4),
                    ...step.builder(context),
                  ],
                ),
              ),
            ),
            if (widget.messageWidget != null) ...[
              const SizedBox(height: Tokens.s4),
              widget.messageWidget!,
            ],
          ],
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.steps, required this.index});

  final List<WizardStep> steps;
  final int index;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < steps.length; i++) {
      final done = i < index;
      final active = i == index;
      children.add(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? Tokens.brand
                    : active
                        ? Tokens.brandSoft
                        : Tokens.surfaceMuted,
                border: Border.all(
                  color: (done || active) ? Tokens.brand : Tokens.line,
                  width: active ? 1.6 : 1,
                ),
              ),
              child: Icon(
                done ? Icons.check_rounded : steps[i].icon,
                size: 19,
                color: done
                    ? Colors.white
                    : active
                        ? Tokens.brandDeep
                        : Tokens.inkFaint,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              steps[i].label,
              style: Tokens.caption.copyWith(
                color: active ? Tokens.ink : Tokens.inkSoft,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      );
      if (i < steps.length - 1) {
        children.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22, left: 6, right: 6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 2.5,
                decoration: BoxDecoration(
                  color: i < index ? Tokens.brand : Tokens.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        );
      }
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}


/// شاشة نتيجة كاملة بعد التسجيل: أيقونة نجاح، رسالة واضحة، وزر رجوع للدخول.
class AuthResultPage extends StatelessWidget {
  const AuthResultPage({required this.title, required this.message, super.key});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.s5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(color: Tokens.successSoft, shape: BoxShape.circle),
                  child: const Icon(Icons.mark_email_read_outlined, color: Tokens.success, size: 48),
                ),
              ),
              const SizedBox(height: Tokens.s5),
              Text(title, style: Tokens.h1, textAlign: TextAlign.center),
              const SizedBox(height: Tokens.s3),
              Text(message,
                  style: Tokens.body.copyWith(color: Tokens.inkSoft, height: 1.6),
                  textAlign: TextAlign.center),
              const SizedBox(height: Tokens.s6),
              AuthPrimaryButton(
                label: 'رجوع لتسجيل الدخول',
                busy: false,
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
