# ⚡ FlashQuest

**Anki-style flashcards with game mechanics.** Download decks from a live trivia API, study them with spaced repetition, and earn XP, levels, streaks and achievements while you learn.

> Course project: Mobile Development (RMPFlutter 3301), Narxoz University

## The problem and the user

Students forget most of what they read within a few days. Spaced repetition apps like Anki work, but they feel like homework, and most people quit in the first week.

FlashQuest is for **students who want to remember facts long-term but struggle to study every day**. It keeps Anki's proven algorithm and adds what keeps people coming back to games: XP for every answer, levels, a daily goal, a streak counter and badges to unlock.

## Screenshots

| Library (home) | Discover (live API) | Debounced search |
|:---:|:---:|:---:|
| <img src="screenshots/09_library_with_deck.png" width="230"> | <img src="screenshots/02_discover.png" width="230"> | <img src="screenshots/03_search.png" width="230"> |

| Deck detail (Stack banner + Hero) | Study: question | Study: answer + Anki buttons |
|:---:|:---:|:---:|
| <img src="screenshots/05_deck_detail.png" width="230"> | <img src="screenshots/06_study_question.png" width="230"> | <img src="screenshots/07_study_answer.png" width="230"> |

| Session complete | Profile + achievements | Dark mode, after kill & restart |
|:---:|:---:|:---:|
| <img src="screenshots/08_session_complete.png" width="230"> | <img src="screenshots/10_profile.png" width="230"> | <img src="screenshots/12_after_restart.png" width="230"> |

## Features

**Learning (Anki-style)**
- Flashcards downloaded from [The Trivia API](https://the-trivia-api.com), 10 categories, thousands of cards
- 3D flip-card animation: tap to see the answer, hint and explanation
- **Again / Hard / Good / Easy** buttons with a simplified SM-2 algorithm, the same idea Anki uses. Each button shows when the card will come back
- Cards you forget ("Again") come back later in the same session
- Works **offline**: downloaded decks and your progress are saved on the phone

**Gamification**
- XP for every answer (+2 / +5 / +10 / +15) and a level every 100 XP
- Daily goal of 20 cards, with +50 bonus XP when you finish it
- 🔥 Day streak and best streak
- 8 achievements that unlock with a pop-up message
- Favorite decks with an animated heart

## Rubric checklist

| Requirement | Where in the code |
|---|---|
| Folder separation `models/ providers/ screens/ widgets/` | [`lib/`](lib) |
| 3+ connected screens with **GoRouter** | [`lib/router.dart`](lib/router.dart): Home (3 tabs) → Deck Detail → Study |
| No RenderFlex overflow | `Expanded`, `Flexible`, `Wrap`, `FittedBox`, `LayoutBuilder`. Checked by small-screen tests in [`test/screens_test.dart`](test/screens_test.dart) |
| Hero animation + Pull-to-Refresh | [`widgets/deck_icon.dart`](lib/widgets/deck_icon.dart), [`screens/discover_screen.dart`](lib/screens/discover_screen.dart) |
| Stack overlay banner, tags, responsive layout | [`widgets/deck_banner.dart`](lib/widgets/deck_banner.dart), [`screens/deck_detail_screen.dart`](lib/screens/deck_detail_screen.dart) |
| StatefulWidget + `setState()` | [`home_shell.dart`](lib/screens/home_shell.dart) (tabs), [`study_screen.dart`](lib/screens/study_screen.dart) (flip card), [`favorite_button.dart`](lib/widgets/favorite_button.dart) |
| Provider (`ChangeNotifier`) store | [`lib/providers/`](lib/providers) |
| Multi-screen sync | Studying on the Study screen updates the **due-cards badge** on the Library tab |
| `context.watch` in build / `context.read` in callbacks | All screens, e.g. [`profile_screen.dart`](lib/screens/profile_screen.dart) |
| Live REST API with `http` | [`services/trivia_api_service.dart`](lib/services/trivia_api_service.dart) |
| Type-safe `fromJson` with `(json[...] as num).toDouble()` | [`models/flashcard.dart`](lib/models/flashcard.dart), [`models/deck_info.dart`](lib/models/deck_info.dart) |
| Loading → Success → Error + Retry | [`screens/discover_screen.dart`](lib/screens/discover_screen.dart), [`widgets/error_view.dart`](lib/widgets/error_view.dart) |
| Theme loaded **before** `runApp()` | [`lib/main.dart`](lib/main.dart) |
| Decks and progress cached with `jsonEncode` | [`services/storage_service.dart`](lib/services/storage_service.dart) |
| ★ `flutter_secure_storage` | Nickname in Keychain / KeyStore: [`services/secure_storage_service.dart`](lib/services/secure_storage_service.dart) |
| ★ Deep linking | `flashquest://app/deck/science` opens a deck directly |
| ★ Search with debounce | [`providers/discover_provider.dart`](lib/providers/discover_provider.dart) (400 ms) |
| ★ Custom app icon + native splash | `flutter_launcher_icons` + `flutter_native_splash` (see `pubspec.yaml`) |

## Architecture

```
lib/
├── main.dart              # loads saved data from disk, then runApp()
├── app.dart               # MaterialApp.router + light/dark theme
├── router.dart            # GoRouter: all screens and deep-link paths
├── models/                # plain data classes (immutable, fromJson/toJson)
├── providers/             # app state (ChangeNotifier)
├── services/              # talking to the outside world: API, disk, Keychain
├── screens/               # one file per screen
├── widgets/               # small reusable UI pieces
├── theme/                 # colors and component styles
└── utils/                 # helpers: spaced repetition, category icons/colors
```

How data flows:

```
 Trivia API ──► TriviaApiService ──► DiscoverProvider / LibraryProvider ──► Screens
                                              │                          ▲
                                              ▼                          │
                                     StorageService (disk) ── notifyListeners()
```

1. A **screen** calls a provider method in a button callback with `context.read<LibraryProvider>().reviewCard(...)`.
2. The **provider** updates its data, saves it to disk, and calls `notifyListeners()`.
3. Every widget that uses `context.watch<LibraryProvider>()` rebuilds, on every screen at once.

| Provider | Responsible for |
|---|---|
| `ThemeProvider` | light / dark mode |
| `DiscoverProvider` | API deck list, loading / error state, search |
| `LibraryProvider` | downloaded decks and cards, reviews, favorites |
| `ProgressProvider` | XP, level, streak, daily goal, achievements |

## Running the app

```bash
flutter pub get
flutter run
```

Try the deep link on an iOS simulator:

```bash
xcrun simctl openurl booted "flashquest://app/deck/science"
```

Or on an Android emulator:

```bash
adb shell am start -a android.intent.action.VIEW -d "flashquest://app/deck/science"
```

## Tests

```bash
flutter test          # 19 unit + widget tests (no internet needed)
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_flow_test.dart   # full flow on a simulator
```

- `test/models_test.dart`: JSON parsing (int vs double), the offline cache round-trip, spaced repetition
- `test/progress_provider_test.dart`: XP, levels, streaks, achievements, saving to disk
- `test/screens_test.dart`: Error → Retry → Success, debounce search, badge sync, and **no overflow on a 320×568 screen** for every screen
- `integration_test/app_flow_test.dart`: the real app against the real API. Discover → search → download → study → profile → dark mode

## Tech stack

Flutter 3 · Dart 3 (null safety) · provider · go_router · http · shared_preferences · flutter_secure_storage
