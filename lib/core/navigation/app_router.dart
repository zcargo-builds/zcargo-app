import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/view/login_page.dart';
import '../../features/auth/view/no_company_page.dart';
import '../../features/auth/view/pending_review_page.dart';
import '../../features/auth/view/rejected_page.dart';
import '../../features/home/view/home_shell.dart';
import '../../features/splash/view/offline_start_page.dart';
import '../../features/splash/view/splash_page.dart';
import '../auth/session_cubit.dart';
import 'navigation_policy.dart';

/// حارس المسارات: مجهول → شاشة الدخول، مسجل → الغلاف الرئيسي.
/// الشاشات الفرعية (تفاصيل الطلب، التتبع) تُفتح عبر Navigator من داخل الشاشات.
class AppRouter {
  const AppRouter._();

  static const String login = '/login';
  static const String home = '/';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          builder: (_) => const _SessionGate(),
          settings: settings,
        );
      case login:
        return MaterialPageRoute<void>(
          builder: (_) => const LoginPage(),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const _SessionGate(),
          settings: settings,
        );
    }
  }
}

class _SessionGate extends StatefulWidget {
  const _SessionGate();

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  // شاشة البداية تظهر لمدة قصيرة على الأقل حتى لا تومض وتختفي.
  bool _minElapsed = false;

  @override
  void initState() {
    super.initState();
    // العداد يبدأ بعد أول إطار فعلي، وإلا انتهت شاشة البداية قبل أن تُرسم على الأجهزة البطيئة.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 2200), () {
        if (mounted) setState(() => _minElapsed = true);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (!_minElapsed) return const SplashPage();
        return switch (state) {
          SessionLoading() => const SplashPage(),
          SessionSignedOut() => const LoginPage(),
          SessionOffline() => const OfflineStartPage(),
          SessionPendingReview(:final email) => PendingReviewPage(email: email),
          SessionRejected(:final email, :final reason) => RejectedPage(email: email, reason: reason),
          SessionActive(:final role, :final companyId, :final email) =>
            NavigationPolicy.needsCompanyLink(role.upgradeWith(const <String>{}), companyId)
                ? NoCompanyPage(
                    email: email,
                    onSignOut: () => context.read<SessionCubit>().signOut(),
                  )
                : const HomeShell(),
        };
      },
    );
  }
}
