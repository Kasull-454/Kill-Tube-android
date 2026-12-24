// Ported from Hazel - https://github.com/SibtainOcn/Hazel
// Copyright (C) 2026 SibtainOcn
// SPDX-License-Identifier: GPL-3.0-or-later
// Additional terms under GPLv3 section 7 apply, see Hazel's NOTICE.
//
// The glass styles, their palettes, the glow layout and the accent colours
// come from Hazel's ui/theme/Glass.kt and ui/theme/Color.kt, by SibtainOcn,
// rewritten in Flutter for Kill-Tube (a different app, not Hazel).

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The colour family behind the glass: four glows painted over a dark (or
/// light) ground. [wallpaper] takes the system's Material You colours;
/// [accent] derives four hues from the chosen accent.
enum MTGlassStyle {
  aurora,
  ocean,
  accent,
  wallpaper,
  sunset,
  nebula,
  forest,
  mono,
  rose,
  ember,
  lagoon,
  dusk,
  sand;

  static const fallback = MTGlassStyle.nebula;

  static MTGlassStyle fromKey(String? key) =>
      values.firstWhere((s) => s.name == key, orElse: () => fallback);

  /// The name shown in the picker: the same in every language, as in Hazel.
  String get label => name[0].toUpperCase() + name.substring(1);
}

const _auroraDark = [
  Color(0xFF16B8E6),
  Color(0xFF3D5BFF),
  Color(0xFFFF4FA8),
  Color(0xFFFFAE2C),
];
const _auroraLight = [
  Color(0xFF7FDCFF),
  Color(0xFF9DB0FF),
  Color(0xFFFFB3D6),
  Color(0xFFFFD59A),
];

const Map<MTGlassStyle, List<Color>> _fixed = {
  MTGlassStyle.sunset: [
    Color(0xFFFF6B35),
    Color(0xFFFF2E63),
    Color(0xFFA239CA),
    Color(0xFFFFC93C),
  ],
  MTGlassStyle.ocean: [
    Color(0xFF00C9A7),
    Color(0xFF0077FF),
    Color(0xFF00B4D8),
    Color(0xFF7AE7C7),
  ],
  MTGlassStyle.nebula: [
    Color(0xFF8B5CF6),
    Color(0xFF4F46E5),
    Color(0xFFE040FB),
    Color(0xFF38BDF8),
  ],
  MTGlassStyle.forest: [
    Color(0xFF10B981),
    Color(0xFF15803D),
    Color(0xFF84CC16),
    Color(0xFF2DD4BF),
  ],
  MTGlassStyle.mono: [
    Color(0xFF9AA0AA),
    Color(0xFF6B7280),
    Color(0xFFC9CED6),
    Color(0xFF4B5563),
  ],
  MTGlassStyle.rose: [
    Color(0xFFFF7EB3),
    Color(0xFFC084FC),
    Color(0xFFFFB4A2),
    Color(0xFFE879F9),
  ],
  MTGlassStyle.ember: [
    Color(0xFFEF4444),
    Color(0xFFF97316),
    Color(0xFFB91C1C),
    Color(0xFFF59E0B),
  ],
  MTGlassStyle.lagoon: [
    Color(0xFF06B6D4),
    Color(0xFF99F6E4),
    Color(0xFF22D3EE),
    Color(0xFF5EEAD4),
  ],
  MTGlassStyle.dusk: [
    Color(0xFF7C3AED),
    Color(0xFF1E3A8A),
    Color(0xFFFB923C),
    Color(0xFFA78BFA),
  ],
  MTGlassStyle.sand: [
    Color(0xFFD6A35C),
    Color(0xFFE8C9A0),
    Color(0xFFB7791F),
    Color(0xFFF3D9B1),
  ],
};

Color _shiftHue(Color c, double degrees) {
  final hsv = HSVColor.fromColor(c);
  return hsv.withHue((hsv.hue + degrees + 360) % 360).toColor();
}

List<Color> _accentPalette(Color accent) => [
  accent,
  _shiftHue(accent, 30),
  _shiftHue(accent, -35),
  _shiftHue(accent, 160),
];

/// The four glow colours for [style]. In light mode they are softened
/// toward white, as Hazel does.
List<Color> mtGlassPalette(
  MTGlassStyle style, {
  required bool dark,
  required Color accent,
  ColorScheme? wallpaper,
}) {
  final List<Color> base;
  switch (style) {
    case MTGlassStyle.aurora:
      return dark ? _auroraDark : _auroraLight;
    case MTGlassStyle.accent:
      base = _accentPalette(accent);
    case MTGlassStyle.wallpaper:
      if (wallpaper == null) return dark ? _auroraDark : _auroraLight;
      base = [
        wallpaper.primary,
        wallpaper.tertiary,
        wallpaper.secondary,
        wallpaper.inversePrimary,
      ];
    default:
      base = _fixed[style]!;
  }
  return dark
      ? base
      : [for (final c in base) Color.lerp(c, Colors.white, 0.45)!];
}

/// One of Hazel's accent colours: the primary in each theme and its
/// container tone.
class MTAccent {
  const MTAccent(
    this.name,
    this.dark,
    this.light,
    this.containerDark,
    this.containerLight,
  );

  final String name;
  final Color dark;
  final Color light;
  final Color containerDark;
  final Color containerLight;

  static MTAccent? byName(String? name) {
    for (final a in mtAccents) {
      if (a.name == name) return a;
    }
    return null;
  }
}

const mtAccents = [
  MTAccent(
    'White',
    Color(0xFFE0E0E0),
    Color(0xFF616161),
    Color(0xFF1A1A1A),
    Color(0xFFF5F5F5),
  ),
  MTAccent(
    'Teal',
    Color(0xFF009688),
    Color(0xFF00695C),
    Color(0xFF001F1B),
    Color(0xFFB2DFDB),
  ),
  MTAccent(
    'Blush',
    Color(0xFFFFB1C8),
    Color(0xFFA3264F),
    Color(0xFF3A0F1E),
    Color(0xFFFFE3EC),
  ),
  MTAccent(
    'Powder',
    Color(0xFFA8CBFF),
    Color(0xFF2B5C9E),
    Color(0xFF0E2440),
    Color(0xFFDCEBFF),
  ),
  MTAccent(
    'Brown',
    Color(0xFFAB7850),
    Color(0xFF6B4226),
    Color(0xFF2B1A0E),
    Color(0xFFF0E0D3),
  ),
  MTAccent(
    'Caramel',
    Color(0xFFC68E5A),
    Color(0xFF8A5A2B),
    Color(0xFF301F0F),
    Color(0xFFF7E6D3),
  ),
  MTAccent(
    'Chestnut',
    Color(0xFFBC6E52),
    Color(0xFF7F3A28),
    Color(0xFF2F150D),
    Color(0xFFF6DDD4),
  ),
  MTAccent(
    'Sage',
    Color(0xFFA8E0B8),
    Color(0xFF2F6B45),
    Color(0xFF0E2A18),
    Color(0xFFDDF3E3),
  ),
  MTAccent(
    'Peach',
    Color(0xFFFFC8A8),
    Color(0xFFA4502A),
    Color(0xFF3A1A0C),
    Color(0xFFFFE8DA),
  ),
  MTAccent(
    'Cyan',
    Color(0xFF00BCD4),
    Color(0xFF00838F),
    Color(0xFF002B31),
    Color(0xFFB2EBF2),
  ),
  MTAccent(
    'Sky',
    Color(0xFF38BDF8),
    Color(0xFF0369A1),
    Color(0xFF06263A),
    Color(0xFFD6EFFF),
  ),
  MTAccent(
    'Blue',
    Color(0xFF2196F3),
    Color(0xFF1565C0),
    Color(0xFF051E33),
    Color(0xFFBBDEFB),
  ),
  MTAccent(
    'Indigo',
    Color(0xFF5C6BC0),
    Color(0xFF283593),
    Color(0xFF0C1033),
    Color(0xFFC5CAE9),
  ),
  MTAccent(
    'Violet',
    Color(0xFF8B5CF6),
    Color(0xFF6D28D9),
    Color(0xFF1E1038),
    Color(0xFFEDE4FF),
  ),
  MTAccent(
    'Lavender',
    Color(0xFFC4B5FD),
    Color(0xFF6D5BBA),
    Color(0xFF231C3B),
    Color(0xFFF1EDFF),
  ),
  MTAccent(
    'Purple',
    Color(0xFFAB47BC),
    Color(0xFF7B1FA2),
    Color(0xFF200A29),
    Color(0xFFE1BEE7),
  ),
  MTAccent(
    'Magenta',
    Color(0xFFE040FB),
    Color(0xFFA21CAF),
    Color(0xFF2E0833),
    Color(0xFFFAE0FF),
  ),
  MTAccent(
    'Pink',
    Color(0xFFEC407A),
    Color(0xFFAD1457),
    Color(0xFF3B0720),
    Color(0xFFF8BBD0),
  ),
  MTAccent(
    'Rose',
    Color(0xFFFB7185),
    Color(0xFFBE123C),
    Color(0xFF3A0A16),
    Color(0xFFFFE4E8),
  ),
  MTAccent(
    'Crimson',
    Color(0xFFDC143C),
    Color(0xFFB00E30),
    Color(0xFF3A0612),
    Color(0xFFFFD1DA),
  ),
  MTAccent(
    'Coral',
    Color(0xFFFF7F50),
    Color(0xFFC2410C),
    Color(0xFF3A1408),
    Color(0xFFFFE0D3),
  ),
  MTAccent(
    'Orange',
    Color(0xFFFF9800),
    Color(0xFFE65100),
    Color(0xFF331400),
    Color(0xFFFFE0B2),
  ),
  MTAccent(
    'Amber',
    Color(0xFFFFB300),
    Color(0xFFB45309),
    Color(0xFF332200),
    Color(0xFFFFECB3),
  ),
  MTAccent(
    'Gold',
    Color(0xFFFFD600),
    Color(0xFFC49000),
    Color(0xFF332B00),
    Color(0xFFFFF8E1),
  ),
  MTAccent(
    'Lime',
    Color(0xFFA3E635),
    Color(0xFF4D7C0F),
    Color(0xFF1E2B06),
    Color(0xFFECFCCB),
  ),
  MTAccent(
    'Green',
    Color(0xFF4CAF50),
    Color(0xFF2E7D32),
    Color(0xFF0A290B),
    Color(0xFFC8E6C9),
  ),
  MTAccent(
    'Mint',
    Color(0xFF34D399),
    Color(0xFF047857),
    Color(0xFF052E22),
    Color(0xFFD1FAE8),
  ),
  MTAccent(
    'Mocha',
    Color(0xFFBCAAA4),
    Color(0xFF6D4C41),
    Color(0xFF2A1F1B),
    Color(0xFFEFE6E2),
  ),
  MTAccent(
    'Slate',
    Color(0xFF94A3B8),
    Color(0xFF475569),
    Color(0xFF151B24),
    Color(0xFFE2E8F0),
  ),
];

/// The glass ground: [palette]'s four soft glows over black (or the light
/// ground), with a faint vertical wash, the way Hazel paints a screen.
class MTGlassBackground extends StatelessWidget {
  const MTGlassBackground({
    super.key,
    required this.palette,
    required this.dark,
    required this.child,
  });

  final List<Color> palette;
  final bool dark;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(painter: _GlassPainter(palette, dark)),
      ),
      child,
    ],
  );
}

class _Spot {
  const _Spot(this.x, this.y, this.radius, this.strength);
  final double x, y, radius, strength;
}

// Hazel's glow layout and bell-shaped falloff (no visible rim).
const _spots = [
  _Spot(0.10, 0.06, 0.78, 1),
  _Spot(1.00, 0.36, 0.66, 0.8),
  _Spot(0.50, 1.02, 0.62, 0.7),
  _Spot(0.92, 0.90, 0.38, 0.45),
];
const _stops = [0.0, 0.15, 0.3, 0.45, 0.6, 0.75, 0.9, 1.0];
const _levels = [1.0, 0.94, 0.79, 0.58, 0.33, 0.13, 0.02, 0.0];

class _GlassPainter extends CustomPainter {
  _GlassPainter(this.palette, this.dark);

  final List<Color> palette;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..color = dark ? const Color(0xFF000000) : const Color(0xFFF7F7F8),
    );
    final opacity = dark ? 0.4 : 0.52;
    if (palette.length >= 3) {
      final w = opacity * 0.18;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              palette[0].withValues(alpha: w),
              Colors.transparent,
              palette[2].withValues(alpha: w * 0.8),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(rect),
      );
    }
    // Tall areas get oval glows, so a phone screen is not dotted with discs.
    final stretch = (size.height / math.max(size.width, 1)).clamp(1.0, 1.5);
    for (var i = 0; i < math.min(_spots.length, palette.length); i++) {
      final s = _spots[i];
      final a = opacity * s.strength;
      final center = Offset(size.width * s.x, size.height * s.y);
      final r = size.width * s.radius * 1.15;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(1, stretch);
      canvas.drawCircle(
        Offset.zero,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              for (final l in _levels) palette[i].withValues(alpha: a * l),
            ],
            stops: _stops,
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.dark != dark || !_same(old.palette, palette);

  static bool _same(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Hazel's wavy badge: a soft scalloped disc behind an icon, used by the
/// empty states.
class MTScallopBadge extends StatelessWidget {
  const MTScallopBadge({super.key, required this.icon, this.size = 88});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _ScallopPainter(scheme.surfaceContainerHighest),
        child: Icon(icon, size: size * 0.38, color: scheme.onSurface),
      ),
    );
  }
}

class _ScallopPainter extends CustomPainter {
  _ScallopPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const waves = 10;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final path = Path();
    for (var i = 0; i <= 180; i++) {
      final t = i / 180 * 2 * math.pi;
      final rr = r * (0.95 + 0.05 * math.cos(waves * t));
      final p = c + Offset(math.cos(t) * rr, math.sin(t) * rr);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ScallopPainter old) => old.color != color;
}
