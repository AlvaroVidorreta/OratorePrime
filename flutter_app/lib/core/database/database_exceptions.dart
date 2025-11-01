/// Base exception for database operations
abstract class DatabaseException implements Exception {
  final String message;
  final String? details;
  final Object? originalError;
  
  const DatabaseException(this.message, {this.details, this.originalError});
  
  @override
  String toString() {
    final buffer = StringBuffer('$runtimeType: $message');
    if (details != null) {
      buffer.write('\nDetails: $details');
    }
    if (originalError != null) {
      buffer.write('\nOriginal error: $originalError');
    }
    return buffer.toString();
  }
}

/// Exception thrown when database initialization fails
class DatabaseInitializationException extends DatabaseException {
  const DatabaseInitializationException(
    String message, {
    String? details,
    Object? originalError,
  }) : super(message, details: details, originalError: originalError);
}

/// Exception thrown when database migration fails
class DatabaseMigrationException extends DatabaseException {
  final int fromVersion;
  final int toVersion;
  
  const DatabaseMigrationException(
    String message,
    this.fromVersion,
    this.toVersion, {
    String? details,
    Object? originalError,
  }) : super(message, details: details, originalError: originalError);
}

/// Exception thrown when a database transaction fails
class DatabaseTransactionException extends DatabaseException {
  const DatabaseTransactionException(
    String message, {
    String? details,
    Object? originalError,
  }) : super(message, details: details, originalError: originalError);
}

/// Exception thrown when a database query fails
class DatabaseQueryException extends DatabaseException {
  final String query;
  final List<Object?>? arguments;
  
  const DatabaseQueryException(
    String message,
    this.query, {
    this.arguments,
    String? details,
    Object? originalError,
  }) : super(message, details: details, originalError: originalError);
}

/// Exception thrown when data validation fails before database operation
class DatabaseValidationException extends DatabaseException {
  final Map<String, dynamic>? invalidData;
  
  const DatabaseValidationException(
    String message, {
    this.invalidData,
    String? details,
    Object? originalError,
  }) : super(message, details: details, originalError: originalError);
}

/// Exception thrown when a required record is not found
class RecordNotFoundException extends DatabaseException {
  final String tableName;
  final String identifier;
  
  const RecordNotFoundException(
    this.tableName,
    this.identifier, {
    String? details,
  }) : super(
          'Record not found in $tableName with identifier: $identifier',
          details: details,
        );
}

/// Exception thrown when attempting to insert a duplicate record
class DuplicateRecordException extends DatabaseException {
  final String tableName;
  final String identifier;
  
  const DuplicateRecordException(
    this.tableName,
    this.identifier, {
    String? details,
  }) : super(
          'Duplicate record in $tableName with identifier: $identifier',
          details: details,
        );
}