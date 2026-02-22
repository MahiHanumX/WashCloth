// theme.dart

import 'package:flutter/material.dart';
import 'package:project/core/theme/theme.dart' as AppColor;

// Primary Colors
const Color primaryBlue = Color(0xFF1E88E5); // Blue 600
const Color primaryBlueLight = Color(0xFF64B5F6); // Blue 300
const Color primaryBlueDark = Color(0xFF1565C0); // Blue 800
const Color onPrimaryWhite = Color(0xFFFFFFFF);

// Secondary Colors
const Color secondaryGreen = Color(0xFF4CAF50); // Green 500
const Color secondaryGreenLight = Color(0xFF81C784); // Green 300
const Color secondaryGreenDark = Color(0xFF388E3C); // Green 700
const Color onSecondaryWhite = Color(0xFFFFFFFF);

// Accent Colors
const Color accentOrange = Color(0xFFFF6F00); // Orange 900
const Color accentOrangeLight = Color(0xFFFFB74D); // Orange 300
const Color accentOrangeDark = Color(0xFFE65100); // Orange 900
const Color onAccentWhite = Color(0xFFFFFFFF);

// Background Colors (Light Mode)
const Color backgroundLight = Color(0xFFF5F7FA); // Main screen backgrounds
const Color surfaceWhite = Color(0xFFFFFFFF); // Cards, Dialogs

// Background Colors (Dark Mode)
const Color backgroundDark = Color(0xFF121212);
const Color surfaceDark = Color(0xFF1E1E1E);
const Color surfaceDarkVariant = Color(0xFF2C2C2C);

// Text Colors (Light Mode)
const Color textPrimaryLight = Color(0xFF212121); // Grey 900
const Color textSecondaryLight = Color(0xFF757575); // Grey 600
const Color textHintLight = Color(0xFFBDBDBD); // Grey 400
const Color textInverseWhite = Color(0xFFFFFFFF);

// Text Colors (Dark Mode)
const Color textPrimaryDark = Color(0xFFE0E0E0); // Lighter for contrast
const Color textSecondaryDark = Color(0xFF9E9E9E);
const Color textHintDark = Color(0xFF757575);
const Color textHighEmphasisDark = Color(0xDEFFFFFF); // 87% white
const Color textMediumEmphasisDark = Color(0x99FFFFFF); // 60% white
const Color textDisabledDark = Color(0x61FFFFFF); // 38% white

// Semantic Colors
const Color errorRed = Color(0xFFF44336); // Red 500
const Color errorRedLight = Color(0xFFEF5350); // Red 400
const Color errorRedDark = Color(0xFFD32F2F); // Red 700
const Color warningAmber = Color(0xFFFFC107); // Amber 500
const Color infoBlue = Color(0xFF2196F3); // Blue 500
const Color successGreen = Color(0xFF4CAF50); // Same as secondary

// Border Colors
const Color borderDefault = Color(0xFFE0E0E0); // Grey 300
const Color borderFocus = primaryBlue;
const Color borderError = errorRed;

// Overlay Colors
const Color overlayDark = Color(0x99000000); // Black 60% opacity
const Color overlayLight = Color(0xE6FFFFFF); // White 90% opacity
const Color rippleColor = Color(0x1F1E88E5); // Primary Blue 12% opacity

// Status Colors
const Color statusOnline = Color(0xFF4CAF50);
const Color statusAway = Color(0xFFFFC107);
const Color statusOffline = Color(0xFF9E9E9E);
const Color statusBusy = Color(0xFFF44336);

// Special Purpose Colors
const Color badgeRed = Color(0xFFF44336);
const Color linkBlue = Color(0xFF1E88E5);
const Color disabledGrey = Color(0xFFBDBDBD);
const Color dividerGrey = Color(0xFFE0E0E0);

// Gradient Colors (for convenience, not direct Theme properties)
// You might use these with BoxDecoration directly
LinearGradient primaryGradient = const LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [primaryBlue, primaryBlueDark],
);

LinearGradient successGradient = const LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [successGreen, secondaryGreenLight],
);

LinearGradient warningGradient = const LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [accentOrange, accentOrangeLight],
);

LinearGradient purpleGradient = const LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF9C27B0), Color(0xFFBA68C8)], // Purple 600, Purple 300
);

// -----------------------------------------------------------------------------
// 2. Spacing System Definitions
// -----------------------------------------------------------------------------

class AppSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double s = 12.0;
  static const double m = 16.0; // Most common
  static const double l = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  // Specific Spacing Rules
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: m,
    vertical: l,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(m);
  static const double cardGap = s;
  static const double sectionGap = l;
  static const double formInputGap = m;
  static const double formLabelToInputGap = xs;
  static const double formButtonToInputGap = l;
  static const double listItemGap = m;
}

// -----------------------------------------------------------------------------
// 3. Border Radius Definitions
// -----------------------------------------------------------------------------

class AppBorderRadius {
  static const BorderRadius small = BorderRadius.all(Radius.circular(4.0));
  static const BorderRadius medium = BorderRadius.all(Radius.circular(8.0));
  static const BorderRadius large = BorderRadius.all(Radius.circular(10.0));
  static const BorderRadius extraLarge = BorderRadius.all(
    Radius.circular(12.0),
  );
  static const BorderRadius xxl = BorderRadius.all(Radius.circular(16.0));
  static const BorderRadius circular = BorderRadius.all(
    Radius.circular(1000.0),
  ); // Represents 50% for full circles
}

// -----------------------------------------------------------------------------
// 4. Animation Durations
// -----------------------------------------------------------------------------

class AppDurations {
  static const Duration micro = Duration(milliseconds: 75);
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration long = Duration(milliseconds: 400);
  static const Duration loading = Duration(milliseconds: 1500); // Per rotation
}

// -----------------------------------------------------------------------------
// 5. Typography System
// -----------------------------------------------------------------------------

// Define text themes
TextTheme _buildTextTheme(Color primaryTextColor, Color secondaryTextColor) {
  const String fontName = 'Poppins'; // Defined font family

  return TextTheme(
    // Heading 1 (Display Large)
    displayLarge: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w700, // Bold
      fontSize: 32.0,
      height: 1.2, // 38.4px
      letterSpacing: 0.0,
      color: primaryTextColor,
    ),
    // Heading 2 (Display Medium)
    displayMedium: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w600, // SemiBold
      fontSize: 24.0,
      height: 1.2, // 28.8px
      letterSpacing: 0.0,
      color: primaryTextColor,
    ),
    // Heading 3 (Display Small)
    displaySmall: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w500, // Medium
      fontSize: 20.0,
      height: 1.2, // 24px
      letterSpacing: 0.0,
      color: primaryTextColor,
    ),
    // Body Large
    headlineLarge: TextStyle(
      // Mapping to headlineLarge for more semantic Flutter
      fontFamily: fontName,
      fontWeight: FontWeight.w400, // Regular
      fontSize: 16.0,
      height: 1.4, // 22.4px
      letterSpacing: 0.0,
      color: primaryTextColor,
    ),
    // Body Regular (Default) - using bodyMedium
    bodyMedium: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w400, // Regular
      fontSize: 14.0,
      height: 1.5, // 21px
      letterSpacing: 0.0,
      color: primaryTextColor,
    ),
    // Caption / Small - using bodySmall
    bodySmall: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w400, // Regular
      fontSize: 12.0,
      height: 1.4, // 16.8px
      letterSpacing: 0.0,
      color: secondaryTextColor,
    ),
    // Button Text - using labelLarge for buttons
    labelLarge: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w600, // SemiBold
      fontSize: 16.0, // Base size, can be overridden for specific buttons
      height: 1.0,
      letterSpacing: 0.5,
      color: textInverseWhite, // Default for primary buttons
    ),
    // Overline / Label - using labelSmall
    labelSmall: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w600, // SemiBold
      fontSize: 10.0,
      height: 1.2, // 12px
      letterSpacing: 1.0,
      color: secondaryTextColor,
      // textBaseline: TextBaseline.alphabetic, // Flutter defaults generally handle this
    ),
    // Subtitle 1 - using titleMedium
    titleMedium: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w500, // Medium
      fontSize: 16.0,
      height: 1.4, // 22.4px
      letterSpacing: 0.15,
      color: primaryTextColor,
    ),
    // Subtitle 2 - using titleSmall
    titleSmall: TextStyle(
      fontFamily: fontName,
      fontWeight: FontWeight.w500, // Medium
      fontSize: 14.0,
      height: 1.4, // 19.6px
      letterSpacing: 0.1,
      color: secondaryTextColor,
    ),
  );
}

// -----------------------------------------------------------------------------
// 6. Custom App Colors (Extension for easy access via Theme.of(context))
// -----------------------------------------------------------------------------

// Extend ThemeData with custom colors, useful for semantic access
class AppColors {
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color onPrimary;
  final Color secondary;
  final Color secondaryLight;
  final Color secondaryDark;
  final Color onSecondary;
  final Color accent;
  final Color accentLight;
  final Color accentDark;
  final Color onAccent;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color textInverse;
  final Color error;
  final Color errorLight;
  final Color errorDark;
  final Color warning;
  final Color info;
  final Color success;
  final Color borderDefault;
  final Color borderFocus;
  final Color borderError;
  final Color overlay;
  final Color ripple;
  final Color disabled;
  final Color divider;
  final Color badge;
  final Color link;
  final Color statusOnline;
  final Color statusAway;
  final Color statusOffline;
  final Color statusBusy;

  const AppColors({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.onPrimary,
    required this.secondary,
    required this.secondaryLight,
    required this.secondaryDark,
    required this.onSecondary,
    required this.accent,
    required this.accentLight,
    required this.accentDark,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.textInverse,
    required this.error,
    required this.errorLight,
    required this.errorDark,
    required this.warning,
    required this.info,
    required this.success,
    required this.borderDefault,
    required this.borderFocus,
    required this.borderError,
    required this.overlay,
    required this.ripple,
    required this.disabled,
    required this.divider,
    required this.badge,
    required this.link,
    required this.statusOnline,
    required this.statusAway,
    required this.statusOffline,
    required this.statusBusy,
  });

  // Light theme colors
  static late final AppColors light = AppColors(
    primary: primaryBlue,
    primaryLight: primaryBlueLight,
    primaryDark: primaryBlueDark,
    onPrimary: onPrimaryWhite,
    secondary: secondaryGreen,
    secondaryLight: secondaryGreenLight,
    secondaryDark: secondaryGreenDark,
    onSecondary: onSecondaryWhite,
    accent: accentOrange,
    accentLight: accentOrangeLight,
    accentDark: accentOrangeDark,
    onAccent: onAccentWhite,
    background: backgroundLight,
    surface: surfaceWhite,
    // FIX: Using the literal color value instead of the constant name 'borderDefault'
    // to avoid conflict with the instance member 'borderDefault' within the static initializer.
    surfaceVariant: const Color(0xFFE0E0E0),
    textPrimary: textPrimaryLight,
    textSecondary: textSecondaryLight,
    textHint: textHintLight,
    textInverse: textInverseWhite,
    error: errorRed,
    errorLight: errorRedLight,
    errorDark: errorRedDark,
    warning: warningAmber,
    info: infoBlue,
    success: successGreen,
    borderDefault: AppColor.borderDefault,
    borderFocus: AppColor.borderFocus,
    borderError: AppColor.borderError,
    overlay: overlayDark, // Dark overlay for modals
    ripple: rippleColor,
    disabled: disabledGrey,
    divider: dividerGrey,
    badge: badgeRed,
    link: linkBlue,
    statusOnline: AppColor.statusOnline,
    statusAway: AppColor.statusAway,
    statusOffline: AppColor.statusOffline,
    statusBusy: AppColor.statusBusy,
  );

  // Dark theme colors
  static const AppColors dark = AppColors(
    primary: primaryBlueLight, // Lighter blue for dark mode primary
    primaryLight: primaryBlue,
    primaryDark: primaryBlueDark,
    onPrimary: textPrimaryLight, // Darker text on light primary
    secondary: secondaryGreenLight, // Lighter green for dark mode secondary
    secondaryLight: secondaryGreen,
    secondaryDark: secondaryGreenDark,
    onSecondary: textPrimaryLight, // Darker text on light secondary
    accent: accentOrangeLight, // Lighter orange for dark mode accent
    accentLight: accentOrange,
    accentDark: accentOrangeDark,
    onAccent: textPrimaryLight, // Darker text on light accent
    background: backgroundDark,
    surface: surfaceDark,
    surfaceVariant: surfaceDarkVariant,
    textPrimary: textHighEmphasisDark, // High emphasis white
    textSecondary: textMediumEmphasisDark, // Medium emphasis white
    textHint: textDisabledDark, // Disabled emphasis white for hints
    textInverse: textPrimaryLight, // Black text on light backgrounds
    error: errorRedLight, // Lighter red for dark mode error
    errorLight: errorRed,
    errorDark: errorRedDark,
    warning: warningAmber, // Same amber is usually fine
    info: infoBlue, // Same blue is usually fine
    success: secondaryGreenLight, // Lighter green for dark mode success
    borderDefault: surfaceDarkVariant, // Darker border
    borderFocus: primaryBlueLight,
    borderError: errorRedLight,
    overlay: overlayDark, // Dark overlay still appropriate
    ripple: Color(0x1FAAAAAA), // Lighter ripple for dark mode
    disabled: textDisabledDark,
    divider: surfaceDarkVariant,
    badge: badgeRed, // Red usually works across themes
    link: primaryBlueLight,
    statusOnline: AppColor.statusOnline,
    statusAway: AppColor.statusAway,
    statusOffline: AppColor.statusOffline,
    statusBusy: AppColor.statusBusy,
  );
}

// Helper to access custom colors via Theme.of(context).appColors
extension CustomThemeColors on ThemeData {
  AppColors get appColors =>
      brightness == Brightness.light ? AppColors.light : AppColors.dark;
}

// -----------------------------------------------------------------------------
// 7. Theme Data Definitions (Light and Dark)
// -----------------------------------------------------------------------------

class AppTheme {
  // Light Theme
  static ThemeData get lightTheme {
    final AppColors colors = AppColors.light;
    final TextTheme textTheme = _buildTextTheme(
      colors.textPrimary,
      colors.textSecondary,
    );

    return ThemeData(
      brightness: Brightness.light,
      fontFamily: 'Poppins',
      primaryColor: colors.primary,
      // primaryColorLight: colors.primaryLight, // No direct mapping in new ThemeData
      // primaryColorDark: colors.primaryDark,
      canvasColor: colors.background, // Used for scaffold background
      scaffoldBackgroundColor: colors.background,
      cardColor: colors.surface,
      dividerColor: colors.divider,
      // focusColor: colors.borderFocus, // No direct mapping
      // hoverColor: colors.ripple, // No direct mapping
      hintColor: colors.textHint,

      colorScheme: ColorScheme.light(
        primary: colors.primary,
        primaryContainer:
            colors.primaryLight, // Often used for lighter primary tones
        onPrimary: colors.onPrimary,
        secondary: colors.secondary,
        secondaryContainer:
            colors.secondaryLight, // Often used for lighter secondary tones
        onSecondary: colors.onSecondary,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        background: colors.background,
        onBackground: colors.textPrimary,
        error: colors.error,
        onError: colors.onPrimary, // White text on error
        brightness: Brightness.light,
      ),

      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: colors.onPrimary, // Text on primary background
        displayColor: colors.onPrimary,
      ),

      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary, // For icons and text
        elevation: 0.0, // Default to flat
        toolbarHeight: 56.0,
        centerTitle: false, // Or true based on preference
        titleTextStyle: textTheme.displaySmall?.copyWith(
          color: colors.onPrimary,
          fontWeight: FontWeight.w600, // SemiBold for app bar titles
          fontSize: 18.0, // Specific app bar title font size
        ),
      ),

      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary, // Default primary button background
          foregroundColor: colors.onPrimary, // Default text color
          minimumSize: const Size(120, 52.0), // Height 52dp
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
          ), // 24dp horizontal
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.extraLarge,
          ), // 12dp radius
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 16.0,
          ), // 16sp SemiBold
          elevation: 3.0,
          animationDuration: AppDurations.short, // Button press feedback
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary, // Text color
          minimumSize: const Size(0, 48.0), // Height 48dp
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m + 4.0,
          ), // 20dp horizontal
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.extraLarge,
          ), // 12dp radius
          side: BorderSide(color: colors.primary, width: 2.0), // 2dp border
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 14.0,
          ), // Can adjust button text size
          animationDuration: AppDurations.short,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary, // Text color
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 14.0),
          animationDuration: AppDurations.short,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.textSecondary,
          minimumSize: const Size(48.0, 48.0), // Min touch target
          padding: const EdgeInsets.all(
            AppSpacing.s,
          ), // Icon size 24dp, padding 12dp
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 6.0,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.circular, // ✅ Correct type
        ),
        sizeConstraints: BoxConstraints.tightFor(
          width: 56.0,
          height: 56.0,
        ), // Large FAB
      ),

      // Input Decoration Theme (Text Fields)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF5F5F5), // Normal fill color
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ), // 16dp horiz, 12dp vert
        border: OutlineInputBorder(
          borderRadius: AppBorderRadius.large, // 10dp radius
          borderSide: BorderSide(color: colors.borderDefault, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(color: colors.borderDefault, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(
            color: colors.borderFocus,
            width: 2.0,
          ), // 2dp focus border
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(
            color: colors.borderError,
            width: 2.0,
          ), // 2dp error border
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(color: colors.borderError, width: 2.0),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: colors.textHint,
        ), // Hint color for labels
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textHint),
        errorStyle: textTheme.bodySmall?.copyWith(color: colors.error),
        prefixIconColor: colors.textSecondary, // For icons in input field
        suffixIconColor: colors.textSecondary,
        // Helper text style will be derived from textTheme.bodySmall
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(
          color: colors.primary,
        ), // Focus label color
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 2.0,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.extraLarge,
        ), // 12dp radius
        margin: EdgeInsets.zero, // Default to no margin, apply with padding
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.textSecondary,
        elevation: 8.0,
        type:
            BottomNavigationBarType.fixed, // Use fixed for more items if needed
        selectedLabelStyle: textTheme.bodySmall?.copyWith(fontSize: 10.0),
        unselectedLabelStyle: textTheme.bodySmall?.copyWith(fontSize: 10.0),
        selectedIconTheme: const IconThemeData(size: 24.0),
        unselectedIconTheme: const IconThemeData(size: 24.0),
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        elevation: 24.0,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.xxl,
        ), // 16dp radius
        titleTextStyle: textTheme.displayMedium,
        contentTextStyle: textTheme.bodyMedium,
      ),

      // SnackBar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textPrimaryLight, // Dark background
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: textInverseWhite,
        ),
        actionTextColor: secondaryGreenLight, // Lighter green for action
        elevation: 6.0,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.medium,
        ), // 8dp
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: colors.background, // Unselected background
        selectedColor: colors.primary,
        labelStyle: textTheme.bodySmall?.copyWith(fontSize: 12.0),
        secondaryLabelStyle: textTheme.bodySmall?.copyWith(
          color: colors.onPrimary,
          fontSize: 12.0,
        ), // For selected chip label
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.xxl,
        ), // Pill shape 16dp
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s,
        ), // 12dp horizontal padding
        labelPadding: EdgeInsets.zero, // Adjust if icon/label spacing needed
        brightness: Brightness.light,
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1.0,
        space: AppSpacing.m, // Default vertical space around divider
      ),

      // Progress Indicator Theme
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.primary.withOpacity(0.2),
        circularTrackColor: colors.primary.withOpacity(0.2),
      ),

      // Page Transitions (Defaulting to Material for simple cross-platform)
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      tabBarTheme: TabBarThemeData(indicatorColor: colors.primary),

      // More component themes can be added as needed following this pattern
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    final AppColors colors = AppColors.dark;
    final TextTheme textTheme = _buildTextTheme(
      colors.textPrimary,
      colors.textSecondary,
    );

    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Poppins',
      primaryColor: colors.primary,
      canvasColor: colors.background,
      scaffoldBackgroundColor: colors.background,
      cardColor: colors.surface,
      dividerColor: colors.divider,
      hintColor: colors.textHint,
      indicatorColor: colors.primary,

      colorScheme: ColorScheme.dark(
        primary: colors.primary,
        primaryContainer: colors.primaryDark,
        onPrimary: colors.onPrimary,
        secondary: colors.secondary,
        secondaryContainer: colors.secondaryDark,
        onSecondary: colors.onSecondary,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        background: colors.background,
        onBackground: colors.textPrimary,
        error: colors.error,
        onError: colors.onPrimary,
        brightness: Brightness.dark,
      ),

      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: colors.onPrimary,
        displayColor: colors.onPrimary,
      ),

      // AppBar Theme (Dark Mode)
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface, // Dark surface for AppBar
        foregroundColor: colors.textPrimary, // White text on dark
        elevation: 0.0,
        toolbarHeight: 56.0,
        centerTitle: false,
        titleTextStyle: textTheme.displaySmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 18.0,
        ),
      ),

      // Button Themes (Dark Mode)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size(120, 52.0),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.extraLarge,
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16.0),
          elevation: 3.0,
          animationDuration: AppDurations.short,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          minimumSize: const Size(0, 48.0),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m + 4.0),
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.extraLarge,
          ),
          side: BorderSide(color: colors.primary, width: 2.0),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 14.0),
          animationDuration: AppDurations.short,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 14.0),
          animationDuration: AppDurations.short,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.textSecondary,
          minimumSize: const Size(48.0, 48.0),
          padding: const EdgeInsets.all(AppSpacing.s),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 6.0,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.circular, // ✅ Correct type
        ),
        sizeConstraints: BoxConstraints.tightFor(width: 56.0, height: 56.0),
      ),

      // Input Decoration Theme (Dark Mode)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceVariant, // Darker fill color
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        border: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(color: colors.borderDefault, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(color: colors.borderDefault, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(color: colors.borderFocus, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(color: colors.borderError, width: 2.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.large,
          borderSide: BorderSide(color: colors.borderError, width: 2.0),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: colors.textHint),
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textHint),
        errorStyle: textTheme.bodySmall?.copyWith(color: colors.error),
        prefixIconColor: colors.textSecondary,
        suffixIconColor: colors.textSecondary,
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(
          color: colors.primary,
        ),
      ),

      // Card Theme (Dark Mode)
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 2.0,
        shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.extraLarge),
        margin: EdgeInsets.zero,
      ),

      // Bottom Navigation Bar Theme (Dark Mode)
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.textSecondary,
        elevation: 8.0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: textTheme.bodySmall?.copyWith(fontSize: 10.0),
        unselectedLabelStyle: textTheme.bodySmall?.copyWith(fontSize: 10.0),
        selectedIconTheme: const IconThemeData(size: 24.0),
        unselectedIconTheme: const IconThemeData(size: 24.0),
      ),

      // Dialog Theme (Dark Mode)
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        elevation: 24.0,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.xxl,
        ), // 16dp radius
        titleTextStyle: textTheme.displayMedium,
        contentTextStyle: textTheme.bodyMedium,
      ),

      // SnackBar Theme (Dark Mode)
      snackBarTheme: SnackBarThemeData(
        backgroundColor:
            colors.surfaceVariant, // Slightly lighter dark background
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.textPrimary,
        ), // High emphasis text
        actionTextColor: colors.primary, // Primary color for action
        elevation: 6.0,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.medium,
        ), // 8dp
      ),

      // Chip Theme (Dark Mode)
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceVariant, // Unselected background
        selectedColor: colors.primary,
        labelStyle: textTheme.bodySmall?.copyWith(
          fontSize: 12.0,
          color: colors.textPrimary,
        ), // White text on unselected
        secondaryLabelStyle: textTheme.bodySmall?.copyWith(
          color: colors.onPrimary,
          fontSize: 12.0,
        ), // White text on selected
        shape: RoundedRectangleBorder(
          borderRadius: AppBorderRadius.xxl,
        ), // Pill shape 16dp
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
        labelPadding: EdgeInsets.zero,
        brightness: Brightness.dark,
      ),

      // Divider Theme (Dark Mode)
      dividerTheme: DividerThemeData(
        color: colors.divider, // SurfaceVariant or similar
        thickness: 1.0,
        space: AppSpacing.m,
      ),

      // Progress Indicator Theme (Dark Mode)
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.primary.withOpacity(0.2),
        circularTrackColor: colors.primary.withOpacity(0.2),
      ),

      // Page Transitions (Same as Light Mode)
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
