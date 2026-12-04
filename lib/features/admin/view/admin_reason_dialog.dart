import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// يسأل عن سبب إداري (٣ أحرف على الأقل) قبل أي تغيير حالة.
/// الخادم يرفض أي تغيير إداري بلا سبب، فالسبب ليس زخرفة هنا.
Future<String?> askAdminReason(
  BuildContext context, {
  required String title,
  required String actionLabel,
}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(context);
      String? error;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Tokens.canvas,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rLg)),
          title: Text(title, style: Tokens.h2),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                style: Tokens.body,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: l10n.adminReason,
                  hintStyle: Tokens.caption.copyWith(color: Tokens.inkFaint),
                  errorText: error,
                  filled: true,
                  fillColor: Tokens.surfaceMuted,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Tokens.rMd),
                    borderSide: const BorderSide(color: Tokens.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Tokens.rMd),
                    borderSide: const BorderSide(color: Tokens.line),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.adminCancel, style: Tokens.caption),
            ),
            FilledButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.length < 3) {
                  setState(() => error = l10n.adminReasonRequired);
                  return;
                }
                Navigator.of(dialogContext).pop(text);
              },
              child: Text(actionLabel),
            ),
          ],
        ),
      );
    },
  );
}
