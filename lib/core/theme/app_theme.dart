import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'tokens.dart';

/// ثيم ZCargo على نظام ZSpeed البصري: خلفية بيضاء، أسطح رمادية فاتحة،
/// حدود رقيقة بدل الظلال، برتقالي العلامة للعناصر النشطة، وخط Cairo.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final canvas = isDark ? Tokens.darkCanvas : Tokens.canvas;
    final surface = isDark ? Tokens.darkSurface : Tokens.surface;
    final muted = isDark ? Tokens.darkElevated : Tokens.surfaceMuted;
    final line = isDark ? Tokens.darkLine : Tokens.line;
    final ink = isDark ? Tokens.darkInk : Tokens.ink;
    final inkSoft = isDark ? Tokens.darkInkSoft : Tokens.inkSoft;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: Tokens.brand,
      onPrimary: Colors.white,
      secondary: isDark ? const Color(0xFFFF7A59) : Tokens.brandSoft,
      onSecondary: isDark ? Colors.white : Tokens.brandDeep,
      surface: surface,
      onSurface: ink,
      surfaceContainerHighest: muted,
      onSurfaceVariant: inkSoft,
      outline: line,
      outlineVariant: line,
      error: Tokens.danger,
      onError: Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: Tokens.fontFamily,
      scaffoldBackgroundColor: canvas,
      canvasColor: canvas,
      cardColor: muted,
      dividerColor: line,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme
          .apply(fontFamily: Tokens.fontFamily, bodyColor: ink, displayColor: ink)
          .copyWith(
            displaySmall: Tokens.display.copyWith(color: ink),
            headlineSmall: Tokens.h1.copyWith(color: ink),
            titleLarge: Tokens.h2.copyWith(color: ink),
            titleMedium: Tokens.h3.copyWith(color: ink),
            bodyLarge: Tokens.body.copyWith(color: ink),
            bodyMedium: Tokens.body.copyWith(color: ink),
            bodySmall: Tokens.caption.copyWith(color: inkSoft),
            labelSmall: Tokens.overline.copyWith(color: inkSoft),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: Tokens.h1.copyWith(color: ink),
        iconTheme: IconThemeData(color: ink, size: 22),
        toolbarHeight: 60,
      ),
      cardTheme: CardThemeData(
        color: muted,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.rLg),
          side: BorderSide(color: line),
        ),
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      chipTheme: ChipThemeData(
        backgroundColor: muted,
        selectedColor: Tokens.brand.withValues(alpha: isDark ? 0.25 : 0.15),
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s2, vertical: Tokens.s1),
        labelStyle: Tokens.caption.copyWith(color: ink),
        side: BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rPill)),
        brightness: brightness,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Tokens.brand,
        foregroundColor: Colors.white,
        elevation: 0,
        focusElevation: 0,
        highlightElevation: 0,
        hoverElevation: 0,
        shape: StadiumBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Tokens.brand,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          textStyle: Tokens.h3.copyWith(color: Colors.white),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rMd)),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size.fromHeight(46),
          textStyle: Tokens.h3.copyWith(color: ink),
          side: BorderSide(color: line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rMd)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Tokens.brand,
          textStyle: Tokens.h3.copyWith(color: Tokens.brand),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: Tokens.s4, vertical: Tokens.s3),
        labelStyle: Tokens.body.copyWith(color: inkSoft),
        hintStyle: Tokens.body.copyWith(color: inkSoft),
        prefixIconColor: Tokens.brand,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Tokens.rMd),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Tokens.rMd),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Tokens.rMd),
          borderSide: const BorderSide(color: Tokens.brand, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Tokens.rMd),
          borderSide: const BorderSide(color: Tokens.danger),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? Tokens.darkSurface : Tokens.canvas,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Tokens.brandSoft,
        height: 66,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected) ? Tokens.brandDeep : inkSoft,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => Tokens.caption.copyWith(
            color: states.contains(WidgetState.selected) ? Tokens.brandDeep : inkSoft,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.rXl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rLg)),
        titleTextStyle: Tokens.h2.copyWith(color: ink),
        contentTextStyle: Tokens.body.copyWith(color: inkSoft),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? Tokens.darkElevated : Tokens.ink,
        contentTextStyle: Tokens.body.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rMd)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: Tokens.brand),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }
}
