# Platform Setup Guide

Complete guide for setting up in-app purchases on iOS and Android.

## iOS Setup

### 1. App Store Connect

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Select your app → **In-App Purchases**
3. Click **+** to create a new product

#### Product Types

| Type | Use Case | Example |
|------|----------|---------|
| Consumable | Can buy multiple times | Gems, coins |
| Non-Consumable | Buy once, own forever | Remove ads |
| Auto-Renewable Subscription | Recurring payment | Pro monthly |

#### Creating a Product

1. Select product type
2. Enter **Reference Name** (internal use)
3. Enter **Product ID** (must match your code)
   - Example: `com.yourapp.pro_monthly`
4. Add pricing
5. Add localization (name, description)
6. Submit for review

### 2. Xcode Configuration

#### Enable In-App Purchase Capability

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select **Runner** target
3. Go to **Signing & Capabilities**
4. Click **+ Capability**
5. Add **In-App Purchase**

#### StoreKit Configuration (for Testing)

1. In Xcode, go to **File → New → File**
2. Select **StoreKit Configuration File**
3. Add your products for local testing

### 3. Sandbox Testing

1. Go to App Store Connect → **Users and Access**
2. Click **Sandbox** → **Testers**
3. Add a sandbox tester email
4. On your device, sign out of App Store
5. Sign in with sandbox account when purchasing

### 4. Info.plist (Optional)

```xml
<!-- For subscription status UI -->
<key>SKIncludeConsumableInAppPurchaseHistory</key>
<true/>
```

---

## Android Setup

### 1. Google Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Select your app → **Monetize** → **Products**
3. Click **Create product**

#### Product Types

| Type | Use Case | Example |
|------|----------|---------|
| One-time (Consumable) | Can buy multiple times | Gems, coins |
| One-time (Non-Consumable) | Buy once, own forever | Remove ads |
| Subscription | Recurring payment | Pro monthly |

#### Creating a Product

1. Enter **Product ID** (must match your code)
   - Example: `pro_monthly`
2. Enter name and description
3. Set price
4. Activate the product

### 2. Gradle Configuration

#### android/app/build.gradle

```gradle
dependencies {
    implementation 'com.android.billingclient:billing:6.0.1'
}
```

### 3. License Testing

1. Go to Play Console → **Settings** → **License testing**
2. Add tester email addresses
3. Select license response:
   - **LICENSED** - Simulate successful purchase
   - **NOT_LICENSED** - Simulate failure
   - **RESPOND_NORMALLY** - Real behavior

### 4. Internal Testing Track

1. Create an internal testing track
2. Upload your APK/AAB
3. Add testers
4. Share the opt-in link

---

## Product ID Best Practices

### Naming Convention

```
com.yourapp.product_name
```

Examples:
- `com.yourapp.pro_monthly`
- `com.yourapp.pro_yearly`
- `com.yourapp.gems_100`
- `com.yourapp.remove_ads`

### Matching IDs in Code

```dart
final iap = await EasyIap.init(
  products: [
    // iOS uses full bundle-style IDs
    // Android uses short IDs
    // Easy IAP handles this automatically
    IapProduct.subscription('pro_monthly'),
    IapProduct.nonConsumable('remove_ads'),
  ],
);
```

---

## Subscription Setup

### iOS Subscription Groups

1. In App Store Connect, create a **Subscription Group**
2. Add subscriptions to the group
3. Set subscription levels (for upgrades/downgrades)

### Android Base Plans

1. In Play Console, create a subscription
2. Add **Base Plans** (monthly, yearly)
3. Add **Offers** (free trial, introductory price)

---

## Testing Checklist

### Before Testing

- [ ] Products created in store console
- [ ] Products activated/approved
- [ ] Sandbox/License testers added
- [ ] App signed with correct certificate
- [ ] In-App Purchase capability enabled (iOS)
- [ ] Billing permission in manifest (Android)

### Test Scenarios

- [ ] Successful purchase
- [ ] Cancelled purchase
- [ ] Restore purchases
- [ ] Subscription renewal (sandbox)
- [ ] Network error handling

---

## Troubleshooting

### iOS Issues

| Issue | Solution |
|-------|----------|
| Products not loading | Check Product IDs match exactly |
| "Cannot connect to iTunes" | Sign in with sandbox account |
| Purchase always fails | Enable In-App Purchase capability |

### Android Issues

| Issue | Solution |
|-------|----------|
| Products not loading | Upload APK to internal track first |
| "Item not available" | Activate product in Play Console |
| "Authentication required" | Add email to license testers |

---

## Server Verification (Recommended)

### iOS Receipt Validation

```dart
verifyPurchase: (receipt) async {
  final response = await http.post(
    Uri.parse('https://your-server.com/verify/ios'),
    body: {
      'receipt': receipt.purchaseToken,
      'productId': receipt.product.id,
    },
  );
  return response.statusCode == 200;
},
```

### Android Purchase Verification

```dart
verifyPurchase: (receipt) async {
  final response = await http.post(
    Uri.parse('https://your-server.com/verify/android'),
    body: {
      'purchaseToken': receipt.purchaseToken,
      'productId': receipt.product.id,
      'packageName': 'com.yourapp',
    },
  );
  return response.statusCode == 200;
},
```

---

## Quick Reference

### Minimum Requirements

| Platform | Version |
|----------|---------|
| iOS | 12.0+ |
| Android | API 21+ (Android 5.0) |
| Flutter | 3.22.0+ |

### Dependencies

```yaml
dependencies:
  easy_iap: ^0.1.0
```

### Permissions

**Android** - Added automatically by the plugin

**iOS** - Enable In-App Purchase capability in Xcode
