import 'package:go_router/go_router.dart';

import 'screens/deck_detail_screen.dart';
import 'screens/home_shell.dart';
import 'screens/study_screen.dart';

/// All screens of the app and their URLs.
///
///   /                     -> Home (tabs: Library, Discover, Profile)
///   /deck/science         -> Deck details
///   /study/science        -> Study session
///
/// The same paths work as deep links, for example:
///   flashquest://app/deck/science
final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeShell(),
      routes: [
        GoRoute(
          path: 'deck/:deckId',
          builder: (context, state) =>
              DeckDetailScreen(deckId: state.pathParameters['deckId']!),
        ),
        GoRoute(
          path: 'study/:deckId',
          builder: (context, state) =>
              StudyScreen(deckId: state.pathParameters['deckId']!),
        ),
      ],
    ),
  ],
);
