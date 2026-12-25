import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metube_super/di.dart';
import 'package:metube_super/features/activity/activity_screen.dart';
import 'package:mt_core/mt_core.dart';
import 'package:mt_ui/mt_ui.dart';

void main() {
  Future<int> readsAfter(WidgetTester tester, {required bool visible}) async {
    var reads = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          historyProvider.overrideWith((ref) async {
            reads++;
            return const HistoryResponse(done: [], queue: [], pending: []);
          }),
        ],
        child: MaterialApp(
          theme: mtTheme(MTVariant.superApp, Brightness.dark),
          localizationsDelegates: MTLocalizations.localizationsDelegates,
          supportedLocales: MTLocalizations.supportedLocales,
          home: TickerMode(enabled: visible, child: const ActivityScreen()),
        ),
      ),
    );
    await tester.pump();
    final before = reads;
    await tester.pump(const Duration(seconds: 40));
    await tester.pump();
    final after = reads - before;
    // Stop the timer before the test ends.
    await tester.pumpWidget(const SizedBox());
    return after;
  }

  testWidgets('a hidden Activity tab never reads the history again', (
    tester,
  ) async {
    expect(await readsAfter(tester, visible: false), 0);
  });

  testWidgets('a visible, idle Activity tab reads it every 15 s, not every 3', (
    tester,
  ) async {
    final reads = await readsAfter(tester, visible: true);
    expect(reads, inInclusiveRange(1, 3));
  });
}
