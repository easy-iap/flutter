import 'iap_product.dart';

/// Represents a successful purchase receipt.
///
/// Contains all information about a completed purchase, including
/// verification data for server-side validation.
class IapReceipt {
  /// The purchased product.
  final IapProduct product;

  /// Unique transaction identifier.
  final String transactionId;

  /// Purchase timestamp.
  final DateTime purchaseDate;

  /// Receipt data for server-side verification (iOS).
  final String? receiptData;

  /// Purchase token for server-side verification (Android).
  final String? purchaseToken;

  /// Signature for verification (Android).
  final String? signature;

  /// Order ID (Android).
  final String? orderId;

  /// Whether this is a restored purchase.
  final bool isRestored;

  /// Original transaction ID (for restored purchases).
  final String? originalTransactionId;

  /// Subscription expiration date (if applicable).
  final DateTime? expiresAt;

  /// Whether the subscription will auto-renew.
  final bool? autoRenewing;

  /// Raw purchase data from the store.
  final dynamic rawPurchase;

  const IapReceipt({
    required this.product,
    required this.transactionId,
    required this.purchaseDate,
    this.receiptData,
    this.purchaseToken,
    this.signature,
    this.orderId,
    this.isRestored = false,
    this.originalTransactionId,
    this.expiresAt,
    this.autoRenewing,
    this.rawPurchase,
  });

  /// Whether this receipt is for a subscription.
  bool get isSubscription => product.isSubscription;

  /// Whether the subscription has expired.
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  /// Time remaining until subscription expires.
  Duration get timeUntilExpiry {
    if (expiresAt == null) return Duration.zero;
    final remaining = expiresAt!.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Whether the subscription is expiring soon (within threshold).
  bool isExpiringSoon([Duration threshold = const Duration(days: 3)]) {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!.subtract(threshold));
  }

  /// Convert to JSON for storage or API calls.
  Map<String, dynamic> toJson() => {
        'productId': product.id,
        'productType': product.type.name,
        'transactionId': transactionId,
        'purchaseDate': purchaseDate.toIso8601String(),
        if (receiptData != null) 'receiptData': receiptData,
        if (purchaseToken != null) 'purchaseToken': purchaseToken,
        if (signature != null) 'signature': signature,
        if (orderId != null) 'orderId': orderId,
        'isRestored': isRestored,
        if (originalTransactionId != null)
          'originalTransactionId': originalTransactionId,
        if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String(),
        if (autoRenewing != null) 'autoRenewing': autoRenewing,
      };

  /// Creates a receipt from JSON.
  factory IapReceipt.fromJson(Map<String, dynamic> json) {
    return IapReceipt(
      product: IapProduct(
        id: json['productId'] as String,
        type: ProductType.values.firstWhere(
          (t) => t.name == json['productType'],
          orElse: () => ProductType.consumable,
        ),
      ),
      transactionId: json['transactionId'] as String,
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      receiptData: json['receiptData'] as String?,
      purchaseToken: json['purchaseToken'] as String?,
      signature: json['signature'] as String?,
      orderId: json['orderId'] as String?,
      isRestored: json['isRestored'] as bool? ?? false,
      originalTransactionId: json['originalTransactionId'] as String?,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      autoRenewing: json['autoRenewing'] as bool?,
    );
  }

  @override
  String toString() =>
      'IapReceipt(${product.id}, txn: $transactionId, restored: $isRestored)';
}
