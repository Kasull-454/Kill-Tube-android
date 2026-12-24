// The layout of this screen (count chips, pill bar, wavy empty badge)
// follows Hazel's Download Activity - https://github.com/SibtainOcn/Hazel
// Copyright (C) 2026 SibtainOcn, GPL-3.0-or-later; rewritten for Kill-Tube.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mt_core/mt_core.dart';
import 'package:mt_ui/mt_ui.dart';

import '../../di.dart';
import '../home/add_flow.dart';

enum ActivityTab { running, waiting, saved, failed }

/// What the server is doing, in four lists: running, waiting, saved
/// (finished, newest first) and failed. Built from `/history`, refreshed
/// every few seconds while the screen is open.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

/// The four lists for [history], each filtered by [query] (title or link).
Map<ActivityTab, List<HistoryItem>> activityLists(
  HistoryResponse? history, {
  String query = '',
}) {
  final q = query.trim().toLowerCase();
  bool hit(HistoryItem i) =>
      q.isEmpty ||
      (i.title ?? '').toLowerCase().contains(q) ||
      i.canonicalUrl.toLowerCase().contains(q);
  bool running(HistoryItem i) {
    final raw = i.rawStatus?.toLowerCase();
    return raw == 'downloading' ||
        raw == 'preparing' ||
        raw == 'postprocessing' ||
        raw == 'running';
  }

  final queue = history?.queue ?? const <HistoryItem>[];
  final done = [...?history?.done]
    ..sort(
      (a, b) =>
          (b.timestamp ?? DateTime(0)).compareTo(a.timestamp ?? DateTime(0)),
    );
  return {
    ActivityTab.running: queue.where(running).where(hit).toList(),
    ActivityTab.waiting: [
      ...queue.where((i) => !running(i)),
      ...?history?.pending,
    ].where(hit).toList(),
    ActivityTab.saved: done
        .where((i) => i.status == ItemStatus.completed)
        .where(hit)
        .toList(),
    ActivityTab.failed: done
        .where((i) => i.status == ItemStatus.failed)
        .where(hit)
        .toList(),
  };
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  ActivityTab _tab = ActivityTab.running;
  bool _searching = false;
  String _query = '';
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    // Progress only moves if the history is read again.
    _poll = Timer.periodic(
      const Duration(seconds: 3),
      (_) => ref.invalidate(historyProvider),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  String _label(MTLocalizations l10n, ActivityTab t) => switch (t) {
    ActivityTab.running => l10n.activityRunning,
    ActivityTab.waiting => l10n.activityWaiting,
    ActivityTab.saved => l10n.activitySaved,
    ActivityTab.failed => l10n.activityFailed,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.mtl;
    final history = ref.watch(historyProvider).valueOrNull;
    final lists = activityLists(history, query: _query);
    final items = lists[_tab]!;

    return Scaffold(
      appBar: MTPillAppBar(
        icon: Icons.history_rounded,
        title: l10n.activityTitle,
        actions: [
          MTBarAction(
            tooltip: l10n.activitySearch,
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) _query = '';
            }),
            icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MTSpace.lg,
                0,
                MTSpace.lg,
                MTSpace.sm,
              ),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.activitySearch,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: MTSpace.lg),
              children: [
                for (final t in ActivityTab.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: MTSpace.sm),
                    child: ChoiceChip(
                      label: Text('${_label(l10n, t)} · ${lists[t]!.length}'),
                      selected: _tab == t,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _tab = t),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: MTSpace.sm),
          Expanded(
            child: items.isEmpty
                ? _Empty(tab: _tab)
                : RefreshIndicator(
                    onRefresh: () => ref.refresh(historyProvider.future),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        MTSpace.lg,
                        0,
                        MTSpace.lg,
                        MTSpace.xxl,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: MTSpace.sm),
                      itemBuilder: (_, i) => _ActivityCard(
                        item: items[i],
                        tab: _tab,
                        onRetry: _tab == ActivityTab.failed
                            ? () => openAddSheet(
                                context,
                                ref,
                                initialUrl: items[i].canonicalUrl,
                              )
                            : null,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.tab});
  final ActivityTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.mtl;
    final (icon, text) = switch (tab) {
      ActivityTab.running => (
        Icons.download_rounded,
        l10n.activityEmptyRunning,
      ),
      ActivityTab.waiting => (
        Icons.hourglass_empty_rounded,
        l10n.activityEmptyWaiting,
      ),
      ActivityTab.saved => (Icons.check_rounded, l10n.activityEmptySaved),
      ActivityTab.failed => (
        Icons.error_outline_rounded,
        l10n.activityEmptyFailed,
      ),
    };
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MTScallopBadge(icon: icon),
          const SizedBox(height: MTSpace.lg),
          Text(text, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.item, required this.tab, this.onRetry});

  final HistoryItem item;
  final ActivityTab tab;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.mtl;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final progress = item.progress;
    return Container(
      padding: const EdgeInsets.all(MTSpace.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(MTRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title ?? item.canonicalUrl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                if (item.uploader != null)
                  Text(
                    item.uploader!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                if (tab == ActivityTab.running) ...[
                  const SizedBox(height: MTSpace.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                    ),
                  ),
                  if (progress != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: text.labelSmall,
                      ),
                    ),
                ],
                if (tab == ActivityTab.failed && (item.error ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      item.error!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: scheme.error),
                    ),
                  ),
              ],
            ),
          ),
          if (onRetry != null)
            IconButton(
              tooltip: l10n.retry,
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      ),
    );
  }
}
