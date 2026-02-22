# Mama Storia Comics - Flutter App

A Flutter application for creating and managing comics, built with modern Flutter practices and Firebase backend.

## Features

- Comic creation and editing
- User authentication with Google Sign-In
- Push notifications via Firebase Messaging
- Offline comic reading
- PDF export functionality
- Multi-language support (English and Indonesian)
- Dark/Light theme support

## Architecture

This project follows Clean Architecture principles with:

- **Presentation Layer**: Widgets and screens using Riverpod for state management
- **Domain Layer**: Business logic in providers and repositories
- **Data Layer**: API calls and local storage

### Key Technologies

- **State Management**: Riverpod
- **Navigation**: Go Router
- **Networking**: Dio with Retrofit
- **Local Storage**: Shared Preferences
- **Backend**: Firebase (Firestore, Messaging, Data Connect)
- **Code Generation**: Freezed, JSON Serializable

## Getting Started

### Prerequisites

- Flutter SDK (^3.8.0)
- Dart SDK
- Firebase project with configured services

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd mama_story_flutter
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure Firebase:
   - Copy `google-services.json` to `android/app/`
   - Copy `GoogleService-Info.plist` to `ios/Runner/`
   - Update Firebase configuration in `lib/firebase_options.dart`

4. Set up environment variables:
   - Copy `.env.example` to `.env`
   - Fill in required API keys and configurations

5. Generate code:
   ```bash
   flutter pub run build_runner build
   ```

6. Run the app:
   ```bash
   flutter run
   ```

### Testing

Run tests with coverage:
```bash
flutter test --coverage
```

### Building

Build for production:
```bash
flutter build apk --release
flutter build ios --release
```

## Project Structure

```
lib/
├── core/                 # Core utilities and configurations
├── models/               # Data models
├── providers/            # Riverpod providers
├── repositories/         # Data repositories
├── screens/              # UI screens
├── widgets/              # Reusable widgets
└── l10n/                 # Localization files

test/                     # Unit and widget tests
android/                  # Android specific code
ios/                      # iOS specific code
```

## Contributing

1. Follow the established code style (enforced by flutter_lints)
2. Write tests for new features
3. Update documentation as needed
4. Ensure all tests pass before submitting PR

## License

This project is proprietary. See LICENSE file for details.
