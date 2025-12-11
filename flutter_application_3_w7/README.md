# flutter_application_3_w7 — Contact Management (Persistent)

CRUD contact manager with camera/gallery photos and local persistence (SQLite on mobile/desktop, SharedPreferences JSON on web).

## Features
- Create, edit, and delete contacts with name, phone, and optional photo.
- Image picker supports gallery or camera; shows broken-image fallback if missing.
- Persists data via `sqflite` on devices and `shared_preferences` on web.
- Simple empty-state guidance and snackbars for user feedback.

## Tech Stack
- Flutter 3.10
- Packages: `sqflite`, `shared_preferences`, `path`, `image_picker`, `url_launcher` (configured), `cupertino_icons`.

## Run
```bash
flutter pub get
flutter run
```

## Platform Notes
- Android/iOS: ensure camera/photo permissions are configured if you build for devices (update platform manifests as needed).
- Web: images are referenced by local paths; choose files that remain reachable in the browser session.

## Notable Files
- `lib/main.dart` — list screen with load/edit/delete and empty state.
- `lib/screens/contact_form.dart` — add/edit form, validation, image picker.
- `lib/services/database_helper.dart` — SQLite and SharedPreferences persistence.
- `lib/services/image_service.dart` — file validation helpers.
- `lib/models/contact.dart` — contact model and mapping helpers.
