import 'dart:io';
import 'package:intl/intl.dart';

/// Utility for formatting prices with proper localization.
///
/// ```dart
/// final formatter = PriceFormatter();
///
/// // Format with currency symbol
/// formatter.format(9.99, 'USD'); // '$9.99'
/// formatter.format(9.99, 'KRW'); // '₩9,990'
///
/// // Format subscription price
/// formatter.formatSubscription(9.99, 'USD', 'month'); // '$9.99/month'
/// ```
class PriceFormatter {
  /// Current locale for formatting.
  final String locale;

  /// Creates a price formatter.
  ///
  /// If [locale] is not provided, uses the system locale.
  PriceFormatter({String? locale})
      : locale = locale ?? Platform.localeName.replaceAll('_', '-');

  /// Formats a price with currency symbol.
  ///
  /// ```dart
  /// format(9.99, 'USD'); // '$9.99'
  /// format(9990, 'KRW'); // '₩9,990'
  /// ```
  String format(double price, String currencyCode) {
    try {
      final format = NumberFormat.currency(
        locale: locale,
        symbol: _getCurrencySymbol(currencyCode),
        decimalDigits: _getDecimalDigits(currencyCode),
      );
      return format.format(price);
    } catch (_) {
      // Fallback to simple format
      return '${_getCurrencySymbol(currencyCode)}${price.toStringAsFixed(2)}';
    }
  }

  /// Formats a subscription price with period.
  ///
  /// ```dart
  /// formatSubscription(9.99, 'USD', 'month'); // '$9.99/month'
  /// formatSubscription(99.99, 'USD', 'year'); // '$99.99/year'
  /// ```
  String formatSubscription(
    double price,
    String currencyCode,
    String period,
  ) {
    return '${format(price, currencyCode)}/$period';
  }

  /// Formats a price range.
  ///
  /// ```dart
  /// formatRange(9.99, 99.99, 'USD'); // '$9.99 - $99.99'
  /// ```
  String formatRange(
    double minPrice,
    double maxPrice,
    String currencyCode,
  ) {
    return '${format(minPrice, currencyCode)} - ${format(maxPrice, currencyCode)}';
  }

  /// Calculates and formats savings percentage.
  ///
  /// ```dart
  /// formatSavings(9.99, 99.99, 12); // 'Save 17%'
  /// ```
  String formatSavings(
    double monthlyPrice,
    double yearlyPrice,
    int monthsInYear, {
    String prefix = 'Save ',
  }) {
    final fullPrice = monthlyPrice * monthsInYear;
    final savings = ((fullPrice - yearlyPrice) / fullPrice * 100).round();
    return '$prefix$savings%';
  }

  /// Gets the currency symbol for a currency code.
  String _getCurrencySymbol(String currencyCode) {
    const symbols = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'JPY': '¥',
      'KRW': '₩',
      'CNY': '¥',
      'INR': '₹',
      'BRL': 'R\$',
      'RUB': '₽',
      'TRY': '₺',
      'THB': '฿',
      'VND': '₫',
      'PHP': '₱',
      'MYR': 'RM',
      'SGD': 'S\$',
      'HKD': 'HK\$',
      'TWD': 'NT\$',
      'AUD': 'A\$',
      'CAD': 'C\$',
      'CHF': 'CHF',
      'SEK': 'kr',
      'NOK': 'kr',
      'DKK': 'kr',
      'PLN': 'zł',
      'CZK': 'Kč',
      'HUF': 'Ft',
      'ILS': '₪',
      'AED': 'د.إ',
      'SAR': '﷼',
      'ZAR': 'R',
      'MXN': '\$',
      'ARS': '\$',
      'CLP': '\$',
      'COP': '\$',
      'PEN': 'S/',
    };
    return symbols[currencyCode.toUpperCase()] ?? currencyCode;
  }

  /// Gets the decimal digits for a currency.
  int _getDecimalDigits(String currencyCode) {
    const noDecimals = {'JPY', 'KRW', 'VND', 'HUF', 'CLP'};
    return noDecimals.contains(currencyCode.toUpperCase()) ? 0 : 2;
  }
}

/// Extension for easy price formatting on double.
extension PriceFormatExtension on double {
  /// Formats this number as a price.
  ///
  /// ```dart
  /// 9.99.asPrice('USD'); // '$9.99'
  /// ```
  String asPrice(String currencyCode, {String? locale}) {
    return PriceFormatter(locale: locale).format(this, currencyCode);
  }

  /// Formats this number as a subscription price.
  ///
  /// ```dart
  /// 9.99.asSubscription('USD', 'month'); // '$9.99/month'
  /// ```
  String asSubscription(
    String currencyCode,
    String period, {
    String? locale,
  }) {
    return PriceFormatter(locale: locale)
        .formatSubscription(this, currencyCode, period);
  }
}
