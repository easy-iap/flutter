import 'iap_failure.dart';
import 'iap_receipt.dart';

/// Result of a purchase operation.
///
/// Use functional patterns to handle success and failure:
///
/// ```dart
/// // Using fold
/// result.fold(
///   onSuccess: (receipt) => unlockFeature(),
///   onFailure: (failure) => showError(failure.message),
/// );
///
/// // Using when (with cancelled handling)
/// result.when(
///   success: (receipt) => unlockFeature(),
///   cancelled: () => showSnackBar('Purchase cancelled'),
///   failure: (failure) => showError(failure.message),
/// );
///
/// // Chaining
/// result
///   .onSuccess((receipt) => saveReceipt(receipt))
///   .onFailure((failure) => logError(failure));
/// ```
class IapResult {
  final bool _success;
  final IapReceipt? _receipt;
  final IapFailure? _failure;

  const IapResult._({
    required bool success,
    IapReceipt? receipt,
    IapFailure? failure,
  })  : _success = success,
        _receipt = receipt,
        _failure = failure;

  /// Creates a successful result with receipt.
  factory IapResult.success(IapReceipt receipt) {
    return IapResult._(success: true, receipt: receipt);
  }

  /// Creates a failed result.
  factory IapResult.failure(IapFailure failure) {
    return IapResult._(success: false, failure: failure);
  }

  /// Creates a cancelled result.
  factory IapResult.cancelled([String? message]) {
    return IapResult._(
      success: false,
      failure: IapFailure.cancelled(
        message: message ?? 'Purchase was cancelled',
      ),
    );
  }

  /// Whether the purchase was successful.
  bool get success => _success;

  /// Whether the purchase failed.
  bool get failed => !_success;

  /// Whether the user cancelled the purchase.
  bool get cancelled => _failure?.isCancelled ?? false;

  /// The purchase receipt (null if failed).
  IapReceipt? get receipt => _receipt;

  /// The failure information (null if successful).
  IapFailure? get failure => _failure;

  /// Error message (empty if successful).
  String get errorMessage => _failure?.message ?? '';

  /// Error code (empty if successful).
  String get errorCode => _failure?.code ?? '';

  // ============================================
  // Functional patterns
  // ============================================

  /// Handle success and failure cases.
  ///
  /// ```dart
  /// result.fold(
  ///   onSuccess: (receipt) => print('Purchased: ${receipt.product.id}'),
  ///   onFailure: (failure) => print('Failed: ${failure.message}'),
  /// );
  /// ```
  T fold<T>({
    required T Function(IapReceipt receipt) onSuccess,
    required T Function(IapFailure failure) onFailure,
  }) {
    final receipt = _receipt;
    if (_success && receipt != null) {
      return onSuccess(receipt);
    }
    return onFailure(_failure ??
        const IapFailure(code: 'unknown', message: 'Unknown error'));
  }

  /// Handle success, cancelled, and failure cases separately.
  ///
  /// ```dart
  /// result.when(
  ///   success: (receipt) => goToHome(),
  ///   cancelled: () => showToast('Cancelled'),
  ///   failure: (failure) => showError(failure.message),
  /// );
  /// ```
  T when<T>({
    required T Function(IapReceipt receipt) success,
    required T Function() cancelled,
    required T Function(IapFailure failure) failure,
  }) {
    final receipt = _receipt;
    if (_success && receipt != null) {
      return success(receipt);
    }
    if (_failure?.isCancelled ?? false) {
      return cancelled();
    }
    return failure(_failure ??
        const IapFailure(code: 'unknown', message: 'Unknown error'));
  }

  /// Execute callback on success (chainable).
  ///
  /// ```dart
  /// result
  ///   .onSuccess((receipt) => saveReceipt(receipt))
  ///   .onFailure((failure) => logError(failure));
  /// ```
  IapResult onSuccess(void Function(IapReceipt receipt) callback) {
    final receipt = _receipt;
    if (_success && receipt != null) {
      callback(receipt);
    }
    return this;
  }

  /// Execute callback on failure (chainable).
  IapResult onFailure(void Function(IapFailure failure) callback) {
    final failure = _failure;
    if (!_success && failure != null) {
      callback(failure);
    }
    return this;
  }

  /// Execute callback on cancellation (chainable).
  IapResult onCancelled(void Function() callback) {
    if (_failure?.isCancelled ?? false) {
      callback();
    }
    return this;
  }

  /// Map receipt to another value, or return default.
  ///
  /// ```dart
  /// final productId = result.mapReceiptOr(
  ///   (receipt) => receipt.product.id,
  ///   'unknown',
  /// );
  /// ```
  T mapReceiptOr<T>(T Function(IapReceipt receipt) mapper, T defaultValue) {
    final receipt = _receipt;
    if (_success && receipt != null) {
      return mapper(receipt);
    }
    return defaultValue;
  }

  /// Get receipt or null.
  IapReceipt? getReceiptOrNull() => _receipt;

  /// Get receipt or throw.
  IapReceipt getReceiptOrThrow() {
    final receipt = _receipt;
    if (receipt != null) return receipt;
    throw StateError('Cannot get receipt from failed result: $errorMessage');
  }

  @override
  String toString() {
    if (_success) {
      return 'IapResult.success(${_receipt?.product.id})';
    }
    return 'IapResult.failure(${_failure?.code}: ${_failure?.message})';
  }
}
