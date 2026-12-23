import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../l10n/bidi.dart';
import '../l10n/l10n.dart';
import '../theme/mt_theme.dart';
import '../tokens/tokens.dart';
import 'mt_equalizer.dart';
import 'mt_highlight_surface.dart';
import 'mt_location_badge.dart';
import 'mt_media_card.dart' show MTMediaLocation;
import 'mt_platform_chip.dart';
import 'mt_polish.dart';
import 'mt_thumb_pill.dart';

/// The library card **led by its cover**: a 16:9 thumbnail first, with two
/// lines of title underneath. It serves two modes:
///
/// - **Grid**, the default: two columns, so a row shows twice what the
/// list shows and scanning video visually is far quicker.
/// - **Cards** ([feed], requested 2026-09-08, the YouTube pattern): one
/// column with a wide cover and larger text, for unhurried browsing.
///
/// **The two modes share the cover on purpose**: duration, favourite and
/// "more" all live over the thumbnail, and two copies of that would
/// diverge at the first edit. The only differences are text sizes and
/// whether the location badge is shown.
///
/// Presentation only, exactly like [MTMediaCard]: it knows nothing of a
/// server or an index.
class MTMediaGridCard extends StatelessWidget {
  const MTMediaGridCard({
    super.key,
    required this.title,
    this.thumbnail,
    this.duration,
    this.platform = MTPlatformKind.other,
    this.subtitle,
    this.location = MTMediaLocation.none,
    this.locationLabel,
    this.selected = false,
    this.highlighted = false,
    this.playing = false,
    this.paused = false,
    this.favorite = false,
    this.audio = false,
    this.feed = false,
    this.onTap,
    this.onLongPress,
    this.onFavoriteToggle,
    this.onMore,
  });

  final String title;
  final Widget? thumbnail;
  final String? duration;
  final MTPlatformKind platform;
  final String? subtitle;
  final MTMediaLocation location;
  final String? locationLabel;
  final bool selected;
  final bool highlighted;
  final bool playing;

  /// [playing] means "this is the current item"; [paused] means it is
  /// suspended, so the indicator shows still instead of dancing over a clip
  /// that is not running.
  final bool paused;
  final bool favorite;

  /// An audio file: its cover carries a music-note mark.
  final bool audio;

  /// Cards mode: a single column, so there is room for larger text and a
  /// location badge.
  final bool feed;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onMore;

  String _semanticsLabel(MTLocalizations l10n) => [
    title,
    ?subtitle,
    ?locationLabel,
    if (audio) l10n.filterAudio,
    if (favorite) l10n.favorites,
    if (playing) l10n.nowPlaying,
  ].join(l10n.listSeparator);

  @override
  Widget build(BuildContext context) {
    final p = MTThemeX.of(context).palette;
    final l10n = context.mtl;
    final text = Theme.of(context).textTheme;
    final (titleDirection, titleAlign) = mtForeignLine(context, title);

    if (feed) {
      return Semantics(
        button: onTap != null,
        selected: selected,
        label: _semanticsLabel(l10n),
        explicitChildNodes: true,
        child: MTHighlightSurface(
          selected: selected,
          highlighted: highlighted,
          borderRadius: BorderRadius.circular(MTRadius.card),
          child: _FeedCard(card: this),
        ),
      );
    }

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: _semanticsLabel(l10n),
      explicitChildNodes: true,
      child: MTHighlightSurface(
        selected: selected,
        highlighted: highlighted,
        borderRadius: BorderRadius.circular(MTRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(MTRadius.card),
          onLongPress: onLongPress == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onLongPress!();
                },
          child: Padding(
            padding: const EdgeInsets.all(MTSpace.xxs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _Cover(
                  duration: duration,
                  playing: playing,
                  paused: paused,
                  favorite: favorite,
                  audio: audio,
                  onFavoriteToggle: onFavoriteToggle,
                  onMore: onMore,
                  child: thumbnail,
                ),
                SizedBox(height: feed ? MTSpace.sm : MTSpace.xs),
                Text(
                  title,
                  textDirection: titleDirection,
                  textAlign: titleAlign,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (feed ? text.bodyMedium! : text.bodySmall!).copyWith(
                    color: p.ink,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    if (platform != MTPlatformKind.other) ...[
                      MTPlatformChip(kind: platform),
                      const SizedBox(width: MTSpace.xxs),
                    ],
                    if (subtitle != null)
                      Flexible(
                        child: Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (feed ? text.bodySmall! : text.labelSmall!)
                              .copyWith(color: p.ink3),
                        ),
                      ),
                    // The location badge appears in cards mode only: a grid
                    // cell is half a screen wide and already carries the
                    // chip and the meta line.
                    if (feed &&
                        location != MTMediaLocation.none &&
                        locationLabel != null) ...[
                      const SizedBox(width: MTSpace.xs),
                      MTLocationBadge(
                        location: location,
                        label: locationLabel!,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 16:9 thumbnail carrying duration, favourite and more. Every card
/// action lives on the cover because a grid cell has no width for a column
/// of buttons beside it.
class _Cover extends StatelessWidget {
  const _Cover({
    required this.duration,
    required this.playing,
    required this.paused,
    required this.favorite,
    required this.audio,
    required this.onFavoriteToggle,
    required this.onMore,
    this.child,
  });

  final String? duration;
  final bool playing;
  final bool paused;
  final bool favorite;
  final bool audio;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onMore;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = MTThemeX.of(context).palette;
    final l10n = context.mtl;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: p.cardAlt,
          borderRadius: BorderRadius.circular(MTRadius.thumb),
          border: Border.all(color: p.line),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child ?? Icon(Icons.music_note_rounded, size: 22, color: p.ink3),
            if (playing)
              Align(
                alignment: Alignment.center,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.ink.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(MTSpace.xs),
                    child: MTEqualizer(animate: !paused),
                  ),
                ),
              ),
            if (duration != null)
              PositionedDirectional(
                bottom: 5,
                start: 5,
                child: MTThumbPill.duration(duration!),
              ),
            // Without a cover the placeholder is already a music note, so
            // a second one would only repeat it.
            if (audio && child != null)
              PositionedDirectional(
                bottom: 5,
                end: 5,
                child: MTThumbPill.audio(),
              ),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: Row(
                children: [
                  if (onFavoriteToggle != null)
                    _CoverButton(
                      icon: favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      tooltip: favorite
                          ? l10n.removeFromFavorites
                          : l10n.addToFavorites,
                      // **A fixed white, not `p.bg`**: the
                      // chip always sits over a dark cover, so the theme
                      // background colour made it dark on dark at night,
                      // all but invisible.
                      color: favorite ? p.favorite : Colors.white,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onFavoriteToggle!();
                      },
                    ),
                  if (onMore != null)
                    _CoverButton(
                      icon: Icons.more_vert_rounded,
                      tooltip: l10n.itemOptions,
                      color: Colors.white,
                      onTap: onMore!,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverButton extends StatelessWidget {
  const _CoverButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(MTSpace.xs),
        // The favourite heart fades and expands rather than jumping (polish
        // 2026-09-04).
        child: MTIconSwap(
          icon: icon,
          size: 17,
          color: color,
          // Icons over a thumbnail of unknown colour: a light shadow keeps
          // them legible over both pale and dark covers.
          shadows: const [Shadow(color: Color(0x99000000), blurRadius: 5)],
        ),
      ),
    ),
  );
}

/// **Cards mode after Hazel**: the cover fills the card edge to edge, the
/// title and the meta line sit over its top on a dark fade, the running
/// time and where the file lives over its bottom start, and the heart and a
/// round white "more" button over its bottom end.
class _FeedCard extends StatelessWidget {
  const _FeedCard({required this.card});

  final MTMediaGridCard card;

  @override
  Widget build(BuildContext context) {
    final p = MTThemeX.of(context).palette;
    final l10n = context.mtl;
    final text = Theme.of(context).textTheme;
    final (titleDirection, titleAlign) = mtForeignLine(context, card.title);
    final radius = BorderRadius.circular(MTRadius.card);
    // Always light over the cover's fade, in either theme.
    const onCover = Color(0xFFFFFFFF);
    const shadow = [Shadow(color: Color(0x99000000), blurRadius: 6)];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: MTSpace.xs),
      child: Material(
        color: p.card,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: card.onTap,
          onLongPress: card.onLongPress == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  card.onLongPress!();
                },
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                card.thumbnail ??
                    ColoredBox(
                      color: p.cardAlt,
                      child: Icon(
                        Icons.music_note_rounded,
                        size: 36,
                        color: p.ink3,
                      ),
                    ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, 0.45, 0.7, 1],
                      colors: [
                        Color(0xB3000000),
                        Color(0x00000000),
                        Color(0x00000000),
                        Color(0x8C000000),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: MTSpace.md,
                  start: MTSpace.lg,
                  end: MTSpace.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.title,
                        textDirection: titleDirection,
                        textAlign: titleAlign,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium!.copyWith(
                          color: onCover,
                          fontSize: 15.5,
                          height: 1.3,
                          shadows: shadow,
                        ),
                      ),
                      if (card.subtitle != null)
                        Text(
                          card.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall!.copyWith(
                            color: onCover.withValues(alpha: 0.85),
                            shadows: shadow,
                          ),
                        ),
                    ],
                  ),
                ),
                if (card.playing)
                  Align(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Color(0x8C000000),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(MTSpace.sm),
                        child: MTEqualizer(animate: !card.paused),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  bottom: MTSpace.md,
                  start: MTSpace.md,
                  child: Row(
                    children: [
                      if (card.duration != null)
                        MTThumbPill.duration(card.duration!),
                      if (card.audio && card.thumbnail != null) ...[
                        const SizedBox(width: MTSpace.xxs),
                        MTThumbPill.audio(),
                      ],
                      if (card.platform != MTPlatformKind.other) ...[
                        const SizedBox(width: MTSpace.xxs),
                        MTPlatformChip(kind: card.platform),
                      ],
                      if (card.location != MTMediaLocation.none &&
                          card.locationLabel != null) ...[
                        const SizedBox(width: MTSpace.xxs),
                        MTLocationBadge(
                          location: card.location,
                          label: card.locationLabel!,
                        ),
                      ],
                    ],
                  ),
                ),
                PositionedDirectional(
                  bottom: MTSpace.sm,
                  end: MTSpace.sm,
                  child: Row(
                    children: [
                      if (card.onFavoriteToggle != null)
                        _CoverButton(
                          icon: card.favorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          tooltip: card.favorite
                              ? l10n.removeFromFavorites
                              : l10n.addToFavorites,
                          color: card.favorite ? p.favorite : onCover,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            card.onFavoriteToggle!();
                          },
                        ),
                      if (card.onMore != null) ...[
                        const SizedBox(width: MTSpace.xxs),
                        Tooltip(
                          message: l10n.itemOptions,
                          child: Material(
                            color: onCover,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: card.onMore,
                              child: const Padding(
                                padding: EdgeInsets.all(MTSpace.sm),
                                child: Icon(
                                  Icons.more_horiz_rounded,
                                  size: 20,
                                  color: Color(0xFF000000),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
