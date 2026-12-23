import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mt_ui/mt_ui.dart';

/// Material You (after Hazel's "Wallpaper" style): the wallpaper gives the
/// accent, and nothing else changes.
void main() {
  for (final brightness in Brightness.values) {
    test('a dynamic scheme replaces the accent only ($brightness)', () {
      final dynamicScheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF2E7DFF),
        brightness: brightness,
      );
      final plain = mtTheme(MTVariant.superApp, brightness);
      final tinted = mtTheme(
        MTVariant.superApp,
        brightness,
        dynamicScheme: dynamicScheme,
      );
      expect(tinted.colorScheme.primary, dynamicScheme.primary);
      expect(tinted.colorScheme.onPrimary, dynamicScheme.onPrimary);
      expect(
        tinted.colorScheme.primaryContainer,
        dynamicScheme.primaryContainer,
      );
      expect(tinted.colorScheme.surface, plain.colorScheme.surface);
      expect(tinted.scaffoldBackgroundColor, plain.scaffoldBackgroundColor);
      final p = tinted.extension<MTThemeX>()!.palette;
      expect(p.favorite, MTPalette.of(MTVariant.superApp, brightness).favorite);
      expect(p.offline, MTPalette.of(MTVariant.superApp, brightness).offline);
    });
  }
}
