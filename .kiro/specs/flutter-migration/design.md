# Flutter Migration Design Document

## Overview

This document outlines the comprehensive design for migrating Oratore from a TypeScript/React/Express web application to a native Flutter/Dart mobile application. The design follows Clean Architecture principles and Flutter best practices to create a scalable, maintainable, and performant cross-platform mobile app.

## Architecture

### High-Level Architecture

The Flutter app will follow Clean Architecture with three main layers:

```
┌─────────────────────────────────────────┐
│           Presentation Layer            │
│  (UI, Widgets, State Management)        │
├─────────────────────────────────────────┤
│             Domain Layer                │
│  (Business Logic, Use Cases, Entities)  │
├─────────────────────────────────────────┤
│              Data Layer                 │
│  (Repositories, Data Sources, Models)   │
└─────────────────────────────────────────┘
```

### State Management Strategy

**Primary Choice: Riverpod**
- Provides compile-time safety and excellent testing support
- Handles dependency injection elegantly
- Supports both synchronous and asynchronous state
- Excellent for complex state relationships in educational apps

### Project Structure

```
lib/
├── core/                    # Core utilities and constants
│   ├── constants/
│   ├── errors/
│   ├── network/
│   └── utils/
├── features/               # Feature-based organization
│   ├── practice/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── history/
│   ├── progress/
│   └── settings/
├── shared/                 # Shared components and widgets
│   ├── widgets/
│   ├── models/
│   └── services/
└── main.dart              # App entry point
```

## Components and Interfaces

### 1. Audio Recording Module

**Core Components:**
- `AudioRecordingService`: Handles native audio recording
- `AudioProcessor`: Converts and processes audio data
- `RecordingState`: Manages recording session state

**Key Interfaces:**
```dart
abstract class AudioRecordingRepository {
  Future<void> startRecording();
  Future<String> stopRecording(); // Returns base64 audio
  Stream<RecordingState> get recordingStream;
  Future<bool> hasPermission();
  Future<void> requestPermission();
}
```

**Implementation Details:**
- Use `flutter_sound` plugin for cross-platform audio recording
- Implement platform-specific optimizations for audio quality
- Handle background recording with proper lifecycle management
- Support multiple audio formats (WebM for web compatibility, AAC for mobile)

### 2. AI Analysis Service

**Core Components:**
- `GeminiApiClient`: HTTP client for Google Gemini API
- `TranscriptionService`: Handles audio-to-text conversion
- `RhetoricAnalysisService`: Processes speech analysis
- `AnalysisResultProcessor`: Formats and validates AI responses

**Key Interfaces:**
```dart
abstract class AiAnalysisRepository {
  Future<String> transcribeAudio(String audioBase64);
  Future<AnalysisResult> analyzeRhetoric(
    String transcript,
    DifficultyLevel difficulty,
    PracticeMode mode,
    String? topic,
  );
}
```

**Implementation Details:**
- Use `dio` for HTTP requests with retry logic and timeout handling
- Implement request/response interceptors for logging and error handling
- Cache analysis results locally to reduce API calls
- Handle network connectivity issues gracefully

### 3. Local Storage System

**Core Components:**
- `DatabaseService`: SQLite database management
- `SessionRepository`: Practice session CRUD operations
- `PreferencesService`: User settings and preferences
- `CacheManager`: Temporary data and offline support

**Database Schema:**
```sql
CREATE TABLE practice_sessions (
  id TEXT PRIMARY KEY,
  mode TEXT NOT NULL,
  duration INTEGER NOT NULL,
  difficulty TEXT NOT NULL,
  topic TEXT,
  transcript TEXT,
  feedback_json TEXT,
  created_at INTEGER NOT NULL
);

CREATE TABLE user_preferences (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

**Key Interfaces:**
```dart
abstract class SessionRepository {
  Future<void> saveSession(PracticeSession session);
  Future<PracticeSession?> getSession(String id);
  Future<List<PracticeSession>> getAllSessions();
  Future<void> deleteSession(String id);
  Future<void> deleteAllSessions();
}
```

### 4. Navigation System

**Implementation:**
- Use `go_router` for declarative routing
- Implement nested navigation for complex flows
- Support deep linking for session results
- Handle navigation state persistence

**Route Structure:**
```dart
final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => HomeScreen()),
    GoRoute(path: '/practice-setup', builder: (context, state) => PracticeSetupScreen()),
    GoRoute(path: '/practice', builder: (context, state) => PracticeScreen()),
    GoRoute(path: '/results/:sessionId', builder: (context, state) => ResultsScreen()),
    GoRoute(path: '/history', builder: (context, state) => HistoryScreen()),
    GoRoute(path: '/progress', builder: (context, state) => ProgressScreen()),
    GoRoute(path: '/settings', builder: (context, state) => SettingsScreen()),
  ],
);
```

### 5. UI Component System

**Design System:**
- Material 3 design language with custom theme
- Consistent color palette inspired by educational apps
- Custom widgets for practice modes, progress indicators, and feedback displays
- Responsive design for different screen sizes

**Key Custom Widgets:**
- `PracticeModeCard`: Interactive cards for mode selection
- `RecordingVisualizer`: Real-time audio waveform display
- `FeedbackScoreCard`: Animated score displays with progress indicators
- `SessionHistoryTile`: Compact session summary for history list

## Data Models

### Core Entities

```dart
// Practice Session Entity
class PracticeSession {
  final String id;
  final PracticeMode mode;
  final Duration duration;
  final DifficultyLevel difficulty;
  final String? topic;
  final String? transcript;
  final AnalysisResult? feedback;
  final DateTime createdAt;
}

// Analysis Result Entity
class AnalysisResult {
  final int overallScore;
  final ScoreDetail structure;
  final ScoreDetail clarity;
  final ScoreDetail fluency;
  final FillerWordsAnalysis fillerWords;
  final PauseAnalysis pauses;
  final List<String> suggestions;
}

// Enums
enum PracticeMode { free, random, bullet, debate, explanation }
enum DifficultyLevel { relaxed, moderate, demanding }
```

### Data Transfer Objects (DTOs)

```dart
// API Request/Response models
class AnalysisRequestDto {
  final String audioData;
  final String mode;
  final String difficulty;
  final String? topic;
  final String duration;
}

class AnalysisResponseDto {
  final String id;
  final String transcript;
  final Map<String, dynamic> feedback;
}
```

## Error Handling

### Error Types and Strategies

1. **Network Errors**
   - Implement exponential backoff retry logic
   - Show user-friendly offline messages
   - Cache requests for retry when connection restored

2. **Audio Recording Errors**
   - Handle permission denied scenarios
   - Provide fallback recording options
   - Show clear error messages with resolution steps

3. **AI Analysis Errors**
   - Implement graceful degradation for API failures
   - Provide offline analysis capabilities where possible
   - Show progress indicators during long-running operations

4. **Storage Errors**
   - Handle database corruption scenarios
   - Implement data backup and recovery
   - Provide clear storage management options

### Error Handling Implementation

```dart
// Custom Exception Classes
class AudioRecordingException implements Exception {
  final String message;
  final AudioRecordingErrorType type;
  AudioRecordingException(this.message, this.type);
}

// Error State Management
class ErrorState {
  final String message;
  final ErrorType type;
  final bool isRetryable;
  final VoidCallback? retryAction;
}
```

## Testing Strategy

### Unit Testing
- Test all business logic in use cases and repositories
- Mock external dependencies (API clients, database)
- Achieve 90%+ code coverage for core business logic
- Use `mockito` for mocking and `test` package for assertions

### Widget Testing
- Test all custom widgets in isolation
- Verify UI state changes and user interactions
- Test navigation flows and route handling
- Use `flutter_test` for widget testing framework

### Integration Testing
- Test complete user flows end-to-end
- Verify audio recording and playback functionality
- Test offline/online state transitions
- Use `integration_test` package for full app testing

### Performance Testing
- Profile audio recording performance on different devices
- Test app startup time and memory usage
- Verify smooth animations and transitions
- Use Flutter DevTools for performance profiling

## Platform-Specific Considerations

### Android Implementation
- Target API level 21+ (Android 5.0)
- Handle audio focus and interruptions properly
- Implement proper background processing for recording
- Use ProGuard for code obfuscation in release builds

### iOS Implementation
- Target iOS 12+ for maximum device compatibility
- Handle AVAudioSession configuration properly
- Implement proper background modes for audio recording
- Follow Apple's Human Interface Guidelines

### Permissions and Privacy
- Request microphone permission with clear explanations
- Implement proper permission handling flows
- Ensure GDPR compliance for EU users
- Provide clear privacy policy and data usage information

## Performance Optimizations

### Memory Management
- Implement proper disposal of audio resources
- Use object pooling for frequently created objects
- Optimize image and asset loading
- Monitor memory usage with Flutter DevTools

### Battery Optimization
- Minimize background processing during recording
- Use efficient audio encoding formats
- Implement smart caching strategies
- Optimize network requests and reduce API calls

### App Size Optimization
- Use code splitting for feature modules
- Optimize asset sizes and formats
- Remove unused dependencies and code
- Implement dynamic feature delivery where appropriate

## Security Considerations

### Data Protection
- Encrypt sensitive user data at rest
- Use secure HTTP (TLS) for all API communications
- Implement proper session management
- Follow OWASP mobile security guidelines

### API Security
- Implement proper API key management
- Use request signing for sensitive operations
- Implement rate limiting and abuse prevention
- Monitor for suspicious usage patterns

## Deployment Strategy

### Build Configuration
- Separate development, staging, and production environments
- Use environment-specific configuration files
- Implement proper signing and certificate management
- Automate build and deployment processes

### Distribution
- Prepare for Google Play Store and Apple App Store submission
- Implement proper app versioning and update mechanisms
- Create comprehensive app store listings with screenshots
- Plan for gradual rollout and A/B testing capabilities