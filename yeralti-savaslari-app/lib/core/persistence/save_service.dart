import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/mining/domain/models/player_state_model.dart';
import '../../core/utils/log.dart';

class SaveService {
  static const String _playerKey = 'derin_kazi_player_save_v1';

  static Future<void> savePlayer(PlayerStateModel player) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(player.toJson());
      await prefs.setString(_playerKey, jsonStr);
    } catch (e) { logError('save_service', e); }
  }

  static Future<PlayerStateModel?> loadPlayer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_playerKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(jsonStr);
        return PlayerStateModel.fromJson(data);
      }
    } catch (e) { logError('save_service', e); }
    return null;
  }

  static const String _questsKey = 'derin_kazi_quests_save_v1';
  static const String _questRoundKey = 'derin_kazi_quest_round_v1';

  static Future<void> saveQuests(List<dynamic> questsJson, int round) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_questsKey, jsonEncode(questsJson));
      await prefs.setInt(_questRoundKey, round);
    } catch (e) { logError('save_service', e); }
  }

  static Future<Map<String, dynamic>?> loadQuests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final questsStr = prefs.getString(_questsKey);
      final round = prefs.getInt(_questRoundKey);
      if (questsStr != null) {
        return {
          'quests': jsonDecode(questsStr) as List<dynamic>,
          'round': round ?? 1,
        };
      }
    } catch (e) { logError('save_service', e); }
    return null;
  }

  static Future<void> clearSave() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_playerKey);
      await prefs.remove(_questsKey);
      await prefs.remove(_questRoundKey);
      await prefs.remove('derin_kazi_quest_reset_v1'); // eski sürümden kalan anahtar
    } catch (e) { logError('save_service', e); }
  }
}
