import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class StorageService {
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);
  Future<void> remove(String key);
  Future<void> clear();
}

class PersistentStorageService implements StorageService {
  Future<SharedPreferences> get _preferences => SharedPreferences.getInstance();

  @override
  Future<void> setString(String key, String value) async {
    final preferences = await _preferences;
    await preferences.setString(key, value);
  }

  @override
  Future<String?> getString(String key) async {
    final preferences = await _preferences;
    return preferences.getString(key);
  }

  @override
  Future<void> remove(String key) async {
    final preferences = await _preferences;
    await preferences.remove(key);
  }

  @override
  Future<void> clear() async {
    final preferences = await _preferences;
    await preferences.clear();
  }
}

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<void> clear() => _storage.deleteAll();
}

class InMemoryStorageService implements StorageService {
  final Map<String, String> _storage = {};

  @override
  Future<void> setString(String key, String value) async {
    _storage[key] = value;
  }

  @override
  Future<String?> getString(String key) async {
    return _storage[key];
  }

  @override
  Future<void> remove(String key) async {
    _storage.remove(key);
  }

  @override
  Future<void> clear() async {
    _storage.clear();
  }
}
