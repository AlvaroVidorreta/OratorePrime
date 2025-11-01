# Oratore Flutter App

A Flutter mobile application for voice training and AI-powered feedback on speaking skills.

## Features

- **Practice Modes**: Free speech, random topics, bullet questions, debates, and explanations
- **AI Analysis**: Speech transcription and feedback using Google's Gemini AI
- **Performance Metrics**: Scoring for structure, clarity, fluency, filler words, and pauses
- **Progressive Difficulty**: Relaxed, moderate, and demanding feedback levels
- **Session Management**: Practice history and progress tracking

## Getting Started

### Prerequisites

- Flutter SDK (>=3.10.0)
- Dart SDK (>=3.0.0)
- Android Studio / Xcode for mobile development
- Android API 21+ / iOS 12+ for deployment

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Generate code (if needed):
   ```bash
   flutter packages pub run build_runner build
   ```

4. Run the app:
   ```bash
   flutter run
   ```

### Development

#### Project Structure

```
lib/
├── core/                    # Core utilities and constants
│   ├── constants/          # App constants
│   ├── errors/             # Error handling
│   ├── router/             # Navigation
│   ├── theme/              # App theming
│   └── utils/              # Utility functions
├── features/               # Feature-based organization
│   ├── practice/           # Practice session features
│   ├── history/            # Session history
│   ├── progress/           # Progress tracking
│   └── settings/           # App settings
└── shared/                 # Shared components
```

#### Testing

Run unit tests:
```bash
flutter test
```

Run integration tests:
```bash
flutter test integration_test/
```

Generate test coverage:
```bash
flutter test --coverage
```

#### Code Generation

This project uses code generation for:
- Riverpod providers
- JSON serialization
- Mock classes for testing

Run code generation:
```bash
flutter packages pub run build_runner build
```

Watch for changes:
```bash
flutter packages pub run build_runner watch
```

### Build

#### Android

```bash
flutter build apk --release
flutter build appbundle --release
```

#### iOS

```bash
flutter build ios --release
```

## Architecture

The app follows Clean Architecture principles with three main layers:

1. **Presentation Layer**: UI components, screens, and state management
2. **Domain Layer**: Business logic, use cases, and entities
3. **Data Layer**: Repositories, data sources, and models

### State Management

- **Riverpod**: Primary state management solution
- **Provider pattern**: For dependency injection
- **Reactive programming**: Using streams and futures

### Key Dependencies

- `flutter_riverpod`: State management
- `go_router`: Navigation
- `dio`: HTTP client
- `flutter_sound`: Audio recording
- `sqflite`: Local database
- `shared_preferences`: Simple key-value storage

## Configuration

### Environment Variables

Create a `.env` file in the root directory:

```
GEMINI_API_KEY=your_api_key_here
```

### Platform Configuration

#### Android

- Minimum SDK: API 21 (Android 5.0)
- Target SDK: Latest stable
- Permissions: Microphone, Storage, Internet

#### iOS

- Minimum version: iOS 12.0
- Permissions: Microphone access
- Background modes: Audio

## Contributing

1. Follow the existing code style and architecture
2. Write tests for new features
3. Update documentation as needed
4. Use conventional commit messages

## License

This project is licensed under the MIT License.