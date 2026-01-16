# Contact Management Server

Python Flask REST API server with SQLite database for contact management.

## Setup

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Run the server:
```bash
python app.py
```

The server will start on `http://localhost:5000`

## API Endpoints

- `GET /api/health` - Health check
- `GET /api/contacts` - Get all contacts
- `GET /api/contacts/<id>` - Get single contact
- `POST /api/contacts` - Create new contact
- `PUT /api/contacts/<id>` - Update contact
- `DELETE /api/contacts/<id>` - Delete contact

## Database

SQLite database file: `contacts.db` (created automatically on first run)

### Contact Schema
```sql
CREATE TABLE contacts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    imagePath TEXT NOT NULL
);
```

## CORS

CORS is enabled for all origins to allow Flutter app to connect.
