# http App — Contact Management with HTTP API

Flutter contact management app that connects to a Python Flask backend server with SQLite database.

## Architecture

- **Frontend**: Flutter app with HTTP client
- **Backend**: Python Flask REST API
- **Database**: SQLite (server-side)

## Features

- Create, read, update, delete contacts via REST API
- Image picker for contact photos (gallery/camera)
- Real-time server communication
- Clean separation of concerns (API service layer)

## Setup

### 1. Start the Python Server

Navigate to the server directory and start Flask:

```bash
cd ../server
pip install -r requirements.txt
python app.py
```

Server runs on `http://localhost:5000`

### 2. Configure API Endpoint

Edit `lib/services/api_service.dart` and update the `baseUrl`:

```dart
// For Android Emulator:
static const String baseUrl = 'http://10.0.2.2:5000/api';

// For iOS Simulator or Desktop:
static const String baseUrl = 'http://localhost:5000/api';

// For Physical Device (replace with your computer's IP):
static const String baseUrl = 'http://192.168.x.x:5000/api';
```

### 3. Run the Flutter App

```bash
flutter pub get
flutter run
```

## Tech Stack

### Flutter Dependencies
- `http: ^1.1.0` - HTTP client for API calls
- `image_picker: ^1.0.5` - Camera/gallery access
- `cupertino_icons: ^1.0.8` - iOS-style icons

### Python Dependencies
- `Flask: 3.0.0` - Web framework
- `flask-cors: 4.0.0` - CORS support

## API Endpoints

- `GET /api/health` - Health check
- `GET /api/contacts` - Get all contacts
- `GET /api/contacts/<id>` - Get single contact
- `POST /api/contacts` - Create contact
- `PUT /api/contacts/<id>` - Update contact
- `DELETE /api/contacts/<id>` - Delete contact

## Project Structure

```
lib/
├── main.dart                  # App entry point
├── models/
│   └── contact.dart          # Contact model
├── screens/
│   └── contact_form.dart     # Add/edit form
└── services/
    ├── api_service.dart      # HTTP API client
    ├── database_helper.dart  # Wrapper for API calls
    └── image_service.dart    # Image utilities
```

## Notes

- Server must be running before launching the app
- Image paths are stored as strings; images remain local to the device
- Network permissions may be required (check platform manifests)
- For production, implement proper authentication and HTTPS

## Troubleshooting

**Cannot connect to server:**
- Verify server is running (`python app.py`)
- Check API baseUrl matches your environment
- For physical devices, ensure computer and device are on same network
- Check firewall settings

**Image picker not working:**
- Android: Add permissions to `AndroidManifest.xml`
- iOS: Add permissions to `Info.plist`
