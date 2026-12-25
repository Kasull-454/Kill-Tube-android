import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mt_ui/mt_ui.dart';

void main() {
  test('a chosen accent becomes the primary colour in each theme', () {
    final violet = MTAccent.byName('Violet')!;
    expect(
      mtTheme(
        MTVariant.superApp,
        Brightness.dark,
        accent: violet,
      ).colorScheme.primary,
      violet.dark,
    );
    expect(
      mtTheme(
        MTVariant.superApp,
        Brightness.light,
        accent: violet,
      ).colorScheme.primary,
      violet.light,
    );
  });

  test('Material You wins over a chosen accent', () {
    final dynamic = ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: Brightness.dark,
    );
    final theme = mtTheme(
      MTVariant.superApp,
      Brightness.dark,
      dynamicScheme: dynamic,
      accent: MTAccent.byName('Pink'),
    );
    expect(theme.colorScheme.primary, dynamic.primary);
  });

  test(
    'glass makes the scaffolds transparent and the surfaces translucent',
    () {
      final theme = mtTheme(MTVariant.superApp, Brightness.dark, glass: true);
      expect(theme.scaffoldBackgroundColor, Colors.transparent);
      expect(theme.colorScheme.surfaceContainerHigh.a, lessThan(1));
      // Sheets and dialogs still sit on something opaque.
      expect(theme.colorScheme.surfaceContainer.a, 1);
      expect(theme.bottomSheetTheme.backgroundColor!.a, 1);
      expect(theme.dialogTheme.backgroundColor!.a, 1);
    },
  );

  test('every glass style has four colours, softer in light mode', () {
    for (final s in MTGlassStyle.values) {
      final dark = mtGlassPalette(s, dark: true, accent: Colors.blue);
      final light = mtGlassPalette(s, dark: false, accent: Colors.blue);
      expect(dark, hasLength(4), reason: s.name);
      expect(
        light.first.computeLuminance(),
        greaterThanOrEqualTo(dark.first.computeLuminance()),
        reason: s.name,
      );
    }
    expect(MTGlassStyle.fromKey('nope'), MTGlassStyle.nebula);
  });

  testWidgets('the glass ground and the wavy badge draw', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: mtTheme(MTVariant.superApp, Brightness.dark, glass: true),
        home: MTGlassBackground(
          dark: true,
          palette: mtGlassPalette(
            MTGlassStyle.nebula,
            dark: true,
            accent: Colors.blue,
          ),
          child: const Scaffold(
            body: Center(child: MTScallopBadge(icon: Icons.download_rounded)),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.download_rounded), findsOneWidget);
  });
}
