#!/usr/bin/env dart

import 'dart:io';
import 'dart:convert';

/// Script to test API connectivity and Firebase services
/// Usage: dart scripts/test_api_connectivity.dart
void main(List<String> args) async {
  print('🧪 Testing API connectivity and Firebase services...\n');

  try {
    // Test Gemini API connectivity
    await testGeminiApi();
    
    // Test Firebase connectivity (basic check)
    await testFirebaseConfig();
    
    print('\n✅ All connectivity tests passed!');
    print('🚀 Ready for production deployment.');
    
  } catch (e) {
    print('\n❌ Connectivity test failed: $e');
    exit(1);
  }
}

/// Test Gemini API connectivity
Future<void> testGeminiApi() async {
  print('🤖 Testing Gemini API connectivity...');
  
  // Read API key from config
  final configFile = File('lib/core/config/app_config.dart');
  if (!configFile.existsSync()) {
    throw Exception('App config file not found');
  }
  
  final configContent = await configFile.readAsString();
  
  // Extract API key (simple regex)
  final apiKeyMatch = RegExp(r'defaultValue: \'([^\']+)\'').firstMatch(configContent);
  if (apiKeyMatch == null) {
    throw Exception('Could not extract API key from config');
  }
  
  final apiKey = apiKeyMatch.group(1)!;
  
  if (apiKey.contains('Dummy')) {
    throw Exception('API key not configured - still using dummy value');
  }
  
  // Test API connectivity with a simple request
  final client = HttpClient();
  try {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey'
    );
    
    final request = await client.getUrl(uri);
    request.headers.set('Content-Type', 'application/json');
    
    final response = await request.close();
    
    if (response.statusCode == 200) {
      print('✅ Gemini API connectivity successful');
    } else if (response.statusCode == 401) {
      throw Exception('Gemini API authentication failed - check API key');
    } else {
      throw Exception('Gemini API returned status ${response.statusCode}');
    }
    
  } finally {
    client.close();
  }
}

/// Test Firebase configuration
Future<void> testFirebaseConfig() async {
  print('🔥 Testing Firebase configuration...');
  
  // Check Android config
  final androidConfig = File('android/app/google-services.json');
  if (androidConfig.existsSync()) {
    try {
      final content = await androidConfig.readAsString();
      final json = jsonDecode(content);
      
      final projectId = json['project_info']['project_id'];
      final appId = json['client'][0]['client_info']['mobilesdk_app_id'];
      
      if (projectId != null && appId != null) {
        print('✅ Android Firebase config valid (Project: $projectId)');
      } else {
        throw Exception('Invalid Android Firebase config structure');
      }
      
    } catch (e) {
      throw Exception('Failed to parse Android Firebase config: $e');
    }
  } else {
    throw Exception('Android Firebase config not found');
  }
  
  // Check iOS config
  final iosConfig = File('ios/Runner/GoogleService-Info.plist');
  if (iosConfig.existsSync()) {
    final content = await iosConfig.readAsString();
    
    if (content.contains('<key>PROJECT_ID</key>') && 
        content.contains('<key>GOOGLE_APP_ID</key>')) {
      print('✅ iOS Firebase config valid');
    } else {
      throw Exception('Invalid iOS Firebase config structure');
    }
  } else {
    throw Exception('iOS Firebase config not found');
  }
  
  print('✅ Firebase configuration tests passed');
}

/// Test network connectivity
Future<void> testNetworkConnectivity() async {
  print('🌐 Testing network connectivity...');
  
  final client = HttpClient();
  try {
    // Test basic internet connectivity
    final request = await client.getUrl(Uri.parse('https://www.google.com'));
    final response = await request.close();
    
    if (response.statusCode == 200) {
      print('✅ Network connectivity successful');
    } else {
      throw Exception('Network connectivity failed');
    }
    
  } finally {
    client.close();
  }
}