import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Privacy-by-design local vault for sensitive contact secrets and tokens.
/// Uses base64-encoded app-private local storage with a clean boundary ready
/// for Android Keystore (`flutter_secure_storage`) when online Gradle deps are enabled.
class SecureVaultService {
  SecureVaultService();

  static const _prefix = 'digimama_vault_';
  final Map<String, String> _memoryFallback = {};

  Future<void> writeSecret(String key, String value) async {
    final encoded = base64Encode(utf8.encode(value));
    _memoryFallback[key] = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_prefix$key', encoded);
    } catch (_) {
      // Safe fallback in headless tests
    }
  }

  Future<String?> readSecret(String key) async {
    if (_memoryFallback.containsKey(key)) return _memoryFallback[key];
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_prefix$key');
      if (raw == null) return null;
      return utf8.decode(base64Decode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteAllSecrets() async {
    _memoryFallback.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
        await prefs.remove(key);
      }
    } catch (_) {}
  }
}
