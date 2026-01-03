/// Error codes for in-app purchase operations.
abstract class ErrorCodes {
  // Store errors
  static const storeUnavailable = 'store_unavailable';
  static const storeNotConfigured = 'store_not_configured';

  // Product errors
  static const productNotFound = 'product_not_found';
  static const invalidProduct = 'invalid_product';
  static const productAlreadyOwned = 'product_already_owned';

  // Purchase errors
  static const purchaseFailed = 'purchase_failed';
  static const purchasePending = 'purchase_pending';
  static const purchaseDeferred = 'purchase_deferred';
  static const cancelled = 'cancelled';

  // Payment errors
  static const paymentDeclined = 'payment_declined';
  static const paymentInvalid = 'payment_invalid';
  static const billingUnavailable = 'billing_unavailable';
  static const notAllowed = 'not_allowed';

  // Network errors
  static const networkError = 'network_error';
  static const timeout = 'timeout';

  // Restore errors
  static const restoreFailed = 'restore_failed';
  static const noPurchasesToRestore = 'no_purchases_to_restore';

  // Verification errors
  static const verificationFailed = 'verification_failed';
  static const receiptInvalid = 'receipt_invalid';

  // General
  static const notInitialized = 'not_initialized';
  static const unknown = 'unknown';
}

/// Exception for in-app purchase errors.
class IapError implements Exception {
  /// Error code.
  final String code;

  /// Error message.
  final String message;

  /// Hint for resolving the error.
  final String? hint;

  /// Original error (if any).
  final Object? originalError;

  const IapError({
    required this.code,
    required this.message,
    this.hint,
    this.originalError,
  });

  /// Creates an error from a code with default message.
  factory IapError.fromCode(String code,
      {String? hint, Object? originalError}) {
    return IapError(
      code: code,
      message: _defaultMessages[code] ?? 'An unknown error occurred',
      hint: hint ?? _defaultHints[code],
      originalError: originalError,
    );
  }

  static const _defaultMessages = {
    ErrorCodes.storeUnavailable: 'Store is currently unavailable',
    ErrorCodes.storeNotConfigured: 'Store is not configured',
    ErrorCodes.productNotFound: 'Product not found',
    ErrorCodes.invalidProduct: 'Invalid product configuration',
    ErrorCodes.productAlreadyOwned: 'You already own this product',
    ErrorCodes.purchaseFailed: 'Purchase failed',
    ErrorCodes.purchasePending: 'Purchase is pending',
    ErrorCodes.purchaseDeferred: 'Purchase requires approval',
    ErrorCodes.cancelled: 'Purchase was cancelled',
    ErrorCodes.paymentDeclined: 'Payment was declined',
    ErrorCodes.paymentInvalid: 'Payment information is invalid',
    ErrorCodes.billingUnavailable: 'Billing service is unavailable',
    ErrorCodes.notAllowed: 'Purchases are not allowed on this device',
    ErrorCodes.networkError: 'Network connection error',
    ErrorCodes.timeout: 'Request timed out',
    ErrorCodes.restoreFailed: 'Failed to restore purchases',
    ErrorCodes.noPurchasesToRestore: 'No purchases to restore',
    ErrorCodes.verificationFailed: 'Purchase verification failed',
    ErrorCodes.receiptInvalid: 'Receipt is invalid',
    ErrorCodes.notInitialized: 'EasyIap is not initialized',
    ErrorCodes.unknown: 'An unknown error occurred',
  };

  static const _defaultHints = {
    ErrorCodes.storeUnavailable: 'Please try again later',
    ErrorCodes.productNotFound: 'Check your product ID configuration',
    ErrorCodes.paymentDeclined: 'Please check your payment method',
    ErrorCodes.billingUnavailable: 'Please sign in to the store',
    ErrorCodes.notAllowed: 'Check parental controls or device restrictions',
    ErrorCodes.networkError: 'Please check your internet connection',
    ErrorCodes.timeout: 'Please try again',
    ErrorCodes.noPurchasesToRestore:
        'No previous purchases found for this account',
  };

  @override
  String toString() => 'IapError($code): $message';
}

/// Maps store-specific errors to standard error codes.
class IapErrorMapper {
  /// Maps an exception to an IapError.
  static IapError mapException(Object error) {
    final errorString = error.toString().toLowerCase();

    // Cancelled
    if (errorString.contains('cancel') ||
        errorString.contains('user_canceled')) {
      return IapError.fromCode(ErrorCodes.cancelled, originalError: error);
    }

    // Network
    if (errorString.contains('network') || errorString.contains('socket')) {
      return IapError.fromCode(ErrorCodes.networkError, originalError: error);
    }

    // Payment
    if (errorString.contains('payment') || errorString.contains('billing')) {
      return IapError.fromCode(ErrorCodes.paymentDeclined,
          originalError: error);
    }

    // Product
    if (errorString.contains('product') || errorString.contains('sku')) {
      return IapError.fromCode(ErrorCodes.productNotFound,
          originalError: error);
    }

    // Not allowed
    if (errorString.contains('not_allowed') ||
        errorString.contains('restricted')) {
      return IapError.fromCode(ErrorCodes.notAllowed, originalError: error);
    }

    // Default
    return IapError(
      code: ErrorCodes.unknown,
      message: error.toString(),
      originalError: error,
    );
  }
}
