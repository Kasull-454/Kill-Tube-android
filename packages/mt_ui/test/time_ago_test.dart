import 'package:flutter_test/flutter_test.dart';
import 'package:mt_ui/mt_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

/// "8 hours ago" stayed English in the Italian app: timeago knows only
/// English until a language is registered.
void main() {
  setUpAll(initMTL10n);

  test('every app language has its own relative time', () {
    final when = DateTime.now().subtract(const Duration(hours: 8));
    final english = timeago.format(when, locale: 'en');
    for (final locale in MTLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      expect(
        timeago.format(when, locale: locale.languageCode),
        isNot(english),
        reason: locale.languageCode,
      );
    }
    expect(timeago.format(when, locale: 'it'), contains('ore'));
  });
}
