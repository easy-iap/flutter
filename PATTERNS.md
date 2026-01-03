# Easy IAP Code Patterns

Copy-paste ready code patterns for common in-app purchase scenarios.

## Initialization

### Basic Setup

```dart
import 'package:easy_iap/easy_iap.dart';

late final EasyIap iap;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  iap = await EasyIap.init(
    products: [
      IapProduct.subscription('pro_monthly'),
      IapProduct.nonConsumable('remove_ads'),
      IapProduct.consumable('gems_100'),
    ],
  );

  runApp(MyApp());
}
```

### With Server Verification

```dart
iap = await EasyIap.init(
  products: [...],
  verifyPurchase: (receipt) async {
    final response = await api.post('/verify', body: {
      'productId': receipt.product.id,
      'token': receipt.purchaseToken,
      'platform': Platform.isIOS ? 'ios' : 'android',
    });
    return response.statusCode == 200;
  },
);
```

## Purchase Flow

### Simple Purchase

```dart
final result = await iap.purchase('pro_monthly');

if (result.success) {
  unlockPro();
} else if (result.cancelled) {
  // User cancelled - do nothing
} else {
  showError(result.errorMessage);
}
```

### Using fold (Recommended)

```dart
final result = await iap.purchase('pro_monthly');

result.fold(
  onSuccess: (receipt) {
    saveReceipt(receipt);
    navigateToHome();
  },
  onFailure: (failure) {
    showSnackBar(failure.displayMessage);
  },
);
```

### Using when (With Cancellation)

```dart
final result = await iap.purchase('pro_monthly');

result.when(
  success: (receipt) => navigateToHome(),
  cancelled: () => {}, // Do nothing
  failure: (failure) => showError(failure.message),
);
```

### Smart Error Handling

```dart
result.onFailure((failure) {
  // Ignore cancelled purchases
  if (failure.shouldIgnore) return;

  // Offer retry for network errors
  if (failure.canRetry) {
    showRetryDialog(onRetry: () => purchase(productId));
    return;
  }

  // Guide user to fix payment issues
  if (failure.requiresUserAction) {
    showPaymentSettingsDialog();
    return;
  }

  // Generic error
  showErrorDialog(failure.displayMessage);
});
```

### Chaining Callbacks

```dart
result
  .onSuccess((receipt) {
    analytics.logPurchase(receipt);
    unlockContent();
  })
  .onCancelled(() {
    analytics.logCancellation();
  })
  .onFailure((failure) {
    analytics.logError(failure.code);
    showError(failure.message);
  });
```

## Check Ownership

### Single Product

```dart
if (iap.isOwned('remove_ads')) {
  hideAds();
}
```

### Any Subscription

```dart
if (iap.hasActiveSubscription) {
  showPremiumContent();
} else {
  showUpgradePrompt();
}
```

### Specific Subscription

```dart
if (iap.hasSubscription('pro_yearly')) {
  showYearlyBadge();
}
```

## Reactive UI

### IapBuilder - Single Product

```dart
IapBuilder(
  iap: iap,
  productId: 'remove_ads',
  owned: () => AdFreeContent(),
  notOwned: () => ContentWithAds(),
)
```

### SubscriptionBuilder - Any Subscription

```dart
SubscriptionBuilder(
  iap: iap,
  subscribed: (receipts) => PremiumScreen(receipts: receipts),
  notSubscribed: () => PaywallScreen(),
)
```

### PurchaseListener - Global Events

```dart
PurchaseListener(
  iap: iap,
  onPurchase: (receipt) {
    showConfetti();
    analytics.logPurchase(receipt);
  },
  child: MaterialApp(...),
)
```

## Restore Purchases

### Basic Restore

```dart
Future<void> restorePurchases() async {
  showLoading();

  final receipts = await iap.restore();

  hideLoading();

  if (receipts.isEmpty) {
    showSnackBar('No purchases to restore');
  } else {
    showSnackBar('Restored ${receipts.length} purchase(s)');
  }
}
```

## Testing with MockEasyIap

### Setup Mock

```dart
final mockIap = MockEasyIap(
  products: [
    IapProduct.subscription('pro_monthly'),
    IapProduct.nonConsumable('remove_ads'),
  ],
);
await mockIap.initialize();
```

### Simulate Success

```dart
mockIap.mockPurchaseSuccess('pro_monthly');
final result = await mockIap.purchase('pro_monthly');
expect(result.success, true);
```

### Simulate Failure

```dart
mockIap.mockPurchaseFailure('pro_monthly', 'payment_declined');
final result = await mockIap.purchase('pro_monthly');
expect(result.success, false);
expect(result.errorCode, 'payment_declined');
```

### Simulate Cancellation

```dart
mockIap.mockPurchaseCancelled('pro_monthly');
final result = await mockIap.purchase('pro_monthly');
expect(result.cancelled, true);
```

### Pre-set Ownership

```dart
// Set owned products
mockIap.setOwned({'remove_ads'});
expect(mockIap.isOwned('remove_ads'), true);

// Add subscription
mockIap.addSubscription('pro_monthly');
expect(mockIap.hasActiveSubscription, true);
```

## Product Types Quick Reference

```dart
// Consumable: Can buy multiple times (gems, coins)
IapProduct.consumable('gems_100')

// Non-Consumable: Buy once, own forever (remove ads)
IapProduct.nonConsumable('remove_ads')

// Subscription: Recurring payment (pro monthly)
IapProduct.subscription('pro_monthly')
```

## Error Codes Quick Reference

| Code | Description | User Action |
|------|-------------|-------------|
| `cancelled` | User cancelled | None |
| `payment_declined` | Payment failed | Check payment method |
| `network_error` | No connection | Retry later |
| `product_not_found` | Invalid product ID | Check configuration |
| `already_owned` | Already purchased | None (success) |
| `not_allowed` | Restricted | Check device settings |

## Complete Purchase Screen Example

```dart
class PurchaseScreen extends StatefulWidget {
  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  bool _loading = false;

  Future<void> _purchase(String productId) async {
    setState(() => _loading = true);

    final result = await iap.purchase(productId);

    if (mounted) {
      setState(() => _loading = false);

      result.when(
        success: (receipt) {
          Navigator.pop(context, true);
        },
        cancelled: () {
          // Do nothing
        },
        failure: (failure) {
          if (failure.shouldIgnore) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.displayMessage),
              action: failure.canRetry
                ? SnackBarAction(
                    label: 'Retry',
                    onPressed: () => _purchase(productId),
                  )
                : null,
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Upgrade')),
      body: Column(
        children: [
          ListTile(
            title: Text('Pro Monthly'),
            subtitle: Text('\$9.99/month'),
            trailing: _loading
              ? CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: () => _purchase('pro_monthly'),
                  child: Text('Buy'),
                ),
          ),
          Divider(),
          TextButton(
            onPressed: iap.restore,
            child: Text('Restore Purchases'),
          ),
        ],
      ),
    );
  }
}
```
