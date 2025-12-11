# flutter_application_1 — Namer App

Word-pair generator with favorites, built from the Flutter codelab and wired with Provider state.

## Features
- Generate random word pairs and like/unlike them.
- View your favorites list; selections persist in memory during the session.
- Responsive layout using `NavigationRail` for wide screens.
- State managed with `ChangeNotifier` + `Provider`.

## Tech Stack
- Flutter 3.9
- Packages: `english_words`, `provider`.

## Run
```bash
flutter pub get
flutter run
```

## Notable Files
- `lib/main.dart` — app entry, navigation rail, generator, favorites list.
