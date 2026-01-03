/// Easy IAP: Simple and elegant in-app purchase SDK for Flutter.
///
/// Unified API for iOS App Store and Google Play Store with
/// functional patterns (fold, when) and multi-language support.
///
/// ## Quick Start
///
/// ```dart
/// // Initialize
/// final iap = await EasyIap.init(
///   products: [
///     IapProduct.subscription('pro_monthly'),
///     IapProduct.consumable('gems_100'),
///     IapProduct.nonConsumable('remove_ads'),
///   ],
/// );
///
/// // Purchase
/// final result = await iap.purchase('pro_monthly');
/// result.fold(
///   onSuccess: (receipt) => unlockPro(),
///   onFailure: (failure) => showError(failure.message),
/// );
///
/// // Check subscription
/// if (iap.hasActiveSubscription) {
///   showProContent();
/// }
/// ```
///
/// ## State-based UI
///
/// ```dart
/// IapBuilder(
///   iap: iap,
///   productId: 'pro_monthly',
///   owned: () => ProScreen(),
///   notOwned: () => UpgradeScreen(),
/// )
/// ```
library;

// Models
export 'models/iap_product.dart';
export 'models/iap_receipt.dart';
export 'models/iap_result.dart';
export 'models/iap_failure.dart';

// Errors
export 'errors/iap_error.dart';

// Utils
export 'utils/logger.dart';
export 'utils/price_formatter.dart';
export 'utils/subscription_helpers.dart';

// Widgets
export 'widgets/iap_builder.dart';

// Testing
export 'testing/mock_easy_iap.dart';

// Main
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'models/iap_product.dart';
import 'models/iap_receipt.dart';
import 'models/iap_result.dart';
import 'models/iap_failure.dart';
import 'errors/iap_error.dart';
import 'utils/logger.dart';

/// Callback for purchase events.
typedef OnPurchaseCallback = Future<void> Function(IapReceipt receipt);

/// Callback for purchase verification (server-side).
typedef VerifyPurchaseCallback = Future<bool> Function(IapReceipt receipt);

/// Easy IAP main class.
///
/// Manages all in-app purchase operations with a simple, unified API.
///
/// ## Initialization
///
/// ```dart
/// final iap = await EasyIap.init(
///   products: [
///     IapProduct.subscription('pro_monthly'),
///     IapProduct.nonConsumable('remove_ads'),
///   ],
///   onPurchase: (receipt) async {
///     await saveToServer(receipt);
///   },
/// );
/// ```
///
/// ## Parameters
///
/// **Required**:
/// - [products]: List of products to manage
///
/// **Callbacks**:
/// - [onPurchase]: Called after successful purchase (for analytics, server sync)
/// - [verifyPurchase]: Server-side verification callback
///
/// **Options**:
/// - [autoConsume]: Automatically consume consumable products (default: true)
/// - [autoRestore]: Restore purchases on init (default: true)
class EasyIap {
  /// List of configured products.
  final List<IapProduct> products;

  /// Callback for successful purchases.
  final OnPurchaseCallback? onPurchase;

  /// Callback for server-side verification.
  final VerifyPurchaseCallback? verifyPurchase;

  /// Whether to auto-consume consumable products.
  final bool autoConsume;

  /// In-app purchase instance.
  final InAppPurchase _iap;

  /// Stream subscription for purchase updates.
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  /// Purchase stream controller.
  final _purchaseController = StreamController<IapReceipt>.broadcast();

  /// Ownership stream controller.
  final _ownershipController = StreamController<Set<String>>.broadcast();

  /// Product details from store.
  final Map<String, ProductDetails> _productDetails = {};

  /// Owned product IDs.
  final Set<String> _ownedProducts = {};

  /// Active subscription receipts.
  final Map<String, IapReceipt> _activeSubscriptions = {};

  /// Pending purchase completer.
  Completer<IapResult>? _pendingPurchase;

  /// Whether initialized.
  bool _initialized = false;

  /// Whether store is available.
  bool _storeAvailable = false;

  /// Creates an EasyIap instance.
  ///
  /// Use [EasyIap.init] instead for most cases.
  EasyIap({
    required this.products,
    this.onPurchase,
    this.verifyPurchase,
    this.autoConsume = true,
    InAppPurchase? iapInstance,
  }) : _iap = iapInstance ?? InAppPurchase.instance;

  /// Initialize EasyIap (recommended).
  ///
  /// Creates an instance and initializes the store connection.
  ///
  /// ## Parameters
  ///
  /// **Required**:
  /// - [products]: List of products to manage
  ///
  /// **Callbacks**:
  /// - [onPurchase]: Called after successful purchase
  /// - [verifyPurchase]: Server-side verification callback
  ///
  /// **Options**:
  /// - [autoConsume]: Auto-consume consumables (default: true)
  /// - [autoRestore]: Restore on init (default: true)
  ///
  /// ## Example
  ///
  /// ```dart
  /// final iap = await EasyIap.init(
  ///   products: [
  ///     IapProduct.subscription('pro_monthly'),
  ///     IapProduct.consumable('gems_100'),
  ///   ],
  ///   onPurchase: (receipt) async {
  ///     await analytics.logPurchase(receipt);
  ///   },
  ///   autoRestore: true,
  /// );
  /// ```
  static Future<EasyIap> init({
    required List<IapProduct> products,
    OnPurchaseCallback? onPurchase,
    VerifyPurchaseCallback? verifyPurchase,
    bool autoConsume = true,
    bool autoRestore = true,
  }) async {
    final iap = EasyIap(
      products: products,
      onPurchase: onPurchase,
      verifyPurchase: verifyPurchase,
      autoConsume: autoConsume,
    );

    await iap.initialize(autoRestore: autoRestore);

    return iap;
  }

  /// Whether EasyIap is initialized.
  bool get isInitialized => _initialized;

  /// Whether the store is available.
  bool get isStoreAvailable => _storeAvailable;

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

  /// Initialize the store connection.
  Future<void> initialize({bool autoRestore = true}) async {
    if (_initialized) {
      IapLogger.debug('Already initialized');
      return;
    }

    IapLogger.info('Initializing EasyIap', data: {
      'products': products.map((p) => p.id).toList(),
    });

    // Check store availability
    _storeAvailable = await _iap.isAvailable();
    if (!_storeAvailable) {
      IapLogger.warning('Store is not available');
      _initialized = true;
      return;
    }

    // Listen to purchase updates
    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (error) {
        IapLogger.error('Purchase stream error', error: error);
      },
    );

    // Load product details
    await _loadProducts();

    _initialized = true;
    IapLogger.info('EasyIap initialized');

    // Auto restore
    if (autoRestore) {
      await restore();
    }
  }

  /// Load product details from store.
  Future<void> _loadProducts() async {
    if (products.isEmpty) return;

    final productIds = products.map((p) => p.id).toSet();
    final response = await _iap.queryProductDetails(productIds);

    if (response.notFoundIDs.isNotEmpty) {
      IapLogger.warning('Products not found', data: {
        'ids': response.notFoundIDs.toList(),
      });
    }

    for (final detail in response.productDetails) {
      _productDetails[detail.id] = detail;
      IapLogger.debug('Product loaded', data: {
        'id': detail.id,
        'price': detail.price,
      });
    }
  }

  /// Handle purchase updates from store.
  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      IapLogger.debug('Purchase update', data: {
        'productId': purchase.productID,
        'status': purchase.status.name,
      });

      switch (purchase.status) {
        case PurchaseStatus.pending:
          // Purchase is pending
          break;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _handleSuccessfulPurchase(purchase);
          break;

        case PurchaseStatus.error:
          _handlePurchaseError(purchase);
          break;

        case PurchaseStatus.canceled:
          _handlePurchaseCancelled(purchase);
          break;
      }

      // Complete purchase if needed
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  /// Handle successful purchase.
  Future<void> _handleSuccessfulPurchase(PurchaseDetails purchase) async {
    final product = products.firstWhere(
      (p) => p.id == purchase.productID,
      orElse: () =>
          IapProduct(id: purchase.productID, type: ProductType.consumable),
    );

    final receipt = IapReceipt(
      product: product,
      transactionId: purchase.purchaseID ?? '',
      purchaseDate: DateTime.now(),
      purchaseToken: purchase.verificationData.serverVerificationData,
      receiptData: purchase.verificationData.localVerificationData,
      isRestored: purchase.status == PurchaseStatus.restored,
      rawPurchase: purchase,
    );

    // Verify purchase if callback provided
    if (verifyPurchase != null) {
      final isValid = await verifyPurchase!(receipt);
      if (!isValid) {
        IapLogger.warning('Purchase verification failed', data: {
          'productId': product.id,
        });
        _pendingPurchase?.complete(IapResult.failure(
          const IapFailure(
            code: ErrorCodes.verificationFailed,
            message: 'Purchase verification failed',
          ),
        ));
        _pendingPurchase = null;
        return;
      }
    }

    // Update ownership
    if (!product.isConsumable) {
      _ownedProducts.add(product.id);
      _ownershipController.add(Set.from(_ownedProducts));
    }

    // Track subscriptions
    if (product.isSubscription) {
      _activeSubscriptions[product.id] = receipt;
    }

    // Notify listeners
    _purchaseController.add(receipt);

    // Call purchase callback
    if (onPurchase != null) {
      try {
        await onPurchase!(receipt);
      } catch (e) {
        IapLogger.error('onPurchase callback error', error: e);
      }
    }

    // Complete pending purchase
    _pendingPurchase?.complete(IapResult.success(receipt));
    _pendingPurchase = null;

    IapLogger.info('Purchase successful', data: {
      'productId': product.id,
      'restored': receipt.isRestored,
    });
  }

  /// Handle purchase error.
  void _handlePurchaseError(PurchaseDetails purchase) {
    final error = IapErrorMapper.mapException(
      purchase.error ?? Exception('Unknown error'),
    );

    _pendingPurchase?.complete(IapResult.failure(IapFailure(
      code: error.code,
      message: error.message,
      hint: error.hint,
      originalError: purchase.error,
    )));
    _pendingPurchase = null;

    IapLogger.error('Purchase error', data: {
      'productId': purchase.productID,
      'error': error.message,
    });
  }

  /// Handle purchase cancelled.
  void _handlePurchaseCancelled(PurchaseDetails purchase) {
    _pendingPurchase?.complete(IapResult.cancelled());
    _pendingPurchase = null;

    IapLogger.info('Purchase cancelled', data: {
      'productId': purchase.productID,
    });
  }

  /// Purchase a product.
  ///
  /// ```dart
  /// final result = await iap.purchase('pro_monthly');
  ///
  /// result.fold(
  ///   onSuccess: (receipt) => unlockPro(),
  ///   onFailure: (failure) => showError(failure.message),
  /// );
  /// ```
  Future<IapResult> purchase(String productId) async {
    _ensureInitialized();

    if (!_storeAvailable) {
      return IapResult.failure(const IapFailure(
        code: ErrorCodes.storeUnavailable,
        message: 'Store is not available',
      ));
    }

    final productDetail = _productDetails[productId];
    if (productDetail == null) {
      return IapResult.failure(IapFailure(
        code: ErrorCodes.productNotFound,
        message: 'Product not found: $productId',
        hint: 'Check your product configuration in the store',
      ));
    }

    // Check if already owned (non-consumable)
    final product = products.firstWhere(
      (p) => p.id == productId,
      orElse: () => IapProduct(id: productId, type: ProductType.consumable),
    );

    if (product.isNonConsumable && _ownedProducts.contains(productId)) {
      return IapResult.failure(const IapFailure(
        code: ErrorCodes.productAlreadyOwned,
        message: 'You already own this product',
      ));
    }

    IapLogger.info('Starting purchase', data: {'productId': productId});

    // Create purchase param
    final purchaseParam = PurchaseParam(productDetails: productDetail);

    // Set up completer
    _pendingPurchase = Completer<IapResult>();

    try {
      final bool success;
      if (product.isConsumable) {
        success = await _iap.buyConsumable(purchaseParam: purchaseParam);
      } else {
        success = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      }

      if (!success) {
        _pendingPurchase = null;
        return IapResult.failure(const IapFailure(
          code: ErrorCodes.purchaseFailed,
          message: 'Failed to initiate purchase',
        ));
      }

      // Wait for purchase result
      return await _pendingPurchase!.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          _pendingPurchase = null;
          return IapResult.failure(const IapFailure(
            code: ErrorCodes.timeout,
            message: 'Purchase timed out',
            hint: 'Please try again',
          ));
        },
      );
    } catch (e) {
      _pendingPurchase = null;
      final error = IapErrorMapper.mapException(e);
      return IapResult.failure(IapFailure(
        code: error.code,
        message: error.message,
        hint: error.hint,
        originalError: e,
      ));
    }
  }

  /// Restore previous purchases.
  ///
  /// ```dart
  /// final results = await iap.restore();
  /// print('Restored ${results.length} purchases');
  /// ```
  Future<List<IapReceipt>> restore() async {
    _ensureInitialized();

    if (!_storeAvailable) {
      IapLogger.warning('Cannot restore: store unavailable');
      return [];
    }

    IapLogger.info('Restoring purchases');

    try {
      await _iap.restorePurchases();

      // Wait a bit for restore to complete
      await Future.delayed(const Duration(seconds: 2));

      IapLogger.info('Restore complete', data: {
        'ownedCount': _ownedProducts.length,
      });

      return activeSubscriptions;
    } catch (e) {
      IapLogger.error('Restore failed', error: e);
      return [];
    }
  }

  /// Check if a product is owned.
  ///
  /// ```dart
  /// if (iap.isOwned('remove_ads')) {
  ///   hideAds();
  /// }
  /// ```
  bool isOwned(String productId) {
    return _ownedProducts.contains(productId);
  }

  /// Check if user has a specific subscription.
  ///
  /// ```dart
  /// if (iap.hasSubscription('pro_monthly')) {
  ///   showProFeatures();
  /// }
  /// ```
  bool hasSubscription(String productId) {
    return _activeSubscriptions.containsKey(productId);
  }

  /// Get product details by ID.
  IapProductDetails? getProductDetails(String productId) {
    final detail = _productDetails[productId];
    if (detail == null) return null;

    final product = products.firstWhere(
      (p) => p.id == productId,
      orElse: () => IapProduct(id: productId, type: ProductType.consumable),
    );

    return IapProductDetails(
      product: product,
      title: detail.title,
      description: detail.description,
      price: detail.price,
      priceInMicros: (detail.rawPrice * 1000000).toInt(),
      currencyCode: detail.currencyCode,
      currencySymbol: detail.currencySymbol,
      rawProduct: detail,
    );
  }

  /// Get all product details.
  List<IapProductDetails> getAllProductDetails() {
    return products
        .map((p) => getProductDetails(p.id))
        .whereType<IapProductDetails>()
        .toList();
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw IapError.fromCode(ErrorCodes.notInitialized);
    }
  }

  /// Dispose resources.
  void dispose() {
    _subscription?.cancel();
    _purchaseController.close();
    _ownershipController.close();
  }

  // ============================================
  // Testing support
  // ============================================

  /// Set owned products for testing.
  @visibleForTesting
  void setOwnedForTesting(Set<String> productIds) {
    _ownedProducts.clear();
    _ownedProducts.addAll(productIds);
    _ownershipController.add(Set.from(_ownedProducts));
  }

  /// Reset state for testing.
  @visibleForTesting
  void resetForTesting() {
    _ownedProducts.clear();
    _activeSubscriptions.clear();
    _productDetails.clear();
    _initialized = false;
    _storeAvailable = false;
  }
}
