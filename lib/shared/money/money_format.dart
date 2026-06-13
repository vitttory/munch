import 'app_currency.dart';

class MoneyFormat {
  const MoneyFormat._();

  static double displayAmount(
    double amount,
    AppCurrency currency, {
    bool amountIsUsd = false,
    required double usdToUahRate,
  }) {
    if (amountIsUsd && currency == AppCurrency.uah) {
      return amount * usdToUahRate;
    }
    return amount;
  }

  static String format(
    double amount,
    AppCurrency currency, {
    bool amountIsUsd = false,
    required double usdToUahRate,
    int? fractionDigits,
  }) {
    final value = displayAmount(
      amount,
      currency,
      amountIsUsd: amountIsUsd,
      usdToUahRate: usdToUahRate,
    );
    final digits = fractionDigits ??
        switch (currency) {
          AppCurrency.usd => 2,
          AppCurrency.uah => 0,
        };

    final rounded = value.toStringAsFixed(digits);
    return switch (currency) {
      AppCurrency.usd => '\$$rounded',
      AppCurrency.uah => '₴$rounded',
    };
  }

  static String formatCompact(
    double amount,
    AppCurrency currency, {
    bool amountIsUsd = false,
    required double usdToUahRate,
  }) {
    return format(
      amount,
      currency,
      amountIsUsd: amountIsUsd,
      usdToUahRate: usdToUahRate,
      fractionDigits: 0,
    );
  }

  /// AI recipe savings are stored/generated in USD; convert for UAH display.
  static String formatRecipeSavings(
    double amountUsd,
    AppCurrency currency, {
    required double usdToUahRate,
  }) {
    return formatCompact(
      amountUsd,
      currency,
      amountIsUsd: true,
      usdToUahRate: usdToUahRate,
    );
  }

  /// Product prices and pantry analytics — stored in the user's currency.
  static String formatProductCompact(
    double amount,
    AppCurrency currency, {
    required double usdToUahRate,
  }) {
    return formatCompact(
      amount,
      currency,
      usdToUahRate: usdToUahRate,
    );
  }

  static double recipeSavingsInUserCurrency(
    double amountUsd,
    AppCurrency currency, {
    required double usdToUahRate,
  }) {
    return displayAmount(
      amountUsd,
      currency,
      amountIsUsd: true,
      usdToUahRate: usdToUahRate,
    );
  }

  static String symbol(AppCurrency currency) => switch (currency) {
        AppCurrency.usd => '\$',
        AppCurrency.uah => '₴',
      };
}
