import 'package:material_ui/material_ui.dart';

/// Semantic colours for CaliPlan.
///
/// Widgets read these roles through `Theme.of(context).colors` instead of
/// hardcoding hex values. Both themes are two tonal maps of the same warm
/// stone and terracotta palette.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSunken,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.outline,
    required this.accent,
    required this.accentText,
    required this.accentHover,
    required this.onAccent,
    required this.cta,
    required this.onCta,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  static const AppColors dark = AppColors(
    canvas: Color(0xFF1C1D1A),
    surface: Color(0xFF252622),
    surfaceElevated: Color(0xFF30312C),
    surfaceSunken: Color(0xFF171815),
    textPrimary: Color(0xFFE9E3D8),
    textSecondary: Color(0xFFA6A197),
    divider: Color(0xFF3B3B35),
    outline: Color(0xFF7A7A6E),
    accent: Color(0xFFC56B4F),
    accentText: Color(0xFFD98265),
    accentHover: Color(0xFFD98265),
    onAccent: Color(0xFF1C1D1A),
    cta: Color(0xFFA95038),
    onCta: Color(0xFFFFFFFF),
    success: Color(0xFFA3C08F),
    onSuccess: Color(0xFF1C1D1A),
    successContainer: Color(0xFF2E3B2A),
    onSuccessContainer: Color(0xFFC9DDBB),
    error: Color(0xFFE8927F),
    onError: Color(0xFF1C1D1A),
    errorContainer: Color(0xFF5C2B22),
    onErrorContainer: Color(0xFFFFDAD3),
    warning: Color(0xFFE0B15C),
    onWarning: Color(0xFF1C1D1A),
    warningContainer: Color(0xFF4A3708),
    onWarningContainer: Color(0xFFF5E3B8),
  );

  static const AppColors light = AppColors(
    canvas: Color(0xFFF5F0E6),
    surface: Color(0xFFFBF8F1),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFEEE8DB),
    textPrimary: Color(0xFF1C1D1A),
    textSecondary: Color(0xFF5F5B52),
    divider: Color(0xFFD5CEC0),
    outline: Color(0xFF8A8274),
    accent: Color(0xFFA95038),
    accentText: Color(0xFFA95038),
    accentHover: Color(0xFF8E4029),
    onAccent: Color(0xFFFFFFFF),
    cta: Color(0xFFA95038),
    onCta: Color(0xFFFFFFFF),
    success: Color(0xFF3F6B3A),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDDEBD4),
    onSuccessContainer: Color(0xFF23401F),
    error: Color(0xFFA33A2B),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBDAD3),
    onErrorContainer: Color(0xFF5C2B22),
    warning: Color(0xFF7A5A12),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFF5E3B8),
    onWarningContainer: Color(0xFF4A3708),
  );

  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSunken;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final Color outline;
  final Color accent;
  final Color accentText;
  final Color accentHover;
  final Color onAccent;
  final Color cta;
  final Color onCta;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSunken,
    Color? textPrimary,
    Color? textSecondary,
    Color? divider,
    Color? outline,
    Color? accent,
    Color? accentText,
    Color? accentHover,
    Color? onAccent,
    Color? cta,
    Color? onCta,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      divider: divider ?? this.divider,
      outline: outline ?? this.outline,
      accent: accent ?? this.accent,
      accentText: accentText ?? this.accentText,
      accentHover: accentHover ?? this.accentHover,
      onAccent: onAccent ?? this.onAccent,
      cta: cta ?? this.cta,
      onCta: onCta ?? this.onCta,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) {
      return this;
    }
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      cta: Color.lerp(cta, other.cta, t)!,
      onCta: Color.lerp(onCta, other.onCta, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onErrorContainer: Color.lerp(
        onErrorContainer,
        other.onErrorContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
    );
  }
}

/// Convenience lookup so widgets can write `context.colors.accent`.
extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
