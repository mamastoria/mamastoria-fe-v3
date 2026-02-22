/// Network configuration constants
///
/// Centralized network timeout and retry configuration
/// to ensure consistent behavior across the application
class NetworkConstants {
  NetworkConstants._();

  // Connection timeouts
  /// Maximum time to wait for initial connection establishment
  /// Default: 90 seconds (increased to handle slow mobile networks & heavy AI generation)
  static const Duration connectTimeout = Duration(seconds: 90);

  /// Maximum time to wait for sending request data
  /// Default: 120 seconds (allows for larger file uploads)
  static const Duration sendTimeout = Duration(seconds: 120);

  /// Maximum time to wait for receiving response data
  /// Default: 120 seconds (allows for larger file downloads & AI generation)
  static const Duration receiveTimeout = Duration(seconds: 120);

  // Token refresh configuration
  /// Time before token expiry to trigger proactive refresh
  /// Default: 10 seconds before expiry (minimizes proactive refresh)
  static const Duration tokenRefreshBuffer = Duration(seconds: 10);

  /// Maximum number of token refresh attempts
  static const int maxRefreshAttempts = 10;

  /// Time window for rate limiting refresh attempts
  /// Default: 1 minute (max 3 attempts per minute)
  static const Duration refreshRateLimitWindow = Duration(minutes: 1);

  // Retry configuration
  /// Maximum number of retry attempts for failed requests
  static const int maxRetryAttempts = 3;

  /// Base delay for exponential backoff retry strategy
  /// Actual delay = baseRetryDelay * (2 ^ attemptNumber)
  static const Duration baseRetryDelay = Duration(milliseconds: 500);

  /// Maximum delay between retry attempts
  static const Duration maxRetryDelay = Duration(seconds: 10);
}
