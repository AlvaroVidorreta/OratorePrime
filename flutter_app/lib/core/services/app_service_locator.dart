import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../database/database_service.dart';
import '../network/gemini_api_client.dart';
import '../preferences/preferences_service.dart';
import '../permissions/permission_service.dart';
import '../../features/practice/data/repositories/session_repository.dart';
import '../../features/practice/data/repositories/sqlite_session_repository.dart';
import '../../features/practice/data/audio_recording_repository.dart';
import '../../features/practice/data/flutter_sound_recording_repository.dart';
import '../../features/practice/data/ai_analysis_repository.dart';
import '../../features/practice/data/gemini_analysis_repository.dart';

/// Central service locator for dependency injection
class AppServiceLocator {
  static final AppServiceLocator _instance = AppServiceLocator._internal();
  factory AppServiceLocator() => _instance;
  AppServiceLocator._internal();

  // Core services
  late final DatabaseService _databaseService;
  late final GeminiApiClient _geminiApiClient;
  late final PreferencesService _preferencesService;
  late final PermissionService _permissionService;

  // Repositories
  late final SessionRepository _sessionRepository;
  late final AudioRecordingRepository _audioRecordingRepository;
  late final AiAnalysisRepository _aiAnalysisRepository;

  bool _initialized = false;

  /// Initialize all services
  Future<void> initialize() async {
    if (_initialized) return;

    // Validate configuration
    AppConfig.validateConfig();

    // Initialize core services
    _databaseService = DatabaseService.instance;
    await _databaseService.initialize();

    _geminiApiClient = GeminiApiClient(apiKey: AppConfig.geminiApiKey);
    _preferencesService = PreferencesService();
    await _preferencesService.initialize();

    _permissionService = PermissionService();

    // Initialize repositories
    _sessionRepository = SqliteSessionRepository(_databaseService);
    _audioRecordingRepository = FlutterSoundRecordingRepository();
    _aiAnalysisRepository = GeminiAnalysisRepository(_geminiApiClient);

    _initialized = true;
  }

  /// Get database service
  DatabaseService get databaseService {
    _ensureInitialized();
    return _databaseService;
  }

  /// Get Gemini API client
  GeminiApiClient get geminiApiClient {
    _ensureInitialized();
    return _geminiApiClient;
  }

  /// Get preferences service
  PreferencesService get preferencesService {
    _ensureInitialized();
    return _preferencesService;
  }

  /// Get permission service
  PermissionService get permissionService {
    _ensureInitialized();
    return _permissionService;
  }

  /// Get session repository
  SessionRepository get sessionRepository {
    _ensureInitialized();
    return _sessionRepository;
  }

  /// Get audio recording repository
  AudioRecordingRepository get audioRecordingRepository {
    _ensureInitialized();
    return _audioRecordingRepository;
  }

  /// Get AI analysis repository
  AiAnalysisRepository get aiAnalysisRepository {
    _ensureInitialized();
    return _aiAnalysisRepository;
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('AppServiceLocator must be initialized before use');
    }
  }

  /// Dispose all services
  Future<void> dispose() async {
    if (!_initialized) return;

    await _audioRecordingRepository.dispose();
    await _databaseService.close();
    
    _initialized = false;
  }
}

/// Riverpod providers for services
final appServiceLocatorProvider = Provider<AppServiceLocator>((ref) {
  return AppServiceLocator();
});

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return ref.watch(appServiceLocatorProvider).databaseService;
});

final geminiApiClientProvider = Provider<GeminiApiClient>((ref) {
  return ref.watch(appServiceLocatorProvider).geminiApiClient;
});

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return ref.watch(appServiceLocatorProvider).preferencesService;
});

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return ref.watch(appServiceLocatorProvider).permissionService;
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return ref.watch(appServiceLocatorProvider).sessionRepository;
});

final audioRecordingRepositoryProvider = Provider<AudioRecordingRepository>((ref) {
  return ref.watch(appServiceLocatorProvider).audioRecordingRepository;
});

final aiAnalysisRepositoryProvider = Provider<AiAnalysisRepository>((ref) {
  return ref.watch(appServiceLocatorProvider).aiAnalysisRepository;
});