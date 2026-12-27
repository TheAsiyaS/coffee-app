import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static final dark = ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      brightness: Brightness.dark,
      primary: AppColors.goldLight,
      onPrimary: Colors.black,
      surface: Colors.black,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: AppColors.surfaceHigh,
    ),
    scaffoldBackgroundColor: Colors.black,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: AppText.title,
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.goldLight,
      unselectedLabelColor: AppColors.gold,
      indicatorColor: AppColors.goldLight,
      dividerColor: Colors.transparent,
      labelStyle: AppText.tab,
      unselectedLabelStyle: AppText.tab,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.black,
      indicatorColor: AppColors.brownDark,
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: Colors.black,
      indicatorColor: AppColors.brownDark,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.brown,
        foregroundColor: Colors.white,
        minimumSize: const Size(120, 48),
        textStyle: AppText.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: AppColors.gold),
        minimumSize: const Size(120, 48),
        textStyle: AppText.button,
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.brown),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.brownDark,
      contentTextStyle: TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

abstract final class AppText {
  static const _serif = 'PlayfairDisplay';

  static const headline = TextStyle(
    fontFamily: _serif,
    fontSize: 30,
    height: 1.2,
    color: Colors.white,
  );
  static const title = TextStyle(
    fontFamily: _serif,
    fontSize: 22,
    color: Colors.white,
  );
  static const button = TextStyle(
    fontFamily: _serif,
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );
  static const tab = TextStyle(
    fontFamily: _serif,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );
  static const script = TextStyle(
    fontFamily: 'DancingScript',
    fontSize: 24,
    color: AppColors.gold,
  );
  static const muted = TextStyle(color: AppColors.grey);
}
