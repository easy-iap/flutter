/// Represents a purchase failure with detailed information.
///
/// Provides convenience methods to determine how to handle the failure:
///
/// ```dart
/// result.onFailure((failure) {
///   if (failure.shouldIgnore) return;  // User cancelled, etc.
///   if (failure.canRetry) {
///     showRetryButton();
///   } else {
///     showError(failure.displayMessage);
///   }
/// });
/// ```
class IapFailure {
  /// Error code for programmatic handling.
  final String code;

  /// Human-readable error message.
  final String message;

  /// Hint for resolving the error (optional).
  final String? hint;

  /// Whether the user cancelled the purchase (explicit flag).
  final bool _isCancelledFlag;

  /// Original exception (if available).
  final Object? originalError;

  const IapFailure({
    required this.code,
    required this.message,
    this.hint,
    bool isCancelled = false,
    this.originalError,
  }) : _isCancelledFlag = isCancelled;

  /// Creates a cancelled failure.
  const IapFailure.cancelled({
    this.code = 'cancelled',
    this.message = 'Purchase was cancelled',
    this.hint,
  })  : _isCancelledFlag = true,
        originalError = null;

  /// Whether the user cancelled the purchase.
  bool get isCancelled {
    if (_isCancelledFlag) return true;
    const cancelledCodes = ['cancelled', 'user_cancelled'];
    return cancelledCodes.contains(code);
  }

  /// Whether this error can be safely ignored (user-initiated cancellation or already owned).
  bool get shouldIgnore {
    if (isCancelled) return true;
    const ignorableCodes = ['already_owned', 'product_already_owned', 'pending', 'purchase_pending'];
    return ignorableCodes.contains(code);
  }

  /// Whether the user can retry the purchase.
  bool get canRetry {
    const retryableCodes = [
      'network_error',
      'store_unavailable',
      'service_unavailable',
      'timeout',
      'unknown',
    ];
    return retryableCodes.contains(code) && !isCancelled;
  }

  /// User-friendly message suitable for display.
  String get displayMessage {
    if (isCancelled) return message;
    if (hint != null) return '$message\n$hint';
    return message;
  }

  /// Whether this is a network-related error.
  bool get isNetworkError => code == 'network_error' || code == 'timeout';

  /// Whether this is a configuration error (developer issue).
  bool get isConfigurationError {
    const configCodes = [
      'product_not_found',
      'invalid_product',
      'store_not_configured',
    ];
    return configCodes.contains(code);
  }

  /// Whether the user needs to take action (e.g., payment method issue).
  bool get requiresUserAction {
    const actionCodes = [
      'payment_declined',
      'payment_invalid',
      'billing_unavailable',
      'not_allowed',
      'not_signed_in',
    ];
    return actionCodes.contains(code);
  }

  @override
  String toString() => 'IapFailure($code: $message)';
}
