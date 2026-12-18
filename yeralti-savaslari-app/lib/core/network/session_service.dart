import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'cpanel_api_service.dart';

/// Sunucu oturumunu (Bearer token + oyuncu ID) yönetir.
///
/// Token, SharedPreferences yerine işletim sisteminin güvenli deposunda
/// (Android Keystore / iOS Keychain) saklanır. Depo kullanılamıyorsa
/// (ör. test ortamı) hata fırlatmaz, oturum yalnızca o çalıştırma için geçerli olur.
class SessionService {
  static const String _tokenKey = 'derin_kazi_session_token';
  static const String _playerIdKey = 'derin_kazi_session_player_id';

  final FlutterSecureStorage _storage;

  SessionService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> readToken() => _read(_tokenKey);

  Future<int?> readPlayerId() async => int.tryParse(await _read(_playerIdKey) ?? '');

  Future<void> clear() async {
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _playerIdKey);
    } catch (e) {
      if (kDebugMode) debugPrint('SessionService.clear: $e');
    }
  }

  /// Giriş yapar veya ilk kez kayıt olur ve token'ı API servisine tanıtır.
  /// Başarılıysa true döner; sunucuya ulaşılamazsa false (oyun çevrimdışı sürer).
  Future<bool> ensureSession(
    CPanelApiService api, {
    required String username,
  }) async {
    final storedToken = await readToken();
    if (storedToken != null && storedToken.isNotEmpty) {
      api.setAuthToken(storedToken);
    }

    final res = await api.loginOrRegister(username: username);
    final data = res.data;
    if (!res.success || data == null) return false;

    // Yeni kayıtta sunucu düz token'ı yalnızca bir kez döner; mevcut oturumda dönmez.
    final newToken = data['auth_token']?.toString();
    final token = (newToken != null && newToken.isNotEmpty) ? newToken : storedToken;
    final playerId = int.tryParse('${data['id']}');
    if (token == null || token.isEmpty || playerId == null) return false;

    await _write(_tokenKey, token);
    await _write(_playerIdKey, playerId.toString());
    api.setAuthToken(token);
    return true;
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      if (kDebugMode) debugPrint('SessionService.read: $e');
      return null;
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      if (kDebugMode) debugPrint('SessionService.write: $e');
    }
  }
}
