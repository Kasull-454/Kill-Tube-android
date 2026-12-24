// The look of this screen (suggested looks, glass style and accent pickers)
// follows Hazel's Appearance screen - https://github.com/SibtainOcn/Hazel
// Copyright (C) 2026 SibtainOcn, GPL-3.0-or-later; rewritten for Kill-Tube.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mt_ui/mt_ui.dart';

import '../../di.dart';
import 'settings_state.dart';

/// A ready-made appearance, set in one tap: theme, accent (null for
/// Kill-Tube's ink) and glass style (null for no glass).
class _Look {
  const _Look(this.name, {required this.dark, this.accent, this.glass});

  final String Function(MTLocalizations) name;
  final bool dark;
  final String? accent;
  final MTGlassStyle? glass;

  bool matches(SuperSettings s, Brightness current) =>
      (current == Brightness.dark) == dark &&
      s.accentName == accent &&
      s.glass == (glass != null) &&
      (glass == null || s.glassStyle == glass!.name);
}

final _looks = [
  _Look((l) => l.lookKillTube, dark: true),
  _Look(
    (l) => l.lookNebulaGlass,
    dark: true,
    accent: 'Violet',
    glass: MTGlassStyle.nebula,
  ),
  _Look(
    (l) => l.lookIndigoGlass,
    dark: true,
    accent: 'Indigo',
    glass: MTGlassStyle.accent,
  ),
  _Look((l) => l.lookVividTeal, dark: true, accent: 'Teal'),
  _Look(
    (l) => l.lookMonoGlass,
    dark: true,
    accent: 'White',
    glass: MTGlassStyle.mono,
  ),
  _Look(
    (l) => l.lookDaylight,
    dark: false,
    accent: 'Teal',
    glass: MTGlassStyle.accent,
  ),
  _Look(
    (l) => l.lookTealGlass,
    dark: true,
    accent: 'Teal',
    glass: MTGlassStyle.accent,
  ),
];

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.mtl;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final style = MTGlassStyle.fromKey(settings.glassStyle);
    final accent = MTAccent.byName(settings.accentName);

    Future<void> apply(_Look look) async {
      await notifier.setThemeMode(look.dark ? ThemeMode.dark : ThemeMode.light);
      await notifier.setAccent(look.accent);
      await notifier.setGlass(look.glass != null);
      if (look.glass != null) await notifier.setGlassStyle(look.glass!.name);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appearance)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          MTSpace.lg,
          0,
          MTSpace.lg,
          MTSpace.xxl,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: MTSpace.xs, bottom: MTSpace.sm),
            child: Text(
              l10n.suggestedLooks,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _looks.length,
              separatorBuilder: (_, _) => const SizedBox(width: MTSpace.sm),
              itemBuilder: (_, i) => _LookCard(
                look: _looks[i],
                label: _looks[i].name(l10n),
                selected: _looks[i].matches(settings, brightness),
                onTap: () => apply(_looks[i]),
              ),
            ),
          ),
          const SizedBox(height: MTSpace.lg),
          MTSettingsTile(
            icon: Icons.dark_mode_outlined,
            title: l10n.theme,
            subtitle: switch (settings.themeMode) {
              ThemeMode.system => l10n.themeSystem,
              ThemeMode.light => l10n.themeLight,
              ThemeMode.dark => l10n.themeDark,
            },
            onTap: () => _pick<ThemeMode>(
              context,
              title: l10n.theme,
              options: [
                (ThemeMode.system, l10n.themeSystem, null),
                (ThemeMode.light, l10n.themeLight, null),
                (ThemeMode.dark, l10n.themeDark, null),
              ],
              selected: settings.themeMode,
              onPick: notifier.setThemeMode,
            ),
          ),
          MTSettingsTile(
            icon: Icons.blur_on_rounded,
            title: l10n.glassEffect,
            subtitle: l10n.glassEffectHelp,
            onTap: () => notifier.setGlass(!settings.glass),
            trailing: Switch(
              value: settings.glass,
              onChanged: notifier.setGlass,
            ),
          ),
          if (settings.glass)
            MTSettingsTile(
              icon: Icons.auto_awesome_outlined,
              title: l10n.glassStyle,
              subtitle: style.label,
              trailing: _Swatch(_glassColors(style, brightness, scheme)),
              onTap: () => _pick<MTGlassStyle>(
                context,
                title: l10n.glassStyle,
                options: [
                  for (final s in MTGlassStyle.values)
                    (s, s.label, _Swatch(_glassColors(s, brightness, scheme))),
                ],
                selected: style,
                onPick: (s) => notifier.setGlassStyle(s.name),
              ),
            ),
          MTSettingsTile(
            icon: Icons.palette_outlined,
            title: l10n.accentColor,
            subtitle: settings.materialYou
                ? l10n.accentMaterialYouNote
                : (accent?.name ?? l10n.accentDefault),
            trailing: _Swatch([_accentColor(accent, brightness)]),
            onTap: () => _pick<String?>(
              context,
              title: l10n.accentColor,
              options: [
                (
                  null,
                  l10n.accentDefault,
                  _Swatch([_accentColor(null, brightness)]),
                ),
                for (final a in mtAccents)
                  (a.name, a.name, _Swatch([_accentColor(a, brightness)])),
              ],
              selected: settings.accentName,
              onPick: notifier.setAccent,
            ),
          ),
          MTSettingsTile(
            icon: Icons.wallpaper_outlined,
            title: l10n.materialYou,
            subtitle: l10n.materialYouHelp,
            onTap: () => notifier.setMaterialYou(!settings.materialYou),
            trailing: Switch(
              value: settings.materialYou,
              onChanged: notifier.setMaterialYou,
            ),
          ),
          const SizedBox(height: MTSpace.lg),
          OutlinedButton.icon(
            onPressed: () =>
                apply(_looks.first)
                    .then((_) => notifier.setThemeMode(ThemeMode.system)),
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.resetAppearance),
          ),
        ],
      ),
    );
  }

  static Color _accentColor(MTAccent? a, Brightness b) => a == null
      ? (b == Brightness.dark
            ? const Color(0xFFF5F5F7)
            : const Color(0xFF111113))
      : (b == Brightness.dark ? a.dark : a.light);

  static List<Color> _glassColors(
    MTGlassStyle s,
    Brightness b,
    ColorScheme scheme,
  ) => mtGlassPalette(s, dark: b == Brightness.dark, accent: scheme.primary);

  /// A list dialog with a tick on [selected], as Hazel's pickers.
  static Future<void> _pick<T>(
    BuildContext context, {
    required String title,
    required List<(T, String, Widget?)> options,
    required T selected,
    required Future<void> Function(T) onPick,
  }) => showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        title: Text(title),
        contentPadding: const EdgeInsets.symmetric(vertical: MTSpace.sm),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final (value, label, leading) in options)
                ListTile(
                  leading: leading,
                  title: Text(label),
                  selected: value == selected,
                  selectedColor: scheme.primary,
                  trailing: value == selected
                      ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                      : null,
                  onTap: () {
                    Navigator.of(dialogContext).pop();
                    onPick(value);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// A round colour sample: one colour, or a gradient of several.
class _Swatch extends StatelessWidget {
  const _Swatch(this.colors);
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: colors.length == 1 ? colors.first : null,
      gradient: colors.length > 1
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors.take(3).toList(),
            )
          : null,
    ),
  );
}

/// A miniature of the look: its ground, glass and accent bar, as Hazel draws.
class _LookCard extends StatelessWidget {
  const _LookCard({
    required this.look,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final _Look look;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final a = MTAccent.byName(look.accent);
    final tint = a == null
        ? (look.dark ? const Color(0xFFF5F5F7) : const Color(0xFF111113))
        : (look.dark ? a.dark : a.light);
    final ground = look.dark ? Colors.black : const Color(0xFFF7F7F8);
    final bar = look.dark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFF111113).withValues(alpha: 0.06);
    final glass = look.glass == null
        ? null
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              for (final c in mtGlassPalette(
                look.glass!,
                dark: look.dark,
                accent: tint,
              ))
                c.withValues(alpha: 0.45),
            ],
          );
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: selected ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 108,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
            border: selected
                ? Border.all(color: scheme.primary, width: 2)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 96,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ground,
                  gradient: glass,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 6,
                      decoration: BoxDecoration(
                        color: tint,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    for (var i = 0; i < 2; i++) ...[
                      const SizedBox(height: 6),
                      Container(
                        height: 16,
                        decoration: BoxDecoration(
                          color: bar,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 6, 2, 0),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
