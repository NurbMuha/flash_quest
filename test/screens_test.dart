import 'dart:convert';

import 'package:flash_quest/app.dart';
import 'package:flash_quest/models/deck.dart';
import 'package:flash_quest/models/flashcard.dart';
import 'package:flash_quest/models/user_progress.dart';
import 'package:flash_quest/providers/discover_provider.dart';
import 'package:flash_quest/providers/library_provider.dart';
import 'package:flash_quest/providers/progress_provider.dart';
import 'package:flash_quest/providers/theme_provider.dart';
import 'package:flash_quest/router.dart';
import 'package:flash_quest/services/storage_service.dart';
import 'package:flash_quest/services/trivia_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A fake server, so widget tests never touch the real internet.
/// When [failFirst] is true, the first request fails (to test Retry).
TriviaApiService fakeApi({bool failFirst = false}) {
  var calls = 0;
  return TriviaApiService(
    client: MockClient((request) async {
      calls++;
      if (failFirst && calls == 1) {
        throw http.ClientException('offline');
      }
      return http.Response(
        jsonEncode({
          'byCategory': {'science': 1996, 'history': 1664},
        }),
        200,
      );
    }),
  );
}

Deck sampleDeck() {
  final card = Flashcard(
    id: 'c1',
    question:
        'A deliberately long question to check that long text never '
        'overflows the card, even on a very small phone screen?',
    answer: 'A long answer',
    explanation: 'Some explanation text that is shown on the back side.',
    difficulty: 'hard',
    tags: const ['science:chemistry', 'science:physics'],
    dueDate: DateTime(2020),
  );
  return Deck(id: 'science', cards: [card], isFavorite: true);
}

/// Builds the whole app with fake data, like main() does.
Future<void> pumpApp(
  WidgetTester tester, {
  required TriviaApiService api,
  List<Deck> decks = const [],
}) async {
  SharedPreferences.setMockInitialValues({});
  final storage = StorageService(await SharedPreferences.getInstance());
  appRouter.go('/');

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(storage: storage, isDarkMode: false),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              LibraryProvider(storage: storage, api: api, initialDecks: decks),
        ),
        ChangeNotifierProvider(
          create: (_) => ProgressProvider(
            storage: storage,
            initialProgress: const UserProgress(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DiscoverProvider(api: api)..loadDecks(),
        ),
      ],
      child: const FlashQuestApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// iPhone SE (1st gen) size: 320 x 568 points.
void useSmallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Discover: Error with Retry, then Success', (tester) async {
    await pumpApp(tester, api: fakeApi(failFirst: true));

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Science'), findsOneWidget);
    expect(find.text('1996 cards available'), findsOneWidget);
  });

  testWidgets('Discover: search filters the list after debounce', (
    tester,
  ) async {
    await pumpApp(tester, api: fakeApi());
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'hist');
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('History'), findsOneWidget);
    expect(find.text('Science'), findsNothing);
  });

  testWidgets('Studying a card updates the Library badge', (tester) async {
    await pumpApp(tester, api: fakeApi(), decks: [sampleDeck()]);

    // The tab badge shows 1 due card.
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('1')),
      findsWidgets,
    );

    appRouter.go('/study/science');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show answer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();
    expect(find.text('Session complete!'), findsOneWidget);

    appRouter.go('/');
    await tester.pumpAndSettle();
    expect(find.text('Done ✓'), findsOneWidget);
  });

  group('No RenderFlex overflow on a small screen', () {
    // Any overflow makes a widget test fail automatically.
    testWidgets('Library', (tester) async {
      useSmallScreen(tester);
      await pumpApp(tester, api: fakeApi(), decks: [sampleDeck()]);
      expect(find.text('My decks'), findsOneWidget);
    });

    testWidgets('Discover', (tester) async {
      useSmallScreen(tester);
      await pumpApp(tester, api: fakeApi());
      await tester.tap(find.text('Discover'));
      await tester.pumpAndSettle();
    });

    testWidgets('Profile', (tester) async {
      useSmallScreen(tester);
      await pumpApp(tester, api: fakeApi(), decks: [sampleDeck()]);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
    });

    testWidgets('Deck detail', (tester) async {
      useSmallScreen(tester);
      await pumpApp(tester, api: fakeApi(), decks: [sampleDeck()]);
      appRouter.go('/deck/science');
      await tester.pumpAndSettle();
    });

    testWidgets('Study (question and answer)', (tester) async {
      useSmallScreen(tester);
      await pumpApp(tester, api: fakeApi(), decks: [sampleDeck()]);
      appRouter.go('/study/science');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show answer'));
      await tester.pumpAndSettle();
      expect(find.text('Easy'), findsOneWidget);
    });
  });
}
