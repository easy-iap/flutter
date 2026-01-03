import '../models/iap_receipt.dart';

/// Subscription status for display.
enum SubscriptionStatus {
  /// Subscription is active and not expiring soon.
  active,

  /// Subscription is active but expiring soon.
  expiringSoon,

  /// Subscription has expired.
  expired,

  /// Subscription is in grace period (expired but still accessible).
  gracePeriod,

  /// No subscription.
  none,
}

/// Extension for subscription status on IapReceipt.
extension SubscriptionStatusExtension on IapReceipt {
  /// Gets the subscription status.
  ///
  /// ```dart
  /// final status = receipt.subscriptionStatus;
  /// if (status == SubscriptionStatus.expiringSoon) {
  ///   showRenewalPrompt();
  /// }
  /// ```
  SubscriptionStatus get subscriptionStatus {
    if (!isSubscription) return SubscriptionStatus.none;
    if (expiresAt == null) return SubscriptionStatus.active;

    final now = DateTime.now();
    if (now.isAfter(expiresAt!)) {
      // Check for grace period (3 days after expiry)
      final gracePeriodEnd = expiresAt!.add(const Duration(days: 3));
      if (now.isBefore(gracePeriodEnd)) {
        return SubscriptionStatus.gracePeriod;
      }
      return SubscriptionStatus.expired;
    }

    // Check if expiring soon (within 3 days)
    final soonThreshold = expiresAt!.subtract(const Duration(days: 3));
    if (now.isAfter(soonThreshold)) {
      return SubscriptionStatus.expiringSoon;
    }

    return SubscriptionStatus.active;
  }

  /// Formatted expiry date.
  ///
  /// ```dart
  /// receipt.formattedExpiryDate; // 'Jan 15, 2026'
  /// ```
  String get formattedExpiryDate {
    if (expiresAt == null) return 'Never';
    return _formatDate(expiresAt!);
  }

  /// Formatted time until expiry.
  ///
  /// ```dart
  /// receipt.formattedTimeRemaining; // '15 days'
  /// receipt.formattedTimeRemaining; // '3 hours'
  /// ```
  String get formattedTimeRemaining {
    if (expiresAt == null) return 'Unlimited';
    if (isExpired) return 'Expired';

    final remaining = timeUntilExpiry;
    if (remaining.inDays > 0) {
      return '${remaining.inDays} day${remaining.inDays == 1 ? '' : 's'}';
    }
    if (remaining.inHours > 0) {
      return '${remaining.inHours} hour${remaining.inHours == 1 ? '' : 's'}';
    }
    if (remaining.inMinutes > 0) {
      return '${remaining.inMinutes} minute${remaining.inMinutes == 1 ? '' : 's'}';
    }
    return 'Less than a minute';
  }

  /// Human-readable status message.
  ///
  /// ```dart
  /// receipt.statusMessage; // 'Active - renews in 15 days'
  /// receipt.statusMessage; // 'Expiring soon - 2 days left'
  /// receipt.statusMessage; // 'Expired'
  /// ```
  String get statusMessage {
    switch (subscriptionStatus) {
      case SubscriptionStatus.active:
        if (autoRenewing == true) {
          return 'Active - renews in $formattedTimeRemaining';
        }
        return 'Active - $formattedTimeRemaining remaining';
      case SubscriptionStatus.expiringSoon:
        return 'Expiring soon - $formattedTimeRemaining left';
      case SubscriptionStatus.gracePeriod:
        return 'Grace period - please renew';
      case SubscriptionStatus.expired:
        return 'Expired on $formattedExpiryDate';
      case SubscriptionStatus.none:
        return 'Not a subscription';
    }
  }

  /// Whether user should be prompted to renew.
  bool get shouldPromptRenewal {
    final status = subscriptionStatus;
    return status == SubscriptionStatus.expiringSoon ||
        status == SubscriptionStatus.gracePeriod ||
        status == SubscriptionStatus.expired;
  }

  /// Days until expiry (negative if expired).
  int get daysUntilExpiry {
    if (expiresAt == null) return 999999;
    return expiresAt!.difference(DateTime.now()).inDays;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

/// Extension for subscription lists.
extension SubscriptionListExtension on List<IapReceipt> {
  /// Gets all active subscriptions.
  List<IapReceipt> get active =>
      where((r) => r.subscriptionStatus == SubscriptionStatus.active).toList();

  /// Gets all expiring soon subscriptions.
  List<IapReceipt> get expiringSoon =>
      where((r) => r.subscriptionStatus == SubscriptionStatus.expiringSoon)
          .toList();

  /// Gets all expired subscriptions.
  List<IapReceipt> get expired =>
      where((r) => r.subscriptionStatus == SubscriptionStatus.expired).toList();

  /// Gets the subscription that expires soonest.
  IapReceipt? get soonestToExpire {
    if (isEmpty) return null;
    return reduce((a, b) => a.daysUntilExpiry < b.daysUntilExpiry ? a : b);
  }

  /// Gets the subscription that expires latest.
  IapReceipt? get latestToExpire {
    if (isEmpty) return null;
    return reduce((a, b) => a.daysUntilExpiry > b.daysUntilExpiry ? a : b);
  }

  /// Whether any subscription needs renewal.
  bool get anyNeedsRenewal => any((r) => r.shouldPromptRenewal);
}
