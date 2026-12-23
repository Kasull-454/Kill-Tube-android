import 'package:flutter/material.dart';

import '../theme/mt_theme.dart';
import '../tokens/tokens.dart';

/// The top bar of a main tab, after Hazel: the screen's name in a grey
/// pill on the start side, round grey buttons on the end side. Inner
/// screens keep the plain bar with a back arrow.
class MTPillAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MTPillAppBar({
    super.key,
    required this.icon,
    required this.title,
    this.actions = const [],
  });

  final IconData icon;
  final String title;

  /// Usually [MTBarAction]s.
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final p = MTThemeX.of(context).palette;
    final text = Theme.of(context).textTheme;
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: MTSpace.pagePad,
      title: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MTSpace.md,
          MTSpace.xs + 1,
          MTSpace.lg,
          MTSpace.xs + 1,
        ),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(MTRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: p.ink),
            const SizedBox(width: MTSpace.xs + 1),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleLarge!.copyWith(height: 1.2),
              ),
            ),
          ],
        ),
      ),
      actions: [
        for (final action in actions)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: MTSpace.xs),
            child: action,
          ),
        const SizedBox(width: MTSpace.pagePad - MTSpace.xs),
      ],
    );
  }
}

/// A round grey button for [MTPillAppBar].
class MTBarAction extends StatelessWidget {
  const MTBarAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = MTThemeX.of(context).palette;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: icon,
      style: IconButton.styleFrom(
        backgroundColor: p.card,
        foregroundColor: p.ink,
        fixedSize: const Size(44, 44),
        shape: const CircleBorder(),
      ),
    );
  }
}
