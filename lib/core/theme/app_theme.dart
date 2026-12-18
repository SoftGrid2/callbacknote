import 'package:flutter/material.dart';

import '../widgets/app_icon.dart';

/// Every colour, text style, spacing and radius of the app is defined here.

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class AppRadius {
  static const control = BorderRadius.all(Radius.circular(12));
  static const card = BorderRadius.all(Radius.circular(16));
  static const badge = BorderRadius.all(Radius.circular(12));
  static const pill = BorderRadius.all(Radius.circular(100));
  static const sheet = BorderRadius.vertical(top: Radius.circular(20));
}

abstract final class AppSizes {
  static const double icon = 22;
  static const double smallIcon = 16;
  static const double badge = 40;
  static const double touchTarget = 48;
  static const double button = 52;

  /// At this width and above, the navigation rail replaces the bottom bar.
  static const double railBreakpoint = 600;
  static const double maxContentWidth = 720;

  /// At this width and above, History shows the list and the details side by
  /// side.
  static const double detailBreakpoint = 840;
}

/// Motion is short and only for state changes. With Android's "Remove
/// animations" setting on, there is none.
abstract final class AppMotion {
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// The length of a state change, or zero when animations are off.
  static Duration of(
    BuildContext context, [
    Duration length = AppTheme.stateChange,
  ]) => reduced(context) ? Duration.zero : length;

  static const curve = Curves.easeOutCubic;

  /// For bottom sheets. Null keeps the default, which is 250 ms in and 200 out.
  static AnimationStyle? sheet(BuildContext context) =>
      reduced(context) ? AnimationStyle.noAnimation : null;

  /// For dialogs. Null keeps the default fade of 150 ms.
  static AnimationStyle? dialog(BuildContext context) =>
      reduced(context) ? AnimationStyle.noAnimation : null;
}

/// Android's page transition, including the predictive back gesture, but
/// 200 ms long, and none when animations are turned off.
class AppPageTransitions extends PredictiveBackPageTransitionsBuilder {
  const AppPageTransitions();

  @override
  Duration get transitionDuration => AppTheme.stateChange;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;
    return super.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.text,
    required this.secondaryText,
    required this.primary,
    required this.onPrimary,
    required this.success,
    required this.error,
    required this.warningIcon,
    required this.primarySoft,
    required this.successSoft,
    required this.errorSoft,
    required this.warningSoft,
    required this.neutralSoft,
  });

  static const light = AppColors(
    background: Color(0xFFF6F7F6),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFDDE2E0),
    text: Color(0xFF17211F),
    secondaryText: Color(0xFF5B6764),
    primary: Color(0xFF0F4C5C),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF1E7A46),
    error: Color(0xFFB3372B),
    warningIcon: Color(0xFFC9821B),
    primarySoft: Color(0xFFE3EDF0),
    successSoft: Color(0xFFE6F2EA),
    errorSoft: Color(0xFFFAE9E7),
    warningSoft: Color(0xFFFBF0DF),
    neutralSoft: Color(0xFFEDF0EF),
  );

  static const dark = AppColors(
    background: Color(0xFF101615),
    surface: Color(0xFF18201F),
    border: Color(0xFF2C3735),
    text: Color(0xFFE8EDEB),
    secondaryText: Color(0xFFA3B0AC),
    primary: Color(0xFF7FC4D3),
    onPrimary: Color(0xFF06272F),
    success: Color(0xFF6CC592),
    error: Color(0xFFF08A7E),
    warningIcon: Color(0xFFE5AD55),
    primarySoft: Color(0xFF1B3237),
    successSoft: Color(0xFF1A3024),
    errorSoft: Color(0xFF3A2321),
    warningSoft: Color(0xFF362C1C),
    neutralSoft: Color(0xFF222B2A),
  );

  final Color background;
  final Color surface;
  final Color border;
  final Color text;
  final Color secondaryText;
  final Color primary;
  final Color onPrimary;
  final Color success;
  final Color error;

  /// For icons only. Its contrast is too low for text.
  final Color warningIcon;

  /// Quiet backgrounds behind icons and status labels. Text in the matching
  /// colour keeps 4.5:1 on them.
  final Color primarySoft;
  final Color successSoft;
  final Color errorSoft;
  final Color warningSoft;
  final Color neutralSoft;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      text: mix(text, other.text),
      secondaryText: mix(secondaryText, other.secondaryText),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      success: mix(success, other.success),
      error: mix(error, other.error),
      warningIcon: mix(warningIcon, other.warningIcon),
      primarySoft: mix(primarySoft, other.primarySoft),
      successSoft: mix(successSoft, other.successSoft),
      errorSoft: mix(errorSoft, other.errorSoft),
      warningSoft: mix(warningSoft, other.warningSoft),
      neutralSoft: mix(neutralSoft, other.neutralSoft),
    );
  }
}

/// Names from the design, so screens do not use Material's names.
extension AppTextStyles on TextTheme {
  TextStyle get screenTitle => headlineSmall!;
  TextStyle get sectionHeading => titleMedium!;
  TextStyle get body => bodyLarge!;
  TextStyle get listTitle => titleSmall!;
  TextStyle get secondary => bodyMedium!;
  TextStyle get label => labelLarge!;

  /// Small headings above a group of rows.
  TextStyle get groupLabel => labelMedium!;
  TextStyle get statValue => displayLarge!;
}

extension TabularFigures on TextStyle {
  /// Digits of equal width, for counts and times.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;

  double get pagePadding =>
      MediaQuery.sizeOf(this).width >= AppSizes.railBreakpoint
      ? AppSpacing.xl
      : AppSpacing.lg;
}

abstract final class AppTheme {
  static const stateChange = Duration(milliseconds: 200);

  static final ThemeData light = _build(AppColors.light, Brightness.light);
  static final ThemeData dark = _build(AppColors.dark, Brightness.dark);

  static TextTheme _textTheme(AppColors c) {
    TextStyle style(double size, FontWeight weight, [Color? color]) =>
        TextStyle(
          fontFamily: 'Mukta',
          fontSize: size,
          fontWeight: weight,
          height: 1.4,
          letterSpacing: 0,
          color: color ?? c.text,
        );
    final title = style(26, FontWeight.w600).copyWith(height: 1.25);
    final section = style(17, FontWeight.w600);
    final body = style(16, FontWeight.w400);
    final secondary = style(14, FontWeight.w400, c.secondaryText);
    final small = style(13, FontWeight.w400, c.secondaryText);
    return TextTheme(
      displayLarge: style(28, FontWeight.w600).copyWith(height: 1.1),
      displayMedium: title,
      displaySmall: title,
      headlineLarge: title,
      headlineMedium: title,
      headlineSmall: title,
      titleLarge: section,
      titleMedium: section,
      titleSmall: style(16, FontWeight.w500),
      bodyLarge: body,
      bodyMedium: secondary,
      bodySmall: small,
      labelLarge: style(15, FontWeight.w600),
      labelMedium: style(14, FontWeight.w600, c.secondaryText),
      labelSmall: small,
    );
  }

  static ThemeData _build(AppColors c, Brightness brightness) {
    final text = _textTheme(c);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.surface,
      onPrimaryContainer: c.text,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      secondaryContainer: c.border,
      onSecondaryContainer: c.text,
      error: c.error,
      onError: c.surface,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.secondaryText,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.surface,
      surfaceTint: Colors.transparent,
      outline: c.secondaryText,
      outlineVariant: c.border,
      inverseSurface: c.text,
      onInverseSurface: c.background,
      inversePrimary: c.border,
    );
    const controlShape = RoundedRectangleBorder(
      borderRadius: AppRadius.control,
    );
    const buttonSize = Size(AppSizes.touchTarget, AppSizes.touchTarget);
    const mainButtonSize = Size(AppSizes.touchTarget, AppSizes.button);
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.xl,
      vertical: AppSpacing.sm,
    );
    OutlineInputBorder input(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: color, width: width),
        );
    WidgetStateProperty<T> whenSelected<T>(T selected, T other) =>
        WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? selected : other,
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      fontFamily: 'Mukta',
      textTheme: text,
      extensions: [c],
      iconTheme: IconThemeData(size: AppSizes.icon, color: c.secondaryText),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: AppPageTransitions()},
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: mainButtonSize,
          elevation: 0,
          padding: buttonPadding,
          shape: controlShape,
          textStyle: text.label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: controlShape,
          foregroundColor: c.primary,
          side: BorderSide(color: c.secondaryText),
          textStyle: text.label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonSize,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: controlShape,
          textStyle: text.label,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        border: input(c.secondaryText),
        enabledBorder: input(c.secondaryText),
        focusedBorder: input(c.primary, 2),
        errorBorder: input(c.error),
        focusedErrorBorder: input(c.error, 2),
        helperMaxLines: 4,
        errorMaxLines: 3,
        helperStyle: text.secondary,
        errorStyle: text.secondary.copyWith(color: c.error),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primarySoft,
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        height: 72,
        labelTextStyle: whenSelected(
          text.labelMedium!.copyWith(
            color: c.primary,
            fontWeight: FontWeight.w600,
          ),
          text.labelMedium!,
        ),
        iconTheme: whenSelected(
          IconThemeData(size: 24, color: c.primary),
          IconThemeData(size: 24, color: c.secondaryText),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primarySoft,
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        selectedLabelTextStyle: text.labelMedium!.copyWith(
          color: c.primary,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: text.labelMedium,
        selectedIconTheme: IconThemeData(size: 24, color: c.primary),
        unselectedIconTheme: IconThemeData(size: 24, color: c.secondaryText),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const AppIcon(AppIcons.back),
        closeButtonIconBuilder: (_) => const AppIcon(AppIcons.close),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.screenTitle,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
        titleTextStyle: text.sectionHeading,
        contentTextStyle: text.body,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.background,
        showDragHandle: true,
        dragHandleColor: c.border,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: controlShape,
        backgroundColor: c.text,
        contentTextStyle: text.body.copyWith(color: c.background),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: whenSelected(c.onPrimary, c.secondaryText),
        trackColor: whenSelected(c.primary, c.neutralSoft),
        trackOutlineColor: whenSelected(Colors.transparent, c.secondaryText),
        trackOutlineWidth: const WidgetStatePropertyAll(1.5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.primary,
        disabledColor: c.neutralSoft,
        checkmarkColor: c.onPrimary,
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.secondaryText,
          ),
        ),
        shape: const StadiumBorder(),
        labelStyle: text.label.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? c.onPrimary : c.text,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        showCheckmark: true,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.primary,
        unselectedLabelColor: c.secondaryText,
        labelStyle: text.label,
        unselectedLabelStyle: text.label,
        indicatorColor: c.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: c.border,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.control,
          side: BorderSide(color: c.border),
        ),
        textStyle: text.body,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.primarySoft,
        circularTrackColor: Colors.transparent,
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: text.listTitle,
        subtitleTextStyle: text.secondary,
        iconColor: c.secondaryText,
      ),
    );
  }
}
