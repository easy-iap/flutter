# Easy IAP Flutter

Simple and elegant in-app purchase SDK for Flutter (v0.2.0). Unified API for iOS App Store and Google Play Store.

## Requirements

| Environment | Minimum Version |
|-------------|-----------------|
| Flutter | 3.22.0 |
| Dart | 3.4.0 |
| iOS | 12.0 |
| Android | API 21 |

## Project Structure

```
lib/
├── easy_iap.dart            # Main entry point (EasyIap, exports)
├── errors/
│   └── iap_error.dart       # Error codes and error mapping
├── models/
│   ├── iap_failure.dart     # Failure info (isCancelled, canRetry, shouldIgnore)
│   ├── iap_product.dart     # Product definition (consumable, subscription)
│   ├── iap_receipt.dart     # Purchase receipt with verification data
│   └── iap_result.dart      # Purchase result (fold, when functional patterns)
├── testing/
│   └── mock_easy_iap.dart   # MockEasyIap for testing
├── utils/
│   └── logger.dart          # Debug logging (IapLogger)
└── widgets/
    └── iap_builder.dart     # Reactive widgets (IapBuilder, SubscriptionBuilder)

test/
└── easy_iap_test.dart       # Unit tests

example/
└── lib/
    └── main.dart            # Demo app with MockEasyIap
```

## Core Concepts

### Main Classes
- **EasyIap**: Main class. `EasyIap.init()`, `purchase()`, `restore()`, `isOwned()`
- **EasyIap.init()**: Factory method. Initialize + auto-restore
- **IapResult**: Purchase result. fold/when/onSuccess/onFailure functional patterns
- **IapReceipt**: Purchase receipt with transaction data
- **IapProduct**: Product types (consumable, nonConsumable, subscription)
- **IapFailure**: Failure info with smart helpers
- **IapBuilder**: Reactive widget for ownership state
- **MockEasyIap**: Mock class for testing

### Product Types
```dart
IapProduct.consumable('gems_100')      // Can buy multiple times
IapProduct.nonConsumable('remove_ads') // One-time, permanent
IapProduct.subscription('pro_monthly') // Recurring payment
```

### Convenience Getters (EasyIap)
- `iap.isOwned('product_id')` - Check product ownership
- `iap.hasSubscription('product_id')` - Check specific subscription
- `iap.hasActiveSubscription` - Check if any subscription active
- `iap.ownedProductIds` - Set of owned product IDs

## Development Commands

```bash
flutter pub get              # Install dependencies
flutter test                 # Run tests
dart analyze                 # Static analysis
flutter pub publish --dry-run  # Publish verification
```

## Code Style

- All code and documentation in English
- Functional patterns (fold, when, onSuccess/onFailure chaining)
- Wraps in_app_purchase plugin with unified, simple API

## Dependencies

- `in_app_purchase`: Official Flutter IAP plugin
- `in_app_purchase_android`: Android billing client
- `in_app_purchase_storekit`: iOS StoreKit

## Testing

```bash
flutter test                      # All tests
flutter test test/easy_iap_test.dart  # Unit tests
```

## AI Code Generation Guide

> This section helps AI code generators (Claude Code, GitHub Copilot, etc.) generate easy_iap code easily.

### Most Common Code Patterns (Copy & Use)

#### 1. Basic Initialization

```dart
import 'package:flutter/material.dart';
import 'package:easy_iap/easy_iap.dart';

late final EasyIap iap;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize with products
  iap = await EasyIap.init(
    products: [
      IapProduct.subscription('pro_monthly'),
      IapProduct.subscription('pro_yearly'),
      IapProduct.consumable('gems_100'),
      IapProduct.nonConsumable('remove_ads'),
    ],
  );

  runApp(MyApp());
}
```

#### 2. Purchase Handling (3 Ways)

**Simple way** - Prototyping, quick implementation
```dart
final result = await iap.purchase('pro_monthly');
if (result.success) {
  print('Purchased: ${result.receipt?.product.id}');
} else {
  print('Failed: ${result.errorMessage}');
}
```

**Recommended** - fold pattern (functional)
```dart
final result = await iap.purchase('pro_monthly');
result.fold(
  onSuccess: (receipt) => unlockPro(),
  onFailure: (failure) => showError(failure.message),
);
```

**Production** - when pattern (success/cancelled/failure)
```dart
final result = await iap.purchase('pro_monthly');
result.when(
  success: (receipt) => unlockPro(),
  cancelled: () => showSnackBar('Purchase cancelled'),
  failure: (failure) => showError(failure.message),
);
```

**IapFailure convenience methods**
```dart
result.onFailure((failure) {
  if (failure.shouldIgnore) return;  // Cancelled, etc.
  if (failure.canRetry) {
    showRetryButton();  // Network error, etc.
  } else if (failure.requiresUserAction) {
    showPaymentSettings();  // Payment declined, etc.
  } else {
    showError(failure.displayMessage);
  }
});
```

#### 3. Reactive UI (IapBuilder)

```dart
// Ownership-based UI
IapBuilder(
  iap: iap,
  productId: 'remove_ads',
  owned: () => AdFreeContent(),
  notOwned: () => ContentWithAds(),
  loading: () => LoadingSpinner(),
)

// Subscription-based UI
SubscriptionBuilder(
  iap: iap,
  subscribed: (subscriptions) => PremiumContent(),
  notSubscribed: () => UpgradePrompt(),
)

// Purchase event listener
PurchaseListener(
  iap: iap,
  onPurchase: (receipt) {
    analytics.logPurchase(receipt);
    showSuccessAnimation();
  },
  child: YourContent(),
)
```

#### 4. Check Ownership

```dart
// Check specific product
if (iap.isOwned('remove_ads')) {
  hideAds();
}

// Check any subscription
if (iap.hasActiveSubscription) {
  showProContent();
}

// Check specific subscription
if (iap.hasSubscription('pro_monthly')) {
  showMonthlyBadge();
}
```

#### 5. Restore Purchases

```dart
final receipts = await iap.restore();
for (final receipt in receipts) {
  print('Restored: ${receipt.product.id}');
}
```

#### 6. Server-Side Verification

```dart
final iap = await EasyIap.init(
  products: [...],
  verifyPurchase: (receipt) async {
    final response = await myApi.verifyPurchase(
      productId: receipt.product.id,
      token: receipt.purchaseToken,
      platform: Platform.isIOS ? 'ios' : 'android',
    );
    return response.isValid;
  },
);
```

### Testing with MockEasyIap

```dart
final mockIap = MockEasyIap(
  products: [
    IapProduct.subscription('pro_monthly'),
    IapProduct.nonConsumable('remove_ads'),
  ],
);
await mockIap.initialize();

// Simulate successful purchase
mockIap.mockPurchaseSuccess('pro_monthly');

// Simulate failure
mockIap.mockPurchaseFailure('pro_monthly', 'payment_declined');

// Simulate cancellation
mockIap.mockPurchaseCancelled('pro_monthly');

// Set up owned products
mockIap.setOwned({'remove_ads'});
mockIap.addSubscription('pro_monthly');
```

### Reference Files

When generating code, refer to:
- **example/lib/main.dart** - Production example with Demo mode
- **lib/easy_iap.dart** - Main class API
- **lib/models/iap_result.dart** - Result handling patterns
- **test/easy_iap_test.dart** - Test examples

### Common Mistakes

#### Don't do this (Anti-patterns)

```dart
// 1. purchase() before initialize()
final iap = EasyIap(...);
await iap.purchase('product');  // Error!

// 2. Access receipt without null check
final result = await iap.purchase('product');
print(result.receipt.product.id);  // receipt can be null!

// 3. Ignore cancellation handling
result.onFailure((f) => showError(f.message));  // Shows error on cancel!
```

#### Do this (Best practices)

```dart
// 1. Use EasyIap.init() (recommended)
final iap = await EasyIap.init(products: [...]);

// 2. Always use fold/when (type-safe)
result.fold(
  onSuccess: (receipt) => print(receipt.product.id),
  onFailure: (failure) => print(failure.message),
);

// 3. Handle cancellation separately
result.when(
  success: (receipt) => unlock(),
  cancelled: () => {}, // Ignore
  failure: (failure) => showError(failure.message),
);
```

### Quick Reference

```dart
// Initialize
final iap = await EasyIap.init(products: [...]);

// Purchase
await iap.purchase('product_id');

// Restore
await iap.restore();

// Check ownership
iap.isOwned('product_id')
iap.hasSubscription('product_id')
iap.hasActiveSubscription
iap.ownedProductIds

// Streams
iap.purchaseStream       // Purchase events
iap.ownershipStream      // Ownership changes

// Dispose
iap.dispose();
```
