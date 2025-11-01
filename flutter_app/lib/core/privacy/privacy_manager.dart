import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/logger.dart';
import '../security/security_manager.dart';

/// Privacy manager for user data protection and consent management
class PrivacyManager {
  static final PrivacyManager _instance = PrivacyManager._internal();
  factory PrivacyManager() => _instance;
  PrivacyManager._internal();

  SharedPreferences? _prefs;
  final SecurityManager _securityManager = SecurityManager();
  bool _isInitialized = false;

  // Privacy settings keys
  static const String _consentKey = 'privacy_consent';
  static const String _dataRetentionKey = 'data_retention_settings';
  static const String _analyticsKey = 'analytics_enabled';
  static const String _crashReportingKey = 'crash_reporting_enabled';
  static const String _dataExportKey = 'data_export_requests';
  static const String _dataDeletionKey = 'data_deletion_requests';

  /// Initialize privacy manager
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      Logger.info('Initializing privacy manager');
      
      _prefs = await SharedPreferences.getInstance();
      await _securityManager.initialize();
      
      // Set default privacy settings if not exists
      await _setDefaultPrivacySettings();
      
      _isInitialized = true;
      Logger.info('Privacy manager initialized');
    } catch (e) {
      Logger.error('Failed to initialize privacy manager', error: e);
      rethrow;
    }
  }

  /// Set default privacy settings
  Future<void> _setDefaultPrivacySettings() async {
    if (_prefs == null) return;

    // Set conservative defaults
    if (!_prefs!.containsKey(_analyticsKey)) {
      await _prefs!.setBool(_analyticsKey, false);
    }
    
    if (!_prefs!.containsKey(_crashReportingKey)) {
      await _prefs!.setBool(_crashReportingKey, false);
    }

    // Set default data retention period (30 days)
    if (!_prefs!.containsKey(_dataRetentionKey)) {
      final settings = DataRetentionSettings(
        sessionDataDays: 30,
        audioDataDays: 7,
        analyticsDataDays: 90,
        crashDataDays: 30,
      );
      await _saveDataRetentionSettings(settings);
    }
  }

  /// Record user consent
  Future<void> recordConsent(PrivacyConsent consent) async {
    try {
      if (_prefs == null) {
        throw PrivacyException('Privacy manager not initialized');
      }

      final consentData = {
        'version': consent.version,
        'timestamp': consent.timestamp.toIso8601String(),
        'dataCollection': consent.dataCollection,
        'analytics': consent.analytics,
        'crashReporting': consent.crashReporting,
        'marketing': consent.marketing,
        'ipAddress': consent.ipAddress,
        'userAgent': consent.userAgent,
      };

      await _securityManager.storeSecureData(_consentKey, jsonEncode(consentData));
      Logger.info('Privacy consent recorded: version ${consent.version}');
    } catch (e) {
      Logger.error('Failed to record privacy consent', error: e);
      throw PrivacyException('Failed to record consent: ${e.toString()}');
    }
  }

  /// Get current consent status
  Future<PrivacyConsent?> getConsent() async {
    try {
      final consentJson = await _securityManager.getSecureData(_consentKey);
      if (consentJson == null) return null;

      final consentData = jsonDecode(consentJson) as Map<String, dynamic>;
      
      return PrivacyConsent(
        version: consentData['version'] as String,
        timestamp: DateTime.parse(consentData['timestamp'] as String),
        dataCollection: consentData['dataCollection'] as bool,
        analytics: consentData['analytics'] as bool,
        crashReporting: consentData['crashReporting'] as bool,
        marketing: consentData['marketing'] as bool,
        ipAddress: consentData['ipAddress'] as String?,
        userAgent: consentData['userAgent'] as String?,
      );
    } catch (e) {
      Logger.error('Failed to get privacy consent', error: e);
      return null;
    }
  }

  /// Check if user has given consent for specific purpose
  Future<bool> hasConsentFor(ConsentPurpose purpose) async {
    try {
      final consent = await getConsent();
      if (consent == null) return false;

      switch (purpose) {
        case ConsentPurpose.dataCollection:
          return consent.dataCollection;
        case ConsentPurpose.analytics:
          return consent.analytics;
        case ConsentPurpose.crashReporting:
          return consent.crashReporting;
        case ConsentPurpose.marketing:
          return consent.marketing;
      }
    } catch (e) {
      Logger.error('Failed to check consent for purpose: $purpose', error: e);
      return false;
    }
  }

  /// Update consent for specific purpose
  Future<void> updateConsent(ConsentPurpose purpose, bool granted) async {
    try {
      final currentConsent = await getConsent();
      if (currentConsent == null) {
        throw PrivacyException('No existing consent found');
      }

      PrivacyConsent updatedConsent;
      switch (purpose) {
        case ConsentPurpose.dataCollection:
          updatedConsent = currentConsent.copyWith(dataCollection: granted);
          break;
        case ConsentPurpose.analytics:
          updatedConsent = currentConsent.copyWith(analytics: granted);
          break;
        case ConsentPurpose.crashReporting:
          updatedConsent = currentConsent.copyWith(crashReporting: granted);
          break;
        case ConsentPurpose.marketing:
          updatedConsent = currentConsent.copyWith(marketing: granted);
          break;
      }

      await recordConsent(updatedConsent);
      Logger.info('Updated consent for $purpose: $granted');
    } catch (e) {
      Logger.error('Failed to update consent', error: e);
      throw PrivacyException('Failed to update consent: ${e.toString()}');
    }
  }

  /// Set data retention settings
  Future<void> setDataRetentionSettings(DataRetentionSettings settings) async {
    try {
      await _saveDataRetentionSettings(settings);
      Logger.info('Data retention settings updated');
    } catch (e) {
      Logger.error('Failed to set data retention settings', error: e);
      throw PrivacyException('Failed to set retention settings: ${e.toString()}');
    }
  }

  /// Get data retention settings
  Future<DataRetentionSettings> getDataRetentionSettings() async {
    try {
      final settingsJson = await _securityManager.getSecureData(_dataRetentionKey);
      if (settingsJson == null) {
        return const DataRetentionSettings();
      }

      final settingsData = jsonDecode(settingsJson) as Map<String, dynamic>;
      
      return DataRetentionSettings(
        sessionDataDays: settingsData['sessionDataDays'] as int? ?? 30,
        audioDataDays: settingsData['audioDataDays'] as int? ?? 7,
        analyticsDataDays: settingsData['analyticsDataDays'] as int? ?? 90,
        crashDataDays: settingsData['crashDataDays'] as int? ?? 30,
      );
    } catch (e) {
      Logger.error('Failed to get data retention settings', error: e);
      return const DataRetentionSettings();
    }
  }

  /// Save data retention settings
  Future<void> _saveDataRetentionSettings(DataRetentionSettings settings) async {
    final settingsData = {
      'sessionDataDays': settings.sessionDataDays,
      'audioDataDays': settings.audioDataDays,
      'analyticsDataDays': settings.analyticsDataDays,
      'crashDataDays': settings.crashDataDays,
    };

    await _securityManager.storeSecureData(_dataRetentionKey, jsonEncode(settingsData));
  }

  /// Request data export
  Future<String> requestDataExport() async {
    try {
      final requestId = _generateRequestId();
      final request = DataRequest(
        id: requestId,
        type: DataRequestType.export,
        timestamp: DateTime.now(),
        status: DataRequestStatus.pending,
      );

      await _saveDataRequest(_dataExportKey, request);
      Logger.info('Data export requested: $requestId');
      
      return requestId;
    } catch (e) {
      Logger.error('Failed to request data export', error: e);
      throw PrivacyException('Failed to request data export: ${e.toString()}');
    }
  }

  /// Request data deletion
  Future<String> requestDataDeletion() async {
    try {
      final requestId = _generateRequestId();
      final request = DataRequest(
        id: requestId,
        type: DataRequestType.deletion,
        timestamp: DateTime.now(),
        status: DataRequestStatus.pending,
      );

      await _saveDataRequest(_dataDeletionKey, request);
      Logger.info('Data deletion requested: $requestId');
      
      return requestId;
    } catch (e) {
      Logger.error('Failed to request data deletion', error: e);
      throw PrivacyException('Failed to request data deletion: ${e.toString()}');
    }
  }

  /// Get data requests
  Future<List<DataRequest>> getDataRequests(DataRequestType type) async {
    try {
      final key = type == DataRequestType.export ? _dataExportKey : _dataDeletionKey;
      final requestsJson = await _securityManager.getSecureData(key);
      
      if (requestsJson == null) return [];

      final requestsList = jsonDecode(requestsJson) as List<dynamic>;
      
      return requestsList.map((requestData) {
        final data = requestData as Map<String, dynamic>;
        return DataRequest(
          id: data['id'] as String,
          type: DataRequestType.values.firstWhere(
            (t) => t.toString() == data['type'],
          ),
          timestamp: DateTime.parse(data['timestamp'] as String),
          status: DataRequestStatus.values.firstWhere(
            (s) => s.toString() == data['status'],
          ),
        );
      }).toList();
    } catch (e) {
      Logger.error('Failed to get data requests', error: e);
      return [];
    }
  }

  /// Save data request
  Future<void> _saveDataRequest(String key, DataRequest request) async {
    final existingRequests = await getDataRequests(request.type);
    existingRequests.add(request);

    final requestsData = existingRequests.map((r) => {
      'id': r.id,
      'type': r.type.toString(),
      'timestamp': r.timestamp.toIso8601String(),
      'status': r.status.toString(),
    }).toList();

    await _securityManager.storeSecureData(key, jsonEncode(requestsData));
  }

  /// Generate unique request ID
  String _generateRequestId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp * 1000 + (timestamp % 1000)).toString();
    return 'req_$random';
  }

  /// Anonymize user data
  Map<String, dynamic> anonymizeData(Map<String, dynamic> data) {
    try {
      final anonymized = Map<String, dynamic>.from(data);

      // Remove or hash personally identifiable information
      final piiFields = ['userId', 'email', 'name', 'phone', 'address'];
      
      for (final field in piiFields) {
        if (anonymized.containsKey(field)) {
          final value = anonymized[field];
          if (value is String && value.isNotEmpty) {
            anonymized[field] = _securityManager.hashData(value);
          } else {
            anonymized.remove(field);
          }
        }
      }

      // Remove IP addresses
      anonymized.remove('ipAddress');
      anonymized.remove('ip');

      // Generalize timestamps (remove precise timing)
      if (anonymized.containsKey('timestamp')) {
        final timestamp = DateTime.parse(anonymized['timestamp'] as String);
        final generalizedTimestamp = DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
        );
        anonymized['timestamp'] = generalizedTimestamp.toIso8601String();
      }

      Logger.debug('Data anonymized');
      return anonymized;
    } catch (e) {
      Logger.error('Failed to anonymize data', error: e);
      return data;
    }
  }

  /// Check if data should be retained
  Future<bool> shouldRetainData(String dataType, DateTime createdAt) async {
    try {
      final settings = await getDataRetentionSettings();
      final now = DateTime.now();
      
      int retentionDays;
      switch (dataType.toLowerCase()) {
        case 'session':
          retentionDays = settings.sessionDataDays;
          break;
        case 'audio':
          retentionDays = settings.audioDataDays;
          break;
        case 'analytics':
          retentionDays = settings.analyticsDataDays;
          break;
        case 'crash':
          retentionDays = settings.crashDataDays;
          break;
        default:
          retentionDays = 30; // Default retention
      }

      final retentionDate = createdAt.add(Duration(days: retentionDays));
      return now.isBefore(retentionDate);
    } catch (e) {
      Logger.error('Failed to check data retention', error: e);
      return true; // Default to retain if check fails
    }
  }

  /// Get privacy status
  Future<PrivacyStatus> getPrivacyStatus() async {
    try {
      final consent = await getConsent();
      final retentionSettings = await getDataRetentionSettings();
      final exportRequests = await getDataRequests(DataRequestType.export);
      final deletionRequests = await getDataRequests(DataRequestType.deletion);

      return PrivacyStatus(
        hasConsent: consent != null,
        consentVersion: consent?.version,
        dataRetentionSettings: retentionSettings,
        pendingExportRequests: exportRequests.where((r) => r.status == DataRequestStatus.pending).length,
        pendingDeletionRequests: deletionRequests.where((r) => r.status == DataRequestStatus.pending).length,
      );
    } catch (e) {
      Logger.error('Failed to get privacy status', error: e);
      return const PrivacyStatus(
        hasConsent: false,
        dataRetentionSettings: DataRetentionSettings(),
        pendingExportRequests: 0,
        pendingDeletionRequests: 0,
      );
    }
  }

  /// Clear all privacy data
  Future<void> clearAllPrivacyData() async {
    try {
      await _securityManager.removeSecureData(_consentKey);
      await _securityManager.removeSecureData(_dataRetentionKey);
      await _securityManager.removeSecureData(_dataExportKey);
      await _securityManager.removeSecureData(_dataDeletionKey);
      
      Logger.info('All privacy data cleared');
    } catch (e) {
      Logger.error('Failed to clear privacy data', error: e);
    }
  }

  /// Dispose privacy manager
  void dispose() {
    Logger.info('Disposing privacy manager');
    _isInitialized = false;
  }
}

/// Privacy consent model
class PrivacyConsent {
  final String version;
  final DateTime timestamp;
  final bool dataCollection;
  final bool analytics;
  final bool crashReporting;
  final bool marketing;
  final String? ipAddress;
  final String? userAgent;

  const PrivacyConsent({
    required this.version,
    required this.timestamp,
    required this.dataCollection,
    required this.analytics,
    required this.crashReporting,
    required this.marketing,
    this.ipAddress,
    this.userAgent,
  });

  PrivacyConsent copyWith({
    String? version,
    DateTime? timestamp,
    bool? dataCollection,
    bool? analytics,
    bool? crashReporting,
    bool? marketing,
    String? ipAddress,
    String? userAgent,
  }) {
    return PrivacyConsent(
      version: version ?? this.version,
      timestamp: timestamp ?? this.timestamp,
      dataCollection: dataCollection ?? this.dataCollection,
      analytics: analytics ?? this.analytics,
      crashReporting: crashReporting ?? this.crashReporting,
      marketing: marketing ?? this.marketing,
      ipAddress: ipAddress ?? this.ipAddress,
      userAgent: userAgent ?? this.userAgent,
    );
  }
}

/// Data retention settings
class DataRetentionSettings {
  final int sessionDataDays;
  final int audioDataDays;
  final int analyticsDataDays;
  final int crashDataDays;

  const DataRetentionSettings({
    this.sessionDataDays = 30,
    this.audioDataDays = 7,
    this.analyticsDataDays = 90,
    this.crashDataDays = 30,
  });
}

/// Data request model
class DataRequest {
  final String id;
  final DataRequestType type;
  final DateTime timestamp;
  final DataRequestStatus status;

  const DataRequest({
    required this.id,
    required this.type,
    required this.timestamp,
    required this.status,
  });
}

/// Privacy status
class PrivacyStatus {
  final bool hasConsent;
  final String? consentVersion;
  final DataRetentionSettings dataRetentionSettings;
  final int pendingExportRequests;
  final int pendingDeletionRequests;

  const PrivacyStatus({
    required this.hasConsent,
    this.consentVersion,
    required this.dataRetentionSettings,
    required this.pendingExportRequests,
    required this.pendingDeletionRequests,
  });
}

/// Consent purposes
enum ConsentPurpose {
  dataCollection,
  analytics,
  crashReporting,
  marketing,
}

/// Data request types
enum DataRequestType {
  export,
  deletion,
}

/// Data request status
enum DataRequestStatus {
  pending,
  processing,
  completed,
  failed,
}

/// Privacy exception
class PrivacyException implements Exception {
  final String message;
  
  const PrivacyException(this.message);
  
  @override
  String toString() => 'PrivacyException: $message';
}