import 'package:intl/intl.dart';
import 'package:mama_story_flutter/models/subscription/subscription_plans.dart';

/// Utility class for subscription package pricing calculations
///
/// Handles discount calculations, original price lookups, and currency formatting.
/// All pricing data comes from the API via SubscriptionPlan objects.
/// No hardcoded values - fully dynamic based on API response.
class PaymentCalculations {
  PaymentCalculations._();

  /// Calculate discount percentage for a package compared to base package
  ///
  /// Returns discount string (e.g., "23% OFF") if the package has a better
  /// price per quota than the base package, null otherwise.
  ///
  /// Uses epsilon comparison for floating point safety.
  static String? calculateDiscount(SubscriptionPlan package, SubscriptionPlan basePackage) {
    // Validate required fields
    if (!_hasValidPricing(package) || !_hasValidPricing(basePackage)) {
      return null;
    }

    // Avoid division by zero
    if (package.publishQuota == 0 || basePackage.publishQuota == 0) {
      return null;
    }

    final basePricePerQuota = basePackage.price! / basePackage.publishQuota!;
    final packagePricePerQuota = package.price! / package.publishQuota!;

    // Check if current package has better rate (using epsilon for float comparison)
    const epsilon = 0.00001;
    if (packagePricePerQuota < basePricePerQuota - epsilon) {
      final discountPercent = (1 - (packagePricePerQuota / basePricePerQuota)) * 100;
      return "${discountPercent.round()}% OFF";
    }

    return null;
  }

  /// Calculate original price before discount for a package
  ///
  /// Returns the original price (for strikethrough display) if the package
  /// has a discount compared to the base package rate.
  ///
  /// Calculates dynamically based on base package pricing.
  static int? calculateOriginalPrice(SubscriptionPlan package, SubscriptionPlan basePackage) {
    // Validate required fields
    if (!_hasValidPricing(package) || !_hasValidPricing(basePackage)) {
      return null;
    }

    // Calculate based on base package rate
    final basePricePerQuota = basePackage.price! / basePackage.publishQuota!;
    final packagePricePerQuota = package.price! / package.publishQuota!;

    // Only show original price if there's a discount
    if (packagePricePerQuota < basePricePerQuota) {
      return (package.publishQuota! * basePricePerQuota).round();
    }

    return null;
  }

  /// Format price in IDR to USD with exchange rate
  ///
  /// Example: formatUsd(82500, 15000) => "5.5 USD"
  static String formatUsd(int priceInIdr, double exchangeRate) {
    if (priceInIdr == 0) return "0 USD";

    final usdAmount = priceInIdr / exchangeRate;
    return "${NumberFormat('#.#', 'en_US').format(usdAmount)} USD";
  }

  /// Helper to validate if a package has valid pricing data
  static bool _hasValidPricing(SubscriptionPlan package) {
    return package.publishQuota != null && package.price != null;
  }

  /// Calculate price per quota for a package
  ///
  /// Useful for comparing package value.
  /// Returns null if package doesn't have valid pricing.
  static double? getPricePerQuota(SubscriptionPlan package) {
    if (!_hasValidPricing(package) || package.publishQuota == 0) {
      return null;
    }

    return package.price! / package.publishQuota!;
  }

  /// Find the best value package from a list
  ///
  /// Returns the package with the lowest price per quota.
  /// Returns null if list is empty or no valid packages.
  static SubscriptionPlan? findBestValuePackage(List<SubscriptionPlan> packages) {
    if (packages.isEmpty) return null;

    SubscriptionPlan? bestPackage;
    double? lowestPricePerQuota;

    for (final package in packages) {
      final pricePerQuota = getPricePerQuota(package);
      if (pricePerQuota != null) {
        if (lowestPricePerQuota == null || pricePerQuota < lowestPricePerQuota) {
          lowestPricePerQuota = pricePerQuota;
          bestPackage = package;
        }
      }
    }

    return bestPackage;
  }
}
