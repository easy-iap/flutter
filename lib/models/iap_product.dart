/// Product type for in-app purchases.
enum ProductType {
  /// One-time purchase that can be consumed (e.g., coins, gems).
  consumable,

  /// One-time purchase that persists (e.g., remove ads, unlock feature).
  nonConsumable,

  /// Recurring subscription (e.g., premium monthly).
  subscription,
}

/// Represents an in-app purchase product.
///
/// Define your products when initializing [EasyIap]:
///
/// ```dart
/// final iap = await EasyIap.init(
///   products: [
///     IapProduct.consumable('gems_100', title: '100 Gems'),
///     IapProduct.nonConsumable('remove_ads', title: 'Remove Ads'),
///     IapProduct.subscription('pro_monthly', title: 'Pro Monthly'),
///   ],
/// );
/// ```
class IapProduct {
  /// Unique product identifier (must match store configuration).
  final String id;

  /// Product type (consumable, non-consumable, or subscription).
  final ProductType type;

  /// Display title (optional, can be overridden by store data).
  final String? title;

  /// Display description (optional, can be overridden by store data).
  final String? description;

  const IapProduct({
    required this.id,
    required this.type,
    this.title,
    this.description,
  });

  /// Creates a consumable product (can be purchased multiple times).
  ///
  /// ```dart
  /// IapProduct.consumable('gems_100', title: '100 Gems')
  /// ```
  const IapProduct.consumable(
    this.id, {
    this.title,
    this.description,
  }) : type = ProductType.consumable;

  /// Creates a non-consumable product (one-time permanent purchase).
  ///
  /// ```dart
  /// IapProduct.nonConsumable('remove_ads', title: 'Remove Ads')
  /// ```
  const IapProduct.nonConsumable(
    this.id, {
    this.title,
    this.description,
  }) : type = ProductType.nonConsumable;

  /// Creates a subscription product (recurring payment).
  ///
  /// ```dart
  /// IapProduct.subscription('pro_monthly', title: 'Pro Monthly')
  /// ```
  const IapProduct.subscription(
    this.id, {
    this.title,
    this.description,
  }) : type = ProductType.subscription;

  /// Whether this product is a subscription.
  bool get isSubscription => type == ProductType.subscription;

  /// Whether this product is consumable.
  bool get isConsumable => type == ProductType.consumable;

  /// Whether this product is non-consumable.
  bool get isNonConsumable => type == ProductType.nonConsumable;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IapProduct && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'IapProduct(id: $id, type: ${type.name})';
}

/// Product details retrieved from the store.
///
/// Contains pricing and localized information from App Store or Google Play.
class IapProductDetails {
  /// The product definition.
  final IapProduct product;

  /// Localized title from the store.
  final String title;

  /// Localized description from the store.
  final String description;

  /// Formatted price with currency symbol (e.g., "$9.99").
  final String price;

  /// Raw price in micros (e.g., 9990000 for $9.99).
  final int priceInMicros;

  /// Currency code (e.g., "USD", "KRW").
  final String currencyCode;

  /// Currency symbol (e.g., "$", "₩").
  final String currencySymbol;

  /// Original store product data.
  final dynamic rawProduct;

  const IapProductDetails({
    required this.product,
    required this.title,
    required this.description,
    required this.price,
    required this.priceInMicros,
    required this.currencyCode,
    required this.currencySymbol,
    this.rawProduct,
  });

  /// Numeric price value (e.g., 9.99).
  double get priceValue => priceInMicros / 1000000;

  @override
  String toString() => 'IapProductDetails(${product.id}: $price)';
}
