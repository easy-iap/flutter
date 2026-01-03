# Contributing to Easy IAP

Thank you for your interest in contributing to Easy IAP!

## Getting Started

### Prerequisites

- Flutter 3.22.0+
- Dart 3.4.0+

### Setup

```bash
git clone https://github.com/easy-iap/flutter.git
cd flutter
flutter pub get
```

### Running Tests

```bash
flutter test
```

### Code Analysis

```bash
dart analyze
dart format .
```

## Development Workflow

### 1. Create a Branch

```bash
git checkout -b feat/your-feature
```

### 2. Make Changes

- Write clean, readable code
- Add tests for new features
- Update documentation if needed

### 3. Run Checks

```bash
dart format .
dart analyze
flutter test
```

### 4. Commit

Use conventional commits:

```
feat: add price formatting utility
fix: handle network timeout correctly
docs: update setup guide
test: add IapResult edge cases
chore: update dependencies
```

### 5. Submit PR

- Create a pull request
- Describe your changes
- Link related issues

## Code Style

### General

- Use English for all code and comments
- Keep functions small and focused
- Prefer composition over inheritance

### Naming

```dart
// Classes: PascalCase
class IapProduct {}

// Functions/Variables: camelCase
void purchaseProduct() {}
final productId = 'pro_monthly';

// Constants: camelCase or SCREAMING_SNAKE_CASE
const defaultTimeout = Duration(seconds: 30);
const MAX_RETRIES = 3;

// Private: prefix with underscore
final _internalState = {};
```

### Documentation

```dart
/// Brief description of the class.
///
/// Longer description if needed.
///
/// ```dart
/// // Example usage
/// final product = IapProduct.subscription('pro_monthly');
/// ```
class IapProduct {
  /// Brief description of the method.
  void doSomething() {}
}
```

## Testing

### Test Structure

```dart
group('ClassName', () {
  test('method does expected behavior', () {
    // Arrange
    final input = ...;

    // Act
    final result = ...;

    // Assert
    expect(result, expected);
  });
});
```

### Test Naming

- Use descriptive names
- Start with the behavior being tested

```dart
test('purchase returns success for valid product', () {});
test('purchase returns failure when not initialized', () {});
test('fold calls onSuccess for success result', () {});
```

## Pull Request Guidelines

### Before Submitting

- [ ] All tests pass
- [ ] No analyzer warnings
- [ ] Code is formatted
- [ ] Documentation updated (if applicable)

### PR Description

```markdown
## Summary
Brief description of changes.

## Changes
- Added X
- Fixed Y
- Updated Z

## Testing
How was this tested?

## Related Issues
Fixes #123
```

## Issue Guidelines

### Bug Reports

```markdown
**Description**
What happened?

**Expected Behavior**
What should have happened?

**Steps to Reproduce**
1. Step one
2. Step two

**Environment**
- Flutter version:
- Platform: iOS/Android
- Device:
```

### Feature Requests

```markdown
**Use Case**
Why is this feature needed?

**Proposed Solution**
How should it work?

**Alternatives Considered**
Other approaches you've considered.
```

## Project Structure

```
lib/
├── easy_iap.dart         # Main entry point
├── models/               # Data models
├── errors/               # Error handling
├── widgets/              # UI widgets
├── testing/              # Mock utilities
└── utils/                # Helpers

test/
└── easy_iap_test.dart    # Unit tests

docs/
└── SETUP.md              # Platform setup guide
```

## Release Process

1. Update version in `pubspec.yaml`
2. Update `CHANGELOG.md`
3. Create PR for version bump
4. After merge, tag release: `git tag v0.x.x`
5. Push tag: `git push origin v0.x.x`
6. GitHub Actions will publish to pub.dev

## Questions?

- Open an issue for questions
- Check existing issues first
- Be patient and respectful

Thank you for contributing!
