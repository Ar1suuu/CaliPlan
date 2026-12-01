import 'dart:math' as math;

import 'package:caliplan/ui/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG relative luminance for a colour.
double _luminance(Color color) {
  final argb = color.toARGB32();

  double channel(int shift) {
    final value = ((argb >> shift) & 0xFF) / 255;
    return value <= 0.04045
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0);
}

double _contrast(Color a, Color b) {
  final first = _luminance(a);
  final second = _luminance(b);
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('AppColors contrast', () {
    for (final entry in {
      'dark': AppColors.dark,
      'light': AppColors.light,
    }.entries) {
      final name = entry.key;
      final colors = entry.value;

      void expectReadable(Color foreground, Color background, String label) {
        final ratio = _contrast(foreground, background);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '$name $label contrast is ${ratio.toStringAsFixed(2)}:1',
        );
      }

      void expectInteractive(Color foreground, Color background, String label) {
        final ratio = _contrast(foreground, background);
        expect(
          ratio,
          greaterThanOrEqualTo(3),
          reason: '$name $label contrast is ${ratio.toStringAsFixed(2)}:1',
        );
      }

      test('$name text passes on both surface tiers', () {
        for (final surface in [colors.surface, colors.surfaceElevated]) {
          expectReadable(colors.textPrimary, surface, 'textPrimary');
          expectReadable(colors.textSecondary, surface, 'textSecondary');
          expectReadable(colors.accentText, surface, 'accentText');
        }
      });

      test('$name status colours pass on surface', () {
        for (final status in [colors.success, colors.error, colors.warning]) {
          expectReadable(status, colors.surface, 'status');
        }
      });

      test('$name status containers pass', () {
        expectReadable(
          colors.onSuccessContainer,
          colors.successContainer,
          'onSuccessContainer',
        );
        expectReadable(
          colors.onErrorContainer,
          colors.errorContainer,
          'onErrorContainer',
        );
        expectReadable(
          colors.onWarningContainer,
          colors.warningContainer,
          'onWarningContainer',
        );
      });

      test('$name accent and CTA labels pass', () {
        expectReadable(colors.onAccent, colors.accent, 'onAccent');
        expectReadable(colors.onCta, colors.cta, 'onCta');
        expectReadable(colors.onSuccess, colors.success, 'onSuccess');
        expectReadable(colors.onError, colors.error, 'onError');
        expectReadable(colors.onWarning, colors.warning, 'onWarning');
      });

      test('$name interactive outline meets 3:1', () {
        expectInteractive(colors.outline, colors.surface, 'outline');
        expectInteractive(colors.outline, colors.surfaceElevated, 'outline');
      });
    }
  });
}
