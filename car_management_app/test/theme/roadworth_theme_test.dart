import 'dart:math' as math;

import 'package:car_management_app/theme/roadworth_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light and dark palettes meet text contrast requirements', () {
    for (final theme in [RoadWorthTheme.light(), RoadWorthTheme.dark()]) {
      final scheme = theme.colorScheme;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, scheme.brightness);
      expect(
        _contrastRatio(scheme.onSurface, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onSurfaceVariant, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      for (final surface in [
        scheme.surfaceContainerLowest,
        scheme.surfaceContainerLow,
        scheme.surfaceContainer,
        scheme.surfaceContainerHigh,
      ]) {
        expect(
          _contrastRatio(scheme.onSurface, surface),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });
}

double _contrastRatio(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter = math.max(firstLuminance, secondLuminance);
  final darker = math.min(firstLuminance, secondLuminance);
  return (lighter + 0.05) / (darker + 0.05);
}
