import 'package:mama_story_flutter/core/utils/error_logger.dart';

/// Service for credit management and validation
///
/// Handles credit calculations, validation, and business logic
/// extracted from AuthProvider for better separation of concerns.
class CreditService {
  CreditService._();

  static const _context = 'CreditService';
  static const double minCreditAmount = 0.01;
  static const double maxCreditAmount = 1000000;
  static const double authorCommissionRate = 0.25;

  /// Validate credit amount
  ///
  /// Throws ArgumentError if amount is invalid.
  /// Returns true if valid.
  static bool validateCreditAmount(double amount) {
    if (amount < minCreditAmount) {
      final error = 'Credit amount must be at least $minCreditAmount';
      ErrorLogger.logWarning(error, context: _context);
      throw ArgumentError(error);
    }

    if (amount > maxCreditAmount) {
      final error = 'Credit amount cannot exceed $maxCreditAmount';
      ErrorLogger.logWarning(error, context: _context);
      throw ArgumentError(error);
    }

    return true;
  }

  /// Validate credit description
  ///
  /// Throws ArgumentError if description is invalid.
  /// Returns true if valid.
  static bool validateDescription(String description) {
    if (description.trim().isEmpty) {
      final error = 'Credit description cannot be empty';
      ErrorLogger.logWarning(error, context: _context);
      throw ArgumentError(error);
    }

    if (description.length > 255) {
      final error = 'Credit description cannot exceed 255 characters';
      ErrorLogger.logWarning(error, context: _context);
      throw ArgumentError(error);
    }

    return true;
  }

  /// Calculate new balance after credit operation
  ///
  /// Supports 'add' and 'subtract' operations.
  /// Throws ArgumentError if operation would result in negative balance.
  static double calculateNewBalance({
    required double currentBalance,
    required double amount,
    required String type,
  }) {
    validateCreditAmount(amount);

    final newBalance = switch (type.toLowerCase()) {
      'add' => currentBalance + amount,
      'subtract' => currentBalance - amount,
      _ => throw ArgumentError('Invalid credit type: $type. Must be "add" or "subtract"'),
    };

    if (newBalance < 0) {
      final error = 'Insufficient credit balance. Current: $currentBalance, Required: $amount';
      ErrorLogger.logWarning(error, context: _context);
      throw ArgumentError(error);
    }

    return _roundCredit(newBalance);
  }

  /// Format credit description with timestamp
  ///
  /// Adds timestamp prefix for audit trail.
  static String formatDescription(String description) {
    validateDescription(description);

    final timestamp = DateTime.now().toIso8601String();
    return '[$timestamp] ${description.trim()}';
  }

  /// Check if user has sufficient credit for an operation
  ///
  /// Returns true if user has enough credit, false otherwise.
  static bool hasSufficientCredit({
    required double currentBalance,
    required double requiredAmount,
  }) {
    if (requiredAmount < 0) {
      throw ArgumentError('Required amount cannot be negative');
    }

    return currentBalance >= requiredAmount;
  }

  /// Get credit requirement for comic actions
  ///
  /// Returns the credit cost for different comic interactions.
  static double getCreditRequirement(String action) {
    return switch (action.toLowerCase()) {
      'like' || 'watch' || 'read' => 1.0,
      'create_comic' || 'generate_comic' => 15.0,
      'create_video' => 5.0,
      'download_pdf' => 5.0,
      'print_hd' => 10.0,
      'remove_watermark' => 15.0,
      'download_mp4' => 10.0,
      'request_comic' || 'print_souvenir' => 120.0,
      'upgrade_premium' || 'activate_premium' => 100.0,
      _ => throw ArgumentError('Unknown action: $action'),
    };
  }

  static double getAuthorCommission(double cost) {
    // Commission is a percentage of the credit cost
    // Example: if cost is 1 credit, commission = 1 × 0.25 = 0.25 credit
    return _roundCredit(cost * authorCommissionRate);
  }

  static String formatCredit(double amount) {
    // Round to 2 decimal places first to ensure consistency
    final rounded = double.parse(amount.toStringAsFixed(2));
    // Convert to string and remove trailing .0 if it's an integer
    return rounded.toString().replaceFirst(RegExp(r'\.0$'), '');
  }

  static String formatRupiah(double amount) {
    final intAmount = amount.toInt();
    final str = intAmount.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }

    return 'Rp ${buffer.toString()}';
  }

  static double _roundCredit(double amount) => double.parse(amount.toStringAsFixed(2));
}
