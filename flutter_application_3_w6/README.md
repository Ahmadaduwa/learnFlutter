# flutter_application_3
# flutter_application_3_w6 — Contact List (In-Memory)

Simple contact list that ships with sample avatars, allows adding new people, and shows a detail screen.

## Features
- Preloaded contacts with circular avatars from `assets/images/`.
- Add contact form with validation for name and Thai-style phone numbers.
- Detail screen displays the selected contact image, name, and phone.
- Navigation via named routes (`/`, `/second`, `/addPerson`).

## Run
```bash
flutter pub get
flutter run
```

## Notes
- Contacts are kept in memory only; restarting the app resets data.
- Ensure the images under `assets/images/` exist (e.g., `ahmad.jpg`, `thankrit.gif`, `niti.jpg`, `profile.jpg`).

## Notable Files
- `lib/main.dart` — home list, navigation, add button.
- `lib/AddPerson.dart` — form and validation.
- `lib/secondScreen.dart` — contact detail view.
