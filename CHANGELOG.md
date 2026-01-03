# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.1] - 2026-01-04

### Added
- Example app with demo mode
- CLAUDE.md for AI code generation guide
- GitHub Actions CI/CD workflows

### Changed
- Applied dart format to all files
- Cleaned up empty directories

## [0.1.0] - 2026-01-04

### Added

- **Initial release**
- `EasyIap` - Main class for managing in-app purchases
  - `EasyIap.init()` - Factory method for initialization
  - `purchase()` - Purchase a product
  - `restore()` - Restore previous purchases
  - `isOwned()` - Check product ownership
  - `hasSubscription()` - Check subscription status
  - `hasActiveSubscription` - Check if any subscription is active
- `IapProduct` - Product definition
  - `IapProduct.consumable()` - Consumable products
  - `IapProduct.nonConsumable()` - Non-consumable products
  - `IapProduct.subscription()` - Subscription products
- `IapResult` - Purchase result with functional patterns
  - `fold()` - Handle success/failure
  - `when()` - Handle success/cancelled/failure
  - `onSuccess()`, `onFailure()`, `onCancelled()` - Chaining
- `IapReceipt` - Purchase receipt with verification data
- `IapFailure` - Failure information with smart helpers
  - `shouldIgnore` - Whether error can be ignored
  - `canRetry` - Whether purchase can be retried
  - `requiresUserAction` - Whether user action needed
- `IapBuilder` - Reactive widget for ownership state
- `SubscriptionBuilder` - Reactive widget for subscription state
- `PurchaseListener` - Widget for purchase events
- `MockEasyIap` - Mock for testing
- `IapLogger` - Debug logging with customizable levels
