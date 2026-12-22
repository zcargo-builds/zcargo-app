import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../client/data/client_repository.dart';

/// اختيار لغة الواجهة (عربي / إنجليزي) مع حفظ الاختيار ومزامنته مع الملف إن وُجدت جلسة.
Future<void> showLanguageSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final current = context.read<LocaleCubit>().state.languageCode;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Tokens.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.rLg)),
    ),
    builder: (c) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Tokens.line,
                    borderRadius: BorderRadius.circular(Tokens.rPill),
                  ),
                ),
              ),
              const SizedBox(height: Tokens.s4),
              Text(l10n.language, style: Tokens.h2),
              const SizedBox(height: Tokens.s2),
              Text(
                l10n.languageSheetHint,
                style: Tokens.caption.copyWith(color: Tokens.inkSoft),
              ),
              const SizedBox(height: Tokens.s4),
              _LangOption(
                title: l10n.arabic,
                selected: current == 'ar',
                onTap: () => _select(c, const Locale('ar')),
              ),
              const SizedBox(height: Tokens.s2),
              _LangOption(
                title: l10n.english,
                selected: current == 'en',
                onTap: () => _select(c, const Locale('en')),
              ),
              const SizedBox(height: Tokens.s2),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _select(BuildContext sheetContext, Locale locale) async {
  final cubit = sheetContext.read<LocaleCubit>();
  await cubit.setLocale(locale);
  // مزامنة تفضيل اللغة مع الخادم لو فيه جلسة (best-effort).
  try {
    await locator<ClientRepository>().updateProfile(language: locale.languageCode);
  } catch (_) {}
  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
}

class _LangOption extends StatelessWidget {
  const _LangOption({
    required this.title,
    this.selected = false,
    this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Tokens.brandSoft : Tokens.surfaceMuted,
      borderRadius: BorderRadius.circular(Tokens.rMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Tokens.rMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Tokens.s3, vertical: Tokens.s3),
          child: Row(
            children: [
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 22,
                color: selected ? Tokens.brand : Tokens.inkFaint,
              ),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Text(
                  title,
                  style: Tokens.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Tokens.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
