import 'package:flutter/foundation.dart';

import '../utils/formatters.dart';
import 'storage_service.dart';

/// Manages the selected application currency persisted in [StorageService].
class CurrencyService extends ChangeNotifier {
  CurrencyService({StorageService? storageService})
    : _storageService = storageService ?? PersistentStorageService();

  static const String storageKey = 'settings_currency';

  final StorageService _storageService;
  String _currencyCode = 'USD';

  String get currencyCode => _currencyCode;
  String get symbol => Formatters.currencySymbol(_currencyCode);

  Future<void> load() async {
    final stored = await _storageService.getString(storageKey);
    if (stored != null && stored.isNotEmpty) {
      _currencyCode = stored;
      notifyListeners();
    }
  }

  Future<void> setCurrency(String code) async {
    _currencyCode = code;
    await _storageService.setString(storageKey, code);
    notifyListeners();
  }

  String format(double amount) =>
      Formatters.formatCurrency(amount, currency: _currencyCode);
}
