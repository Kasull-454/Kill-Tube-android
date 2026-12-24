import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mt_ui/mt_ui.dart';

import 'di.dart';
import 'features/settings/auto_switch.dart';
import 'router.dart';

/// The Kill-Tube root: the Wahaj theme in Super's identity, plus
/// localisation and the router.
class SuperApp extends ConsumerWidget {
  const SuperApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final localeCode = ref.watch(settingsProvider.select((s) => s.localeCode));
    final materialYou = ref.watch(
      settingsProvider.select((s) => s.materialYou),
    );
    final glass = ref.watch(settingsProvider.select((s) => s.glass));
    final glassStyle = MTGlassStyle.fromKey(
      ref.watch(settingsProvider.select((s) => s.glassStyle)),
    );
    final accent = MTAccent.byName(
      ref.watch(settingsProvider.select((s) => s.accentName)),
    );
    // It lives for the life of the app rather than of a screen: a network
    // change must be caught wherever the user is, including when the app
    // was in the background and comes back.
    ref.watch(autoSwitchProvider);

    // The system's Material You schemes are null before Android 12; the app
    // then keeps its own accent even with the setting on.
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) => MaterialApp.router(
        title: 'Kill-Tube',
        debugShowCheckedModeBanner: false,
        theme: mtTheme(
          MTVariant.superApp,
          Brightness.light,
          dynamicScheme: materialYou ? lightDynamic : null,
          accent: accent,
          glass: glass,
        ),
        darkTheme: mtTheme(
          MTVariant.superApp,
          Brightness.dark,
          dynamicScheme: materialYou ? darkDynamic : null,
          accent: accent,
          glass: glass,
        ),
        themeMode: themeMode,
        locale: localeCode == null ? null : Locale(localeCode),
        localizationsDelegates: MTLocalizations.localizationsDelegates,
        supportedLocales: MTLocalizations.supportedLocales,
        localeListResolutionCallback: mtLocaleResolution,
        routerConfig: router,
        // **The system bars follow the theme**, without the contrast scrim
        // Android imposes behind the three navigation buttons, which cuts
        // across
        // the colour of the bottom bar.
        builder: (context, child) {
          Widget body = MTSystemBars(child: child ?? const SizedBox.shrink());
          if (glass) {
            // The glow ground behind every screen; the theme makes the
            // scaffolds transparent so it shows through.
            final theme = Theme.of(context);
            final dark = theme.brightness == Brightness.dark;
            body = MTGlassBackground(
              dark: dark,
              palette: mtGlassPalette(
                glassStyle,
                dark: dark,
                accent: theme.colorScheme.primary,
                wallpaper: dark ? darkDynamic : lightDynamic,
              ),
              child: body,
            );
          }
          return body;
        },
      ),
    );
  }
}
