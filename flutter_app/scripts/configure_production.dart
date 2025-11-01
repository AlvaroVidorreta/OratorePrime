#!/usr/bin/env dart

import 'dart:io';
import 'dart:convert';

/// Script to configure production API keys and Firebase settings
/// Usage: dart scripts/configure_production.dart
void main(List<String> args) async {
  print('🔧 Configuring Oratore for production deployment...\n');

  // Check if running in CI/CD environment
  final isCI = Platform.environment['CI'] == 'true';
  
  try {
    // Configure Gemini API Key
    await configureGeminiApiKey(isCI);
    
    // Configure Firebase
    await configureFirebase(isCI);
    
    // Validate configuration
    await validateConfiguration();
    
    print('\n✅ Production configuration completed successfully!');
    print('📱 Ready to build production releases.');
    
  } catch (e) {
    print('\n❌ Configuration failed: $e');
    exit(1);
  }
}

/// Configure Gemini API key for production
Future<void> configureGeminiApiKey(bool isCI) async {
  print('🔑 Configuring Gemini API key...');
  
  String? apiKey;
  
  if (isCI) {
    // In CI/CD, get from environment variable
    apiKey = Platform.environment['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY environment variable not set in CI/CD');
    }
  } else {
    // Interactive mode - prompt user
    stdout.write('Enter your Gemini API key: ');
    apiKey = stdin.readLineSync();
    
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Gemini API key is required');
    }
    
    // Basic validation
    if (apiKey.length < 20 || !apiKey.startsWith('AIza')) {
      throw Exception('Invalid Gemini API key format');
    }
  }
  
  // Update app config with the API key
  final configFile = File('lib/core/config/app_config.dart');
  if (!configFile.existsSync()) {
    throw Exception('App config file not found');
  }
  
  String configContent = await configFile.readAsString();
  configContent = configContent.replaceAll(
    'AIzaSyDummyGeminiKeyForProductionReplaceMeWithRealKey',
    apiKey,
  );
  
  await configFile.writeAsString(configContent);
  print('✅ Gemini API key configured');
}

/// Configure Firebase project settings
Future<void> configureFirebase(bool isCI) async {
  print('🔥 Configuring Firebase...');
  
  // Check if Firebase config files exist
  final androidConfig = File('android/app/google-services.json');
  final iosConfig = File('ios/Runner/GoogleService-Info.plist');
  
  if (!androidConfig.existsSync()) {
    if (isCI) {
      // In CI/CD, expect config to be provided via secrets
      final configContent = Platform.environment['GOOGLE_SERVICES_JSON'];
      if (configContent != null) {
        await androidConfig.writeAsString(configContent);
      } else {
        throw Exception('google-services.json not found and GOOGLE_SERVICES_JSON not set');
      }
    } else {
      print('⚠️  google-services.json not found. Please download from Firebase Console.');
      print('   Place it at: android/app/google-services.json');
    }
  }
  
  if (!iosConfig.existsSync()) {
    if (isCI) {
      // In CI/CD, expect config to be provided via secrets
      final configContent = Platform.environment['GOOGLE_SERVICE_INFO_PLIST'];
      if (configContent != null) {
        await iosConfig.writeAsString(configContent);
      } else {
        throw Exception('GoogleService-Info.plist not found and GOOGLE_SERVICE_INFO_PLIST not set');
      }
    } else {
      print('⚠️  GoogleService-Info.plist not found. Please download from Firebase Console.');
      print('   Place it at: ios/Runner/GoogleService-Info.plist');
    }
  }
  
  print('✅ Firebase configuration checked');
}

/// Validate the production configuration
Future<void> validateConfiguration() async {
  print('🔍 Validating configuration...');
  
  final errors = <String>[];
  
  // Check Gemini API key
  final configFile = File('lib/core/config/app_config.dart');
  if (configFile.existsSync()) {
    final content = await configFile.readAsString();
    if (content.contains('Dummy')) {
      errors.add('Gemini API key still contains dummy value');
    }
  } else {
    errors.add('App config file not found');
  }
  
  // Check Firebase Android config
  final androidConfig = File('android/app/google-services.json');
  if (androidConfig.existsSync()) {
    try {
      final content = await androidConfig.readAsString();
      final json = jsonDecode(content);
      if (json['project_info']['project_id'] == 'oratore-production') {
        // This is still the template - warn user
        print('⚠️  Using template Firebase project ID. Update with your actual project.');
      }
    } catch (e) {
      errors.add('Invalid google-services.json format');
    }
  } else {
    errors.add('google-services.json not found');
  }
  
  // Check Firebase iOS config
  final iosConfig = File('ios/Runner/GoogleService-Info.plist');
  if (!iosConfig.existsSync()) {
    errors.add('GoogleService-Info.plist not found');
  }
  
  // Check signing configuration
  final keyProperties = File('android/key.properties');
  if (!keyProperties.existsSync()) {
    print('⚠️  Android signing not configured. Run signing setup script.');
  }
  
  if (errors.isNotEmpty) {
    throw Exception('Configuration validation failed:\n${errors.join('\n')}');
  }
  
  print('✅ Configuration validation passed');
}