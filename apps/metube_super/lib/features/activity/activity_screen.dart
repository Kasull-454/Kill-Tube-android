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
import '../shared/error_text.dart';
import 'uploads.dart';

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
  bool _visible = false;

  /// How often the history is read again while this tab is on screen:
  /// often while something moves, rarely otherwise. **Only while visible**:
  /// the shell keeps every tab alive, and a timer started in initState read
  /// the whole history every 3 s from any tab (2.5 MB on a large library),
  /// rebuilding the tags under a tag sheet as it was being edited.
  static Duration pollInterval({required bool busy}) =>
      busy ? const Duration(seconds: 3) : const Duration(seconds: 15);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // go_router turns tickers off for the tabs not shown.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    if (visible) {
      ref.invalidate(historyProvider);
      _schedule();
    } else {
      _poll?.cancel();
      _poll = null;
    }
  }

  void _schedule() {
    _poll?.cancel();
    final lists = activityLists(ref.read(historyProvider).valueOrNull);
    final busy =
        lists[ActivityTab.running]!.isNotEmpty ||
        lists[ActivityTab.waiting]!.isNotEmpty ||
        ref.read(uploadsProvider).isNotEmpty;
    _poll = Timer(pollInterval(busy: busy), () {
      if (!mounted || !_visible) return;
      ref.invalidate(historyProvider);
      _schedule();
    });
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
    // Uploads from this phone: in flight under Running, failed under Failed.
    final uploads = ref.watch(uploadsProvider);
    final uploadsFor = <ActivityTab, List<UploadJob>>{
      ActivityTab.running: [
        for (final u in uploads)
          if (u.phase != UploadPhase.failed) u,
      ],
      ActivityTab.failed: [
        for (final u in uploads)
          if (u.phase == UploadPhase.failed) u,
      ],
    };
    final tabUploads = uploadsFor[_tab] ?? const <UploadJob>[];
    int count(ActivityTab t) => lists[t]!.length + (uploadsFor[t]?.length ?? 0);

    return Scaffold(
      appBar: MTPillAppBar(
        icon: Icons.history_rounded,
        title: l10n.activityTitle,
        actions: [
          MTBarAction(
            tooltip: l10n.uploadLocalVideo,
            onPressed: () async {
              if (ref.read(apiClientProvider) == null) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.noServerMessage)));
                return;
              }
              setState(() => _tab = ActivityTab.running);
              await ref.read(uploadsProvider.notifier).pickAndUpload();
            },
            icon: const Icon(Icons.upload_rounded),
          ),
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
                      label: Text('${_label(l10n, t)} · ${count(t)}'),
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
            child: items.isEmpty && tabUploads.isEmpty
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
                      itemCount: tabUploads.length + items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: MTSpace.sm),
                      itemBuilder: (_, index) {
                        if (index < tabUploads.length) {
                          final job = tabUploads[index];
                          return _UploadCard(
                            job: job,
                            onDismiss: job.phase == UploadPhase.failed
                                ? () => ref
                                      .read(uploadsProvider.notifier)
                                      .dismiss(job.id)
                                : null,
                          );
                        }
                        final i = index - tabUploads.length;
                        return _ActivityCard(
                          item: items[i],
                          tab: _tab,
                          onRetry: _tab == ActivityTab.failed
                              ? () => openAddSheet(
                                  context,
                                  ref,
                                  initialUrl: items[i].canonicalUrl,
                                )
                              : null,
                        );
                      },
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

/// An upload from this phone: its progress, then "saving on the server",
/// or the error with a dismiss button.
class _UploadCard extends StatelessWidget {
  const _UploadCard({required this.job, this.onDismiss});

  final UploadJob job;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.mtl;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final failed = job.phase == UploadPhase.failed;
    final saving = job.phase == UploadPhase.saving;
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.upload_rounded,
                            size: 14,
                            color: scheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.uploadBadge,
                            style: text.labelSmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: MTSpace.sm),
                    Expanded(
                      child: Text(
                        job.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: MTSpace.sm),
                if (failed)
                  Text(
                    errorText(l10n, job.error ?? ''),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: scheme.error),
                  )
                else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: saving ? null : job.progress,
                      minHeight: 6,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      saving
                          ? l10n.uploadSaving
                          : '${((job.progress ?? 0) * 100).round()}% · ${mtFormatSize(job.sent)} / ${mtFormatSize(job.total)}',
                      style: text.labelSmall,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              tooltip: l10n.dismiss,
              onPressed: onDismiss,
              icon: const Icon(Icons.close_rounded),
            ),
        ],
      ),
    );
  }
}
