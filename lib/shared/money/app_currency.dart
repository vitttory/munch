enum AppCurrency {
  usd('USD'),
  uah('UAH');

  const AppCurrency(this.code);

  final String code;

  static AppCurrency fromCode(String? code) {
    switch (code?.toUpperCase()) {
      case 'UAH':
        return AppCurrency.uah;
      case 'USD':
      default:
        return AppCurrency.usd;
    }
  }
}
