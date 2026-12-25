import 'package:flutter/material.dart';

import '../tokens/tokens.dart';
import '../widgets/mt_motion.dart';
import 'glass.dart';

/// Theme extension: carries the Wahaj palette to every widget through
/// `MTThemeX.of(context)` instead of any literal colour (rule 5).
class MTThemeX extends ThemeExtension<MTThemeX> {
  const MTThemeX({required this.palette, required this.variant});

  final MTPalette palette;
  final MTVariant variant;

  static MTThemeX of(BuildContext context) =>
      Theme.of(context).extension<MTThemeX>()!;

  @override
  MTThemeX copyWith({MTPalette? palette, MTVariant? variant}) => MTThemeX(
    palette: palette ?? this.palette,
    variant: variant ?? this.variant,
  );

  @override
  MTThemeX lerp(MTThemeX? other, double t) => t < 0.5 ? this : other ?? this;
}

/// The Wahaj theme. **A documented lesson**: the five surfaceContainer*
/// roles must be set explicitly, or Material 3 imposes its own greys over
/// the cream ground.
///
/// [dynamicScheme] is the system's Material You scheme for this
/// brightness, when the user turned it on and the phone has one: its
/// primary family replaces the accent (see [MTPalette.withAccent]).
ThemeData mtTheme(
  MTVariant variant,
  Brightness brightness, {
  ColorScheme? dynamicScheme,
  MTAccent? accent,
  bool glass = false,
}) {
  final isDark = brightness == Brightness.dark;
  final base = MTPalette.of(variant, brightness);
  // Material You wins over a chosen accent: it is the more specific wish.
  final MTPalette tintedP;
  if (dynamicScheme != null) {
    tintedP = base.withAccent(
      accent: dynamicScheme.primary,
      onAccent: dynamicScheme.onPrimary,
      accentSoft: dynamicScheme.primaryContainer,
      accentInk: dynamicScheme.onPrimaryContainer,
    );
  } else if (accent != null) {
    final a = isDark ? accent.dark : accent.light;
    tintedP = base.withAccent(
      accent: a,
      onAccent: a.computeLuminance() > 0.45
          ? const Color(0xFF1A1A1A)
          : const Color(0xFFFFFFFF),
      accentSoft: isDark ? accent.containerDark : accent.containerLight,
      accentInk: isDark
          ? Color.lerp(accent.dark, Colors.white, 0.35)!
          : accent.light,
    );
  } else {
    tintedP = base;
  }
  final p = glass ? tintedP.withGlass() : tintedP;
  final tinted = dynamicScheme != null || accent != null;

  // The warm surface ladder, derived from bg to card to cardAlt at the
  // palette's own hue.
  // A neutral grey ladder from the ground up (Hazel's look: no hue in the
  // greys, so the thumbnails carry all the colour).
  // Glass (Hazel): translucent surfaces over the glow ground, except the
  // container sheets and dialogs sit on, which stays opaque.
  final ink = isDark ? Colors.white : const Color(0xFF111113);
  final (lowest, low, container, high, highest) = glass
      ? (
          ink.withValues(alpha: isDark ? 0.02 : 0.015),
          ink.withValues(alpha: isDark ? 0.035 : 0.03),
          isDark ? const Color(0xFF111318) : const Color(0xFFF2F2F3),
          ink.withValues(alpha: isDark ? 0.085 : 0.065),
          ink.withValues(alpha: isDark ? 0.11 : 0.085),
        )
      : isDark
      ? (
          const Color(0xFF000000),
          const Color(0xFF0E0E10),
          const Color(0xFF151517),
          const Color(0xFF1C1C1F),
          const Color(0xFF242428),
        )
      : (
          const Color(0xFFFFFFFF),
          const Color(0xFFF7F7F8),
          const Color(0xFFF2F2F3),
          const Color(0xFFEBEBED),
          const Color(0xFFE3E3E6),
        );

  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.accent,
    onPrimary: p.onAccent,
    primaryContainer: p.accentSoft,
    onPrimaryContainer: p.accentInk,
    secondary: p.offline,
    onSecondary: p.bg,
    secondaryContainer: p.offlineSoft,
    onSecondaryContainer: p.offlineInk,
    tertiary: p.favorite,
    onTertiary: p.favoriteSoft,
    error: p.err,
    onError: p.bg,
    surface: p.bg,
    onSurface: p.ink,
    onSurfaceVariant: p.ink2,
    outline: p.line2,
    outlineVariant: p.line,
    surfaceContainerLowest: lowest,
    surfaceContainerLow: low,
    surfaceContainer: container,
    surfaceContainerHigh: high,
    surfaceContainerHighest: highest,
    inverseSurface: p.miniBg,
    onInverseSurface: p.miniInk,
    inversePrimary: p.accentSoft,
    shadow: const Color(0xFF000000),
    scrim: p.ink.withValues(alpha: 0.5),
  );

  TextStyle display(double size, FontWeight weight) => TextStyle(
    fontFamily: MTType.display,
    package: MTType.package,
    fontWeight: weight,
    fontSize: size,
    color: p.ink,
    height: 1.4,
  );
  TextStyle body(double size, FontWeight weight, {Color? color}) => TextStyle(
    fontFamily: MTType.body,
    package: MTType.package,
    fontWeight: weight,
    fontSize: size,
    color: color ?? p.ink,
    height: 1.55,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: glass ? Colors.transparent : p.bg,
    fontFamily: 'packages/${MTType.package}/${MTType.body}',
    splashFactory: InkSparkle.splashFactory,
    // Screen transitions slide horizontally and respect the text direction,
    // instead of the default vertical rise that says nothing about how the
    // two screens relate.
    pageTransitionsTheme: mtPageTransitionsTheme,
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    textTheme: TextTheme(
      headlineLarge: display(24, FontWeight.w700),
      headlineMedium: display(20, FontWeight.w700),
      titleLarge: display(17, FontWeight.w700),
      titleMedium: display(14, FontWeight.w700),
      titleSmall: display(12.5, FontWeight.w500),
      bodyLarge: body(15, FontWeight.w400),
      bodyMedium: body(13.5, FontWeight.w400),
      bodySmall: body(11.5, FontWeight.w400, color: p.ink3),
      labelLarge: body(13.5, FontWeight.w700),
      labelMedium: body(12.5, FontWeight.w500),
      labelSmall: body(10.5, FontWeight.w500, color: p.ink3),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: glass ? Colors.transparent : p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: display(24, FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      color: p.card,
      elevation: 0,
      // Surfaces are told apart by their grey, not by an outline.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MTRadius.card),
      ),
      margin: EdgeInsets.zero,
    ),
    chipTheme: ChipThemeData(
      // Filled grey pills; the selected one turns to the ink colour.
      backgroundColor: p.card,
      selectedColor: p.accent,
      side: BorderSide.none,
      // **Label colour follows the state** (full review 2026-09-02): a
      // selected chip is painted with `p.ink` as its background and its
      // label was `p.ink2`, dark ink on dark ink, so **a selected tag could
      // not be read**. Screens that passed their own `labelStyle` were
      // hiding the defect; the tags sheet, which uses a bare `FilterChip`,
      // exposed it.
      labelStyle: body(12.5, FontWeight.w500).copyWith(
        color: WidgetStateColor.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.onAccent : p.ink2,
        ),
      ),
      checkmarkColor: p.onAccent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MTRadius.chip),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: MTSpace.md,
        vertical: MTSpace.xs,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      hintStyle: body(13.5, FontWeight.w400, color: p.ink3),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: MTSpace.lg,
        vertical: MTSpace.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(MTRadius.field),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(MTRadius.field),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(MTRadius.field),
        borderSide: BorderSide(color: p.accent, width: 1.4),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        textStyle: body(13.5, FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MTRadius.fab),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: MTSpace.xl,
          vertical: MTSpace.md,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        backgroundColor: p.card,
        side: BorderSide.none,
        textStyle: body(13.5, FontWeight.w700),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(
          horizontal: MTSpace.xl,
          vertical: MTSpace.md,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.ink,
        textStyle: body(13.5, FontWeight.w700),
        shape: const StadiumBorder(),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.onAccent : p.ink3,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.accent : high,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.ink2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MTRadius.card),
      ),
    ),
    // Under glass, sheets and dialogs stay opaque (Hazel paints them on a
    // near-solid base): a translucent one shows the screen behind through
    // its text.
    dialogTheme: DialogThemeData(
      backgroundColor: glass ? container : p.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MTRadius.cardLg),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.ink,
      linearTrackColor: high,
      circularTrackColor: Colors.transparent,
    ),
    // Material 3 tints the selected state with secondaryContainer, which is
    // the olive that means "offline" in this design language (log §4).
    // Corrected to the accent colour.
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.accent : p.card,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.onAccent : p.ink2,
        ),
        side: const WidgetStatePropertyAll(BorderSide.none),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        textStyle: WidgetStatePropertyAll(body(13, FontWeight.w500)),
      ),
    ),
    // Hazel's bar: icons only, the current one sitting in a grey circle.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: glass ? ink.withValues(alpha: 0.04) : p.bg,
      // The current tab's circle takes the accent's soft tone, so Material
      // You shows there too; by default it is a neutral grey.
      indicatorColor: tinted ? p.accentSoft : highest,
      indicatorShape: const CircleBorder(),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
      height: 64,
      labelTextStyle: WidgetStatePropertyAll(
        body(11.5, FontWeight.w500, color: p.ink2),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? (tinted ? p.accentInk : p.ink)
              : p.ink3,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: glass ? container : (isDark ? low : p.bg),
      surfaceTintColor: Colors.transparent,
      // **One drag handle for all eighteen sheets** (review 2026-09-02: not
      // a single sheet had one). Setting it in the theme rather than in
      // each sheet is what stops the nineteenth sheet from being built
      // without one, which is exactly how an interface starts to look
      // assembled from different eras.
      showDragHandle: true,
      dragHandleColor: p.line2,
      dragHandleSize: const Size(38, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MTRadius.sheet),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.miniBg,
      contentTextStyle: body(13.5, FontWeight.w500, color: p.miniInk),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MTRadius.card),
      ),
    ),
    extensions: [MTThemeX(palette: p, variant: variant)],
  );
}
