import 'package:flutter_test/flutter_test.dart';
import 'package:metube_super/features/activity/activity_screen.dart';
import 'package:mt_core/mt_core.dart';

void main() {
  HistoryResponse history() => HistoryResponse.fromJson({
    'queue': [
      {
        'url': 'https://y/a',
        'title': 'Running one',
        'status': 'downloading',
        'percent': 40,
      },
      {'url': 'https://y/b', 'title': 'Queued one', 'status': 'queued'},
    ],
    'pending': [
      {'url': 'https://y/c', 'title': 'Pending one', 'status': 'pending'},
    ],
    'done': [
      {
        'url': 'https://y/d',
        'title': 'Old',
        'status': 'finished',
        'timestamp': 1000000000000000000,
      },
      {
        'url': 'https://y/e',
        'title': 'New',
        'status': 'finished',
        'timestamp': 2000000000000000000,
      },
      {
        'url': 'https://y/f',
        'title': 'Broken',
        'status': 'error',
        'msg': 'boom',
      },
    ],
  });

  test('items go to running, waiting, saved (newest first) and failed', () {
    final lists = activityLists(history());
    String titles(ActivityTab t) => lists[t]!.map((i) => i.title).join(',');
    expect(titles(ActivityTab.running), 'Running one');
    expect(titles(ActivityTab.waiting), 'Queued one,Pending one');
    expect(titles(ActivityTab.saved), 'New,Old');
    expect(titles(ActivityTab.failed), 'Broken');
    expect(lists[ActivityTab.running]!.single.progress, closeTo(0.4, 1e-9));
  });

  test('the search filters every list by title', () {
    final lists = activityLists(history(), query: 'ne');
    expect(lists[ActivityTab.running]!.map((i) => i.title), ['Running one']);
    expect(lists[ActivityTab.saved]!.map((i) => i.title), ['New']);
  });

  test('no server means four empty lists', () {
    expect(activityLists(null).values.every((l) => l.isEmpty), isTrue);
  });
}
