import 'package:json_annotation/json_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';

class BearerTokenConverter implements JsonConverter<String, String> {
  const BearerTokenConverter();

  @override
  String fromJson(String token) => token;

  @override
  String toJson(String token) {
    return "Bearer $token";
  }
}

class CommaSeparatedStringConverter implements JsonConverter<List<String>?, String?> {
  const CommaSeparatedStringConverter();

  @override
  List<String>? fromJson(String? json) {
    if (json == null || json.isEmpty) return null;

    return json.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  @override
  String? toJson(List<String>? list) {
    if (list == null || list.isEmpty) return null;
    if (list.any((e) => e.contains(','))) {
      throw ArgumentError('List elements must not contain commas');
    }
    return list.join(',');
  }
}

class StringToNumConverter implements JsonConverter<num?, String?> {
  const StringToNumConverter();

  @override
  String? toJson(num? number) => number.toString();

  @override
  num? fromJson(String? stringifiedNum) =>
      stringifiedNum == null ? null : num.parse(stringifiedNum);
}

class DynamicToIntConverter implements JsonConverter<int?, dynamic> {
  const DynamicToIntConverter();

  @override
  dynamic toJson(int? number) => number?.toString(); // Returns String or null

  @override
  int? fromJson(dynamic input) {
    if (input == null) {
      return null;
    }

    // If the input is already an int, return it directly
    if (input is int) {
      return input;
    }

    // If the input is a double, cast it to int (truncating decimals)
    if (input is double) {
      return input.toInt();
    }

    // If the input is a String, try to parse it
    if (input is String) {
      // The trim() is good practice to handle whitespace
      final trimmed = input.trim();

      // Handle empty string case explicitly
      if (trimmed.isEmpty) {
        return null;
      }

      // Use int.tryParse for safe parsing
      return int.tryParse(trimmed) ?? double.tryParse(trimmed)?.toInt();
    }

    // Fallback for any other unexpected type, returns null
    return null;
  }
}

class DynamicToDoubleConverter implements JsonConverter<double?, dynamic> {
  const DynamicToDoubleConverter();

  @override
  dynamic toJson(double? number) => number;

  @override
  double? fromJson(dynamic input) {
    if (input == null) {
      return null;
    }

    if (input is double) {
      return input;
    }

    if (input is int) {
      return input.toDouble();
    }

    if (input is String) {
      final trimmed = input.trim();
      if (trimmed.isEmpty) {
        return null;
      }
      return double.tryParse(trimmed);
    }

    return null;
  }
}

class SafeListConverter<T> implements JsonConverter<List<T>?, dynamic> {
  const SafeListConverter();

  @override
  List<T>? fromJson(dynamic json) {
    if (json == null) return null;
    if (json is List) {
      try {
        return json.cast<T>();
      } catch (_) {
        // In case cast fails, try manual conversion if T is a common type
        // or just return empty list to avoid crash
        return [];
      }
    }
    if (json is Map) {
      // If it's an empty map, return an empty list
      if (json.isEmpty) return [];
      // If it's a non-empty map, maybe we want the values? 
      // This happens with some APIs that return associative arrays for lists
      try {
        return json.values.cast<T>().toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  @override
  dynamic toJson(List<T>? list) => list;
}

class SafeStringListConverter extends SafeListConverter<String> {
  const SafeStringListConverter();
}

class SafeMapListConverter extends SafeListConverter<Map<String, dynamic>> {
  const SafeMapListConverter();
}

class PaginationConverter implements JsonConverter<Pagination?, Map<String, dynamic>?> {
  const PaginationConverter();

  @override
  Pagination? fromJson(Map<String, dynamic>? json) =>
      json == null ? null : Pagination.fromJson(json);

  @override
  Map<String, dynamic>? toJson(Pagination? object) => (object as dynamic)?.toJson();
}

