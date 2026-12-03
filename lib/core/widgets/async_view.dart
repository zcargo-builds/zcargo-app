import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../api/api_exception.dart';

/// عرض موحّد لحالات التحميل والخطأ والفراغ.
class AsyncView extends StatelessWidget {
  const AsyncView({
    required this.child,
    this.loading = false,
    this.error,
    this.onRetry,
    super.key,
  });

  final Widget child;
  final bool loading;
  final ApiException? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      final l10n = AppLocalizations.of(context);
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 12),
              Text(_message(error!, l10n), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              if (onRetry != null)
                OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
            ],
          ),
        ),
      );
    }
    return child;
  }

  String _message(ApiException error, AppLocalizations l10n) {
    if (error.code == 'network_unavailable') return l10n.errorGeneric;
    if (error.isUnauthorized) return l10n.sessionExpired;
    return error.message.isEmpty ? l10n.errorGeneric : error.message;
  }
}
