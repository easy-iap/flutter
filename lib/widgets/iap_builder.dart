import 'dart:async';

import 'package:flutter/widgets.dart';

import '../easy_iap.dart';

/// Builds UI based on product ownership state.
///
/// Automatically updates when ownership changes.
///
/// ```dart
/// IapBuilder(
///   iap: iap,
///   productId: 'pro_monthly',
///   owned: () => ProScreen(),
///   notOwned: () => UpgradeScreen(),
///   loading: () => LoadingScreen(),
/// )
/// ```
class IapBuilder extends StatefulWidget {
  /// EasyIap instance.
  final EasyIap iap;

  /// Product ID to check ownership for.
  final String productId;

  /// Builder for when product is owned.
  final Widget Function() owned;

  /// Builder for when product is not owned.
  final Widget Function() notOwned;

  /// Builder for loading state (optional).
  final Widget Function()? loading;

  const IapBuilder({
    super.key,
    required this.iap,
    required this.productId,
    required this.owned,
    required this.notOwned,
    this.loading,
  });

  @override
  State<IapBuilder> createState() => _IapBuilderState();
}

class _IapBuilderState extends State<IapBuilder> {
  late StreamSubscription<Set<String>> _subscription;
  bool _isOwned = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _isOwned = widget.iap.isOwned(widget.productId);
    _isLoading = !widget.iap.isInitialized;

    _subscription = widget.iap.ownershipStream.listen((ownedIds) {
      if (mounted) {
        setState(() {
          _isOwned = ownedIds.contains(widget.productId);
          _isLoading = false;
        });
      }
    });

    // Check if already initialized
    if (widget.iap.isInitialized) {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && widget.loading != null) {
      return widget.loading!();
    }

    return _isOwned ? widget.owned() : widget.notOwned();
  }
}

/// Builds UI based on subscription state.
///
/// ```dart
/// SubscriptionBuilder(
///   iap: iap,
///   subscribed: () => PremiumContent(),
///   notSubscribed: () => SubscribePrompt(),
/// )
/// ```
class SubscriptionBuilder extends StatefulWidget {
  /// EasyIap instance.
  final EasyIap iap;

  /// Builder for when user has any active subscription.
  final Widget Function(List<IapReceipt> subscriptions) subscribed;

  /// Builder for when user has no subscriptions.
  final Widget Function() notSubscribed;

  /// Builder for loading state (optional).
  final Widget Function()? loading;

  const SubscriptionBuilder({
    super.key,
    required this.iap,
    required this.subscribed,
    required this.notSubscribed,
    this.loading,
  });

  @override
  State<SubscriptionBuilder> createState() => _SubscriptionBuilderState();
}

class _SubscriptionBuilderState extends State<SubscriptionBuilder> {
  late StreamSubscription<Set<String>> _subscription;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _isLoading = !widget.iap.isInitialized;

    _subscription = widget.iap.ownershipStream.listen((_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });

    if (widget.iap.isInitialized) {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && widget.loading != null) {
      return widget.loading!();
    }

    if (widget.iap.hasActiveSubscription) {
      return widget.subscribed(widget.iap.activeSubscriptions);
    }

    return widget.notSubscribed();
  }
}

/// Builds UI based on purchase stream.
///
/// Useful for showing purchase confirmations or animations.
///
/// ```dart
/// PurchaseListener(
///   iap: iap,
///   onPurchase: (receipt) {
///     showSuccessDialog(receipt);
///   },
///   child: YourContent(),
/// )
/// ```
class PurchaseListener extends StatefulWidget {
  /// EasyIap instance.
  final EasyIap iap;

  /// Callback when a purchase is made.
  final void Function(IapReceipt receipt) onPurchase;

  /// Child widget.
  final Widget child;

  const PurchaseListener({
    super.key,
    required this.iap,
    required this.onPurchase,
    required this.child,
  });

  @override
  State<PurchaseListener> createState() => _PurchaseListenerState();
}

class _PurchaseListenerState extends State<PurchaseListener> {
  late StreamSubscription<IapReceipt> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.iap.purchaseStream.listen((receipt) {
      widget.onPurchase(receipt);
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
