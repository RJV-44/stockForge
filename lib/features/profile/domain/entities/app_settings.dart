class AppSettings {
  final String language;
  final String currency;
  final bool orderNotifications;
  final bool deliveryNotifications;
  final bool inventoryAlerts;

  const AppSettings({
    this.language = 'English (US)',
    this.currency = 'USD',
    this.orderNotifications = true,
    this.deliveryNotifications = true,
    this.inventoryAlerts = false,
  });

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      language: (map['language'] ?? 'English (US)').toString(),
      currency: (map['currency'] ?? 'USD').toString(),
      orderNotifications: map['orderNotifications'] as bool? ?? true,
      deliveryNotifications: map['deliveryNotifications'] as bool? ?? true,
      inventoryAlerts: map['inventoryAlerts'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'language': language,
      'currency': currency,
      'orderNotifications': orderNotifications,
      'deliveryNotifications': deliveryNotifications,
      'inventoryAlerts': inventoryAlerts,
    };
  }
}
