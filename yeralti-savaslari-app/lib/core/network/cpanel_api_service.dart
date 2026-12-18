import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? fromData) {
    return ApiResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: fromData != null && json['data'] != null ? fromData(json['data']) : json['data'] as T?,
    );
  }
}

class CPanelApiService {
  final http.Client _client;
  final String baseUrl;

  // Oturum token'ı tüm örnekler arasında paylaşılır: matchmaking ve oda
  // servisleri ayrı örnekler oluştursa da aynı oturumu kullanır.
  static String? _sharedToken;

  CPanelApiService({
    http.Client? client,
    String? baseUrl,
    String? authToken,
  })  : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? AppConfig.cpanelBaseUrl {
    if (authToken != null) _sharedToken = authToken;
  }

  String? get authToken => _sharedToken;

  void setAuthToken(String? token) {
    _sharedToken = token;
  }

  Map<String, String> _headers({bool isJson = false}) {
    final map = <String, String>{};
    if (isJson) {
      map['Content-Type'] = 'application/json; charset=utf-8';
    }
    if (authToken != null && authToken!.isNotEmpty) {
      map['Authorization'] = 'Bearer $authToken';
    }
    return map;
  }

  // 1. Oyuncu Giriş & Kayıt
  Future<ApiResponse<Map<String, dynamic>>> loginOrRegister({
    required String username,
    String? playerTag,
  }) async {
    return _post('auth.php?action=login_or_register', {
      'username': username,
      'player_tag': ?playerTag,
    });
  }

  // 2. #TAG ile Arkadaş Ara
  Future<ApiResponse<List<dynamic>>> searchPlayersByTag(String tag) async {
    return _get('friends.php?action=search_tag&tag=${Uri.encodeComponent(tag)}');
  }

  // 3. 6 Haneli Kod ile Oda Oluştur
  Future<ApiResponse<Map<String, dynamic>>> createRoom({
    required int playerId,
    required String roomName,
    required String mode,
    int maxPlayers = 4,
    int stageNumber = 1,
  }) async {
    return _post('rooms.php?action=create_room', {
      'player_id': playerId,
      'room_name': roomName,
      'mode': mode,
      'max_players': maxPlayers,
      'stage_number': stageNumber,
    });
  }

  // 4. 6 Haneli Kod ile Odaya Katıl
  Future<ApiResponse<Map<String, dynamic>>> joinRoom({
    required int playerId,
    required String roomCode,
  }) async {
    return _post('rooms.php?action=join_room', {
      'player_id': playerId,
      'room_code': roomCode,
    });
  }

  // 5. Oda Detayı & Madencileri Getir
  Future<ApiResponse<Map<String, dynamic>>> getRoomDetails(int roomId) async {
    return _get('rooms.php?action=get_room_details&room_id=$roomId');
  }

  // 6. Canlı Maç Olayı Gönder (Kutu Kırma, Ateş Etme)
  Future<ApiResponse<Map<String, dynamic>>> pushGameEvent({
    required int roomId,
    required int playerId,
    required String eventType,
    required Map<String, dynamic> payload,
  }) async {
    return _post('game_sync.php?action=push_event', {
      'room_id': roomId,
      'player_id': playerId,
      'event_type': eventType,
      'payload': payload,
    });
  }

  // 7. Yeni Olayları Çek (Polling)
  Future<ApiResponse<List<dynamic>>> fetchGameEvents({
    required int roomId,
    required int lastEventId,
  }) async {
    return _get('game_sync.php?action=fetch_events&room_id=$roomId&last_event_id=$lastEventId');
  }

  // 8. Küresel Hızlı Eşleşme: Kuyruğa Katıl
  Future<ApiResponse<Map<String, dynamic>>> enqueueGlobalMatch({
    required int playerId,
    required String username,
    required String countryCode,
    int maxPlayers = 4,
  }) async {
    return _post('matchmaking.php?action=enqueue', {
      'player_id': playerId,
      'username': username,
      'country_code': countryCode,
      'max_players': maxPlayers,
    });
  }

  // 9. Küresel Hızlı Eşleşme: Durum Sorgula
  Future<ApiResponse<Map<String, dynamic>>> pollGlobalMatch({
    required int roomId,
    required int playerId,
  }) async {
    return _get('matchmaking.php?action=poll&room_id=$roomId&player_id=$playerId');
  }

  // 10. Küresel Hızlı Eşleşme: Kuyruktan Çık
  Future<ApiResponse<Map<String, dynamic>>> leaveGlobalMatch({
    required int roomId,
    required int playerId,
  }) async {
    return _post('matchmaking.php?action=leave', {
      'room_id': roomId,
      'player_id': playerId,
    });
  }

  // 11. Hesap ve Verileri Kalıcı Olarak Sil (Play Store Zorunlu)
  Future<ApiResponse<Map<String, dynamic>>> deleteAccount() async {
    return _post('auth.php?action=delete_account', {});
  }

  // 12. Oyuncu Bildir (UGC Play Store Uyumlu)
  Future<ApiResponse<Map<String, dynamic>>> reportPlayer({
    required int reportedPlayerId,
    required String reason,
    String details = '',
  }) async {
    return _post('report.php', {
      'reported_player_id': reportedPlayerId,
      'reason': reason,
      'details': details,
    });
  }

  // --- YARDIMCI HTTP METOTLARI ---
  Future<ApiResponse<T>> _get<T>(String endpoint) async {
    try {
      final uri = Uri.parse('$baseUrl/$endpoint');
      final response = await _client
          .get(uri, headers: _headers())
          .timeout(AppConfig.apiTimeout);
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return ApiResponse.fromJson(json, (d) => d as T);
    } catch (e) {
      return ApiResponse(success: false, message: 'Bağlantı hatası: $e', data: null);
    }
  }

  Future<ApiResponse<T>> _post<T>(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('$baseUrl/$endpoint');
      final response = await _client
          .post(
            uri,
            headers: _headers(isJson: true),
            body: jsonEncode(body),
          )
          .timeout(AppConfig.apiTimeout);

      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return ApiResponse.fromJson(json, (d) => d as T);
    } catch (e) {
      return ApiResponse(success: false, message: 'Bağlantı hatası: $e', data: null);
    }
  }
}
