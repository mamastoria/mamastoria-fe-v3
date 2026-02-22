import 'dart:developer';

/// Wraps JSON deserialization and logs useful details when parsing fails.
///
/// Provides type-safe JSON parsing with comprehensive error logging
/// for easier debugging of API response issues.
///
/// Example usage:
/// ```dart
/// final user = safeFromJson(User.fromJson, json);
/// final users = safeFromJsonList(User.fromJson, jsonList);
/// ```

/// Parse a single JSON object with error handling
///
/// Returns the parsed object or rethrows with detailed error information.
T safeFromJson<T>(
  T Function(Map<String, dynamic>) fromJson,
  Map<String, dynamic> json, {
  String? modelName,
}) {
  try {
    return fromJson(json);
  } catch (e, stack) {
    final name = modelName ?? T.toString();
    log(
      '❌ [safeFromJson] Failed to parse $name\nError: $e\nJSON: $json',
      stackTrace: stack,
      name: 'SafeJson',
      level: 1000, // SEVERE
    );
    rethrow; // Let higher-level handlers or tests catch it
  }
}

/// Parse a JSON array with error handling
///
/// Returns a list of parsed objects or rethrows with detailed error information.
/// Includes the index of the failed item for easier debugging.
///
/// Example:
/// ```dart
/// final comics = safeFromJsonList(Comic.fromJson, jsonArray);
/// ```
List<T> safeFromJsonList<T>(
  T Function(Map<String, dynamic>) fromJson,
  List<dynamic> jsonList, {
  String? modelName,
}) {
  try {
    final results = <T>[];
    for (var i = 0; i < jsonList.length; i++) {
      try {
        final item = jsonList[i] as Map<String, dynamic>;
        results.add(fromJson(item));
      } catch (e, stack) {
        final name = modelName ?? T.toString();
        log(
          '❌ [safeFromJsonList] Failed to parse $name at index $i\nError: $e\nJSON item: ${jsonList[i]}',
          stackTrace: stack,
          name: 'SafeJson',
          level: 1000, // SEVERE
        );
        rethrow;
      }
    }
    return results;
  } catch (e, stack) {
    final name = modelName ?? T.toString();
    log(
      '❌ [safeFromJsonList] Failed to parse list of $name\nError: $e\nJSON array length: ${jsonList.length}',
      stackTrace: stack,
      name: 'SafeJson',
      level: 1000, // SEVERE
    );
    rethrow;
  }
}

/// Parse a single JSON object with a fallback value
///
/// Returns the parsed object or the fallback value if parsing fails.
/// Logs the error but does not throw.
///
/// Example:
/// ```dart
/// final user = safeFromJsonOrDefault(User.fromJson, json, User.empty());
/// ```
T safeFromJsonOrDefault<T>(
  T Function(Map<String, dynamic>) fromJson,
  Map<String, dynamic> json,
  T defaultValue, {
  String? modelName,
}) {
  try {
    return fromJson(json);
  } catch (e, stack) {
    final name = modelName ?? T.toString();
    log(
      '⚠️ [safeFromJsonOrDefault] Failed to parse $name, using default\nError: $e\nJSON: $json',
      stackTrace: stack,
      name: 'SafeJson',
      level: 900, // WARNING
    );
    return defaultValue;
  }
}
