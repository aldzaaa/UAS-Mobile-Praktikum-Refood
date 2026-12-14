import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan token Sanctum di perangkat supaya user tetap login setelah app ditutup.
/// (Untuk produksi, pertimbangkan flutter_secure_storage.)
class TokenStorage {
  TokenStorage(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'auth_token';

  String? get token => _prefs.getString(_key);
  bool get hasToken => (token ?? '').isNotEmpty;

  Future<void> save(String token) => _prefs.setString(_key, token);
  Future<void> clear() => _prefs.remove(_key);
}
