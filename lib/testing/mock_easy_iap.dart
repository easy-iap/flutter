import 'dart:async';

import '../models/iap_product.dart';
import '../models/iap_receipt.dart';
import '../models/iap_result.dart';
import '../models/iap_failure.dart';
import '../errors/iap_error.dart';

/// Mock EasyIap for testing.
///
/// Simulates in-app purchase behavior without connecting to real stores.
///
/// ```dart
/// final mockIap = MockEasyIap(
///   products: [
///     IapProduct.subscription('pro_monthly'),
///   ],
/// );
///
/// // Simulate successful purchase
/// mockIap.mockPurchaseSuccess('pro_monthly');
///
/// // Or simulate failure
/// mockIap.mockPurchaseFailure('pro_monthly', 'payment_declined');
/// ```
class MockEasyIap {
  /// List of configured products.
  final List<IapProduct> products;

  /// Simulated product details (prices, etc.).
  final Map<String, MockProductDetails> mockProductDetails;

  /// Delay for simulating network latency.
  final Duration delay;

  /// Whether the mock store is available.
  bool isStoreAvailable;

  /// Whether initialized.
  bool _initialized = false;

  /// Owned product IDs.
  final Set<String> _ownedProducts = {};

  /// Active subscriptions.
  final Map<String, IapReceipt> _activeSubscriptions = {};

  /// Mock purchase results.
  final Map<String, IapResult> _mockResults = {};

  /// Purchase stream controller.
  final _purchaseController = StreamController<IapReceipt>.broadcast();

  /// Ownership stream controller.
  final _ownershipController = StreamController<Set<String>>.broadcast();

  MockEasyIap({
    required this.products,
    this.mockProductDetails = const {},
    this.delay = const Duration(milliseconds: 500),
    this.isStoreAvailable = true,
  });

  /// Whether MockEasyIap is initialized.
  bool get isInitialized => _initialized;

  /// Stream of purchase events.
  Stream<IapReceipt> get purchaseStream => _purchaseController.stream;

  /// Stream of ownership changes.
  Stream<Set<String>> get ownershipStream => _ownershipController.stream;

  /// Set of owned product IDs.
  Set<String> get ownedProductIds => Set.unmodifiable(_ownedProducts);

  /// Whether user has any active subscription.
  bool get hasActiveSubscription => _activeSubscriptions.isNotEmpty;

  /// List of active subscription receipts.
  List<IapReceipt> get activeSubscriptions =>
      _activeSubscriptions.values.toList();

  /// Initialize mock.
  Future<void> initialize({bool autoRestore = true}) async {
    await Future.delayed(delay);
    _initialized = true;
  }

  /// Mock a successful purchase for a product.
  void mockPurchaseSuccess(String productId) {
    final product = products.firstWhere(
      (p) => p.id == productId,
      orElse: () => IapProduct(id: productId, type: ProductType.consumable),
    );

    final receipt = IapReceipt(
      product: product,
      transactionId: 'mock_txn_${DateTime.now().millisecondsSinceEpoch}',
      purchaseDate: DateTime.now(),
      purchaseToken: 'mock_token_$productId',
    );

    _mockResults[productId] = IapResult.success(receipt);
  }

  /// Mock a failed purchase for a product.
  void mockPurchaseFailure(String productId, String errorCode) {
    _mockResults[productId] = IapResult.failure(IapFailure(
      code: errorCode,
      message: IapError.fromCode(errorCode).message,
    ));
  }

  /// Mock a cancelled purchase for a product.
  void mockPurchaseCancelled(String productId) {
    _mockResults[productId] = IapResult.cancelled();
  }

  /// Simulate a purchase.
  Future<IapResult> purchase(String productId) async {
    if (!_initialized) {
      return IapResult.failure(const IapFailure(
        code: ErrorCodes.notInitialized,
        message: 'EasyIap is not initialized',
      ));
    }

    if (!isStoreAvailable) {
      return IapResult.failure(const IapFailure(
        code: ErrorCodes.storeUnavailable,
        message: 'Store is not available',
      ));
    }

    await Future.delayed(delay);

    // Check for mock result
    final mockResult = _mockResults[productId];
    if (mockResult != null) {
      if (mockResult.success && mockResult.receipt != null) {
        _handleSuccessfulPurchase(mockResult.receipt!);
      }
      return mockResult;
    }

    // Default: successful purchase
    final product = products.firstWhere(
      (p) => p.id == productId,
      orElse: () => IapProduct(id: productId, type: ProductType.consumable),
    );

    final receipt = IapReceipt(
      product: product,
      transactionId: 'mock_txn_${DateTime.now().millisecondsSinceEpoch}',
      purchaseDate: DateTime.now(),
      purchaseToken: 'mock_token_$productId',
    );

    _handleSuccessfulPurchase(receipt);
    return IapResult.success(receipt);
  }

  void _handleSuccessfulPurchase(IapReceipt receipt) {
    if (!receipt.product.isConsumable) {
      _ownedProducts.add(receipt.product.id);
      _ownershipController.add(Set.from(_ownedProducts));
    }

    if (receipt.product.isSubscription) {
      _activeSubscriptions[receipt.product.id] = receipt;
    }

    _purchaseController.add(receipt);
  }

  /// Simulate restore.
  Future<List<IapReceipt>> restore() async {
    await Future.delayed(delay);
    return activeSubscriptions;
  }

  /// Check if a product is owned.
  bool isOwned(String productId) {
    return _ownedProducts.contains(productId);
  }

  /// Check if user has a specific subscription.
  bool hasSubscription(String productId) {
    return _activeSubscriptions.containsKey(productId);
  }

  /// Set owned products (for test setup).
  void setOwned(Set<String> productIds) {
    _ownedProducts.clear();
    _ownedProducts.addAll(productIds);
    _ownershipController.add(Set.from(_ownedProducts));
  }

  /// Add an active subscription (for test setup).
  void addSubscription(String productId, {DateTime? expiresAt}) {
    final product = products.firstWhere(
      (p) => p.id == productId,
      orElse: () => IapProduct.subscription(productId),
    );

    final receipt = IapReceipt(
      product: product,
      transactionId: 'mock_sub_${DateTime.now().millisecondsSinceEpoch}',
      purchaseDate: DateTime.now(),
      expiresAt: expiresAt ?? DateTime.now().add(const Duration(days: 30)),
    );

    _activeSubscriptions[productId] = receipt;
    _ownedProducts.add(productId);
    _ownershipController.add(Set.from(_ownedProducts));
  }

  /// Clear all mock data.
  void reset() {
    _ownedProducts.clear();
    _activeSubscriptions.clear();
    _mockResults.clear();
    _initialized = false;
    isStoreAvailable = true;
  }

  /// Dispose resources.
  void dispose() {
    _purchaseController.close();
    _ownershipController.close();
  }
}

/// Mock product details for testing.
class MockProductDetails {
  final String title;
  final String description;
  final String price;
  final double rawPrice;
  final String currencyCode;

  const MockProductDetails({
    required this.title,
    required this.description,
    required this.price,
    required this.rawPrice,
    this.currencyCode = 'USD',
  });
}
