import 'package:flutter_test/flutter_test.dart';
import 'package:easy_iap/easy_iap.dart';

void main() {
  // ===========================================================================
  // IapProduct Tests
  // ===========================================================================
  group('IapProduct', () {
    test('creates consumable product', () {
      final product = IapProduct.consumable('gems_100');
      expect(product.id, 'gems_100');
      expect(product.type, ProductType.consumable);
      expect(product.isConsumable, true);
      expect(product.isNonConsumable, false);
      expect(product.isSubscription, false);
    });

    test('creates non-consumable product', () {
      final product = IapProduct.nonConsumable('remove_ads');
      expect(product.id, 'remove_ads');
      expect(product.type, ProductType.nonConsumable);
      expect(product.isConsumable, false);
      expect(product.isNonConsumable, true);
      expect(product.isSubscription, false);
    });

    test('creates subscription product', () {
      final product = IapProduct.subscription('pro_monthly');
      expect(product.id, 'pro_monthly');
      expect(product.type, ProductType.subscription);
      expect(product.isConsumable, false);
      expect(product.isNonConsumable, false);
      expect(product.isSubscription, true);
    });

    test('creates product with explicit type', () {
      final product = IapProduct(id: 'custom', type: ProductType.consumable);
      expect(product.id, 'custom');
      expect(product.type, ProductType.consumable);
    });

    test('toString returns readable format', () {
      final product = IapProduct.subscription('pro_monthly');
      expect(product.toString(), contains('pro_monthly'));
      expect(product.toString(), contains('subscription'));
    });

    test('equality works correctly', () {
      final product1 = IapProduct.subscription('pro_monthly');
      final product2 = IapProduct.subscription('pro_monthly');
      final product3 = IapProduct.subscription('pro_yearly');

      expect(product1, equals(product2));
      expect(product1, isNot(equals(product3)));
    });

    test('hashCode is consistent', () {
      final product1 = IapProduct.subscription('pro_monthly');
      final product2 = IapProduct.subscription('pro_monthly');

      expect(product1.hashCode, equals(product2.hashCode));
    });
  });

  // ===========================================================================
  // IapReceipt Tests
  // ===========================================================================
  group('IapReceipt', () {
    test('creates receipt with required fields', () {
      final now = DateTime.now();
      final product = IapProduct.subscription('pro_monthly');
      final receipt = IapReceipt(
        product: product,
        transactionId: 'txn_123',
        purchaseDate: now,
      );

      expect(receipt.product.id, 'pro_monthly');
      expect(receipt.transactionId, 'txn_123');
      expect(receipt.purchaseDate, now);
      expect(receipt.isRestored, false);
    });

    test('creates receipt with all fields', () {
      final now = DateTime.now();
      final expires = now.add(const Duration(days: 30));
      final product = IapProduct.subscription('pro_monthly');
      final receipt = IapReceipt(
        product: product,
        transactionId: 'txn_123',
        purchaseDate: now,
        expiresAt: expires,
        purchaseToken: 'token_abc',
        originalTransactionId: 'orig_txn_100',
        isRestored: true,
      );

      expect(receipt.expiresAt, expires);
      expect(receipt.purchaseToken, 'token_abc');
      expect(receipt.originalTransactionId, 'orig_txn_100');
      expect(receipt.isRestored, true);
    });

    test('isExpired returns correct value', () {
      final product = IapProduct.subscription('pro_monthly');

      final expiredReceipt = IapReceipt(
        product: product,
        transactionId: 'txn_1',
        purchaseDate: DateTime.now().subtract(const Duration(days: 60)),
        expiresAt: DateTime.now().subtract(const Duration(days: 30)),
      );

      final validReceipt = IapReceipt(
        product: product,
        transactionId: 'txn_2',
        purchaseDate: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );

      final noExpiryReceipt = IapReceipt(
        product: product,
        transactionId: 'txn_3',
        purchaseDate: DateTime.now(),
      );

      expect(expiredReceipt.isExpired, true);
      expect(validReceipt.isExpired, false);
      expect(noExpiryReceipt.isExpired, false);
    });

    test('toJson and fromJson work correctly', () {
      final now = DateTime.now();
      final product = IapProduct.subscription('pro_monthly');
      final receipt = IapReceipt(
        product: product,
        transactionId: 'txn_123',
        purchaseDate: now,
        purchaseToken: 'token_abc',
      );

      final json = receipt.toJson();
      final restored = IapReceipt.fromJson(json);

      expect(restored.product.id, receipt.product.id);
      expect(restored.transactionId, receipt.transactionId);
      expect(restored.purchaseToken, receipt.purchaseToken);
    });

    test('toString returns readable format', () {
      final receipt = IapReceipt(
        product: IapProduct.subscription('pro_monthly'),
        transactionId: 'txn_123',
        purchaseDate: DateTime.now(),
      );

      expect(receipt.toString(), contains('pro_monthly'));
      expect(receipt.toString(), contains('txn_123'));
    });
  });

  // ===========================================================================
  // IapResult Tests
  // ===========================================================================
  group('IapResult', () {
    late IapReceipt testReceipt;

    setUp(() {
      testReceipt = IapReceipt(
        product: IapProduct.subscription('pro_monthly'),
        transactionId: 'txn_123',
        purchaseDate: DateTime.now(),
      );
    });

    test('success result has receipt', () {
      final result = IapResult.success(testReceipt);

      expect(result.success, true);
      expect(result.failed, false);
      expect(result.cancelled, false);
      expect(result.receipt, isNotNull);
      expect(result.receipt!.product.id, 'pro_monthly');
      expect(result.failure, isNull);
      expect(result.errorMessage, isEmpty);
      expect(result.errorCode, isEmpty);
    });

    test('failure result has failure info', () {
      final result = IapResult.failure(const IapFailure(
        code: 'payment_declined',
        message: 'Payment was declined',
      ));

      expect(result.success, false);
      expect(result.failed, true);
      expect(result.cancelled, false);
      expect(result.receipt, isNull);
      expect(result.errorCode, 'payment_declined');
      expect(result.errorMessage, 'Payment was declined');
    });

    test('cancelled result is detected', () {
      final result = IapResult.cancelled();

      expect(result.success, false);
      expect(result.failed, true);
      expect(result.cancelled, true);
      expect(result.failure?.isCancelled, true);
    });

    test('cancelled result with custom message', () {
      final result = IapResult.cancelled('User tapped back');

      expect(result.cancelled, true);
      expect(result.errorMessage, 'User tapped back');
    });

    test('fold calls onSuccess for success result', () {
      final result = IapResult.success(testReceipt);

      final value = result.fold(
        onSuccess: (r) => 'success: ${r.product.id}',
        onFailure: (f) => 'failure: ${f.code}',
      );

      expect(value, 'success: pro_monthly');
    });

    test('fold calls onFailure for failure result', () {
      final result = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));

      final value = result.fold(
        onSuccess: (r) => 'success: ${r.product.id}',
        onFailure: (f) => 'failure: ${f.code}',
      );

      expect(value, 'failure: error');
    });

    test('when handles success', () {
      final result = IapResult.success(testReceipt);

      final value = result.when(
        success: (r) => 'success',
        cancelled: () => 'cancelled',
        failure: (f) => 'failure',
      );

      expect(value, 'success');
    });

    test('when handles cancelled', () {
      final result = IapResult.cancelled();

      final value = result.when(
        success: (r) => 'success',
        cancelled: () => 'cancelled',
        failure: (f) => 'failure',
      );

      expect(value, 'cancelled');
    });

    test('when handles failure', () {
      final result = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));

      final value = result.when(
        success: (r) => 'success',
        cancelled: () => 'cancelled',
        failure: (f) => 'failure',
      );

      expect(value, 'failure');
    });

    test('onSuccess callback is called for success', () {
      final result = IapResult.success(testReceipt);
      var called = false;

      result.onSuccess((r) => called = true);

      expect(called, true);
    });

    test('onSuccess callback is not called for failure', () {
      final result = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));
      var called = false;

      result.onSuccess((r) => called = true);

      expect(called, false);
    });

    test('onFailure callback is called for failure', () {
      final result = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));
      var called = false;

      result.onFailure((f) => called = true);

      expect(called, true);
    });

    test('onCancelled callback is called for cancelled', () {
      final result = IapResult.cancelled();
      var called = false;

      result.onCancelled(() => called = true);

      expect(called, true);
    });

    test('chaining works correctly', () {
      final result = IapResult.success(testReceipt);
      var successCalled = false;
      var failureCalled = false;

      result
          .onSuccess((r) => successCalled = true)
          .onFailure((f) => failureCalled = true);

      expect(successCalled, true);
      expect(failureCalled, false);
    });

    test('mapReceiptOr returns mapped value for success', () {
      final result = IapResult.success(testReceipt);

      final productId = result.mapReceiptOr(
        (r) => r.product.id,
        'unknown',
      );

      expect(productId, 'pro_monthly');
    });

    test('mapReceiptOr returns default for failure', () {
      final result = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));

      final productId = result.mapReceiptOr(
        (r) => r.product.id,
        'unknown',
      );

      expect(productId, 'unknown');
    });

    test('getReceiptOrNull returns receipt for success', () {
      final result = IapResult.success(testReceipt);
      expect(result.getReceiptOrNull(), isNotNull);
    });

    test('getReceiptOrNull returns null for failure', () {
      final result = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));
      expect(result.getReceiptOrNull(), isNull);
    });

    test('getReceiptOrThrow returns receipt for success', () {
      final result = IapResult.success(testReceipt);
      expect(result.getReceiptOrThrow(), isNotNull);
    });

    test('getReceiptOrThrow throws for failure', () {
      final result = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));
      expect(() => result.getReceiptOrThrow(), throwsStateError);
    });

    test('toString returns readable format', () {
      final successResult = IapResult.success(testReceipt);
      final failureResult = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));

      expect(successResult.toString(), contains('success'));
      expect(failureResult.toString(), contains('failure'));
    });
  });

  // ===========================================================================
  // IapFailure Tests
  // ===========================================================================
  group('IapFailure', () {
    test('creates failure with code and message', () {
      const failure = IapFailure(
        code: 'test_error',
        message: 'Test error message',
      );

      expect(failure.code, 'test_error');
      expect(failure.message, 'Test error message');
    });

    test('cancelled factory creates cancelled failure', () {
      const failure = IapFailure.cancelled();

      expect(failure.code, 'cancelled');
      expect(failure.isCancelled, true);
    });

    test('cancelled factory with custom message', () {
      const failure = IapFailure.cancelled(message: 'User cancelled');

      expect(failure.isCancelled, true);
      expect(failure.message, 'User cancelled');
    });

    test('isCancelled returns true for cancelled code', () {
      const failure = IapFailure(code: 'cancelled', message: 'Cancelled');
      expect(failure.isCancelled, true);
    });

    test('isCancelled returns true for user_cancelled code', () {
      const failure = IapFailure(code: 'user_cancelled', message: 'Cancelled');
      expect(failure.isCancelled, true);
    });

    test('shouldIgnore is true for cancelled', () {
      const failure = IapFailure.cancelled();
      expect(failure.shouldIgnore, true);
    });

    test('shouldIgnore is true for already_owned', () {
      const failure = IapFailure(code: 'already_owned', message: 'Already owned');
      expect(failure.shouldIgnore, true);
    });

    test('shouldIgnore is true for pending', () {
      const failure = IapFailure(code: 'pending', message: 'Pending');
      expect(failure.shouldIgnore, true);
    });

    test('canRetry is true for network_error', () {
      const failure = IapFailure(code: 'network_error', message: 'Network error');
      expect(failure.canRetry, true);
    });

    test('canRetry is true for timeout', () {
      const failure = IapFailure(code: 'timeout', message: 'Timeout');
      expect(failure.canRetry, true);
    });

    test('canRetry is true for service_unavailable', () {
      const failure = IapFailure(code: 'service_unavailable', message: 'Service unavailable');
      expect(failure.canRetry, true);
    });

    test('requiresUserAction is true for payment_declined', () {
      const failure = IapFailure(code: 'payment_declined', message: 'Payment declined');
      expect(failure.requiresUserAction, true);
    });

    test('requiresUserAction is true for billing_unavailable', () {
      const failure = IapFailure(code: 'billing_unavailable', message: 'Billing unavailable');
      expect(failure.requiresUserAction, true);
    });

    test('requiresUserAction is true for not_signed_in', () {
      const failure = IapFailure(code: 'not_signed_in', message: 'Not signed in');
      expect(failure.requiresUserAction, true);
    });

    test('displayMessage returns message', () {
      const failure = IapFailure(code: 'error', message: 'Error message');
      expect(failure.displayMessage, 'Error message');
    });

    test('toString returns readable format', () {
      const failure = IapFailure(code: 'error', message: 'Error');
      expect(failure.toString(), contains('error'));
    });
  });

  // ===========================================================================
  // IapError Tests
  // ===========================================================================
  group('IapError', () {
    test('fromCode returns correct error', () {
      final error = IapError.fromCode('payment_declined');
      expect(error.code, 'payment_declined');
      expect(error.message, isNotEmpty);
    });

    test('fromCode keeps code for unknown codes', () {
      final error = IapError.fromCode('invalid_code_xyz');
      expect(error.code, 'invalid_code_xyz');
      expect(error.message, 'An unknown error occurred');
    });

    test('ErrorCodes contains all standard codes', () {
      expect(ErrorCodes.cancelled, 'cancelled');
      expect(ErrorCodes.paymentDeclined, 'payment_declined');
      expect(ErrorCodes.networkError, 'network_error');
      expect(ErrorCodes.productNotFound, 'product_not_found');
      expect(ErrorCodes.productAlreadyOwned, 'product_already_owned');
    });
  });

  // ===========================================================================
  // MockEasyIap Tests
  // ===========================================================================
  group('MockEasyIap', () {
    late MockEasyIap mockIap;

    setUp(() async {
      mockIap = MockEasyIap(
        products: [
          IapProduct.subscription('pro_monthly'),
          IapProduct.subscription('pro_yearly'),
          IapProduct.nonConsumable('remove_ads'),
          IapProduct.consumable('gems_100'),
        ],
        delay: Duration.zero, // No delay for tests
      );
      await mockIap.initialize();
    });

    tearDown(() {
      mockIap.dispose();
    });

    test('initializes correctly', () {
      expect(mockIap.isInitialized, true);
      expect(mockIap.products.length, 4);
    });

    test('purchase fails before initialization', () async {
      final uninitializedMock = MockEasyIap(
        products: [IapProduct.subscription('pro_monthly')],
      );

      final result = await uninitializedMock.purchase('pro_monthly');

      expect(result.success, false);
      expect(result.errorCode, ErrorCodes.notInitialized);
    });

    test('purchase fails when store unavailable', () async {
      mockIap.isStoreAvailable = false;

      final result = await mockIap.purchase('pro_monthly');

      expect(result.success, false);
      expect(result.errorCode, ErrorCodes.storeUnavailable);
    });

    test('default purchase is successful', () async {
      final result = await mockIap.purchase('pro_monthly');

      expect(result.success, true);
      expect(result.receipt?.product.id, 'pro_monthly');
    });

    test('mockPurchaseSuccess works', () async {
      mockIap.mockPurchaseSuccess('pro_monthly');
      final result = await mockIap.purchase('pro_monthly');

      expect(result.success, true);
      expect(result.receipt?.product.id, 'pro_monthly');
    });

    test('mockPurchaseFailure works', () async {
      mockIap.mockPurchaseFailure('pro_monthly', 'payment_declined');
      final result = await mockIap.purchase('pro_monthly');

      expect(result.success, false);
      expect(result.errorCode, 'payment_declined');
    });

    test('mockPurchaseCancelled works', () async {
      mockIap.mockPurchaseCancelled('pro_monthly');
      final result = await mockIap.purchase('pro_monthly');

      expect(result.success, false);
      expect(result.cancelled, true);
    });

    test('non-consumable purchase adds to owned', () async {
      expect(mockIap.isOwned('remove_ads'), false);

      await mockIap.purchase('remove_ads');

      expect(mockIap.isOwned('remove_ads'), true);
    });

    test('consumable purchase does not add to owned', () async {
      await mockIap.purchase('gems_100');

      expect(mockIap.isOwned('gems_100'), false);
    });

    test('subscription purchase adds to subscriptions', () async {
      expect(mockIap.hasSubscription('pro_monthly'), false);

      await mockIap.purchase('pro_monthly');

      expect(mockIap.hasSubscription('pro_monthly'), true);
      expect(mockIap.hasActiveSubscription, true);
    });

    test('setOwned sets owned products', () {
      mockIap.setOwned({'remove_ads', 'pro_monthly'});

      expect(mockIap.isOwned('remove_ads'), true);
      expect(mockIap.isOwned('pro_monthly'), true);
      expect(mockIap.ownedProductIds.length, 2);
    });

    test('addSubscription adds subscription', () {
      mockIap.addSubscription('pro_monthly');

      expect(mockIap.hasSubscription('pro_monthly'), true);
      expect(mockIap.activeSubscriptions.length, 1);
    });

    test('addSubscription with expiry date', () {
      final expires = DateTime.now().add(const Duration(days: 30));
      mockIap.addSubscription('pro_monthly', expiresAt: expires);

      expect(mockIap.hasSubscription('pro_monthly'), true);
      expect(mockIap.activeSubscriptions.first.expiresAt, expires);
    });

    test('restore returns active subscriptions', () async {
      mockIap.addSubscription('pro_monthly');
      mockIap.addSubscription('pro_yearly');

      final receipts = await mockIap.restore();

      expect(receipts.length, 2);
    });

    test('reset clears all state', () async {
      await mockIap.purchase('remove_ads');
      mockIap.addSubscription('pro_monthly');

      mockIap.reset();

      expect(mockIap.isOwned('remove_ads'), false);
      expect(mockIap.hasSubscription('pro_monthly'), false);
      expect(mockIap.isInitialized, false);
    });

    test('purchaseStream emits on purchase', () async {
      final receipts = <IapReceipt>[];
      mockIap.purchaseStream.listen(receipts.add);

      await mockIap.purchase('remove_ads');
      await Future.delayed(Duration.zero);

      expect(receipts.length, 1);
      expect(receipts.first.product.id, 'remove_ads');
    });

    test('ownershipStream emits on ownership change', () async {
      final updates = <Set<String>>[];
      mockIap.ownershipStream.listen(updates.add);

      await mockIap.purchase('remove_ads');
      await Future.delayed(Duration.zero);

      expect(updates.isNotEmpty, true);
      expect(updates.last.contains('remove_ads'), true);
    });

    test('ownedProductIds returns unmodifiable set', () {
      mockIap.setOwned({'remove_ads'});

      expect(() => mockIap.ownedProductIds.add('test'), throwsUnsupportedError);
    });
  });

  // ===========================================================================
  // MockProductDetails Tests
  // ===========================================================================
  group('MockProductDetails', () {
    test('creates with all fields', () {
      const details = MockProductDetails(
        title: 'Pro Monthly',
        description: 'Monthly subscription',
        price: '\$9.99',
        rawPrice: 9.99,
        currencyCode: 'USD',
      );

      expect(details.title, 'Pro Monthly');
      expect(details.description, 'Monthly subscription');
      expect(details.price, '\$9.99');
      expect(details.rawPrice, 9.99);
      expect(details.currencyCode, 'USD');
    });
  });
}
