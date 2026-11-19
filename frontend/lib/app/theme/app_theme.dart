import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.ink4,
      onPrimary: AppColors.white,
      secondary: AppColors.accent1,
      onSecondary: AppColors.white,
      surface: AppColors.page,
      onSurface: AppColors.ink3,
      error: AppColors.destructive,
      onError: AppColors.white,
      outline: AppColors.border1,
      surfaceContainerHighest: AppColors.surface3,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppType.family,
      scaffoldBackgroundColor: AppColors.page,
      canvasColor: AppColors.page,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );

    return base.copyWith(
      textTheme: const TextTheme(
        displaySmall: AppType.title,
        headlineSmall: AppType.heroTitle,
        titleMedium: AppType.sectionTitle,
        titleSmall: AppType.cardTitle,
        bodyLarge: AppType.body,
        bodyMedium: AppType.body,
        bodySmall: AppType.cardDetail,
        labelLarge: AppType.cta,
        labelMedium: AppType.sectionLabel,
        labelSmall: AppType.badge,
      ).apply(
        bodyColor: AppColors.ink3,
        displayColor: AppColors.ink1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppType.sectionTitle,
        iconTheme: IconThemeData(color: AppColors.ink4, size: AppSize.icon),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border5,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.ink4, size: AppSize.icon),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.accent1,
        selectionColor: AppColors.accent4,
        selectionHandleColor: AppColors.accent1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Alias kecil supaya `AppSpace.iconSize` tidak perlu diimpor di mana-mana.
abstract final class AppSize {
  static const icon = AppSpace.iconSize;
}
