class Formatters {
  Formatters._();

  static String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static String currencySymbol([String currency = 'USD']) {
    switch (currency.toUpperCase()) {
      case 'INR':
        return '₹';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'USD':
      default:
        return '\$';
    }
  }

  static String formatCurrency(double amount, {String currency = 'USD'}) {
    return '${currencySymbol(currency)}${amount.toStringAsFixed(2)}';
  }

  static String formatQuantity(int quantity, [String unit = 'pcs']) {
    return '$quantity $unit';
  }
}
