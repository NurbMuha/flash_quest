import 'package:flash_quest/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// End-to-end test of the main user flow on a real simulator:
/// Discover -> search -> open deck -> download from API -> study -> profile.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Pumps frames until [finder] finds something (or the timeout passes).
  /// We can't use pumpAndSettle while a spinner is animating forever.
  Future<void> pumpUntilFound(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      // Real wait, so network responses can arrive.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
      if (finder.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Timed out waiting for $finder');
  }

  /// Prints a marker and pauses, so a script on the computer can take a
  /// simulator screenshot for the README (see README "Screenshots").
  Future<void> screenshot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    debugPrint('SCREENSHOT:$name');
    await Future<void>.delayed(const Duration(seconds: 2));
  }

  testWidgets('full study flow', (tester) async {
    app.main();
    await pumpUntilFound(tester, find.text('FlashQuest'));
    await screenshot(tester, '01_library');

    // ---- Discover: live API data ----
    await tester.tap(find.text('Discover'));
    await pumpUntilFound(tester, find.text('History'));
    await screenshot(tester, '02_discover');

    // ---- Debounced search ----
    await tester.enterText(find.byType(TextField), 'sci');
    await Future<void>.delayed(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('History'), findsNothing);
    await screenshot(tester, '03_search');

    // ---- Deck detail + download ----
    await tester.tap(find.text('Science'));
    await tester.pumpAndSettle();
    final download = find.text('Download 10 cards');
    if (download.evaluate().isNotEmpty) {
      await screenshot(tester, '04_deck_not_downloaded');
      await tester.tap(download);
    }
    await pumpUntilFound(tester, find.textContaining('Study '));
    await screenshot(tester, '05_deck_detail');

    // ---- Study session ----
    await tester.tap(find.textContaining('Study '));
    await tester.pumpAndSettle();
    await screenshot(tester, '06_study_question');

    await tester.tap(find.text('Show answer'));
    await tester.pumpAndSettle();
    await screenshot(tester, '07_study_answer');

    // Answer every card "Good" until the session is over.
    while (find.text('Session complete!').evaluate().isEmpty) {
      final showAnswer = find.text('Show answer');
      if (showAnswer.evaluate().isNotEmpty) {
        await tester.tap(showAnswer);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Good'));
      await tester.pumpAndSettle();
    }
    await screenshot(tester, '08_session_complete');

    // ---- Back to library: badge and XP updated ----
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back)); // banner back button
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await screenshot(tester, '09_library_with_deck');

    // ---- Profile + dark mode (saved for the restart test) ----
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await screenshot(tester, '10_profile');

    // The settings are at the bottom of a lazy list: scroll down first.
    final darkModeSwitch = find.byType(SwitchListTile);
    await tester.scrollUntilVisible(
      darkModeSwitch,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(darkModeSwitch);
    await tester.pumpAndSettle();
    await screenshot(tester, '11_profile_dark');
  });
}
