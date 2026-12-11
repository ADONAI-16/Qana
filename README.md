# QaNa (ቃና)

**An Amharic fiction reading platform.**

QaNa is a Flutter-based application designed to make Amharic fiction accessible through a clean, reader-focused digital experience.

## Features

- User registration and authentication
- Browse and search published books
- View book details and chapters
- Read available book chapters
- Save books to favorites
- User profile management
- Admin book and chapter management
- Book publication controls

## Tech Stack

### Frontend
- Flutter
- Dart

### Backend
- Python
- FastAPI
- SQLAlchemy
- PostgreSQL
- Alembic
- JWT authentication
- Argon2 password hashing

## Project Structure

```text
fiction/
├── android/
├── assets/
├── backend/
│   ├── migrations/
│   ├── main.py
│   ├── models.py
│   ├── database.py
│   ├── security.py
│   └── requirements.txt
├── ios/
├── lib/
│   ├── models/
│   ├── screens/
│   ├── theme/
│   └── widgets/
├── test/
└── pubspec.yaml
```

## Development Status

The backend foundation, database migrations, authentication, book APIs, chapter management, favorites, and automated backend tests have been implemented.

Flutter-to-backend integration and deployment are ongoing.

## Getting Started

### Flutter

```bash
flutter pub get
flutter run
```

### Backend

1. Navigate to the backend directory.
2. Create and activate a Python virtual environment.
3. Install dependencies:

```bash
pip install -r requirements-dev.txt
```

4. Configure the required database environment variables in your local `.env` file.
5. Run the FastAPI development server:

```bash
uvicorn main:app --reload
```

Never commit `.env` files or expose database credentials, JWT secrets, or other sensitive configuration.

## License

No license has been specified yet.
