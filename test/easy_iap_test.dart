import 'package:flutter_test/flutter_test.dart';
import 'package:easy_iap/easy_iap.dart';

void main() {
  group('IapProduct', () {
    test('creates consumable product', () {
      final product = IapProduct.consumable('gems_100');
      expect(product.id, 'gems_100');
      expect(product.type, ProductType.consumable);
      expect(product.isConsumable, true);
      expect(product.isSubscription, false);
    });

    test('creates non-consumable product', () {
      final product = IapProduct.nonConsumable('remove_ads');
      expect(product.id, 'remove_ads');
      expect(product.type, ProductType.nonConsumable);
      expect(product.isNonConsumable, true);
    });

    test('creates subscription product', () {
      final product = IapProduct.subscription('pro_monthly');
      expect(product.id, 'pro_monthly');
      expect(product.type, ProductType.subscription);
      expect(product.isSubscription, true);
    });
  });

  group('IapResult', () {
    test('success result has receipt', () {
      final receipt = IapReceipt(
        product: IapProduct.subscription('pro_monthly'),
        transactionId: 'txn_123',
        purchaseDate: DateTime.now(),
      );
      final result = IapResult.success(receipt);

      expect(result.success, true);
      expect(result.failed, false);
      expect(result.receipt, isNotNull);
      expect(result.receipt!.product.id, 'pro_monthly');
    });

    test('failure result has failure info', () {
      final result = IapResult.failure(const IapFailure(
        code: 'payment_declined',
        message: 'Payment was declined',
      ));

      expect(result.success, false);
      expect(result.failed, true);
      expect(result.errorCode, 'payment_declined');
      expect(result.errorMessage, 'Payment was declined');
    });

    test('cancelled result is detected', () {
      final result = IapResult.cancelled();

      expect(result.success, false);
      expect(result.cancelled, true);
      expect(result.failure?.isCancelled, true);
    });

    test('fold calls correct callback', () {
      final receipt = IapReceipt(
        product: IapProduct.subscription('pro_monthly'),
        transactionId: 'txn_123',
        purchaseDate: DateTime.now(),
      );
      final successResult = IapResult.success(receipt);
      final failureResult = IapResult.failure(const IapFailure(
        code: 'error',
        message: 'Error',
      ));

      final successValue = successResult.fold(
        onSuccess: (r) => 'success: ${r.product.id}',
        onFailure: (f) => 'failure: ${f.code}',
      );

      final failureValue = failureResult.fold(
        onSuccess: (r) => 'success: ${r.product.id}',
        onFailure: (f) => 'failure: ${f.code}',
      );

      expect(successValue, 'success: pro_monthly');
      expect(failureValue, 'failure: error');
    });

    test('when handles cancelled separately', () {
      final cancelledResult = IapResult.cancelled();

      final value = cancelledResult.when(
        success: (r) => 'success',
        cancelled: () => 'cancelled',
        failure: (f) => 'failure',
      );

      expect(value, 'cancelled');
    });
  });

  group('IapFailure', () {
    test('shouldIgnore is true for cancelled', () {
      const failure = IapFailure.cancelled();
      expect(failure.shouldIgnore, true);
      expect(failure.isCancelled, true);
    });

    test('canRetry is true for network errors', () {
      const failure = IapFailure(
        code: 'network_error',
        message: 'Network error',
      );
      expect(failure.canRetry, true);
    });

    test('requiresUserAction is true for payment issues', () {
      const failure = IapFailure(
        code: 'payment_declined',
        message: 'Payment declined',
      );
      expect(failure.requiresUserAction, true);
    });
  });

  group('MockEasyIap', () {
    test('can simulate successful purchase', () async {
      final mockIap = MockEasyIap(
        products: [IapProduct.subscription('pro_monthly')],
      );
      await mockIap.initialize();

      mockIap.mockPurchaseSuccess('pro_monthly');
      final result = await mockIap.purchase('pro_monthly');

      expect(result.success, true);
      expect(result.receipt?.product.id, 'pro_monthly');
    });

    test('can simulate failed purchase', () async {
      final mockIap = MockEasyIap(
        products: [IapProduct.subscription('pro_monthly')],
      );
      await mockIap.initialize();

      mockIap.mockPurchaseFailure('pro_monthly', 'payment_declined');
      final result = await mockIap.purchase('pro_monthly');

      expect(result.success, false);
      expect(result.errorCode, 'payment_declined');
    });

    test('tracks owned products', () async {
      final mockIap = MockEasyIap(
        products: [IapProduct.nonConsumable('remove_ads')],
      );
      await mockIap.initialize();

      expect(mockIap.isOwned('remove_ads'), false);

      await mockIap.purchase('remove_ads');

      expect(mockIap.isOwned('remove_ads'), true);
    });

    test('tracks subscriptions', () async {
      final mockIap = MockEasyIap(
        products: [IapProduct.subscription('pro_monthly')],
      );
      await mockIap.initialize();

      expect(mockIap.hasActiveSubscription, false);

      mockIap.addSubscription('pro_monthly');

      expect(mockIap.hasActiveSubscription, true);
      expect(mockIap.hasSubscription('pro_monthly'), true);
    });
  });
}
